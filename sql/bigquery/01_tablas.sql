CREATE OR REPLACE TABLE shoppy.categorias (
    id_categoria INT64 NOT NULL,
    nombre STRING NOT NULL,
    PRIMARY KEY (id_categoria) NOT ENFORCED
);

CREATE OR REPLACE TABLE shoppy.proveedores (
    id_proveedor INT64 NOT NULL,
    nombre STRING NOT NULL,
    direccion STRING NOT NULL,
    ciudad STRING NOT NULL,
    provincia STRING NOT NULL,
    PRIMARY KEY (id_proveedor) NOT ENFORCED
);

CREATE OR REPLACE TABLE shoppy.piezas (
    id_pieza INT64 NOT NULL,
    nombre STRING NOT NULL,
    color STRING NOT NULL,
    precio NUMERIC NOT NULL,
    id_categoria INT64 NOT NULL,
    PRIMARY KEY (id_pieza) NOT ENFORCED,
    FOREIGN KEY (id_categoria) REFERENCES shoppy.categorias (id_categoria) NOT ENFORCED
);

CREATE OR REPLACE TABLE shoppy.suministros (
    id_suministro INT64 NOT NULL,
    id_proveedor INT64 NOT NULL,
    id_pieza INT64 NOT NULL,
    fecha DATE NOT NULL,
    cantidad INT64 NOT NULL,
    PRIMARY KEY (id_suministro) NOT ENFORCED,
    FOREIGN KEY (id_proveedor) REFERENCES shoppy.proveedores (id_proveedor) NOT ENFORCED,
    FOREIGN KEY (id_pieza) REFERENCES shoppy.piezas (id_pieza) NOT ENFORCED
);
