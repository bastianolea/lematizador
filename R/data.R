#' Diccionario de formas y lemas
#'
#' Tabla de pares forma-lema usada por [lematizar()]. Cada fila es un posible
#' lema para una forma; una forma ambigua tiene varias filas, ordenadas de más
#' a menos probable.
#'
#' @format Un tibble con 937.366 filas y 6 columnas:
#' \describe{
#'   \item{forma}{Palabra flexionada o conjugada, en minúsculas.}
#'   \item{lema}{Lema candidato para la forma, en minúsculas.}
#'   \item{n_usa}{Veces que el par forma-lema aparece en las definiciones del
#'   diccionario.}
#'   \item{n_acepciones}{Número de acepciones del lema en el diccionario.}
#'   \item{en_lemas}{`TRUE` si el lema figura en el listado de lemas de
#'   Wordkers.}
#'   \item{n_alternativas}{Número de lemas candidatos para la forma.}
#' }
#' @source Construido en `data-raw/diccionario.R` a partir de un diccionario
#'   de acepciones y de los listados de formas y lemas de Wordkers.
"diccionario"
