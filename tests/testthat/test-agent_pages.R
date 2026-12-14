# A site as pkgdown writes it, with the pages of AGENTS.md and CLAUDE.md
local_site <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  pages <- c("AGENTS.html", "AGENTS.md", "CLAUDE.html", "CLAUDE.md")
  file.create(file.path(dir, c(pages, "index.html", "search.json")))
  writeLines(
    c(
      "<urlset>",
      "<url><loc>https://example.org/AGENTS.html</loc></url>",
      "<url><loc>https://example.org/CLAUDE.html</loc></url>",
      "<url><loc>https://example.org/index.html</loc></url>",
      "</urlset>"
    ),
    file.path(dir, "sitemap.xml")
  )
  dir
}

test_that("remove_agent_pages removes the pages, not the rest", {
  dir <- local_site()
  searches <- 0
  local_mocked_bindings(
    pkgdown_build_search = function(...) searches <<- searches + 1
  )
  # a page with the same name in a folder is not the one of the root
  dir.create(file.path(dir, "reports"))
  file.create(file.path(dir, "reports", "AGENTS.html"))

  remove_agent_pages(dir, list(destination = dir))
  expect_setequal(
    list.files(dir), c("index.html", "reports", "search.json", "sitemap.xml")
  )
  expect_true(file.exists(file.path(dir, "reports", "AGENTS.html")))
  expect_equal(searches, 1)
  expect_equal(
    readLines(file.path(dir, "sitemap.xml")),
    c(
      "<urlset>",
      "<url><loc>https://example.org/index.html</loc></url>",
      "</urlset>"
    )
  )

  # nothing left to remove: the index is not built again
  remove_agent_pages(dir, list(destination = dir))
  expect_equal(searches, 1)
})

test_that("build_site publishes no page for the coding agents", {
  skip_on_cran()
  skip_if_not_installed("pkgdown")
  skip_if_not(rmarkdown::pandoc_available())
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  withr::local_envvar(PKGDOWN_DEV_MODE = "devel")
  writeLines(
    c(
      "Package: minipkg", "Title: Mini Package", "Version: 0.0.1",
      "Authors@R: person('A', 'B', email = 'a@example.org',",
      "    role = c('aut', 'cre'))",
      "Description: Test of the site.", "License: GPL-3", "Encoding: UTF-8"
    ),
    "DESCRIPTION"
  )
  file.create("NAMESPACE")
  writeLines("# minipkg", "README.md")
  writeLines(c("# Rules", "", "zebra"), "AGENTS.md")
  writeLines("@AGENTS.md", "CLAUDE.md")
  writeLines(
    c("url: https://example.org", "template:", "  bootstrap: 5"),
    "_pkgdown.yml"
  )
  # Only the home page, the sitemap and the index: the package is not
  # installed, as pkgdown::build_site() needs, and the rest does not matter
  local_mocked_bindings(
    pkgdown_build_site = function(override, ...) {
      pkgdown::init_site(override = override)
      pkgdown::build_home(override = override, preview = FALSE)
      pkg <- pkgdown::as_pkgdown(".", override = override)
      writeLines(
        "<url><loc>https://example.org/dev/AGENTS.html</loc></url>",
        file.path(pkg$dst_path, "sitemap.xml")
      )
      pkgdown::build_search(override = override)
      # the defect: the page is written and indexed
      expect_true(file.exists("public/dev/AGENTS.html"))
      expect_match(
        paste(readLines("public/dev/search.json", warn = FALSE), collapse = ""),
        "zebra"
      )
    }
  )
  suppressMessages(build_site())

  expect_false(any(grepl(
    "AGENTS|CLAUDE", list.files("public", recursive = TRUE)
  )))
  for (file in c("search.json", "sitemap.xml")) {
    text <- readLines(file.path("public/dev", file), warn = FALSE)
    expect_false(any(grepl("AGENTS|CLAUDE|zebra", text)))
  }
  # the files of the package are not touched
  expect_true(all(file.exists("AGENTS.md", "CLAUDE.md")))
})
