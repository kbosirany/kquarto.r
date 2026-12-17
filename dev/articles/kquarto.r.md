# Getting started with kquarto.r

`kquarto.r` helps write reports (Quarto *books*) and presentations
(revealjs) in an R package, and publish them in its pkgdown site. A
report can also live in a standalone writing project, without a package
or a site. In a package, the report folders are added to
`.Rbuildignore`.

``` r
library(kquarto.r)

project <- file.path(tempdir(), "my_project")
dir.create(project)
```

## Create reports

[`create_book()`](https://kbosirany.github.io/kquarto.r/dev/reference/create_book.md)
creates one folder per report, copies the files of the template and
writes a filled `_quarto.yml`. The title defaults to the folder name; a
named vector changes only some titles.

``` r
create_book(
  c("technical_report", "summary_note"),
  path_reports = project,
  title = c(summary_note = "Summary note"),
  author = c("Kevin Orlando", "Camille Martin"),
  lang = "en",
  chapters = c("Introduction", "Methods")
)
#> Book(s) created: technical_report, summary_note

list.files(file.path(project, "technical_report"))
#> [1] "_quarto.yml"                 "chapter_01_introduction.qmd"
#> [3] "chapter_02_methods.qmd"      "index.qmd"                  
#> [5] "setup.R"
yml <- file.path(project, "technical_report", "_quarto.yml")
cat(readLines(yml), sep = "\n")
#> project:
#>   type: book
#>   output-dir: _book
#> book:
#>   title: technical_report
#>   chapters:
#>   - index.qmd
#>   - chapter_01_introduction.qmd
#>   - chapter_02_methods.qmd
#>   author:
#>   - Kevin Orlando
#>   - Camille Martin
#> lang: en
#> format:
#>   html:
#>     theme: cosmo
#>     toc: true
#>     number-sections: true
```

Any other field of `_quarto.yml` can be passed through `...`:

``` r
create_book(
  "report",
  format = list(html = list(theme = "flatly", `code-fold` = TRUE))
)
```

## Add chapters

Chapters are numbered after `index.qmd`, with a prefix that follows the
language of the book (`chapitre` in French, `chapter` otherwise).
[`create_book_chapter()`](https://kbosirany.github.io/kquarto.r/dev/reference/create_book_chapter.md)
takes the next number and updates `_quarto.yml`:

``` r
create_book_chapter("technical_report", "Results", path_reports = project)
#> Chapter created: technical_report/chapter_03_results.qmd
list_books(project)
#> [1] "summary_note"     "technical_report"
yaml::read_yaml(yml)$book$chapters
#> [1] "index.qmd"                   "chapter_01_introduction.qmd"
#> [3] "chapter_02_methods.qmd"      "chapter_03_results.qmd"
```

## Render the reports

[`render_book()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_book.md)
calls
[`quarto::quarto_render()`](https://quarto-dev.github.io/quarto-r/reference/quarto_render.html).
By default, the report is rendered into `_book/` inside its folder;
`output_dir` is a path relative to the report folder.

``` r
render_book("technical_report")
render_book("technical_report", output_dir = "../docs/technical_report")
render_book() # all the books of the current folder
```

## PDF output (Typst or LaTeX)

The templates produce HTML. The `formats` argument adds a PDF: `"typst"`
(shipped with Quarto, author required; nothing else to install unless
the book contains widgets, see below) or `"pdf"` (LaTeX, which needs a
distribution such as TinyTeX, installed with `quarto install tinytex`).
`kquarto.r` depends on no LaTeX distribution.

``` r
create_book("report", author = "Kevin Orlando",
            formats = c("html", "typst", "pdf"))
render_book("report", output_format = "typst")
render_book("report", output_format = "pdf")
```

In the PDF,
[`kable()`](https://kbosirany.github.io/kquarto.r/dev/reference/kable.md)
writes the full table instead of the scrolling one, and widgets
(`leaflet`, `plotly`…) are replaced by a screenshot (Chrome or Chromium
and `webshot2` needed:
[`render_book()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_book.md)
warns before rendering if they are missing). Content specific to one
format goes in `::: {.content-visible when-format="html"}`.

## Presentations

A presentation (reveal.js) is a folder with a single `<name>.qmd` file,
independent of the books. It has its own templates, stored in the same
folders as those of the books: a `template.yml` declares their `type`
(`book` by default, or `presentation`), and each listing function shows
only its type.

``` r
create_presentation(
  "seminar",
  title = "My seminar",
  author = "Kevin Orlando"
)
# -> seminar/seminar.qmd

render_presentation("seminar")
# -> seminar/seminar.html (a single self-contained file)

list_presentations()
list_templates_presentation()

# PDF with LaTeX (Beamer) in addition to HTML
create_presentation("seminar", formats = c("revealjs", "beamer"))
render_presentation("seminar", output_format = "beamer")

# Default template, for example in .Rprofile
options(kquarto.r.presentation.template = "mypkg::identity-presentation")

# Derive a template (other logo, slide layouts...)
create_template_presentation("my_unit")
```

The PDF of a presentation goes through Beamer (LaTeX): Quarto has no
Typst slides, and a PDF export of reveal.js would need a browser
(printing from Chrome with `?print-pdf`).

A presentation template holds a `template.yml` (`type: presentation`), a
`slides.qmd` (YAML header and slides) and the files it needs. With
`shared: identity` in its `template.yml`, it also receives the files of
the `shared/identity/` folder next to `templates/` (colours, fonts,
logo), which the books and presentations of one package can share: a
template saved with
[`create_template_presentation()`](https://kbosirany.github.io/kquarto.r/dev/reference/create_template_presentation.md)
receives a copy and stays self-contained.

## Publish in the pkgdown site

In a package, reports live in `reports/` and presentations in
`presentations/`.
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
renders them into the site folder (`public/` by default), adds them to
the navigation bar of `_pkgdown.yml` (`Reports` and `Presentations`
menus), then builds the site with
[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html):

``` r
build_site()

# HTML is always rendered; other formats are added, for the reports and
# presentations that declare them
build_site(output_format = c("typst", "beamer"))
```

A folder whose name starts with `_` (or `.`) is not published, as Quarto
does in a project:
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
does not render it and the navigation bar does not list it. It is the
place for a draft, rendered by hand:

``` r
create_presentation("_internal-seminar")
render_presentation("_internal-seminar")
```

The README describes what comes next: one CI job per report or
presentation.

## Templates

A template is a folder holding at least a `_quarto.yml`, plus all the
files to copy into a new report (chapters, `references.bib`,
`styles.css`, logos…). An already formatted report can become a
template:

``` r
create_template_book("my_template", from = "technical_report")
list_templates_book()
create_book("new_report", template = "my_template")
```

User templates are stored in
[`template_dir()`](https://kbosirany.github.io/kquarto.r/dev/reference/template_dir.md).

### Templates from other packages

A package can also ship its own templates in `inst/templates/<name>/`,
for example for a visual identity:

``` r
# From the root of the mypkg package
create_template_book("identity", dir = "inst/templates")

# Then, anywhere
create_book("report", template = "mypkg::identity")
```
