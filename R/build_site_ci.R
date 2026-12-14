#' Build the pkgdown site in a CI job
#'
#' Calls [build_site()] with the arguments that the CI gives by environment
#' variables, the contract of the site jobs of kpkg.r (`r-pkgdown`, GitHub)
#' and kpkg.r.inrae (GitLab). The `dev/build_site.R` script of a package is
#' then a call to this function, see [use_site_script()].
#'
#' Environment variables, all optional (unset: the default of
#' [build_site()]):
#'
#' * `KPKG_DEST`: folder of the site (`path_site`), e.g. `docs` (GitHub) or
#'   `public` (GitLab).
#' * `KPKG_OUTPUT_FORMAT`: formats rendered in addition to the HTML,
#'   separated by commas, e.g. `"typst,beamer"` (`output_format`).
#' * `KPKG_RENDERED`: `"true"` when the books and the presentations are
#'   already rendered in the site by other CI jobs (see
#'   [render_site_item()]): they are not rendered again, and the build
#'   stops if one of them is missing (`check_rendered`).
#' * `CI_PAGES_URL`: URL of the site (GitLab Pages), given to pkgdown.
#' * `PKGDOWN_DEV_MODE`: read by pkgdown itself, see [build_site()].
#'
#' @param ... Other arguments passed to [build_site()], e.g.
#'   `new_process = FALSE`.
#'
#' @return The result of [build_site()], invisibly.
#' @export
#'
#' @examples
#' \dontrun{
#' # dev/build_site.R
#' kquarto.r::build_site_ci()
#' }
build_site_ci <- function(...) {
  args <- list(...)

  # Folder of the site: build_site() keeps its default when unset
  dest <- Sys.getenv("KPKG_DEST")
  if (nzchar(dest)) args$path_site <- dest

  # "typst, beamer": trimws(), else Quarto ignores " beamer"
  formats <- trimws(strsplit(Sys.getenv("KPKG_OUTPUT_FORMAT"), ",")[[1]])
  formats <- formats[nzchar(formats)]
  if (length(formats) > 0) args$output_format <- formats

  # Items rendered by other jobs: only check that they are in the site
  render <- !identical(tolower(Sys.getenv("KPKG_RENDERED")), "true")
  args$render_reports <- render
  args$render_presentations <- render
  args$check_rendered <- !render

  # URL of GitLab Pages; on GitHub, pkgdown reads `url` in _pkgdown.yml
  url <- Sys.getenv("CI_PAGES_URL")
  if (nzchar(url)) args$override <- c(args$override, list(url = url))

  invisible(do.call(build_site, args))
}
