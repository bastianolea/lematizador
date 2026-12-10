# construye tabla_lemas (forma -> lema, con candidatos ordenados) y la guarda en data/

# paquetes ----
library(tidyverse)
library(yyjsonr)
library(usethis)

# lectura de datos ----
# diccionario completo; solo se usan las acepciones
acepciones <- read_json_file("data-raw/diccionario.json.gz")$acepciones

# se leen solo las columnas necesarias, como texto
formas_verbos <- read_csv(
  "data-raw/formas-verbos.gz",
  col_types = cols(.default = col_character()),
  col_select = c(lema, forma)
)

formas_otras <- read_csv(
  "data-raw/formas-otras.gz",
  col_types = cols(.default = col_character()),
  col_select = c(lema, forma)
)

lemas <- read_csv(
  "data-raw/lemas.gz",
  col_types = cols(.default = col_character()),
  col_select = c(lema)
)

# pares forma -> lema que aparecen en las definiciones ----
# se aplanan todas las palabras de todas las definiciones y se cuentan los pares
palabras_usa <- acepciones |>
  map(6) |>
  list_flatten()

usa <- tibble(
  forma = map_chr(palabras_usa, 1),
  lema = map_chr(palabras_usa, 2)
) |>
  mutate(across(c(forma, lema), str_to_lower)) |>
  count(forma, lema, name = "n_usa")

# número de acepciones por lema ----
n_acepciones <- tibble(lema = str_to_lower(map_chr(acepciones, 1))) |>
  filter(lema != "") |>
  count(lema, name = "n_acepciones")

# lemas de wordkers (para desempatar y para formas idénticas) ----
lemas_wordkers <- lemas |>
  pull(lema) |>
  str_to_lower() |>
  unique()

# formas de wordkers: verbos y otras categorías ----
# no hace falta distinct(): el resumen posterior ya colapsa los pares repetidos
formas_wordkers <- bind_rows(formas_verbos, formas_otras) |>
  mutate(across(c(forma, lema), str_to_lower))

# cada lema conocido es también una forma de sí mismo ----
identidad <- tibble(
  lema = union(n_acepciones$lema, lemas_wordkers),
  forma = lema
)

# tabla final ----
# une las tres fuentes, colapsa pares repetidos y ordena los candidatos por forma
tabla_lemas <- bind_rows(usa, formas_wordkers, identidad) |>
  summarise(n_usa = sum(n_usa, na.rm = TRUE), .by = c(forma, lema)) |>
  left_join(n_acepciones, by = "lema") |>
  mutate(
    n_acepciones = coalesce(n_acepciones, 0L),
    en_lemas = lema %in% lemas_wordkers
  ) |>
  add_count(forma, name = "n_alternativas") |>
  arrange(forma, desc(n_usa), desc(n_acepciones), desc(en_lemas), lema)

use_data(tabla_lemas, overwrite = TRUE)
