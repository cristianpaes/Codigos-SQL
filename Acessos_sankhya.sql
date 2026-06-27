SELECT 
    ACESSO.CODUSU,
    ACESSO.NOMEUSU,
    ACESSO.NOMEGRUPO,
    ACESSO.CODGRUPO,
    ACESSO.IDACESSO,
    ACESSO.PATH,
    ACESSO.NUCONTROLE,
    ACESSO.DESCRCONTROLE
FROM (
    SELECT 
        USU.CODUSU,
        USU.NOMEUSU,
        CON.NUCONTROLE,
        CON.DESCRCONTROLE,
        GRU.NOMEGRUPO,
        GRU.CODGRUPO,
        PER.IDACESSO,
        sankhya.MONTA_PATH_CONTROLE(CON.NUCONTROLE, NULL) AS PATH,
        MAX(CASE WHEN PER.CODUSU > 0 THEN PER.ACESSO ELSE NULL END) AS ACESSO_USU,
        MAX(CASE WHEN PER.CODGRUPO > 0 THEN PER.ACESSO ELSE NULL END) AS ACESSO_GRU
    FROM 
        TDDPER PER
        INNER JOIN TSIUSU USU ON 1 = 1
        INNER JOIN TSIGRU GRU ON GRU.CODGRUPO = USU.CODGRUPO
        INNER JOIN (
            SELECT 
                C.DESCRCONTROLE,
                C.NUCONTROLE,
                CAST(P.VALOR AS VARCHAR(100)) AS RESOURCEID
            FROM TRDCON C
            INNER JOIN TRDPCO P ON P.NUCONTROLE = C.NUCONTROLE
            WHERE 
                C.TIPOCONTROLE = 'MN'
                AND P.NOME = 'resourceID'
                AND C.NUCONTROLE = (
                    SELECT MAX(C2.NUCONTROLE)
                    FROM TRDCON C2
                    WHERE 
                        C2.TIPOCONTROLE = 'MN'
                        AND EXISTS (
                            SELECT 1
                            FROM TRDPCO P2
                            WHERE 
                                P2.NUCONTROLE = C2.NUCONTROLE
                                AND P2.NOME = 'resourceID'
                                AND CAST(P2.VALOR AS VARCHAR(100)) = CAST(P.VALOR AS VARCHAR(100))
                                AND EXISTS (
                                    SELECT 1
                                    FROM TRDFCO FCO
                                    WHERE C2.NUCONTROLE = FCO.NUCONTROLEFILHO
                                )
                        )
                )
        ) CON ON CON.RESOURCEID = PER.IDACESSO
    WHERE 
        --GRU.CODGRUPO IN (:P_GRUPO)
       -- AND 
		(
            (PER.CODGRUPO > 0 AND PER.CODGRUPO = GRU.CODGRUPO)
            OR (PER.CODUSU > 0 AND PER.CODUSU = USU.CODUSU)
        )
        AND FORMAT(ISNULL(USU.DTLIMACESSO, GETDATE()), 'dd/MM/yyyy') >= FORMAT(GETDATE(), 'dd/MM/yyyy')
        AND ISNULL(USU.DTLIMACESSO, GETDATE()) >= GETDATE()
    GROUP BY 
        USU.CODUSU,
        USU.NOMEUSU,
        GRU.NOMEGRUPO,
        GRU.CODGRUPO,
        PER.IDACESSO,
        CON.DESCRCONTROLE,
        CON.NUCONTROLE
) AS ACESSO
--WHERE 
	--CODUSU= 84
   --(:P_CODUSU IS NULL OR CODUSU = :P_CODUSU)
ORDER BY DESCRCONTROLE;
