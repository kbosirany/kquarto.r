# Folder where user templates are stored

Returns the option `kquarto.r.template_dir` if set, otherwise
`tools::R_user_dir("kquarto.r", "data")/templates`.

## Utilisation

``` r
template_dir()
```

## Valeur de retour

A path.

## Exemples

``` r
template_dir()
#> [1] "/github/home/.local/share/R/kquarto.r/templates"
```
