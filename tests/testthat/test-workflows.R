test_that("a released kquarto.r cites its major tag for quarto-render", {
  # In development (x.y.z.9000), the header cites the major tag of the
  # next release: it can only be checked once the version is set for it.
  # The workflow release-tag moves this tag to the release (#41).
  version <- unlist(packageVersion("kquarto.r"))
  skip_if(length(version) > 3, "development version")

  # .github is not in the built package (.Rbuildignore): R CMD check skips
  workflow <- test_path("../../.github/workflows/quarto-render.yaml")
  skip_if_not(file.exists(workflow), "no .github folder")

  expect_true(any(grepl(
    paste0("quarto-render.yaml@v", version[[1]], "$"),
    readLines(workflow)
  )))
})
