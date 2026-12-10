# Proyecto lematizador

Lematizador de español en R: dada una palabra (o vector), devuelve su lema.

## Archivos

- `lematizar.R`: `crear_tabla_lemas(diccionario, dir_datos = "datos")` y `lematizar(palabras, tabla, desconocidas = c("original", "NA"))`.
- `ejemplos.R`: script con ejemplos de uso (lo ejecuta de principio a fin; guarda `datos/tabla_lemas.rds`).
- `cargar.R`: carga inicial de `diccionario.json` con `yyjsonr::read_json_file()`.
- `pendientes.md`: tareas pendientes del usuario.
- `datos/`: ver la sección "Archivos en `datos/`".

## Preferencias del usuario

- Idioma: español.
- Código con tidyverse siempre que sea posible, y dependencias con `::` (sin `library()` dentro de las funciones).
- Pipe nativo `|>`.

## Archivos en `datos/`

Los CSV de Wordkers vienen de https://datos.wordkers.com/formas/ (CC BY 4.0, Karb and Sil; datos de 2026-11-28). Están en UTF-8, con cabecera, y se guardaron sin `.csv` (`readr::read_csv()` los lee igual). Las formas las generan reglas (plural, femenino, conjugación), así que incluyen formas que no se usan. Los nombres exactos de los archivos son los que usa `crear_tabla_lemas()`.

| Archivo | Contenido | Filas | Columnas |
|---|---|---|---|
| `formas-verbos.gz` | Formas de cada verbo, una vez cada una (sin duplicados) | 688 780 | `lema, forma` (10 092 verbos) |
| `formas-otras.gz` | Formas de las demás categorías | 284 571 | `lema, categoria, forma, etiqueta` (94 669 lemas) |
| `lemas.gz` | Un lema por fila y categoría | 129 876 | `lema, categoria, genero, numero, pruebas` |
| `acepciones.gz` | Definiciones del diccionario en CSV plano | 53 114 | `lema, acepcion, orden, categoria, definicion` |
| `diccionario.json` | Diccionario completo (ver sección siguiente) | | |
| `tabla_lemas.rds` | Tabla generada por `ejemplos.R` (no es un dato de origen; se puede regenerar) | 937 366 | |

- `formas-otras`: `etiqueta` es `sg`, `pl`, `ms`, `mp`, `fs`, `fp`, `cs`, `cp`, `ap`, `extra` o `NA` (categorías sin número, como pronombres y artículos). La misma forma puede aparecer con varios lemas (por ejemplo "la" -> `la`, `lo`, `el`; "pobladores" -> `poblador` como nombre y adjetivo). Categorías: `Nombre` (163 906 filas), `Adjetivo` (117 404), `Adverbio`, `Interjección`, `Pronombre`, etc. Los verbos no están aquí.
- `lemas`: `categoria` (`Nombre` 74 427, `Adjetivo` 33 072, `Verbo` 10 265, `Locución`, `Adverbio`, ...; hay 16 con `?`), `genero` (`M`, `F`, `C` o `NA`), `numero` (`normal`, `invariable` o `NA`). `pruebas` es una lista separada por espacios de por qué entra el lema: `libre` (79 741 lemas; está en el lematizador, Wiktionary o WordNet), `dp:<obra>` (diccionario de dominio público) o `corpus` (120 317 lemas; aparece en las Frecuencias del español). Un lema aparece varias veces si tiene varias categorías.
- `acepciones`: `acepcion` equivale al campo `n` de `acepciones` del JSON (0 a 23) y `orden` al campo `orden` (1 a 8 680 602; no se sabe qué mide). No incluye `usa`, `atlas` ni `sid`, por lo que no sirve para construir pares forma -> lema. `categoria` es irregular (`Nombre`/`nombre`, `Verbo`/`verbo`; unas pocas `NA`). 29 120 lemas distintos.
- Archivos duplicados: `acepciones`, `formas-verbos` y `lemas` (sin `.gz`) y `diccionario.json.gz` tienen el mismo contenido que sus versiones comprimidas (mismo tamaño descomprimido; se comprobó que `diccionario.json.gz` y el JSON dan las mismas 53 114 acepciones). `crear_tabla_lemas()` lee solo los `.gz`. `datos/` no está en `.gitignore` (sí `.Rproj.user`, `.Rhistory`, `.RData`, `.Ruserdata`), así que los archivos grandes entrarían en git si no se ignoran.
- No se ha comprobado que el JSON y los CSV contengan exactamente los mismos lemas; solo que la columna de `acepciones` coincide en filas (53 114).
- Necesarios para `crear_tabla_lemas()`: `formas-verbos.gz`, `formas-otras.gz`, `lemas.gz` y `diccionario.json`. No hacen falta `acepciones.gz`, las copias sin `.gz`, `diccionario.json.gz` ni `tabla_lemas.rds` (caché). Para lematizar en sentido estricto bastan las dos de formas; el JSON y `lemas.gz` solo mejoran el desempate (sin el JSON, "fueron" saldría `ir` por orden alfabético; es una deducción, no se ha probado).
- Lectura: `readr::read_csv()` y `yyjsonr::read_json_file()` detectan gzip por el contenido, no por la extensión; `readLines()` no descomprime (hay que usar `gzfile()`). Cuidado con los nombres: los archivos son `formas-verbos.gz`, no `formas-verbos.csv.gz`.

## Estructura de `diccionario.json`

Leído con `yyjsonr`, es una lista de 25 elementos. Las filas son listas posicionales; los nombres de campo están en los elementos `campos_*`.

- `acepciones` (53 114): campos `lema, n, orden, categoria, definicion, usa, atlas, sid` (posiciones 1 a 8). Unos 29 000 lemas distintos.
- `usa` (posición 6): lista de las palabras de la definición, cada una como `[forma, lema, n, sid]`, enlazada a la acepción que la explica (comprobado: `sid` apunta a una acepción con ese lema y `n`). No mide frecuencia.
- Otros componentes: `estructuras`, `sinonimos`, `ejemplos`, `gramaticales`, `parecidas`, `provisionales`, `adjetivos`, `semillas`, `refranes`, `lalengua`, `centros`, `evoca`. `gramaticales` tiene un campo `formas`, pero solo para 42 palabras gramaticales.
- No hay documentación del JSON: lo anterior se dedujo de los datos. No se ha investigado qué miden `atlas` ni `orden`.

## Decisiones de diseño

- El diccionario por sí solo no basta como lematizador: no contiene formas flexionadas como "fueron". Por eso se combina con los CSV de Wordkers (formas de verbos y de otras categorías, generadas por reglas, incluyen formas poco usadas).
- La tabla conserva todos los candidatos (forma, lema), ordenados por: `n_usa` (veces que el par aparece en `usa`), `n_acepciones` del lema, `en_lemas` y orden alfabético. `lematizar()` usa el primer candidato de cada forma.
- `n_usa` solo cuenta apariciones en las definiciones; un 0 no significa que la palabra se use poco. Los desempates son débiles (por ejemplo, "fueron" sale `ser` y no `ir`; "sobre" sale `sobrar`).
- Construir la tabla tarda unos 20 segundos (937 366 filas). No usar `%in%` dentro de `mutate(.by = )` con muchos grupos: es muy lento.

## Pendiente o ideas

- Desempatar con frecuencias reales (Wordkers publica un conjunto de "Frecuencias del español"; no revisado) o con la categoría gramatical.
- Renombrar `n_usa` a algo menos ambiguo (por ejemplo `n_definiciones`).
- Tests con testthat usando datos mínimos.
- Cachear la tabla con `saveRDS()` y cargarla si existe (idea: función que cargue `tabla_lemas.rds` o, si no existe, la construya y la guarde). Opcionalmente guardar una versión compacta (una fila por forma, solo `forma` y `lema`) y los candidatos alternativos aparte. No se ha medido qué parte de la construcción tarda más (JSON o CSV). DuckDB/Arrow no compensan con ~900 000 filas.
- Añadir `datos/` al `.gitignore` y borrar o mover los archivos duplicados.
- Wordkers ofrece una API de lematización (https://apifront.wordkers.com/#morfologia-lematizar); no se ha podido leer su documentación.
