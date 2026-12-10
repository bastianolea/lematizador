# Diccionario de formas y lemas

Tabla de pares forma-lema usada por
[`lematizar()`](https://bastianolea.github.io/lematizador/reference/lematizar.md).
Cada fila es un posible lema para una forma; una forma ambigua tiene
varias filas, ordenadas de más a menos probable.

## Usage

``` r
diccionario
```

## Format

Un tibble con 937.366 filas y 6 columnas:

- forma:

  Palabra flexionada o conjugada, en minúsculas.

- lema:

  Lema candidato para la forma, en minúsculas.

- n_usa:

  Veces que el par forma-lema aparece en las definiciones del
  diccionario.

- n_acepciones:

  Número de acepciones del lema en el diccionario.

- en_lemas:

  `TRUE` si el lema figura en el listado de lemas de Wordkers.

- n_alternativas:

  Número de lemas candidatos para la forma.

## Source

Construido en `data-raw/diccionario.R` a partir de un diccionario de
acepciones y de los listados de formas y lemas de Wordkers.
