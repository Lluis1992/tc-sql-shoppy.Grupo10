-- =============================================================
-- Shoppy · Base de datos de suministros (SQLite)
-- Se puede ejecutar varias veces seguidas: borra y vuelve a crear todo.
-- =============================================================

-- SQLite no comprueba las claves foráneas si no se le pide (hay que repetirlo en cada conexión)
PRAGMA foreign_keys = ON;

-- Orden inverso a las dependencias: primero la tabla que apunta a las demás.
-- Con las claves foráneas activadas, borrar antes una tabla «padre» daría error.
DROP TABLE IF EXISTS suministros;
DROP TABLE IF EXISTS piezas;
DROP TABLE IF EXISTS proveedores;
DROP TABLE IF EXISTS categorias;


-- Una fila por categoría de pieza
CREATE TABLE categorias (
    id_categoria INTEGER PRIMARY KEY,                                   -- código de categoría
    nombre       TEXT    NOT NULL UNIQUE CHECK (trim(nombre) <> '')     -- sin repetidos ni vacíos
);


-- Una fila por proveedor
CREATE TABLE proveedores (
    id_proveedor INTEGER PRIMARY KEY,                                   -- código de proveedor
    nombre       TEXT    NOT NULL CHECK (trim(nombre) <> ''),
    direccion    TEXT    NOT NULL CHECK (trim(direccion) <> ''),
    ciudad       TEXT    NOT NULL CHECK (trim(ciudad) <> ''),
    provincia    TEXT    NOT NULL CHECK (trim(provincia) <> '')         -- depende de la ciudad: ver decisiones de diseño
);


-- Una fila por pieza. Cada pieza pertenece a UNA sola categoría (N piezas : 1 categoría)
CREATE TABLE piezas (
    id_pieza     INTEGER PRIMARY KEY,                                   -- código de pieza
    nombre       TEXT    NOT NULL CHECK (trim(nombre) <> ''),
    color        TEXT    NOT NULL CHECK (trim(color) <> ''),
    precio       NUMERIC NOT NULL CHECK (precio > 0 AND precio = round(precio, 2)),  -- euros, como mucho 2 decimales
    id_categoria INTEGER NOT NULL REFERENCES categorias (id_categoria),
    UNIQUE (nombre, color)                                              -- el mismo modelo en otro color es otra pieza
);


-- Resuelve la relación N:M entre proveedores y piezas: una fila por entrega (lote).
-- Guarda quién entregó qué pieza, en qué fecha y cuántas unidades.
CREATE TABLE suministros (
    id_suministro INTEGER PRIMARY KEY,                                  -- un lote = una fila, aunque se repitan proveedor, pieza y día
    id_proveedor  INTEGER NOT NULL REFERENCES proveedores (id_proveedor),
    id_pieza      INTEGER NOT NULL REFERENCES piezas (id_pieza),
    fecha         TEXT    NOT NULL CHECK (fecha IS date(fecha)),         -- fecha real en formato AAAA-MM-DD
    cantidad      INTEGER NOT NULL CHECK (typeof(cantidad) = 'integer' AND cantidad > 0)  -- unidades enteras y positivas
);


-- Extra: índices en las columnas por las que más se filtra, agrupa y une.
-- SQLite no crea índices para las claves foráneas por su cuenta.
CREATE INDEX idx_suministros_fecha     ON suministros (fecha);
CREATE INDEX idx_suministros_pieza     ON suministros (id_pieza);
CREATE INDEX idx_suministros_proveedor ON suministros (id_proveedor);
CREATE INDEX idx_piezas_categoria      ON piezas (id_categoria);
