-- Duplicados en categorias
SELECT id_categoria, COUNT(*) AS repeticiones
FROM categorias
GROUP BY id_categoria
HAVING COUNT(*) > 1 OR id_categoria IS NULL;

-- Duplicados en proveedores
SELECT id_proveedor, COUNT(*) AS repeticiones
FROM proveedores
GROUP BY id_proveedor
HAVING COUNT(*) > 1 OR id_proveedor IS NULL;

-- Duplicados en piezas
SELECT id_pieza, COUNT(*) AS repeticiones
FROM piezas
GROUP BY id_pieza
HAVING COUNT(*) > 1 OR id_pieza IS NULL;

-- Duplicados en suministros
SELECT id_suministro, COUNT(*) AS repeticiones
FROM suministros
GROUP BY id_suministro
HAVING COUNT(*) > 1 OR id_suministro IS NULL;

-- Referencias inválidas de piezas a categorias
SELECT h.id_pieza, h.id_categoria
FROM piezas AS h
LEFT JOIN categorias AS p ON h.id_categoria = p.id_categoria
WHERE p.id_categoria IS NULL;

-- Referencias inválidas de suministros a piezas
SELECT h.id_suministro, h.id_pieza
FROM suministros AS h
LEFT JOIN piezas AS p ON h.id_pieza = p.id_pieza
WHERE p.id_pieza IS NULL;

-- Referencias inválidas de suministros a proveedores
SELECT h.id_suministro, h.id_proveedor
FROM suministros AS h
LEFT JOIN proveedores AS p ON h.id_proveedor = p.id_proveedor
WHERE p.id_proveedor IS NULL;

-- Campos de texto obligatorios
SELECT 'categorias' AS tabla, id_categoria AS id FROM categorias
WHERE TRIM(COALESCE(nombre, '')) = ''
UNION ALL
SELECT 'proveedores', id_proveedor FROM proveedores
WHERE TRIM(COALESCE(nombre, '')) = ''
   OR TRIM(COALESCE(direccion, '')) = ''
   OR TRIM(COALESCE(ciudad, '')) = ''
   OR TRIM(COALESCE(provincia, '')) = ''
UNION ALL
SELECT 'piezas', id_pieza FROM piezas
WHERE TRIM(COALESCE(nombre, '')) = '' OR TRIM(COALESCE(color, '')) = '';

-- Precios inválidos
SELECT id_pieza, precio FROM piezas
WHERE precio IS NULL OR TYPEOF(precio) NOT IN ('integer', 'real') OR precio < 0;

-- Cantidad o fecha inválida
SELECT id_suministro, cantidad, fecha FROM suministros
WHERE cantidad IS NULL OR TYPEOF(cantidad) <> 'integer' OR cantidad <= 0
   OR fecha IS NULL OR DATE(fecha, '+0 days') IS NULL
   OR DATE(fecha, '+0 days') <> fecha OR fecha > DATE('now');

-- Ciudades asignadas a más de una provincia
SELECT ciudad, COUNT(DISTINCT provincia) AS provincias FROM proveedores
GROUP BY ciudad HAVING COUNT(DISTINCT provincia) > 1;
