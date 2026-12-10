# Cobertura del diccionario de lemas

Calcula cuántos tokens de una columna o vector aparecen como `forma` en
`diccionario`, es decir, cuántas palabras puede lematizar el paquete.
Acepta un vector de caracteres o un *dataframe* con una palabra por
fila.

## Usage

``` r
cobertura(lematizado, columna)
```

## Arguments

- lematizado:

  Vector de caracteres o *dataframe* con una palabra por fila.

- columna:

  Columna con las palabras, sin comillas (por ejemplo, `palabra`). Solo
  se usa si `lematizado` es un *dataframe*.

## Value

Tabla que reporta la cantidad de filas, las palabras presentes en
`diccionario`, y su proporción de cobertura.

## Examples

``` r
cobertura(c("comimos", "riquísimas", "sopaipillas"))
#> # A tibble: 1 × 3
#>   tokens cubiertos cobertura
#>    <int>     <int> <chr>    
#> 1      3         3 100%     
```
