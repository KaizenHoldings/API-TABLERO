

SELECT DISTINCT 'DEVO' AS TIPO_DOC,
       D.NRO_DOC,
       D.FEC_EMIS,
       D.FEC_VENC,
       D.CO_CLI,
       CL.CLI_DES,
       CL.RIF,
       CL.tip_cli,
       D.CO_VEN,
       V.VEN_DES,
       se.seg_des AS CANAL,
       t.des_tipo AS LISTA_PRECIO,
       '' AS CO_ART,
       d.observa AS ART_DES,
       0 AS total_art,
       '' AS co_alma,
       '' AS des_sub,
       0 AS PREC_VTA, 
       D.total_bruto * -1 AS MTO_BRU,
       D.TASA,
       0 AS PREC_USD,
       CONVERT(decimal(18, 2), (d.total_bruto / D.TASA) * -1) AS NETO_USD, 
	   CONVERT(decimal(18, 2), d.total_bruto / tb.tasa_aux * -1) AS NETO_PRL
FROM saDocumentoVenta D 
LEFT JOIN saCliente CL ON D.CO_CLI = CL.CO_CLI 
LEFT JOIN SAVENDEDOR V ON D.CO_VEN = V.CO_VEN
LEFT JOIN saTipoCliente t ON CL.tip_cli = t.tip_cli
LEFT JOIN saSegmento se ON CL.co_seg = se.co_seg
left join OPENQUERY( SRV_REMOTE,  'select * from EMP014_A.dbo.tasa_bi') tb on CONVERT(DATE,D.fec_emis) = tb.fecha

WHERE d.anulado = 0 
  AND D.co_tipo_doc in ('N/CR', 'N/DB')
  AND (UPPER(d.observa) like '%DEVOL%'
       OR UPPER(d.observa) like '%DEVUELTO%')
  AND D.FEC_EMIS > '2026-01-01'

UNION

SELECT DISTINCT 'DEVO' AS TIPO_DOC,
       D.NRO_DOC,
       D.FEC_EMIS,
       D.FEC_VENC,
       D.CO_CLI,
       CL.CLI_DES,
       CL.RIF,
       CL.tip_cli,
       D.CO_VEN,
       V.VEN_DES,
       se.seg_des AS CANAL,
       t.des_tipo AS LISTA_PRECIO,
       '' AS CO_ART,
       d.observa AS ART_DES,
       0 AS total_art,
       '' AS co_alma,
       '' AS des_sub,
       0 AS PREC_VTA, 
       D.total_bruto * -1 AS MTO_BRU,
       D.TASA,
       0 AS PREC_USD,
       CONVERT(decimal(18, 2), (d.total_bruto / D.TASA) * -1) AS NETO_USD, 
	   CONVERT(decimal(18, 2), d.total_bruto / tb.tasa_aux * -1) AS NETO_PRL
FROM saDocumentoVenta D 
LEFT JOIN saCliente CL ON D.CO_CLI = CL.CO_CLI 
LEFT JOIN SAVENDEDOR V ON D.CO_VEN = V.CO_VEN
LEFT JOIN saTipoCliente t ON CL.tip_cli = t.tip_cli
LEFT JOIN saSegmento se ON CL.co_seg = se.co_seg
left join OPENQUERY( SRV_REMOTE,  'select * from EMP014_A.dbo.tasa_bi') tb on CONVERT(DATE,D.fec_emis) = tb.fecha
WHERE d.anulado = 0 
  AND D.FEC_EMIS > '2026-01-01'
  AND D.co_tipo_doc in ('N/CR', 'N/DB')
  AND (UPPER(d.observa)NOT LIKE '%DEVOL%'
  AND UPPER(d.observa) NOT LIKE '%DEVUELTO%')
  AND (UPPER(d.observa) LIKE '%DESC%'
       OR UPPER(d.observa) LIKE '%DPP%'
       OR UPPER(d.observa) LIKE '%SELL OUT%'
       OR UPPER(d.observa) LIKE 'N/C%'
	   OR UPPER(d.observa) LIKE 'DCTO%'
	   OR UPPER(d.observa) LIKE 'CENDIS%'
	   OR UPPER(d.observa) LIKE 'DPC%'
	   OR UPPER(d.observa) LIKE 'DPSP%'
	   OR UPPER(d.observa) LIKE 'DSCTO%'
	   OR UPPER(d.observa) LIKE 'DOC%')

UNION

SELECT DISTINCT 'GIRO' AS TIPO_DOC,
    D.NRO_DOC,
    D.FEC_EMIS,
    D.FEC_VENC,
    D.CO_CLI,
    CL.CLI_DES,
    CL.RIF,
    CL.tip_cli,
    D.CO_VEN,
    V.VEN_DES,
        se.seg_des AS CANAL,
     t.des_tipo AS LISTA_PRECIO,
        '' AS CO_ART,
     d.observa AS ART_DES,
     0 as total_art,
     ''  AS co_alma,
     '' AS des_sub,
     0 AS PREC_VTA ,
     D.total_bruto as MTO_BRU,
     D.TASA,
     0 AS PREC_USD,
       CONVERT(decimal(18, 2), 
		(CASE 
			WHEN D.co_tipo_doc  = 'N/CR' THEN (d.total_bruto / D.TASA) * -1
			WHEN D.co_tipo_doc  = 'N/DB' THEN (d.total_bruto / D.TASA)
			ELSE (d.total_bruto / D.TASA) 
		END)
		) AS NETO_USD,
       CONVERT(decimal(18, 2), 
		(CASE 
			WHEN D.co_tipo_doc = 'N/CR' THEN (d.total_bruto / tb.tasa_aux) * -1
			WHEN D.co_tipo_doc = 'N/DB' THEN (d.total_bruto / tb.tasa_aux)
			ELSE (d.total_bruto / tb.tasa_aux) 
		END)
		) AS NETO_PRL
FROM saDocumentoVenta D 
LEFT JOIN saCliente CL ON D.CO_CLI = CL.CO_CLI 
LEFT JOIN SAVENDEDOR V ON D.CO_VEN = V.CO_VEN
LEFT JOIN saTipoCliente t ON CL.tip_cli = t.tip_cli
LEFT JOIN saSegmento se ON CL.co_seg = se.co_seg
left join OPENQUERY( SRV_REMOTE,  'select * from EMP014_A.dbo.tasa_bi') tb on CONVERT(DATE,D.fec_emis) = tb.fecha

WHERE d.anulado = 0  
  AND D.co_tipo_doc in ('GIRO')
  AND (UPPER(d.observa) NOT LIKE '%DEVOL%'
       AND UPPER(d.observa) NOT LIKE '%DEVUELTO%')
  AND (d.observa NOT LIKE '%DESC%'
       AND d.observa NOT LIKE '%DPP%'
       AND d.observa NOT LIKE '%SELL OUT%'
       AND d.observa NOT LIKE 'N/C%'
	   AND d.observa NOT LIKE 'DCTO%'
	   AND d.observa NOT LIKE 'CENDIS%'
	   AND d.observa NOT LIKE 'DPC%'
	   AND d.observa NOT LIKE 'DPSP%'
	   AND d.observa NOT LIKE 'DSCTO%'
	   AND d.observa NOT LIKE 'DOC%')
  AND D.FEC_EMIS > '2026-01-01'
  AND CL.CLI_DES <> 'CORPORACION INVECA, C.A.'

UNION

SELECT DISTINCT 'OTRO' AS TIPO_DOC,
    D.NRO_DOC,
    D.FEC_EMIS,
    D.FEC_VENC,
    D.CO_CLI,
    CL.CLI_DES,
    CL.RIF,
    CL.tip_cli,
    D.CO_VEN,
    V.VEN_DES,
        se.seg_des AS CANAL,
     t.des_tipo AS LISTA_PRECIO,
        '' AS CO_ART,
     d.observa AS ART_DES,
     0 as total_art,
     ''  AS co_alma,
     '' AS des_sub,
     0 AS PREC_VTA ,
     D.total_bruto as MTO_BRU,
     D.TASA,
     0 AS PREC_USD,
       CONVERT(decimal(18, 2), 
		(CASE 
			WHEN D.co_tipo_doc  = 'N/CR' THEN (d.total_bruto / D.TASA) * -1
			WHEN D.co_tipo_doc  = 'N/DB' THEN (d.total_bruto/ D.TASA)
			ELSE (d.total_bruto / D.TASA) -- Para manejar cualquier otro caso, puedes dejarlo sin cambios o poner otra lógica
		END)
		) AS NETO_USD,
       CONVERT(decimal(18, 2), 
		(CASE 
			WHEN D.co_tipo_doc = 'N/CR' THEN (d.total_bruto / tb.tasa_aux) * -1
			WHEN D.co_tipo_doc  = 'N/DB' THEN (d.total_bruto / tb.tasa_aux)
			ELSE (d.total_bruto / tb.tasa_aux) -- Para manejar cualquier otro caso, puedes dejarlo sin cambios o poner otra lógica
		END)
		) AS NETO_PRL
FROM saDocumentoVenta D 
LEFT JOIN saCliente CL ON D.CO_CLI = CL.CO_CLI 
LEFT JOIN SAVENDEDOR V ON D.CO_VEN = V.CO_VEN
LEFT JOIN saTipoCliente t ON CL.tip_cli = t.tip_cli
LEFT JOIN saSegmento se ON CL.co_seg = se.co_seg
left join OPENQUERY( SRV_REMOTE,  'select * from EMP014_A.dbo.tasa_bi') tb on CONVERT(DATE,D.fec_emis) = tb.fecha
WHERE d.anulado = 0  
  AND D.co_tipo_doc in ('N/CR', 'N/DB')
  AND (UPPER(d.observa) NOT LIKE '%DEVOL%'
       AND UPPER(d.observa) NOT LIKE '%DEVUELTO%')
  AND (d.observa NOT LIKE '%DESC%'
       AND d.observa NOT LIKE '%DPP%'
       AND d.observa NOT LIKE '%SELL OUT%'
       AND d.observa NOT LIKE 'N/C%'
	   AND d.observa NOT LIKE 'DCTO%'
	   AND d.observa NOT LIKE 'CENDIS%'
	   AND d.observa NOT LIKE 'DPC%'
	   AND d.observa NOT LIKE 'DPSP%'
	   AND d.observa NOT LIKE 'DSCTO%'
	   AND d.observa NOT LIKE 'DOC%')
  AND D.FEC_EMIS > '2026-01-01'
  AND CL.CLI_DES <> 'CORPORACION INVECA, C.A.'