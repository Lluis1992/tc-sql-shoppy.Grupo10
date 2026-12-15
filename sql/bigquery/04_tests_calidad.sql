-- Duplicados en categorias
SELECT id_categoria, COUNT(*) AS repeticiones
FROM shoppy.categorias
GROUP BY id_categoria
HAVING COUNT(*) > 1 OR id_categoria IS NULL;

-- Duplicados en proveedores
SELECT id_proveedor, COUNT(*) AS repeticiones
FROM shoppy.proveedores
GROUP BY id_proveedor
HAVING COUNT(*) > 1 OR id_proveedor IS NULL;

-- Duplicados en piezas
SELECT id_pieza, COUNT(*) AS repeticiones
FROM shoppy.piezas
GROUP BY id_pieza
HAVING COUNT(*) > 1 OR id_pieza IS NULL;

-- Duplicados en suministros
SELECT id_suministro, COUNT(*) AS repeticiones
FROM shoppy.suministros
GROUP BY id_suministro
HAVING COUNT(*) > 1 OR id_suministro IS NULL;

-- Referencias inválidas de piezas a categorias
SELECT h.id_pieza, h.id_categoria
FROM shoppy.piezas AS h
LEFT JOIN shoppy.categorias AS p ON h.id_categoria = p.id_categoria
WHERE p.id_categoria IS NULL;

-- Referencias inválidas de suministros a piezas
SELECT h.id_suministro, h.id_pieza
FROM shoppy.suministros AS h
LEFT JOIN shoppy.piezas AS p ON h.id_pieza = p.id_pieza
WHERE p.id_pieza IS NULL;

-- Referencias inválidas de suministros a proveedores
SELECT h.id_suministro, h.id_proveedor
FROM shoppy.suministros AS h
LEFT JOIN shoppy.proveedores AS p ON h.id_proveedor = p.id_proveedor
WHERE p.id_proveedor IS NULL;

-- Cuadre: comparar este resultado de cuatro filas con SQLite
SELECT 'categorias' AS tabla, COUNT(*) AS filas FROM shoppy.categorias
UNION ALL
SELECT 'proveedores' AS tabla, COUNT(*) AS filas FROM shoppy.proveedores
UNION ALL
SELECT 'piezas' AS tabla, COUNT(*) AS filas FROM shoppy.piezas
UNION ALL
SELECT 'suministros' AS tabla, COUNT(*) AS filas FROM shoppy.suministros
ORDER BY tabla;
