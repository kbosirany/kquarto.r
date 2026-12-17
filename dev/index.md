# kquarto.r

Write reports (Quarto *books*) and presentations (revealjs) in an R
package, and publish them in its pkgdown site:

- create a report or a presentation from a template, reusable from one
  project to the next ([Templates](#templates));
- render them to HTML and to other formats: PDF (Typst, LaTeX, Beamer),
  PowerPoint ([PDF output](#pdf-output-typst-or-latex),
  [Presentations](#presentations)), several at once (`workers`);
- add them to the navigation bar of the pkgdown site and build the site
  ([pkgdown site](#pkgdown-site)), locally or in CI, with one job per
  item ([One CI job per book](#one-ci-job-per-book)).

A report can also live in a standalone writing project, without a
package or a site.

A visual identity (logo, colours, fonts) ships in another package, which
provides its templates ([Templates shipped by another
package](#templates-shipped-by-another-package)).

## Installation

``` r
# install.packages("pak")
pak::pak("kbosirany/kquarto.r")
```

[Quarto](https://quarto.org) is also required.

## Usage

``` r
library(kquarto.r)

# Create two reports with a filled _quarto.yml, in reports/ (argument
# path_reports; presentations go in presentations/)
create_book(
  c("technical_report", "summary_note"),
  title = c(summary_note = "Summary note"),
  author = "Kevin Orlando",
  lang = "en",
  chapters = c("Introduction", "Methods")
)
# -> reports/technical_report/chapter_01_introduction.qmd,
#    chapter_02_methods.qmd

# Add a chapter: next number, added to _quarto.yml
create_book_chapter("technical_report", "Results")
# -> chapter_03_results.qmd ("chapitre_03_..." if lang = "fr", the default)

# Render a report (by default in reports/technical_report/_book)
render_book("technical_report")

# ... or elsewhere, path relative to the report folder
render_book("technical_report", output_dir = "../../docs/technical_report")

# Render all the books of reports/
render_book()
```

## PDF output (Typst or LaTeX)

The templates produce HTML. To get a PDF as well, add a format with
`formats`:

``` r
# PDF with Typst (shipped with Quarto; Chrome or Chromium and webshot2
# only if the book contains widgets)
create_book("report", author = "Kevin Orlando",
            formats = c("html", "typst"))
render_book("report", output_format = "typst")

# PDF with LaTeX (needs a LaTeX distribution)
create_book("report", formats = c("html", "pdf"))
render_book("report", output_format = "pdf")
```

|  | Typst (`"typst"`) | LaTeX (`"pdf"`) |
|----|----|----|
| Installation | none (included in Quarto), except widgets (see below) | TinyTeX (`quarto install tinytex`) or TeX Live |
| Author | required | optional |

`kquarto.r` depends on no LaTeX distribution: one is only needed for the
`"pdf"` format.

Interactive elements must be designed for both formats:

- [`kable()`](https://kbosirany.github.io/kquarto.r/dev/reference/kable.md)
  gives a scrolling table in HTML and the full table in the PDF;
- widgets (`leaflet`, `plotly`, `DT`…) are replaced in the PDF by a
  screenshot of their initial state, which needs Chrome or Chromium and
  the `webshot2` package
  ([`render_book()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_book.md)
  warns before rendering if they are missing);
- content specific to one format is written with
  `::: {.content-visible when-format="html"}` (or `"typst"`, `"pdf"`).

## pkgdown site

``` r
# Render the books of reports/ into public/reports/, add them to the
# navigation bar (_pkgdown.yml), then build the pkgdown site
build_site()

# Only update the navigation bar
update_pkgdown_yml()

# HTML is always rendered; other formats are added (only for the books
# and presentations that declare them)
build_site(output_format = c("typst", "beamer"))
```

[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
passes `output_format` to
[`render_book()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_book.md)
and to
[`render_presentation()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_presentation.md),
never to pkgdown. Each format reruns the code of the chapters: cache
slow computations ([`saveRDS()`](https://rdrr.io/r/base/readRDS.html)).

The pages pkgdown builds from `AGENTS.md` and `CLAUDE.md` (instructions
for coding agents) are removed from the site, from its search index and
from its `sitemap.xml`.

A folder whose name starts with `_` (or `.`) is not published, as Quarto
does in a project:
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
does not render it, the navigation bar does not list it and the CI does
not require it. It is the place for a draft or a one-off presentation,
rendered by hand:

``` r
create_presentation("_internal-seminar")
render_presentation("_internal-seminar")
```

### One CI job per book

To render each book and each presentation in its own CI job (in
parallel, with separate logs),
[`render_site_item()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_site_item.md)
renders one item into the site folder:

``` r
# what each `render` job runs, one per item
render_site_item("reports/01_my_book")

# in the `pages` job, once the renders are retrieved as artifacts: fails
# if a book or a presentation is missing from the site
build_site(
  render_reports = FALSE, render_presentations = FALSE,
  check_rendered = TRUE
)
```

The job of each item uploads `<site>/<folder>/<item>/` as an artifact,
and the site job gathers them before
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md).

That job runs `dev/build_site.R`, which
[`use_site_script()`](https://kbosirany.github.io/kquarto.r/dev/reference/use_site_script.md)
writes in the package. The script also works locally:
`Rscript dev/build_site.R`.

### Names that also exist elsewhere

[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
(pkgdown, devtools) and
[`kable()`](https://kbosirany.github.io/kquarto.r/dev/reference/kable.md)
(knitr) exist in other packages. With both packages attached, the last
one loaded masks the other: write
[`kquarto.r::build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
and
[`kquarto.r::kable()`](https://kbosirany.github.io/kquarto.r/dev/reference/kable.md).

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

In a project with a pkgdown site, presentations live in a
`presentations/` folder (as books in `reports/`):
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
renders them into `<dest>/presentations/<name>/index.html` and the
`Presentations` menu of the navigation bar lists them.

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

## Templates

``` r
# Save an already configured report as a reusable template
create_template_book("my_template", from = "technical_report")
list_templates_book()

# Use it in another project
create_book("new_report", template = "my_template")
```

User templates are stored in
[`template_dir()`](https://kbosirany.github.io/kquarto.r/dev/reference/template_dir.md)
(`tools::R_user_dir("kquarto.r", "data")`), which
`options(kquarto.r.template_dir = "...")` changes.

### Templates shipped by another package

A package (for example a visual identity) can ship its templates in
`inst/templates/<name>/`, and the files they share in
`inst/shared/<name>/`:

``` r
# From the root of that package
create_template_book("identity", dir = "inst/templates")

# Usage
create_book("report", template = "mypkg::identity")
list_templates_book(packages = "mypkg")
```

To make it the default template:
`options(kquarto.r.template = "mypkg::identity")`, for example in the
`.onLoad()` of the package or in `.Rprofile`.

This is how
[kquarto.r.inrae](https://forge.inrae.fr/kevin.orlando/kquarto.r.inrae)
adds the INRAE visual identity to `kquarto.r`.
