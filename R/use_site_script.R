#' Add the script that builds the pkgdown site to a package
#'
#' Writes `dev/build_site.R`, the script that the site jobs of kpkg.r
#' (GitHub) and kpkg.r.inrae (GitLab) run, also to be run locally with
#' `Rscript dev/build_site.R`. It installs the package, then calls
#' [build_site_ci()]: the logic stays in kquarto.r, the script has nothing
#' to update. `dev` is added to `.Rbuildignore`.
#'
#' Run it from the root of the package. A package without any book or
#' presentation does not need the script: these jobs then call
#' `pkgdown::build_site()`.
#'
#' @param overwrite Whether to replace an existing script.
#'
#' @return The path of the script, invisibly.
#' @export
#'
#' @examples
#' \dontrun{
#' use_site_script()
#' }
use_site_script <- function(overwrite = FALSE) {
  if (!file.exists("DESCRIPTION")) {
    stop("Run `use_site_script()` from the root of a package.", call. = FALSE)
  }
  path <- "dev/build_site.R"
  if (file.exists(path) && !overwrite) {
    stop(
      "'", path, "' already exists. Use `overwrite = TRUE` to replace it.",
      call. = FALSE
    )
  }
  dir.create("dev", showWarnings = FALSE)
  file.copy(
    system.file("scripts", "build_site.R", package = "kquarto.r"), path,
    overwrite = TRUE
  )
  add_lines(".Rbuildignore", "^dev$")
  message("Script written: ", path)
  invisible(path)
}
