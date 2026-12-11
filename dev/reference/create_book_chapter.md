# Add a chapter to a Quarto book

Creates a numbered chapter file (e.g. `chapitre_03_methodes.qmd`) in a
book folder and appends it to `book: chapters` in `_quarto.yml`. The
number is the highest existing number for this prefix, plus one, so
`index.qmd` is never touched and chapters start at `01`.

## Utilisation

``` r
create_book_chapter(
  book,
  name,
  path_reports = "reports",
  title = name,
  prefix = NULL
)
```

## Arguments

- book:

  Book folder name, relative to `path_reports`.

- name:

  Chapter name, without prefix nor number. It is converted to a file
  name (lower case, no accents, words separated by `-`).

- path_reports:

  Folder containing the book folder.

- title:

  Chapter title written as first heading of the file. By default `name`.

- prefix:

  File name prefix. By default derived from the `lang` of the book's
  `_quarto.yml`: `"chapitre"` for French, `"chapter"` otherwise (see
  [`chapter_prefix()`](https://kbosirany.github.io/kquarto.r/dev/reference/chapter_prefix.md)).

## Valeur de retour

The path of the chapter file, invisibly.

## Détails

When the book folder has a `setup.R` (the templates of
[`create_book()`](https://kbosirany.github.io/kquarto.r/dev/reference/create_book.md)
provide one), the chapter starts with a hidden `setup` chunk that calls
[`source_report_setup()`](https://kbosirany.github.io/kquarto.r/dev/reference/source_report_setup.md).

## Exemples

``` r
tmp <- tempfile()
dir.create(tmp)
create_book("rapport", path_reports = tmp, lang = "fr")
#> Book(s) created: rapport
create_book_chapter("rapport", "Introduction", path_reports = tmp)
#> Chapter created: rapport/chapitre_01_introduction.qmd
create_book_chapter("rapport", "Matériel et méthodes", path_reports = tmp)
#> Chapter created: rapport/chapitre_02_materiel-et-methodes.qmd
list.files(file.path(tmp, "rapport"))
#> [1] "_quarto.yml"                         
#> [2] "chapitre_01_introduction.qmd"        
#> [3] "chapitre_02_materiel-et-methodes.qmd"
#> [4] "index.qmd"                           
#> [5] "setup.R"                             
```
