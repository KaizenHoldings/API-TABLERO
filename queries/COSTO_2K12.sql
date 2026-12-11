SELECT *
FROM
(
    SELECT
        a.co_art,
        a.art_des,
        a.fecha_reg,
        b.co_uni,
        a.relac_unidad,

COALESCE(UltFactura.fe_us_in, UltPrecio.fe_us_in, a.fecha_reg) AS fec_ult_om,

COALESCE(UltFactura.prec_vta, UltPrecio.monto, 0) AS ult_cos_om,

COALESCE(UltFactura.fe_us_in, UltPrecio.fe_us_in, a.fecha_reg) AS fec_pro_om,

COALESCE(UltFactura.prec_vta, UltPrecio.monto, 0) AS cos_pro_om,
        CASE a.tipo
            WHEN 'V' THEN 'VENTA'
            WHEN 'C' THEN 'CONSUMO'
            WHEN 'S' THEN 'SERVICIO'
            WHEN 'F' THEN 'FABRICACION'
            WHEN 'M' THEN 'MATERIA PRIMA'
            WHEN 'E' THEN 'MATERIAL EMPAQUE'
            WHEN 'N' THEN 'MATERIAL ENVASE'
        END AS tipo,

        CASE b.co_uni
            WHEN 'UNIDAD' THEN k.CASEPACK
            WHEN 'UND' THEN k.CASEPACK
            WHEN 'MANGAS' THEN k.CASEPACK
            WHEN 'POT' THEN k.CASEPACK
            WHEN 'BOLSAS' THEN k.CASEPACK
            WHEN 'CAJAS' THEN 1
            WHEN 'CAJ' THEN 1
            WHEN '02' THEN 1
            WHEN '11' THEN 1
            WHEN '09' THEN k.CASEPACK
            WHEN '12' THEN 1
            WHEN 'BOLSON' THEN 1
        END AS unidad

    FROM saArticulo a

    LEFT JOIN OPENQUERY(
        SRV_REMOTE,
        'SELECT * FROM emp009_a.dbo.KEY_PR'
    ) k
        ON a.CO_ART = k.CODIGO_PROFIT

    LEFT JOIN saArtUnidad b
        ON a.CO_ART = b.co_art

OUTER APPLY
(
    SELECT TOP (1)
        fv.fe_us_in,
        fv.prec_vta
    FROM saFacturaVentaReng fv
    WHERE fv.co_art = a.co_art
      AND fv.prec_vta > 0
    ORDER BY fv.fe_us_in DESC
) UltFactura

OUTER APPLY
(
    SELECT TOP (1)
        ap.fe_us_in,
        ap.monto
    FROM saArtPrecio ap
    WHERE ap.co_art = a.co_art
      AND ap.co_precio = '05'
      AND ap.monto > 0
    ORDER BY ap.fe_us_in DESC
) UltPrecio
) subquery
WHERE unidad IS NOT NULL;


