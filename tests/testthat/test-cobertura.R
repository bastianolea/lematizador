test_that("acepta un vector de caracteres", {
  res <- cobertura(c("casa", "fueron", "zzqxq", "wwjkx"))

  expect_s3_class(res, "data.frame")
  expect_named(res, c("tokens", "cubiertos", "cobertura"))
  expect_equal(res$tokens, 4)
  expect_equal(res$cubiertos, 2)
  expect_equal(res$cobertura, "50%")
})

test_that("acepta un data frame con la columna sin comillas", {
  df <- data.frame(
    palabra = c("casa", "fueron", "zzqxq", "wwjkx"),
    otra = 1:4
  )
  res <- cobertura(df, palabra)

  expect_equal(res$tokens, 4)
  expect_equal(res$cubiertos, 2)
  expect_equal(res$cobertura, "50%")
})

test_that("el data frame admite cualquier nombre de columna", {
  df <- data.frame(token = c("casa", "zzqxq"))

  expect_equal(cobertura(df, token)$cubiertos, 1)
})

test_that("vector y data frame dan el mismo resultado", {
  x <- c("casa", "fueron", "zzqxq")

  expect_equal(cobertura(x), cobertura(tibble::tibble(p = x), p))
})

test_that("un data frame sin `columna` da error", {
  expect_error(cobertura(data.frame(palabra = "casa")), "columna")
})

test_that("una entrada de otro tipo da error", {
  expect_error(cobertura(1:3), "vector de caracteres o un data frame")
  expect_error(cobertura(list("casa")), "vector de caracteres o un data frame")
  expect_error(cobertura(NULL), "vector de caracteres o un data frame")
})
