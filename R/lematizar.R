#' Lematiza un vector de palabras
#'
#' @param palabras Vector de caracteres con una o varias palabras.
#' @param desconocidas Qué devolver para palabras que no están en la tabla:
#'   `"original"` (la palabra tal cual, en minúsculas) o `"NA"`.
#' @return Vector de palabras lematizadas
#' @export
#' @examples
#' # lematizar(c("ciencias", "sociales", "maravillosas"))
#'
lematizar <- function(
  palabras,
  desconocidas = "original"
) {
  limpias <- palabras |>
    as.character() |>
    stringr::str_trim() |>
    stringr::str_to_lower()

  lemas <- lematizador::diccionario$lema[match(
    limpias,
    lematizador::diccionario$forma
  )]

  sin_lema <- is.na(lemas) & !is.na(limpias)
  if (any(sin_lema)) {
    no_encontradas <- unique(limpias[sin_lema])

    if (length(no_encontradas) < 10) {
      cli::cli_warn(
        "{length(no_encontradas)} palabra{?s} sin lema: {paste(no_encontradas, collapse = ', ')}"
      )
    } else {
      cli::cli_warn(
        "{length(no_encontradas)} palabra{?s} sin lema: {paste(no_encontradas[1:10], collapse = ', ')} y {length(no_encontradas)-10} más."
      )
    }
  }

  if (desconocidas == "original") {
    lemas <- dplyr::coalesce(lemas, limpias)
  }

  lemas
}
