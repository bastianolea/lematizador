

# Lematizador

Un lematizador sencillo para el español en R: la función `lematizar()`
convierte una palabra (por ejemplo, *fueron*) y en su *lema* (*ser*).

La **lematización** es el proceso de reducir una palabra *flexionada* o
*conjugada* a su forma base, o *lema*, que es la forma que aparece como
entrada en un diccionario. Sirve para **agrupar todas las formas de una
misma palabra.**

El funcionamiento se basa en los [diccionarios de
Wordkers](https://datos.wordkers.com/formas/) (CC BY 4.0). Wordkers
también ofrece [una API para
lematizar](https://apifront.wordkers.com/#morfologia-lematizar) y
[muchas otras sobre el español](https://apifront.wordkers.com).

## Ejemplos

``` r
library(lematizador)
```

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

Las formas verbales no personales en participio:

``` r
lematizar("dicho")
```

    [1] "decir"

Reducir los superlativos:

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
[`tidytext`](https://juliasilge.github.io/tidytext/)). El texto es un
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

# Velocidad

Para probar la velocidad de la lematización en R, cargaremos,
descargaremos un documento PDF desde internet (mi [tesis de postgrado en
Sociología](https://bastimapache.cl/posts/2019/2019-01-29-tesis-magister-estigmatizacion-gordura-salud-apariencia/))
de más de 100 páginas y lo leeremos en R con
[`pdftools`](https://docs.ropensci.org/pdftools/):

``` r
# archivo pdf a descargar
url <- "https://www.bastimapache.cl/posts/2019/2019-01-29-tesis-magister-estigmatizacion-gordura-salud-apariencia/tesis_magister_bastian_olea_estigmatizacion_gordura_salud_apariencia.pdf"

# descargar en archivo temporal
archivo <- tempfile(fileext = ".pdf")
download.file(url, archivo)

# cargar pdf
library(pdftools)
textos <- pdf_text(archivo)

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
library(dplyr)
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

Ahora tenemos un corpus de 15214 palabras, que lematizaremos con la
función `lematizar()`:

``` r
library(tictoc)

tic(paste("lematizando", nrow(palabras), "palabras"))
lematizada <- palabras |> 
  mutate(lema = lematizar(palabra))
```

    Warning: There was 1 warning in `mutate()`.
    ℹ In argument: `lema = lematizar(palabra)`.
    Caused by warning:
    ! 437 palabras sin lema: allon, 1982, carr, friedman, 2005, dejong, 1980, garner,
    puhl, heuer, 2009, 1984, rothblum, 1992, sobal, stunkard, 1989, indeseabilidad,
    crandall, 1994, goode, preissler, 1983, 2018, ritenbaugh, 1991, 1985, eller,
    2014, falkner, 1999, kilbourne, kwan, fackler, 2008, brownell, 2001, 2003,
    weinstein, 2017, socioculturalmente, goffman, 1990, cahnman, 1968, hahn, 1988,
    conrad, schneider, 1992a, ratner, desacreditante, kurzban, leary, 2004,
    desacreditantes, 1990a, douglas, shepard, 1998, sociohistóricamente, crocker,
    maranto, stenoien, 2000, townsend, 1995, roehling, 2007, solovay, energici,
    kushner, foster, annis, hrabosky, 2002, haines, halpern, carpenter, sjöberg,
    nilsson, leppert, eisenberg, shalley, 2012, atribuyen1, delgadas2, 2006, gard,
    2005b, ernsberger, gaesser, lebesco, jeffreys, chernin, 1993, bartky,
    sociodiscursiva, whetten, charmaz, belgrave, glaser, 1967, corbin, wolfswinkel,
    furtmueller, wilderom, 2013, papers, inves, tigación, rela, cionados, térmi,
    satu, gorías, bonner, francis, giacoman, 2010, drewnowski, wann, jutel,
    ettorre, medicalizante, fikkan, 2016, 1997, valenzuela, aphramor, burgard,
    2011, patologizante, piñeyro, guthman, dupuis, 2005a, susie, orbach, blood,
    beattie, gadez, 2015, wooley, 1979, sigelman, klaczynski, crenshaw,
    oposicionales, ralidades, sociodiscursivamente, embodiment, cregan, shilling,
    zandra, pedraza, deleuze, guattari, onto, párr, lupton, 2003a, foucault, 1977b,
    sinórganos, valentine, jorquera, astorga, bourdieu, habitus, gremillion,
    pierre, maurice, merleau, ponty, jacqueline, urla, jennifer, terry, bryan,
    simone, beauvoir, 1953, butler, brush, prediscursiva, 2002c, donna, haraway,
    1987, sobreescribirlo, chris, 2003b, 1963, breton, semiotizaciones, 2002b,
    bover, ebert, simmel, interaccionales, 2002a, reconocibilidad, 1977a, scott,
    rabinow, dotándonos, fairclough, wodak, meyer, barreiro, pedraz, carolan, 1974,
    scribano, sobrecorporeizadas, braidotti, mijaíl, bajtín, elliott,
    gubernamentalidad, categorialmente, charlene, elliot, samantha, 1978, erving,
    1959, 1990b, scri, categorizarlo, disponiéndolos, 1964, 1962, reischer, alcoff,
    kate, coleman, bieger, etcoff, kitaro, colebrook, santayana, 1896, secc,
    tatarkiewicz, 1972, mothersill, jessop, 1932, paración, lorand, dición, seller,
    fallon, heinberg, influencers, tovée, 2010a, rebecca, mónica, lauren, berlant,
    satisfac, ción, figueroa, byung, chul, statu, atrevi, inconsumible, nguyen,
    harris, regan, 1996, teachman, kuipers, giselinde, alemany, velasco, marika,
    tiggemann, ibíd, estéticovisual, vonderen, kinnally, kent, 2010b, featherstone,
    tischner, malson, wiseman, donaghue, clemitshaw, nutter, balsamo, generizadas,
    heteronormada, ginoide, schiebinger, connell, brannon, 1976, transgredería,
    enactar, reenactar, generizados, heteronormados, hipervisibilidad, gailey,
    panopticistas, 2555, gimlin, trautner, configurándolo, susan, nichter, pippa,
    normalizable, posibi, lidades, disatisfacción, allison, moriarty, dion,
    martinez, sociodiscursivos, clasificándola, menéndez, caracte, rísticas,
    treacher, coelho, wiese, maroney, golub, schwartz, frank, nettleton,
    gustafsson, adscribiéndole, posicionándolo, categorizándolo, reinterpretándolo,
    determinándolas, apropiándoselos, determinarlas, ificada, bennet,
    rearticulándolos, 1992b, irving, 1975, reterritorializados, boero, clarke,
    freidson, 1970, osborne, shildrick, elias, castiel, álvarez, dardet, o’brien,
    1977, sparke, wiest, wyatt, conductualmente, hartley, lawrence, bury,
    interaccionismo, 2268, cheryl, thung, meier, 1981, sintomatización,
    patologizantes, illich, howard, becker, otrorizados, nelkin, davies,
    incurrencia, levenstein, cheek, robertson, deborah, otroriza, enactadas,
    interviniéndolos, tecnocientíficamente, interaccionalmente, evalua, tivos,
    talk, virilio, markula, biopedagogías, dotándolos, recha, instruyéndolos,
    halse, hewitt, biopolítico, biociudadanos, christine, biociudadanía,
    biociudadano, internalizarlas, bernamentalidad, stoler, hamann, petersen,
    freund, fisher, normalizarlos, anclarlas, desiciones, besco, kristeva, noyo,
    otrorizada, reterritorialización, determinarlos, culpabilizante, forclusión,
    le’a, estructurándolos, žižek, insegurizadas, inter, calbuco

``` r
toc()
```

    lematizando 15214 palabras: 0.119 sec elapsed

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

## Fuentes

El diccionario de lemas y formas del castellano proviene de
[Wordkers](https://wordkers.com), quienes solidariamente proveen su
trabajo bajo licencia [Creative
Commons](https://creativecommons.org/licenses/by/4.0/deed.es), la cual
reproducimos en este proyecto.
