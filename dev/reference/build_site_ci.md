# Build the pkgdown site in a CI job

Calls
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
with the arguments that the CI gives by environment variables, the
contract of the site jobs of kpkg.r (`r-pkgdown`, GitHub) and
kpkg.r.inrae (GitLab). The `dev/build_site.R` script of a package is
then a call to this function, see
[`use_site_script()`](https://kbosirany.github.io/kquarto.r/dev/reference/use_site_script.md).

## Utilisation

``` r
build_site_ci(...)
```

## Arguments

- ...:

  Other arguments passed to
  [`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md),
  e.g. `new_process = FALSE`.

## Valeur de retour

The result of
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md),
invisibly.

## Détails

Environment variables, all optional (unset: the default of
[`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)):

- `KPKG_DEST`: folder of the site (`path_site`), e.g. `docs` (GitHub) or
  `public` (GitLab).

- `KPKG_OUTPUT_FORMAT`: formats rendered in addition to the HTML,
  separated by commas, e.g. `"typst,beamer"` (`output_format`).

- `KPKG_RENDERED`: `"true"` when the books and the presentations are
  already rendered in the site by other CI jobs (see
  [`render_site_item()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_site_item.md)):
  they are not rendered again, and the build stops if one of them is
  missing (`check_rendered`).

- `CI_PAGES_URL`: URL of the site (GitLab Pages), given to pkgdown.

- `PKGDOWN_DEV_MODE`: read by pkgdown itself, see
  [`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md).

## Exemples

``` r
if (FALSE) { # \dontrun{
# dev/build_site.R
kquarto.r::build_site_ci()
} # }
```
