#' Cobertura de la tabla de lemas sobre datos lematizados
#'
#' Calcula cuántos tokens de una columna aparecen como `forma` en
#' `tabla_lemas`, es decir, cuántas palabras de una tabla puede lematizar el paquete. Se espera un _dataframe_ donde cada fila sea una palabra.
#'
#' @param lematizado _Dataframe_ con una palabra por fila.
#' @param columna Columna con las palabras, sin comillas
#'   (por ejemplo, `palabra`).
#'
#' @returns Tabla que reporta la cantidad de filas, las palabras presentes en `tabla_lemas`, y su proporción de cobertura.
#' @export
#'
#' @examples
#' \dontrun{
#' lematizado |>
#'   cobertura(palabra)
#' }
cobertura <- function(
  lematizado,
  columna
) {
  lematizado |>
    dplyr::summarise(
      tokens = dplyr::n(),
      cubiertos = sum({{ columna }} %in% lematizador::tabla_lemas$forma),
      cobertura = scales::percent(cubiertos / tokens)
    )
}
