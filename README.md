

# Lematizador <a href="https://bastianolea.github.io/lematizador/"><img src="man/figures/logo.png" align="right" height="180" alt="lematizador website" /></a>

Un lematizador sencillo para el español en R: la función `lematizar()`
convierte una o varias palabras (por ejemplo, *fueron*) en su *lema*
(*ser*).

La **lematización** es el proceso de reducir una palabra *flexionada* o
*conjugada* a su forma base, o *lema*, que es la forma que aparece como
entrada en un diccionario. Sirve para **agrupar todas las formas de una
misma palabra.**

El funcionamiento se basa en los [diccionarios de
Wordkers](https://datos.wordkers.com/formas/) (CC BY 4.0), procesados en
R y usados para buscar los lemas de cada palabra. Wordkers también
ofrece [una API para
lematizar](https://apifront.wordkers.com/#morfologia-lematizar) así como
también [muchas otras APIs sobre léxico, fonética, diccionario,
morfología, y más](https://apifront.wordkers.com).

## Ejemplos

Los verbos se reducen al infinitivo:

``` r
lematizar("comiendo")
```

    [1] "comer"

Los plurales se convierten en singulares:

``` r
lematizar("gatos")
```

    [1] "gato"

Los participios se reducen al infinitivo:

``` r
lematizar("dicho")
```

    [1] "decir"

Los superlativos se reducen a su forma base:

``` r
lematizar("riquísimo")
```

    [1] "rico"

## Instalación

``` r
# install.packages("pak")
pak::pak("bastianolea/lematizador")
```

Luego carga el paquete en R para usarlo:

``` r
library(lematizador)
```

## Uso del lematizador

### Lematizar una palabra

``` r
lematizar("fueron")
```

    [1] "ser"

### Varias palabras

`lematizar()` trabaja con vectores:

``` r
lematizar(c("decidieron", "pobladores", "casas", "pertenecían"))
```

    [1] "decidir"    "poblador"   "casa"       "pertenecer"

La función limpia mayúsculas y espacios sobrantes, y los `NA` se
conservan:

``` r
lematizar(c("Fueron", "  Días ", NA, "HORRIBLES"))
```

    [1] "ser"      "día"      NA         "horrible"

### Palabras desconocidas

Si una palabra no está en la tabla, recibes un aviso. Por defecto se
devuelve la palabra original (en minúsculas):

``` r
lematizar(c("comieron", "sopaipletos"))
```

    Warning: 1 palabra sin lema: sopaipletos

    [1] "comer"       "sopaipletos"

### Lematizar un texto

Para lematizar las palabras de un corpus de texto, primero hay que
separarlo en palabras o *tokens* con paquetes como
[`tidytext`](https://juliasilge.github.io/tidytext/). El texto es un
extracto del [poema *150.000.000*, de Vladimir
Mayakovski](https://ciudadseva.com/texto/150-000-000/).

``` r
library(dplyr)
library(tidytext)
library(stopwords)

texto <- "Arrasados los vestigios,
          un mito nuevo se impondrá en el mundo.
          Romperemos con el pie la barrera del tiempo.
          Miles de arcoiris colorearán el cielo.
          En un mundo nuevo se abrirán
          las rosas y los sueños ensuciados por las rimas.
          Todo estará hecho
          para el placer
          de los niños grandes que somos.
          Inventaremos
          rosas nuevas,
          rosas de capitales con pétalos de plazas."

lematizado <- tibble(texto) |>
  unnest_tokens(output = palabra, input = texto) |>
  filter(!palabra %in% stopwords("spanish")) |>
  mutate(lema = lematizar(palabra))

lematizado
```

    # A tibble: 32 × 2
       palabra    lema    
       <chr>      <chr>   
     1 arrasados  arrasar 
     2 vestigios  vestigio
     3 mito       mito    
     4 nuevo      nuevo   
     5 impondrá   imponer 
     6 mundo      mundo   
     7 romperemos romper  
     8 pie        pie     
     9 barrera    barrera 
    10 tiempo     tiempo  
    # ℹ 22 more rows

Con las palabras lematizadas, ahora distintas inflexiones o
conjugaciones de palabras se habrán reducido a su *lema*, y por ende los
conteos de palabras serán más representativos. En este ejemplo, las
palabras *nuevo* y *nueva* se colapsan en *nuevo:*

``` r
lematizado |>
  count(lema, sort = TRUE)
```

    # A tibble: 27 × 2
       lema         n
       <chr>    <int>
     1 nuevo        3
     2 rosa         3
     3 mundo        2
     4 abrir        1
     5 arcoiris     1
     6 arrasar      1
     7 barrera      1
     8 capital      1
     9 cielo        1
    10 colorear     1
    # ℹ 17 more rows

### Cobertura

Para verificar cuántas palabras podría lematizar el diccionario, usa la
función `cobertura()` indicando la columna con las palabras, o el vector
de palabras:

``` r
lematizado |>
  cobertura(palabra)
```

    # A tibble: 1 × 3
      tokens cubiertos cobertura
       <int>     <int> <chr>    
    1     32        32 100%     

## Velocidad

Para probar la velocidad de la lematización en R, descargaremos un
documento PDF desde internet (mi [tesis de postgrado en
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

library(dplyr)
library(stringr)

# limpiar páginas
documento <- tibble(cuerpo = textos) |> 
  mutate(pagina = 1:n()) |> 
  filter(pagina > 5  & pagina < 84) |> 
  # unir palabras cortadas con guiones
  mutate(cuerpo = str_remove_all(cuerpo, "-\n"))

documento
```

    # A tibble: 78 × 2
       cuerpo                                                                 pagina
       <chr>                                                                   <int>
     1 "alimenticios, y millonarios mercados construidos sobre la insegurida…      6
     2 "Estigma\nPor estigma nos referimos a la posesión de un determinado a…      7
     3 "La estigmatización de las corporalidades gordas produce graves conse…      8
     4 "Pregunta y objetivos de la investigación\n\nEl desarrollo de una inv…      9
     5 "El objetivo general de la presente investigación es comprender los p…     10
     6 "  (b) capítulos de libros de índole académica o directamente relacio…     11
     7 "Marco conceptual\n\nEsta sección desarrolla preliminarmente un marco…     12
     8 "Al conceptualizar el cuerpo gordo, nos enfrentamos a la dificultad d…     13
     9 "Campos, 2011, citadas/os en Land, 2018, p. 78), añadiendo una cierta…     14
    10 "gadez mediante la oposición del cuerpo actual e “imperfecto” contra …     15
    # ℹ 68 more rows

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

    # A tibble: 15,214 × 2
       pagina palabra     
        <int> <chr>       
     1      6 alimenticios
     2      6 millonarios 
     3      6 mercados    
     4      6 construidos 
     5      6 inseguridad 
     6      6 respecto    
     7      6 peso        
     8      6 tamaño      
     9      6 corporal    
    10      6 fenómeno    
    # ℹ 15,204 more rows

Ahora tenemos un corpus de 15214 palabras, de las cuales 4222 son
únicas. Lematizamos las palabras con la función `lematizar()`:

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
    ! 437 palabras sin lema: allon, 1982, carr, friedman, 2005, dejong, 1980, garner,
    puhl, heuer y 427 más.

``` r
toc()
```

    lematizando 15214 palabras: 0.232 sec elapsed

``` r
lematizada |> 
  filter(palabra != lema)
```

    # A tibble: 6,222 × 3
       pagina palabra      lema       
        <int> <chr>        <chr>      
     1      6 alimenticios alimenticio
     2      6 millonarios  millonario 
     3      6 mercados     mercado    
     4      6 construidos  construir  
     5      6 cuerpos      cuerpo     
     6      6 gordos       gordo      
     7      6 recibido     recibir    
     8      6 ciencias     ciencia    
     9      6 sociales     social     
    10      6 ampliamente  amplio     
    # ℹ 6,212 more rows

La operación tarda cerca de 0,1 segundo!

Ahora el corpus lematizado tiene 2753 palabras únicas versus las 4222
palabras originales.

## Fuentes

El diccionario de lemas y formas del castellano proviene de
[Wordkers](https://wordkers.com), quienes solidariamente proveen su
trabajo bajo licencia [Creative
Commons](https://creativecommons.org/licenses/by/4.0/deed.es), la cual
reproducimos en este proyecto.
