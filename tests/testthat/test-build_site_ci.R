# build_site_ci() only translates the environment of the CI into the
# arguments of build_site(): build_site() is mocked, its arguments checked.
local_build_site_args <- function(env = parent.frame()) {
  args <- new.env()
  local_mocked_bindings(
    build_site = function(...) {
      args$value <- list(...)
      "built"
    },
    .env = env
  )
  args
}

test_that("build_site_ci renders everything without CI variables", {
  withr::local_envvar(
    KPKG_DEST = NA, KPKG_OUTPUT_FORMAT = NA, KPKG_RENDERED = NA,
    CI_PAGES_URL = NA
  )
  args <- local_build_site_args()
  expect_equal(build_site_ci(), "built")
  # build_site() keeps its own defaults: path_site, rendering, formats
  expect_null(args$value$path_site)
  expect_null(args$value$output_format)
  expect_true(args$value$render_reports)
  expect_true(args$value$render_presentations)
  expect_false(args$value$check_rendered)
  expect_null(args$value$override)
})

test_that("build_site_ci reads the folder of the site and the formats", {
  withr::local_envvar(
    KPKG_DEST = "docs", KPKG_OUTPUT_FORMAT = "typst, beamer",
    KPKG_RENDERED = NA, CI_PAGES_URL = NA
  )
  args <- local_build_site_args()
  build_site_ci()
  expect_equal(args$value$path_site, "docs")
  # "typst, beamer": the space is removed, else Quarto ignores the format
  expect_equal(args$value$output_format, c("typst", "beamer"))
})

test_that("build_site_ci only checks the items rendered by other jobs", {
  withr::local_envvar(KPKG_RENDERED = "true", CI_PAGES_URL = NA)
  args <- local_build_site_args()
  build_site_ci()
  expect_false(args$value$render_reports)
  expect_false(args$value$render_presentations)
  expect_true(args$value$check_rendered)
})

test_that("build_site_ci gives the URL of GitLab Pages to pkgdown", {
  withr::local_envvar(
    CI_PAGES_URL = "https://example.org/site", KPKG_RENDERED = NA
  )
  args <- local_build_site_args()
  build_site_ci(new_process = FALSE)
  expect_equal(args$value$override, list(url = "https://example.org/site"))
  # the other arguments go to build_site()
  expect_false(args$value$new_process)
})
