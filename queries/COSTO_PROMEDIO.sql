


SELECT
    ra.ajue_num,
    ra.lote_asignado AS nro_lote,
    CONVERT(DATE, ra.fe_us_in) AS feccom,
    ra.reng_num,

    ra.co_tipo AS tipo_terminado,
    SMODU.co_tipo AS tipo_componentes,

    ra.co_art AS co_artterminado,
    SMODU.co_art AS co_artcomponentes,

    a.art_des AS art_terminado,

    ISNULL(UltCostoComp.prec_vta, ra.cost_unit) AS cost_unit_om,

    SMODU.art_des AS art_componentes,

    CASE
        WHEN SMODU.art_des LIKE '%SIN IMPRESION%' THEN 'CAJA ALTA SIN IMPRESION'
        WHEN SMODU.art_des LIKE '%CON IMPRESION%' THEN 'CAJA ALTA CON IMPRESION'
        WHEN SMODU.art_des LIKE '%CAJAS%' AND SMODU.art_des LIKE '%BAJAS%' THEN 'CAJAS BAJAS'
        WHEN SMODU.art_des LIKE '%CAJA%' AND SMODU.art_des LIKE '%USADA%' THEN 'CAJA USADA'
        WHEN SMODU.art_des LIKE '%CAJAS%' AND SMODU.art_des LIKE '%P.T.NACIONAL%' THEN 'CAJAS EXPORTACION'
        WHEN SMODU.art_des LIKE '%ETIQUETAS%'
          OR SMODU.art_des LIKE '%TAPA%'
          OR SMODU.art_des LIKE '%PRECINTO%'
          OR SMODU.art_des LIKE '%BOTELLA%'
          OR SMODU.art_des LIKE '%MADUREX%'
          OR SMODU.art_des LIKE '%PIROSIL%'
          OR SMODU.art_des LIKE 'CINTA%'
            THEN 'EMPAQUETADO'
        WHEN SMODU.art_des LIKE 'DESPERDICIO%' THEN 'DESPERDICIO'
        WHEN SMODU.art_des LIKE 'BOLSAS%' THEN 'BOLSAS'
        WHEN SMODU.art_des LIKE 'SABORIZANTE%' THEN 'SABORIZANTE'
        WHEN SMODU.art_des LIKE 'MAQUILA%' THEN 'MAQUILA'
        WHEN SMODU.art_des LIKE 'GAS%' THEN 'GAS'
        WHEN SMODU.art_des LIKE 'Aceite%' THEN 'ACEITE'
        WHEN SMODU.art_des LIKE 'ME%' THEN 'MATERIAL DE EMPAQUE'
        WHEN SMODU.art_des LIKE '%INACTIVO%' THEN 'INACTIVO'
        WHEN SMODU.art_des LIKE '%CAJA%'
          OR SMODU.art_des LIKE '%MANGA%'
          OR SMODU.art_des LIKE '%UNIDAD%'
            THEN 'PRODUCTO TERMINADO'
        WHEN SMODU.art_des LIKE '%REBUSCO%'
          AND SMODU.art_des LIKE '%PLATANO%'
            THEN 'PLATANO REBUSCO'
        WHEN SMODU.art_des LIKE '%REVUELTO%'
          AND SMODU.art_des LIKE '%PLATANO%'
            THEN 'PLATANO REVUELTO'
        WHEN SMODU.art_des LIKE '%RIOJANA%' THEN 'PLATANO RIOJANA'
        WHEN SMODU.art_des LIKE '%YUCA%'
          OR SMODU.art_des LIKE '%YUCA CON CONCHA%'
            THEN 'YUCA'
        WHEN SMODU.art_des LIKE '%OCUMO%' THEN 'OCUMO'
        WHEN SMODU.art_des LIKE '%BATATA%' THEN 'BATATA'
        WHEN SMODU.art_des LIKE '%REMOLACHA%' THEN 'REMOLACHA'
        WHEN SMODU.art_des LIKE '%PELLETS DE CHICHARRON%' THEN 'CHICHARRON'
        WHEN SMODU.art_des LIKE '%NITROGENO%' THEN 'NITROGENO'
        ELSE 'OTROS'
    END AS Material,

    ra.total_art AS total_artterminado,
    SMODU.total_art AS total_componentes,

    ((ra.cost_unit * SMODU.total_art) / NULLIF(ra.total_art,0)) AS costo_art,

    ((a.prec_om * SMODU.total_art) / NULLIF(ra.total_art,0)) AS costobs_art,

    ((ISNULL(UltCostoComp.prec_vta, a.prec_om) * SMODU.total_art)
        / NULLIF(ra.total_art,0)) AS ultcosto_art,

        tb.tasa_bcv,
        tb.tasa_aux
FROM saAjusteReng ra

LEFT JOIN saArticulo a
    ON ra.co_art = a.co_art

LEFT JOIN OPENQUERY(
    SRV_REMOTE,
    'SELECT * FROM emp009_a.dbo.KEY_PR'
) k
    ON a.CO_ART = k.CODIGO_PROFIT

LEFT JOIN OPENQUERY(
    SRV_REMOTE,
    'SELECT * FROM EMP014_A.dbo.tasa_bi'
) tb
    ON CONVERT(DATE, ra.fe_us_in) = tb.fecha

LEFT JOIN
(
    SELECT
        ra.ajue_num,
        ra.reng_num,
        ra.co_tipo,
        ra.co_art,
        a.art_des,
        ra.total_art,
        ra.cost_unit AS cost_unit_om,
        ra.cost_unit AS cost_unit,
        ra.cost_unit AS ult_cos_om
    FROM saAjusteReng ra

    LEFT JOIN saArticulo a
        ON ra.co_art = a.co_art

    LEFT JOIN OPENQUERY(
        SRV_REMOTE,
        'SELECT * FROM emp009_a.dbo.KEY_PR'
    ) k
        ON a.CO_ART = k.CODIGO_PROFIT

    WHERE ra.co_tipo = 'S-MODU'
) SMODU
    ON ra.ajue_num = SMODU.ajue_num

OUTER APPLY
(
    SELECT TOP (1)
        fv.prec_vta
    FROM saFacturaVentaReng fv
    WHERE fv.co_art = ra.co_art
      AND fv.prec_vta > 0
    ORDER BY fv.rowguid DESC
) UltCostoComp
WHERE ra.co_tipo = 'E-MODU'

