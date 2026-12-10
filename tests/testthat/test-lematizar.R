test_that("lematiza plurales y femeninos", {
  expect_equal(
    lematizar(c("ciencias", "sociales", "maravillosas")),
    c("ciencia", "social", "maravilloso")
  )
})

test_that("lematiza formas verbales", {
  expect_equal(lematizar("fueron"), "ser")
})

test_that("devuelve un vector de la misma longitud que la entrada", {
  expect_length(suppressWarnings(lematizar(c("casas", "perros", "xyzqw"))), 3)
  expect_length(lematizar(character(0)), 0)
})

test_that("ignora mayúsculas y espacios alrededor", {
  expect_equal(lematizar(c("  Casas ", "CASAS")), c("casa", "casa"))
})

test_that("las palabras desconocidas se devuelven en minúsculas por defecto", {
  expect_equal(suppressWarnings(lematizar("XyzQW")), "xyzqw")
})

test_that("desconocidas = 'NA' devuelve NA", {
  expect_equal(
    suppressWarnings(lematizar(c("casas", "xyzqw"), desconocidas = "NA")),
    c("casa", NA)
  )
})

test_that("acepta factores", {
  expect_equal(lematizar(factor("casas")), "casa")
})

test_that("NA en la entrada da NA", {
  expect_true(is.na(lematizar(NA_character_)))
})

test_that("avisa de las palabras sin lema, separadas por comas", {
  expect_warning(lematizar(c("casas", "xyzqw", "abcde")), "xyzqw, abcde")
  expect_warning(lematizar(c("casas", "xyzqw", "abcde")), "2 palabras")
})

test_that("avisa de las palabras sin lema pero las abrevia cuando son demasiadas", {
  palabras <- c(
    "xyzqw",
    "qwrtz",
    "plmnk",
    "zxcvb",
    "jkhgf",
    "bnmrt",
    "wqxzl",
    "vbtrk",
    "gfdsy",
    "hjkqp",
    "asadsdssa",
    "dsfdfusdh",
    "ireueut",
    "cjvkcjv"
  )
  expect_warning(lematizar(rep(palabras, 2)), "más")
})

test_that("el aviso no repite palabras y usa singular", {
  expect_warning(
    lematizar(c("xyzqw", "XYZQW ", "xyzqw")),
    "1 palabra sin lema: xyzqw"
  )
})

test_that("avisa también con desconocidas = 'NA'", {
  expect_warning(lematizar("xyzqw", desconocidas = "NA"), "xyzqw")
})

test_that("no avisa si todas las palabras tienen lema ni con NA", {
  expect_no_warning(lematizar(c("casas", "perros")))
  expect_no_warning(lematizar(NA_character_))
})
