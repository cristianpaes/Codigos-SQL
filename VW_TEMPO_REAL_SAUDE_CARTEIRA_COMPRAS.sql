--DROP VIEW VW_TEMPO_REAL_SAUDE_CARTEIRA_COMPRAS 
--CREATE VIEW VW_TEMPO_REAL_SAUDE_CARTEIRA_COMPRAS as 

--saude da carteira tempo real
select 
x.NUMCOTACAO,format(data_startcompras,'dd/MM/yyyy') as dt_compras,format(GETDATE(),'dd/MM/yyyy') as dt_atual,
x.dias_atrasado,
(case
	when x.dias_atrasado <= 1 and x.AD_CODTIPOPER=403 then 'No Prazo'
	when x.dias_atrasado <= 7 and x.AD_CODTIPOPER=400 then 'No Prazo'
	else
	'Fora do Prazo'
end) as st,
concat(x.AD_CODTIPOPER,' - ',x.AD_DESCTIPOPER) as oper,x.CODPROD,x.DESCRPROD,
(case
	when x.class_grupo='Serviços' and x.IDENTIFICACAO='SPOT' then CONCAT(x.class_grupo,' - ',x.IDENTIFICACAO)
	when x.class_grupo='Indiretos' and x.IDENTIFICACAO='CONTRATO' then x.class_grupo
	when x.class_grupo='Serviços' and x.IDENTIFICACAO='<SEM PROJETO>' then ' '
	when x.class_grupo='Serviços' and x.IDENTIFICACAO='CONTRATO' then ' '
	else 
	x.class_grupo
end) as 'Nova Classe'
from (
		select
		co.DHINIC as data_startcompras,
		DateDiff(day,co.DHINIC,GETDATE()) AS dias_atrasado,
		co.NUMCOTACAO,itc.CODPROD,p.DESCRPROD,
		(case when GR.AD_CLASSGRUPO = 'DIR' then 'Diretos'
			when GR.AD_CLASSGRUPO = 'IND' then 'Indiretos'
			when GR.AD_CLASSGRUPO = 'SERV' then 'Serviços'
		end) as class_grupo,
		prj.IDENTIFICACAO,
		--itc.DTCOLETAPRECO,
		--co.SITUACAO as stcot,
		--itc.SITUACAO as stprod,itc.CODPROD,
		--co.*,itc.*
		(SELECT C.CODTIPOPER
			FROM TGFCAB C 
			LEFT JOIN TGFTOP TP ON C.CODTIPOPER = TP.CODTIPOPER AND C.DHTIPOPER = TP.DHALTER
			WHERE C.NUMCOTACAO = ITC.NUMCOTACAO) AS AD_CODTIPOPER,
		(SELECT TP.DESCROPER 
			FROM TGFCAB C 
			LEFT JOIN TGFTOP TP ON C.CODTIPOPER = TP.CODTIPOPER AND C.DHTIPOPER = TP.DHALTER
			WHERE C.NUMCOTACAO = ITC.NUMCOTACAO) AS AD_DESCTIPOPER
		from TGFCOT co
		left join TGFITC itc on co.NUMCOTACAO=itc.NUMCOTACAO
		left join TGFPRO p on itc.CODPROD=p.CODPROD
		left join TGFGRU gr on P.CODGRUPOPROD=gr.CODGRUPOPROD
		left join TCSPRJ prj on co.CODPROJ = prj.CODPROJ
		where 
		co.DHINIC >= '01/01/2024' and co.DHINIC <=  GETDATE()
		and co.SITUACAO not in ('C','F') 	-- r - precificado,  p - aberto, a - aprovado
		and ((select  COUNT(*)
				from tgfitc xitc where xitc.NUMCOTACAO=co.NUMCOTACAO and xitc.CODPROD=itc.CODPROD
		)) = 1
) as x