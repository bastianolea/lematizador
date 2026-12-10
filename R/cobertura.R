#' Cobertura del diccionario de lemas
#'
#' Calcula cuántos tokens de una columna o vector aparecen como `forma` en
#' `tabla_lemas`, es decir, cuántas palabras puede lematizar el paquete.
#' Acepta un vector de caracteres o un _dataframe_ con una palabra por fila.
#'
#' @param lematizado Vector de caracteres o _dataframe_ con una palabra por fila.
#' @param columna Columna con las palabras, sin comillas
#'   (por ejemplo, `palabra`). Solo se usa si `lematizado` es un _dataframe_.
#'
#' @returns Tabla que reporta la cantidad de filas, las palabras presentes en `tabla_lemas`, y su proporción de cobertura.
#' @export
#'
#' @examples
#' cobertura(c("comimos", "riquísimas", "sopaipillas"))
#'
cobertura <- function(
  lematizado,
  columna
) {
  if (is.character(lematizado)) {
    lematizado <- tibble::tibble(palabra = lematizado)
    columna <- rlang::expr(palabra)
  } else if (is.data.frame(lematizado)) {
    if (missing(columna)) {
      cli::cli_abort("Se debe indicar `columna`.")
    }
    columna <- rlang::enexpr(columna)
  } else {
    stop(
      "`lematizado` debe ser un vector de caracteres o un data frame.",
      call. = FALSE
    )
  }

  lematizado |>
    dplyr::summarise(
      tokens = dplyr::n(),
      cubiertos = sum(!!columna %in% lematizador::tabla_lemas$forma),
      cobertura = scales::percent(cubiertos / tokens)
    )
}
