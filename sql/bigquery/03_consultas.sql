-- 1. Cinco proveedores con mayor importe de 2025.
SELECT id_proveedor, proveedor, SUM(importe) AS importe_total
FROM shoppy.vw_resumen_mensual_proveedor
WHERE mes >= DATE '2025-01-01' AND mes < DATE '2026-01-01'
GROUP BY id_proveedor, proveedor
ORDER BY importe_total DESC, id_proveedor
LIMIT 5;

-- 2. Unidades por categoría y año.
SELECT
    categoria,
    EXTRACT(YEAR FROM fecha) AS anio,
    SUM(cantidad) AS unidades
FROM shoppy.vw_suministros_detalle
GROUP BY categoria, anio
ORDER BY anio, categoria;

-- 3. Diez piezas de riesgo con más unidades.
SELECT id_pieza, pieza, categoria, unico_proveedor, unidades_totales
FROM shoppy.vw_riesgo_proveedor_unico
ORDER BY unidades_totales DESC, id_pieza
LIMIT 10;

-- 4. Diez piezas que llevan más días sin suministro a la fecha de corte.
SELECT
    id_pieza,
    pieza,
    MAX(fecha) AS ultimo_suministro,
    DATE_DIFF(DATE '2026-11-30', MAX(fecha), DAY) AS dias_sin_suministro
FROM shoppy.vw_suministros_detalle
WHERE fecha <= DATE '2026-11-30'
GROUP BY id_pieza, pieza
ORDER BY dias_sin_suministro DESC, id_pieza
LIMIT 10;

-- 5. Proveedor principal por categoría. Desempate por identificador.
-- Primero sumamos por categoría y proveedor. Después elegimos el primero.
WITH importes AS (
    SELECT categoria, id_proveedor, proveedor, SUM(importe) AS importe_total
    FROM shoppy.vw_suministros_detalle
    GROUP BY categoria, id_proveedor, proveedor
)
SELECT categoria, id_proveedor, proveedor, importe_total
FROM importes
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY categoria ORDER BY importe_total DESC, id_proveedor
) = 1
ORDER BY categoria;
