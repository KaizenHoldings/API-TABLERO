WITH 
-- CTE para obtener la fecha máxima
MaxFecha AS (
    SELECT MAX(CAST(fecha AS DATE)) AS fecha_max 
    FROM saTasa
),

-- Generar todas las fechas desde 2024-01-01 hasta la máxima
Fechas AS (
    SELECT 
        CAST('2024-01-01' AS DATE) AS fecha,
        (SELECT fecha_max FROM MaxFecha) AS fecha_max
    UNION ALL
    SELECT 
        DATEADD(DAY, 1, fecha),
        fecha_max
    FROM Fechas
    WHERE fecha < fecha_max
),

-- CTE para tasas con valores rellenados
TasasRellenas AS (
    SELECT 
        f.fecha,
        m.co_mone,
        COALESCE(
            t.tasa_v,
            (SELECT TOP 1 tasa_v 
             FROM SATASA
             WHERE co_mone = m.co_mone 
               AND CAST(fecha AS DATE) <= f.fecha 
               AND tasa_v IS NOT NULL 
             ORDER BY fecha DESC)
        ) AS tasa_v
    FROM Fechas f
    CROSS JOIN (SELECT DISTINCT co_mone FROM saTasa) m
    LEFT JOIN saTasa t 
        ON CAST(t.fecha AS DATE) = f.fecha 
        AND t.co_mone = m.co_mone
),

-- CTE final de tasas pivotadas
TasasPivot AS (
    SELECT 
        fecha,
        [USD],
        [TP]
    FROM TasasRellenas
    PIVOT (
        MAX(tasa_v)
        FOR co_mone IN ([USD], [TP])
    ) AS PivotTable
)

-- Consulta principal
SELECT 
    ra.ajue_num,
    ra.lote_asignado,
    ra.fe_us_in,

    ra.reng_num,
    ra.co_uni,
    ra.co_tipo as tipo_terminado,
    SMODU.co_tipo as tipo_componentes,
    ra.co_alma,
    sa.des_alma as almacen,
    ra.co_art as co_artterminado,
    a.art_des as art_terminado,
    ra.total_art as total_artterminado,
    ra.cost_unit,
    SMODU.co_art as co_artcomponentes,
    SMODU.art_des as art_componentes,
    SMODU.total_art as total_componentes,
    CASE
        WHEN t.[USD] IS NULL THEN (SMODU.cost_unit * SMODU.total_art) / ra.total_art
        ELSE ((SMODU.cost_unit / t.[USD]) * SMODU.total_art) / ra.total_art
    END AS costo_art,
    ((SMODU.cost_unit * SMODU.total_art) / ra.total_art)  AS costobs_art,
    ((SMODU.cost_unit * SMODU.total_art) / ra.total_art)  AS ultcosto_art,
    t.[USD],
    t.[TP]
FROM saAjusteReng ra
LEFT JOIN saArticulo a ON ra.co_art = a.co_art
lEFT JOIN OPENQUERY( SRV_REMOTE,  'SELECT * FROM emp009_a.dbo.KEY_PR') k ON RA.CO_ART = k.CODIGO_PROFIT
LEFT JOIN saAlmacen sa ON ra.co_alma = sa.co_alma
LEFT JOIN TasasPivot t ON CONVERT(DATE, ra.fe_us_in) = t.fecha
LEFT JOIN (
    SELECT
        ra.ajue_num,
        ra.reng_num,
        ra.co_tipo,
        ra.co_art,
        a.art_des,
        ra.total_art,

        ra.cost_unit AS cost_unit_om,
        a.prec_om AS cost_unit,
        ra.cost_unit AS ult_cos_om

    FROM saAjusteReng ra
    LEFT JOIN saArticulo a
        ON ra.co_art = a.co_art

    LEFT JOIN OPENQUERY(
        SRV_REMOTE,
        'SELECT * FROM emp009_a.dbo.KEY_PR'
    ) k
        ON ra.CO_ART = k.CODIGO_PROFIT

    WHERE ra.co_tipo = 'S-MODU'
) SMODU
    ON ra.ajue_num = SMODU.ajue_num

WHERE ra.co_tipo IN ('E-MODU')
ORDER BY ra.ajue_num
OPTION (MAXRECURSION 0);





