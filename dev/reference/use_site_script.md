# Add the script that builds the pkgdown site to a package

Writes `dev/build_site.R`, the script that the site jobs of kpkg.r
(GitHub) and kpkg.r.inrae (GitLab) run, also to be run locally with
`Rscript dev/build_site.R`. It installs the package, then calls
[`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md):
the logic stays in kquarto.r, the script has nothing to update. `dev` is
added to `.Rbuildignore`.

## Utilisation

``` r
use_site_script(overwrite = FALSE)
```

## Arguments

- overwrite:

  Whether to replace an existing script.

## Valeur de retour

The path of the script, invisibly.

## Détails

Run it from the root of the package. A package without any book or
presentation does not need the script: these jobs then call
[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

## Exemples

``` r
if (FALSE) { # \dontrun{
use_site_script()
} # }
```
