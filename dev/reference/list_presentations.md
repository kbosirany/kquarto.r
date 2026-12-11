# List the presentations of a folder

A presentation is a folder `<name>/` containing a `<name>.qmd` whose
format is `revealjs`. A folder whose name starts with `_` or `.` is
skipped, as Quarto does in a project: such a presentation is neither
rendered by
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
nor added to the navbar, e.g. a draft (render it with
`render_presentation("_draft")`).

## Utilisation

``` r
list_presentations(path_presentations = "presentations")
```

## Arguments

- path_presentations:

  Folder containing the presentation folders.

## Valeur de retour

The names of the presentation folders.

## Exemples

``` r
tmp <- tempfile()
dir.create(tmp)
create_presentation("seminaire", path_presentations = tmp)
list_presentations(tmp)
#> [1] "seminaire"
```
