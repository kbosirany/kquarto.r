# List the Quarto books of a folder

List the Quarto books of a folder

## Utilisation

``` r
list_books(path_reports = "reports", recursive = FALSE)
```

## Arguments

- path_reports:

  Folder to search in.

- recursive:

  Whether to search in subfolders.

  A folder whose name starts with `_` or `.` is skipped, as Quarto does
  in a project, and so are its subfolders: such a book is neither
  rendered by
  [`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
  nor added to the navbar, e.g. a draft (render it with
  `render_book("_draft")`).

## Valeur de retour

The names (relative to `path_reports`) of the folders containing a
`_quarto.yml` of type `book`.

## Exemples

``` r
tmp <- tempfile()
dir.create(tmp)
create_book(c("rapport_a", "rapport_b"), path_reports = tmp)
#> Book(s) created: rapport_a, rapport_b
list_books(tmp)
#> [1] "rapport_a" "rapport_b"
```
