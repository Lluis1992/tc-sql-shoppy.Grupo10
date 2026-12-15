# AI_LOG · Team Challenge SQL (Murder Mystery y Shoppy)

Este registro no cuenta para la nota. Sirve para ver dónde vais solos y dónde os apoyáis. Si no habéis usado IA en una parte, dejad el nivel en 0: también es un dato útil.

**Grupo 10:** Lluís, Sebastián y Dario

**Herramientas usadas:** (ChatGPT, Claude, Gemini, Copilot, el asistente de BigQuery... o ninguna)

> El repositorio es público: no pongáis datos personales, IDs de proyecto ni contraseñas en los prompts que copiéis aquí.

## Resumen por parte

Niveles: **0** sin IA · **1** consulta puntual, el trabajo es nuestro · **2** la IA escribe partes y las adaptamos · **3** casi todo lo escribe la IA

| Parte | Quién la ha llevado | Nivel de IA (0-3) | Nº de prompts | ¿Lo podríais repetir sin IA? (sí / en parte / no) |
|---|---|---|---|---|
| I · Murder Mystery | Lluís | 1 | 1 | en parte |
| II · Diseño del modelo | Sebastián | 3 | 2 | en parte |
| II · Esquema SQL | Sebastián | 3 | 2 | en parte |
| II · Datos sintéticos y tests | Dario | 1 | 1 | en parte|
| III · BigQuery | Dario | 1 | 2 | en parte |

## Registro de prompts

Copiad este bloque por cada prompt que haya influido en vuestro trabajo.

### Parte I · Prompt 1

- **Objetivo:** ver si el código estaba optimizado y se podía obtener la resolución del asesinato en una sola consulta.
- **Herramienta:** Claude
- **Prompt:** Teniendo en cuenta las siguientes consultas que he realizado para la obtención de los culpables crees que es factible obtener las respuesta en una sola query? 
- **Respuesta relevante:** No veo factible obtener en una sola consulta de SQL los culpables del ejericio planteado. Ten en cuenta que según lo establecido en el enunciado no tienes el expediente policial y debes buscarlo. Eso ya sería una consulta. Si quieres podemos mirar de optimizar tu código para obtener ambos responsables en 3 consultas mejorando así tu ejercicio.
- **Cambios:** No hice ninguna modificación al respecto
- **Comprobación:** No aplica
- **Decisión propia:** No probar con 3 consultas dado que ya había depurado el código. Inicialmente se obtuvo en 15 consultas hasta terminar en las 4 consultas presentadas.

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


### II · Datos sintéticos y tests · Dario · Prompt 1

* **Herramienta:** ChatGPT.

* **Objetivo:** Consultar los comandos de configuración del gestor de paquetes `uv` en macOS para poder levantar el entorno local y ejecutar los tests ya preparados en el repositorio.

* **Prompt:** «vale, dime paso a paso qué comandos pongo para instalar uv en mi Mac y seguir desde donde me he quedado para probar que funciona»

* **Respuesta relevante:** Referencia de los comandos de instalación y activación del entorno virtual con `uv`.

* **Cambios:** No se generó código del proyecto; utilicé la guía de comandos para configurar mi entorno local y lanzar por mi cuenta el script de generación de datos y la batería de tests sobre el esquema de Sebastián.

* **Comprobación:** Ejecuté los 11 tests en SQLite y verifiqué que todos devolvían 0 filas, confirmando la integridad de las 6 categorías, 30 proveedores, 100 piezas y 3.000 suministros.

* **Decisión propia:** Decidí validar localmente toda la consistencia de los datos sintéticos en SQLite antes de dar el salto a la nube.

### III · BigQuery · Dario · Prompt 1

* **Herramienta:** ChatGPT.

* **Objetivo:** Entender el flujo de trabajo y el orden lógico necesario en BigQuery para migrar las tablas de SQLite y lanzar la fase III.

* **Prompt:** «vale, antes de volver al ai_log, dime como podría ahora en BigQuery, para cargar las tablas de Shoppy y probar las consultas de la parte 3»

* **Respuesta relevante:** Explicación conceptual de la secuencia de pasos (creación de dataset, carga de tablas, validación de conteos, despliegue de vistas y ejecución de consultas).

* **Cambios:** Ningún código fue copiado directamente; seguí el esquema mental para configurar manualmente el dataset `shoppy` en la región `EU` dentro del proyecto compartido y ejecutar las celdas correspondientes.

* **Comprobación:** Contrasté manualmente los recuentos de las cuatro tablas entre SQLite y BigQuery hasta verificar que coincidían al 100%, y comprobé la creación correcta de las tres vistas.

* **Decisión propia:** Establecí la región `EU` para el dataset y definí como criterio de aceptación el cuadre exacto de registros frente a SQLite antes de ejecutar las consultas analíticas.

### III · BigQuery · Dario · Prompt 2

* **Herramienta:** ChatGPT.

* **Objetivo:** Consultar cuál es la mejor forma de integrar los cambios recientes de Sebastián sobre las pruebas que ya tenía montadas en local y validar la ejecución completa en BigQuery.

* **Prompt:** «ya está subida también la parte de Sebastián; dime cómo puedo integrar sus cambios sobre las pruebas que ya tenía hechas en local para validar todo el flujo en BigQuery»

* **Respuesta relevante:** Recomendación metodológica sobre cómo incorporar los cambios en una copia de prueba aislada y el orden de ejecución para revalidar el notebook en BigQuery.

* **Cambios:** No se utilizó código generado por la IA; apliqué el procedimiento sugerido sobre mi entorno de pruebas local, gestioné personalmente la sincronización del repositorio y la autenticación en Google Cloud, y lancé la validación de principio a fin.

* **Comprobación:** Audité la salida de los 7 tests de calidad en BigQuery (0 filas erróneas), verifiqué el cuadre de los volúmenes cargados (6 categorías, 30 proveedores, 100 piezas y 3.000 suministros) y revisé el coste de lectura de las 5 consultas (entre 0,076 y 0,100 MB).

* **Decisión propia:** Decidí aislar la integración en un entorno temporal antes de consolidar nada en el repositorio compartido, mantener el control manual de Git y registrar las métricas de consumo de BigQuery.
