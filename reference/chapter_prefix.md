# Default chapter file prefix for a language

Default chapter file prefix for a language

## Utilisation

``` r
chapter_prefix(lang)
```

## Arguments

- lang:

  A language code such as `"fr"`, `"fr-FR"` or `"en"`.

## Valeur de retour

`"chapitre"` for French, `"chapter"` otherwise.

## Exemples

``` r
chapter_prefix("fr-FR")
#> [1] "chapitre"
chapter_prefix("en")
#> [1] "chapter"
```
