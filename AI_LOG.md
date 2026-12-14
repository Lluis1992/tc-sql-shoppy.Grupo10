# AI_LOG · Team Challenge SQL (Murder Mystery y Shoppy)

Este registro no cuenta para la nota. Sirve para ver dónde vais solos y dónde os apoyáis. Si no habéis usado IA en una parte, dejad el nivel en 0: también es un dato útil.

**Grupo:** (nombres)

**Herramientas usadas:** (ChatGPT, Claude, Gemini, Copilot, el asistente de BigQuery... o ninguna)

> El repositorio es público: no pongáis datos personales, IDs de proyecto ni contraseñas en los prompts que copiéis aquí.

## Resumen por parte

Niveles: **0** sin IA · **1** consulta puntual, el trabajo es nuestro · **2** la IA escribe partes y las adaptamos · **3** casi todo lo escribe la IA

| Parte | Quién la ha llevado | Nivel de IA (0-3) | Nº de prompts | ¿Lo podríais repetir sin IA? (sí / en parte / no) |
|---|---|---|---|---|
| I · Murder Mystery | | | | |
| II · Diseño del modelo | Sebastián | 3 | 2 | en parte |
| II · Esquema SQL | Sebastián | 3 | 2 | en parte |
| II · Datos sintéticos y tests | | | | |
| III · BigQuery | | | | |

## Registro de prompts

Copiad este bloque por cada prompt que haya influido en vuestro trabajo.

### Parte X · Prompt 1

- **Objetivo:** qué queríais resolver.
- **Prompt:** copiadlo tal cual.
- **Respuesta relevante:** la parte que usasteis, resumida.
- **Cambios:** qué modificasteis y por qué.
- **Comprobación:** cómo verificasteis que funcionaba (un test de calidad, un cálculo a mano, el coste en BigQuery…).
- **Decisión propia:** qué decidisteis vosotros.

### Parte II · Prompt 1 (diseño del modelo y esquema SQL)

- **Objetivo:** entender qué pide la Parte II y preparar el modelo, el diagrama E/R y `sql/01_esquema.sql`.
- **Herramienta:** Claude (Claude Code).
- **Prompt:** «what do we need to do for part 2» y, después, «can we start now #2?».
- **Respuesta relevante:**
    - Modelo de 4 tablas. `suministros` resuelve la N:M entre proveedores y piezas, con clave propia `id_suministro`.
    - Esquema con claves primarias y foráneas, `CHECK`, `UNIQUE` e índices.
    - Diagrama E/R (`docs/modelo_shoppy.png`, también en Mermaid) y el texto de decisiones de diseño del notebook.
- **Cambios:** adaptamos el texto de decisiones a los datos y tests del equipo. El generador no crea entregas repetidas el mismo día, así que el texto explica que el modelo las admite, sin decir que estén en los datos.
- **Comprobación:**
    - Con el generador y los tests del equipo, el esquema crea `data/shoppy.db` sin errores y los 11 tests devuelven 0 filas.
    - El esquema rechaza inserciones imposibles: proveedor inexistente, cantidad negativa o con decimales, fecha 2025-02-30, precio negativo y pieza repetida.
    - Se puede ejecutar varias veces seguidas sin error.
- **Errores de la IA que salieron al comprobar:**
    - `CHECK (fecha = date(fecha))` dejaba pasar textos que no son fechas, porque un `CHECK` que da `NULL` se da por bueno. Se cambió a `IS`.
    - Un `CHECK (fecha <= date('now'))` se puede crear, pero hace fallar todos los `INSERT`. Las fechas futuras se vigilan con un test.
- **Decisión propia:**
    - Mantener ciudad y provincia en `proveedores` sin normalizar. Está justificado en el notebook y lo vigila un test.
    - Clave propia `id_suministro`, para poder registrar varios lotes el mismo día.
    - No añadir el precio de compra por lote, para que el modelo coincida con las vistas de la Parte III.
