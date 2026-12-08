
use inveca_a;
go 


SELECT distinct R.reng_num,
			   'NOTA' AS TIPO_DOC, 
               R.doc_num,
			   F.FEC_EMIS,
			   F.FEC_VENC,
			   F.CO_CLI,
			   CL.CLI_DES,
			   CL.RIF,
			   CL.TELEFONOS,
			   CL.TIP_cli,
			   F.CO_VEN,
			   V.VEN_DES,
			   t .des_tipo,
			   R.CO_ART,
			   A.ART_DES, 
               CONVERT(decimal(15, 0), R.TOTAL_ART) AS total_art,
			   r.co_alma,
			   al.des_alma,
			   R.PREC_VTA,
			   R.RENG_NETO,
			   F.TASA,
			   CONVERT(decimal(18, 2), (R.PREC_VTA / F.TASA)) AS PREC_USD,
			   CONVERT(decimal(18, 2), R.RENG_NETO / F.TASA) AS NETO_USD,
			   CONVERT(decimal(18, 2), R.RENG_NETO / tb.tasa_aux) AS NETO_PRL,
			   CASE CL.cli_des 
	           WHEN 'INVERSIONES ARASI C.A.' THEN 0 
	           WHEN 'MOVING FOOD CL SPA' THEN 0 /*b*/
	           WHEN 'TROPICAL DEL CAMPO' THEN 0 /*b*/
	           ELSE CASE R.co_art WHEN 'V2099999904'  THEN 0 /*b*/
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
	           END  END END AS NUMERO_CAJAS1,
			   se.seg_des as CANAL,
	       x.des_tipo as LISTA_PRECIO,
	       r.lote_asignado
FROM saNotaEntregaVentaReng R 
     LEFT JOIN saNotaEntregaVenta F ON R.doc_num = F.doc_num
	 LEFT JOIN saCLIENTE CL ON F.CO_CLI = CL.CO_CLI
	 LEFT JOIN saArticulo A ON R.CO_ART = A.CO_ART 
	 LEFT JOIN saVendedor V ON F.CO_VEN = V.CO_VEN 
	 LEFT JOIN saAlmacen al ON  r.co_alma = al.co_alma
	 LEFT JOIN saTipoCliente t ON cl.tip_cli = t.tip_cli 
	 lEFT JOIN OPENQUERY( SRV_REMOTE,  'SELECT * FROM emp009_a.dbo.KEY_PR') k ON R.CO_ART = k.CODIGO_PROFIT
	 left join OPENQUERY( SRV_REMOTE,  'select * from EMP014_A.dbo.tasa_bi') tb on CONVERT(DATE,f.fec_emis) = tb.fecha
	 left join saSegmento se on cl.co_seg = se.co_seg
         left join saTipoCliente x on cl.tip_cli = x.tip_cli
WHERE f.anulado = 0 AND r.pendiente > 0
	  and cl.cli_des <> 'CORPORACION INVECA, C.A.';
