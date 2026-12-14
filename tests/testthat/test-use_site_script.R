test_that("use_site_script writes a script that calls build_site_ci", {
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  writeLines("Package: minipkg", "DESCRIPTION")
  expect_message(path <- use_site_script(), "dev/build_site.R")
  expect_equal(path, "dev/build_site.R")
  calls <- vapply(
    as.list(parse(path)), function(x) deparse(x[[1]]), character(1)
  )
  expect_equal(calls, c("install.packages", "kquarto.r::build_site_ci"))
  expect_equal(readLines(".Rbuildignore"), "^dev$")
})

test_that("use_site_script keeps an existing script by default", {
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  writeLines("Package: minipkg", "DESCRIPTION")
  writeLines(c("^docs$", "^dev$"), ".Rbuildignore")
  dir.create("dev")
  writeLines("# mine", "dev/build_site.R")
  expect_error(use_site_script(), "overwrite = TRUE")
  expect_equal(readLines("dev/build_site.R"), "# mine")

  suppressMessages(use_site_script(overwrite = TRUE))
  expect_true(any(grepl("build_site_ci", readLines("dev/build_site.R"))))
  expect_equal(readLines(".Rbuildignore"), c("^docs$", "^dev$"))
})

test_that("use_site_script stops outside of a package", {
  withr::local_dir(withr::local_tempdir())
  expect_error(use_site_script(), "root of a package")
})
