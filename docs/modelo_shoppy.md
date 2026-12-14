# Modelo de datos de Shoppy

![Modelo de datos de Shoppy](modelo_shoppy.png)

La misma versión en Mermaid. GitHub la dibuja sola, así que se puede pegar tal cual en el README:

```mermaid
erDiagram
    categorias ||--o{ piezas : clasifica
    piezas ||--o{ suministros : "se suministra en"
    proveedores ||--o{ suministros : entrega

    categorias {
        INTEGER id_categoria PK
        TEXT nombre "UNIQUE"
    }
    piezas {
        INTEGER id_pieza PK
        TEXT nombre "UNIQUE junto con color"
        TEXT color
        NUMERIC precio "CHECK mayor que 0"
        INTEGER id_categoria FK "a categorias"
    }
    proveedores {
        INTEGER id_proveedor PK
        TEXT nombre
        TEXT direccion
        TEXT ciudad
        TEXT provincia
    }
    suministros {
        INTEGER id_suministro PK
        INTEGER id_proveedor FK "a proveedores"
        INTEGER id_pieza FK "a piezas"
        TEXT fecha "AAAA-MM-DD"
        INTEGER cantidad "CHECK mayor que 0"
    }
```

* `||--o{` significa «uno a muchos»: cada pieza tiene una sola categoría, y una categoría puede tener ninguna o muchas piezas.
* La relación N:M entre proveedores y piezas se resuelve con `suministros`: una fila por lote.
