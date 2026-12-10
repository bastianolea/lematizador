# Ejemplo con un documento

Para probar un uso real de lematización en R, descargaremos un documento
PDF desde internet (mi [tesis de postgrado en
Sociología](https://bastimapache.cl/posts/2019/2019-01-29-tesis-magister-estigmatizacion-gordura-salud-apariencia/))
de más de 100 páginas y lo leeremos en R con
[`pdftools`](https://docs.ropensci.org/pdftools/):

``` r

# archivo pdf a descargar
url <- "https://www.bastimapache.cl/posts/2019/2019-01-29-tesis-magister-estigmatizacion-gordura-salud-apariencia/tesis_magister_bastian_olea_estigmatizacion_gordura_salud_apariencia.pdf"

# descargar en archivo temporal
archivo <- tempfile(fileext = ".pdf")
download.file(url, archivo)
```

``` r

# cargar pdf
library(pdftools)
textos <- pdf_text(archivo)
```

Con el documento cargado, podemos, por ejemplo, explorar una página:

``` r

library(stringr)

# textos[8]
# textos[73]
textos[81] |> 
  str_remove_all("-\n") |> 
  str_wrap(64) |> 
  str_trunc(1024) |> 
  cat()
```

    A partir de la estigmatización y posterior abyección de
    la gordura, adquieren sentido nociones de salud, belleza,
    ciudadanía, moral, y normatividad de género, cuyos contenidos
    y estructuras jerárquicas se tornan dependientes de la negación
    y rechazo de lo otro, y por ende, articulan procesos sociales
    que reproducen activamente el estigma, para de ese modo mantener
    vigente a su “negatividad definitoria” (Ídem). Ello debido
    a que, como plantea Le’a Kent, la gordura es representada
    como un abyecto; es decir, como aquello que es expulsado para
    hacer posibles las demás representaciones corporales (2001,
    p. 135). La gordura, entonces, parece ser construida como
    un “antagonismo constituyente” (Butler, 2002b, p. 274) que
    estructura formaciones ideológicas al operar como un nodo que
    “cose” o “sutura” al resto de los significantes flotantes en
    torno a sí, estructurándolos en una red de significado (Žižek,
    1989, pp. 95–96). La abyección, entonces, es una exclusión que
    configura (Kristeva, 1982, p. 17), al tornarse en...

Ahora organizamos el documento por páginas dentro de un *dataframe* y
excluímos los índices y páginas de referencias.

``` r

library(dplyr)
library(stringr)

# limpiar páginas
documento <- tibble(cuerpo = textos) |> 
  mutate(pagina = 1:n()) |> 
  filter(pagina >= 5  & pagina < 84) |> 
  # unir palabras cortadas con guiones
  mutate(cuerpo = str_remove_all(cuerpo, "-\n"))

documento
```

    # A tibble: 79 × 2
       cuerpo                                                                 pagina
       <chr>                                                                   <int>
     1 "                                                                 Som…      5
     2 "alimenticios, y millonarios mercados construidos sobre la insegurida…      6
     3 "Estigma\nPor estigma nos referimos a la posesión de un determinado a…      7
     4 "La estigmatización de las corporalidades gordas produce graves conse…      8
     5 "Pregunta y objetivos de la investigación\n\nEl desarrollo de una inv…      9
     6 "El objetivo general de la presente investigación es comprender los p…     10
     7 "  (b) capítulos de libros de índole académica o directamente relacio…     11
     8 "Marco conceptual\n\nEsta sección desarrolla preliminarmente un marco…     12
     9 "Al conceptualizar el cuerpo gordo, nos enfrentamos a la dificultad d…     13
    10 "Campos, 2011, citadas/os en Land, 2018, p. 78), añadiendo una cierta…     14
    # ℹ 69 more rows

Ahora que tenemos un *dataframe* con texto (separado en páginas),
*tokenizaremos* el texto en palabras con
[`tidytext`](https://juliasilge.github.io/tidytext/), eliminando las
*stopwords* o palabras vacías con el paquete
[`stopwords`](https://cran.r-project.org/web/packages/stopwords/readme/README.html):

``` r

library(tidytext)
library(stopwords)

# tokenizar a palabras
palabras <- documento |> 
  unnest_tokens(input = cuerpo,
                output = palabra, 
                token = "words") |> 
  # filtrar stopwords
  filter_out(palabra %in% stopwords("spanish")) |> 
  filter(nchar(palabra) > 3)

palabras
```

    # A tibble: 15,346 × 2
       pagina palabra
        <int> <chr>
     1      5 hipervisibles
     2      5 invisibles
     3      5 doble
     4      5 moral
     5      5 hipocresía
     6      5 crítica
     7      5 moral
     8      5 estética
     9      5 disfrazada
    10      5 salud
    # ℹ 15,336 more rows

Ahora tenemos un corpus de 15346 palabras, de las cuales 4260 son
únicas. Lematizamos las palabras con la función
[`lematizar()`](https://bastianolea.github.io/lematizador/reference/lematizar.md):

``` r

library(lematizador)
library(tictoc)

tic(paste("lematizando", nrow(palabras), "palabras"))
lematizada <- palabras |> 
  mutate(lema = lematizar(palabra))
```

    Warning: There was 1 warning in `mutate()`.
    ℹ In argument: `lema = lematizar(palabra)`.
    Caused by warning:
    ! 438 palabras sin lema: hipervisibles, piñeyro, allon, 1982, carr, friedman,
    2005, dejong, 1980, garner y 428 más.

``` r

toc()
```

    lematizando 15346 palabras: 1.284 sec elapsed

``` r

lematizada |> 
  filter(palabra != lema)
```

    # A tibble: 6,280 × 3
       pagina palabra       lema
        <int> <chr>         <chr>
     1      5 invisibles    invisible
     2      5 crítica       crítico
     3      5 estética      estético
     4      5 disfrazada    disfrazar
     5      5 ojos          ojo
     6      5 quieres       querer
     7      5 existan       existir
     8      5 existimos     existir
     9      5 vamos         ir
    10      5 eminentemente eminente
    # ℹ 6,270 more rows

La operación tarda cerca de 0,1 segundo!

Ahora el corpus lematizado tiene 2778 palabras únicas versus las 4260
palabras originales.

Para ver la utilidad de la lematización en el análisis de texto,
comparemos un **conteo de frecuencia de palabras** originales y
lematizadas:

``` r

conteo_palabras <- lematizada |> 
  count(palabra, name = "n_palabra") |> 
  arrange(desc(n_palabra)) |> 
  slice_max(n = 10, n_palabra)

conteo_lemas <- lematizada |> 
  count(lema, name = "n_lema") |> 
  arrange(desc(n_lema)) |> 
  slice_max(n = 10, n_lema)
  
# unir conteos
bind_cols(
  conteo_palabras,
  conteo_lemas)
```

    # A tibble: 10 × 4
       palabra    n_palabra lema         n_lema
       <chr>          <int> <chr>         <int>
     1 cuerpo           266 cuerpo          504
     2 cuerpos          238 social          330
     3 social           182 gordura         154
     4 gordura          154 corporal        151
     5 salud            127 gordo           136
     6 corporal         117 médico          134
     7 sociales         113 salud           127
     8 belleza           93 sujeto          116
     9 apariencia        83 corporalidad    101
    10 sujetos           81 apariencia       94

Con ambos conteos lado a lado, vemos que en ambos la palabra más
frecuente es *cuerpo*, pero en el conteo lematizado se encuentran 504
acepciones de la palabra, mientras que en el conteo normal son sólo 266.
Ésto es porque el conteo lematizado considera *cuerpo* y *cuerpos* como
una sola palabra. Lo mismo ocurre con la palabra *sociales*, que al
lematizarla se vuelve en *social*, y por eso sube en el conteo de lemas.
