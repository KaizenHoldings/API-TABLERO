use INVECA_A;
go

SELECT        'DEVO' AS TIPO_DOC,
               R.doc_num,
			   F.FEC_EMIS,
			   F.FEC_VENC,
			   F.CO_CLI,
			   CL.CLI_DES,
			   CL.RIF,
			   CL.TELEFONOS,
			   CL.tip_cli,
			   F.CO_VEN,
			   V.VEN_DES,
			   t .des_tipo,
			   R.CO_ART,
			   A.ART_DES, 
               CONVERT(decimal(15, 0), R.TOTAL_ART) * - 1 AS total_art,
			   r.co_alma,
			   al.des_alma,
			   R.PREC_VTA * - 1 AS PREC_VTA,
			   R.RENG_NETO * - 1 AS RENG_NETO,
			   F.TASA,
			   tb.tasa_aux as tasa_paralelo,
	           CONVERT(decimal(18, 2), (F.TASA+TB.TASA_AUX)/2) AS tasa_promedio,
			   CONVERT(decimal(18, 2), (R.PREC_VTA / F.TASA) * - 1) AS PREC_USD,
			   0 AS NETO_USD,
			   CONVERT(decimal(18, 2), R.RENG_NETO / tb.tasa_aux) AS NETO_PRL,
    ISNULL(
        CASE 
            WHEN TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2)) = 0 THEN 0 
            ELSE TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2))
        END, 0) AS descuento,
		ISNULL(
			 CASE 
				WHEN TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2)) = 0 THEN CONVERT(decimal(18, 2), (R.RENG_NETO / F.TASA) * - 1)
				WHEN TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2)) = 100 THEN 0
				ELSE CONVERT(decimal(18, 2), (R.RENG_NETO / F.TASA) / ((100 - TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2))) / 100))
			 END,
		CONVERT(decimal(18, 2), (R.RENG_NETO / F.TASA) * - 1)
				) AS NETO_USD_SDESC,
	ISNULL(
		CASE 
			WHEN TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2)) = 0 THEN CONVERT(decimal(18, 2), R.RENG_NETO / TB.tasa_aux)
			WHEN TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2)) = 100 THEN CONVERT(decimal(18, 2), ((r.prec_vta* r.total_art) / TB.tasa_aux))
			ELSE CONVERT(decimal(18, 2), (R.RENG_NETO / TB.tasa_aux) / ((100 - TRY_CAST(LTRIM(RTRIM(r.porc_desc)) AS decimal(18, 2))) / 100))
		END, 
		CONVERT(decimal(18, 2), R.RENG_NETO / TB.tasa_aux)
				) AS NETO_PRL_SDESC,
			   CASE R.co_art
			   WHEN 'V2099999904'  THEN 0 /*b*/
	           WHEN 'V0725990853' THEN R.total_art/k.CASEPACK /*b*/
	           WHEN 'V0725990854' THEN R.total_art /*b*/
	           WHEN 'V0725990858' THEN R.total_art/k.CASEPACK/*b*/
	           ELSE CASE R.co_uni 
	           WHEN 'UNIDAD' THEN R.total_art/k.CASEPACK /*b*/
	           WHEN 'MANGAS' THEN R.total_art/k.CASEPACK /*b*/
	           WHEN 'UND' THEN R.total_art/k.CASEPACK
	           WHEN 'POT' THEN R.total_art/k.CASEPACK /*b*/
	           WHEN 'BOLSAS' THEN R.total_art/k.CASEPACK /*b*/
	           WHEN 'CAJAS' THEN R.total_art /*b*/
	           WHEN 'CAJ' THEN R.total_art /*b*/
	           WHEN '02' THEN R.total_art /*b*/
	           WHEN '11' THEN R.total_art /*b*/
	           WHEN '09' THEN R.total_art/k.CASEPACK /*b*/
	           WHEN '12'THEN R.total_art  /*b*/
	           WHEN 'BOLSON'THEN R.total_art/*b*/
	           END  END AS NUMERO_CAJAS1,
			   (k.KILOS) as KILOS,
			   se.seg_des as CANAL,
	x.des_tipo as LISTA_PRECIO,
	r.lote_asignado,
	R.comentario as MOTIVO_DEVO
FROM           saDevolucionClienteReng R 
               LEFT JOIN saDevolucionCliente F ON R.doc_num = F.doc_num
			   LEFT JOIN saCliente CL ON F.CO_CLI = CL.CO_CLI
			   LEFT JOIN saArticulo A ON R.CO_ART = A.CO_ART
			   LEFT JOIN saVendedor V ON F.CO_VEN = V.CO_VEN
			   LEFT JOIN saAlmacen al ON r.co_alma = al.co_alma
			   LEFT JOIN saTipoCliente t ON cl.tip_cli = t .tip_cli
			   LEFT JOIN OPENQUERY( SRV_REMOTE,  'SELECT * FROM emp009_a.dbo.KEY_PR') k ON R.CO_ART = k.CODIGO_PROFIT
	           left join saSegmento se on cl.co_seg = se.co_seg
               left join saTipoCliente x on cl.tip_cli = x.tip_cli
			   left join OPENQUERY( SRV_REMOTE,  'select * from EMP014_A.dbo.tasa_bi') tb on CONVERT(DATE,f.fec_emis) = tb.fecha




