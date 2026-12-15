# Team Challenge · SQL — Murder Mystery y Shoppy - Grupo 10

Proyecto en equipo con tres partes: resolver un asesinato con SQL, diseñar y construir la base de datos de suministros de **Shoppy** (un e-commerce B2B de componentes electrónicos) y llevarla a **BigQuery** para analizarla.

---

## 👥 Equipo

| Persona | Rol | Ha liderado |
|---|---|---|
| Lluís Hernández | Scrum Master | Parte I, README y coordinación |
| Sebastian Meza | Dev 1 | Parte II: diagrama, decisiones de diseño y esquema SQL |
| Dario Mititelu | Dev 2 | Parte II: datos sintéticos y tests de calidad · Parte III: BigQuery (proyecto, carga, vistas y consultas) |

---

## 🗂️ Las tres partes

| Parte | Notebook | Qué hacemos | Resultado |
|---|---|---|---|
| **I** | [`01_Murder_Mystery.ipynb`](01_Murder_Mystery.ipynb) | Resolver el caso con SQL sobre `data/sql-murder-mystery.db` | Los dos culpables, validados con `comprobar()` |
| **II** | [`02_Modelo_Shoppy.ipynb`](02_Modelo_Shoppy.ipynb) | Diseñar y construir la base de datos de suministros | Diagrama E/R, esquema SQL, datos sintéticos y tests de calidad |
| **III** | [`03_Shoppy_BigQuery.ipynb`](03_Shoppy_BigQuery.ipynb) | Llevar Shoppy a BigQuery y analizarla | Tablas, vistas de negocio y 5 consultas con su coste |

---

## 🔍 Parte I · SQL Murder Mystery

Se cometió un asesinato en *SQL City* el 15 de enero de 2018 y solo disponemos de SQL para resolverlo. El caso tiene **dos culpables**: quien cometió el crimen y quien está detrás.

* **Cómo lo hemos resuelto:** cada paso del notebook tiene su pregunta, su consulta y su conclusión.
* **Resultado:** [Quién lo hizo] y [quién está detrás], ambos validados con `comprobar()`.

Juego original de **Joon Park y Cathy He** (Knight Lab, Northwestern University): <https://mystery.knightlab.com>.

---

## 🧱 Parte II · El modelo de datos de Shoppy

Shoppy compra componentes a una red de proveedores. Necesitamos registrar **qué cantidad de cada pieza nos entrega cada proveedor y en qué fecha**, para tener trazabilidad si llega un lote defectuoso.

### Diagrama entidad-relación

![Modelo de datos de Shoppy](docs/modelo_shoppy.png)

### Tablas
 
Esquema completo en [`sql/01_esquema.sql`](sql/01_esquema.sql) (SQLite).
 
**`categorias`**: una fila por categoría de pieza.
 
| Columna | Tipo | Restricciones |
|---|---|---|
| `id_categoria` | `INTEGER` | **PK** |
| `nombre` | `TEXT` | `NOT NULL`, `UNIQUE`, no vacío |
 
**`proveedores`**: una fila por proveedor.
 
| Columna | Tipo | Restricciones |
|---|---|---|
| `id_proveedor` | `INTEGER` | **PK** |
| `nombre` | `TEXT` | `NOT NULL`, no vacío |
| `direccion` | `TEXT` | `NOT NULL`, no vacío |
| `ciudad` | `TEXT` | `NOT NULL`, no vacío |
| `provincia` | `TEXT` | `NOT NULL`, no vacío |
 
**`piezas`**: una fila por pieza.
 
| Columna | Tipo | Restricciones |
|---|---|---|
| `id_pieza` | `INTEGER` | **PK** |
| `nombre` | `TEXT` | `NOT NULL`, no vacío |
| `color` | `TEXT` | `NOT NULL`, no vacío |
| `precio` | `NUMERIC` | `NOT NULL`, `> 0`, máximo 2 decimales |
| `id_categoria` | `INTEGER` | `NOT NULL`, **FK** → `categorias.id_categoria` |
| (`nombre`, `color`) | | `UNIQUE`: el mismo modelo en otro color es otra pieza |
 
**`suministros`**: una fila por entrega (lote). Resuelve la relación N:M entre proveedores y piezas.
 
| Columna | Tipo | Restricciones |
|---|---|---|
| `id_suministro` | `INTEGER` | **PK** |
| `id_proveedor` | `INTEGER` | `NOT NULL`, **FK** → `proveedores.id_proveedor` |
| `id_pieza` | `INTEGER` | `NOT NULL`, **FK** → `piezas.id_pieza` |
| `fecha` | `TEXT` | `NOT NULL`, fecha real en formato `AAAA-MM-DD` |
| `cantidad` | `INTEGER` | `NOT NULL`, entero y `> 0` |
 
**Índices** (SQLite no los crea solo para las claves foráneas): `idx_suministros_fecha`, `idx_suministros_pieza`, `idx_suministros_proveedor` e `idx_piezas_categoria`, sobre las columnas por las que más se filtra, agrupa y une.

### Cardinalidades

* `categorias` 1 : N `piezas` (una pieza pertenece a una sola categoría).
* `proveedores` 1 : N `suministros`.
* `piezas` 1 : N `suministros`.
* `proveedores` N : M `piezas`, resuelta con la tabla intermedia `suministros`.


### Cómo reproducirlo

```bash
# Crea data/shoppy.db desde cero ejecutando sql/01_esquema.sql y cargando datos de Faker (semilla fija)
uv run python generar_datos.py
```

* Los datos son sintéticos y **reproducibles**: la semilla fija hace que cualquiera obtenga los mismos.
* Volumen: 6 categorías, 30 proveedores, 100 piezas y 3.000 suministros repartidos en al menos dos años.

### Tests de calidad

[`sql/02_tests_calidad.sql`](sql/02_tests_calidad.sql) contiene consultas que **deben devolver 0 filas**: claves duplicadas, campos vacíos, claves foráneas huérfanas y valores imposibles (cantidades no positivas, precios negativos, fechas futuras). Se ejecutan desde el notebook de la Parte II.

---

## ☁️ Parte III · Shoppy en BigQuery

La base de datos de la Parte II es la de la **aplicación** (normalizada). Para analizarla la copiamos a un **data warehouse** en BigQuery y preparamos vistas desnormalizadas para negocio.

**Proyecto de BigQuery (Sandbox):** `shoppy-tc-grupo-10`
**Dataset:** `shoppy` · **Región:** `EU`

### Qué hay en `sql/bigquery/`

| Fichero | Contenido |
|---|---|
| [`01_tablas.sql`](sql/bigquery/01_tablas.sql) | Las 4 tablas con tipos de BigQuery y claves declaradas `NOT ENFORCED` |
| [`02_vistas.sql`](sql/bigquery/02_vistas.sql) | `vw_suministros_detalle`, `vw_resumen_mensual_proveedor` y `vw_riesgo_proveedor_unico` |
| [`03_consultas.sql`](sql/bigquery/03_consultas.sql) | Las 5 preguntas de negocio, sobre las vistas y sin `SELECT *` |
| [`04_tests_calidad.sql`](sql/bigquery/04_tests_calidad.sql) | Duplicados, huérfanos y cuadre de filas con SQLite |


### Cómo reproducirlo

1. Poned el ID del proyecto en la variable `PROYECTO` del notebook `03_Shoppy_BigQuery.ipynb`.
2. Ejecutad el notebook de arriba abajo. La primera vez se abre el navegador para iniciar sesión con vuestra cuenta de Google (no se guardan claves en el repositorio).

---

## 🚀 Cómo reproducir todo el proyecto

```bash
# 1. Clonar el repositorio
git clone https://github.com/[usuario]/tc-sql-shoppy.git
cd tc-sql-shoppy

# 2. Instalar exactamente las versiones de uv.lock
uv sync

# 3. Generar la base de datos de Shoppy (necesaria para las Partes II y III)
uv run python generar_datos.py
```

**Qué hace cada paso:** `git clone` descarga el proyecto, `uv sync` crea el entorno con las mismas librerías para todo el equipo y `generar_datos.py` construye `data/shoppy.db`.

Después, abrid los notebooks en VS Code con el kernel del `.venv` y ejecutad cada uno con **Restart & Run All**.

---

## 📁 Estructura del repositorio

```
tc-sql-shoppy/
├── 01_Murder_Mystery.ipynb
├── 02_Modelo_Shoppy.ipynb
├── 03_Shoppy_BigQuery.ipynb
├── generar_datos.py
├── data/
│   ├── sql-murder-mystery.db
│   └── shoppy.db
├── sql/
│   ├── 01_esquema.sql
│   ├── 02_tests_calidad.sql
│   └── bigquery/
│       ├── 01_tablas.sql
│       ├── 02_vistas.sql
│       ├── 03_consultas.sql
│       └── 04_tests_calidad.sql
├── docs/modelo_shoppy.png
├── img/
├── AI_LOG.md
├── README.md
├── pyproject.toml
└── uv.lock
```

---
