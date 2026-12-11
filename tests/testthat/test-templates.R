test_that("the default template is shipped with the package", {
  local_book_env()
  templates <- list_templates_book()
  expect_true("default" %in% templates$name[templates$source == "package"])
})

test_that("create_template_book saves a template usable by create_book", {
  dir <- local_book_env()
  suppressMessages(create_book("modele", path_reports = dir, title = "Modele"))
  writeLines("# Methodes", file.path(dir, "modele", "methodes.qmd"))
  dir.create(file.path(dir, "modele", "_book"))
  writeLines("x", file.path(dir, "modele", "_book", "index.html"))

  expect_message(
    path <- create_template_book("mon_modele", from = file.path(dir, "modele")),
    "mon_modele"
  )
  expect_true(file.exists(file.path(path, "methodes.qmd")))
  expect_false(dir.exists(file.path(path, "_book")))
  expect_true("mon_modele" %in% list_templates_book()$name)

  suppressMessages(create_book(
    "nouveau", path_reports = dir, template = "mon_modele"
  ))
  expect_true(file.exists(file.path(dir, "nouveau", "methodes.qmd")))
  config <- yaml::read_yaml(file.path(dir, "nouveau", "_quarto.yml"))
  expect_equal(config$book$title, "nouveau")

  expect_error(create_template_book("mon_modele"), "already exists")
  suppressMessages(create_template_book("mon_modele", overwrite = TRUE))
  expect_false(file.exists(file.path(path, "methodes.qmd")))

  expect_true(remove_template_book("mon_modele"))
  expect_false("mon_modele" %in% list_templates_book()$name)
  expect_error(remove_template_book("mon_modele"), "No user template")
})

test_that("a user template can override the package default", {
  dir <- local_book_env()
  path <- suppressMessages(create_template_book("default"))
  cat("lang: en\n", file = file.path(path, "_quarto.yml"), append = TRUE)
  expect_equal(resolve_template("default"), path)
})

test_that("template names and folders are validated", {
  dir <- local_book_env()
  expect_error(create_template_book("../x"), "letters")
  expect_error(create_template_book("x", from = dir), "_quarto.yml")
})

test_that("templates can come from another package with pkg::name", {
  dir <- local_book_env()
  suppressMessages(
    create_book("r", path_reports = dir, template = "kquarto.r::default")
  )
  expect_true(file.exists(file.path(dir, "r", "index.qmd")))

  templates <- list_templates_book(packages = "kquarto.r")
  expect_true("kquarto.r::default" %in% templates$name)

  expect_error(
    create_book("s", path_reports = dir, template = "pasdepackage123::x"),
    "not installed"
  )
  expect_error(
    create_book("s", path_reports = dir, template = "kquarto.r::nope"),
    "no template"
  )
})

test_that("the default template can be set with an option", {
  dir <- local_book_env()
  tpl <- suppressMessages(
    create_template_book("charte", dir = file.path(dir, "inst_templates"))
  )
  writeLines("# Charte", file.path(tpl, "charte.qmd"))
  withr::local_options(kquarto.r.template = tpl)
  suppressMessages(create_book("r", path_reports = dir))
  expect_true(file.exists(file.path(dir, "r", "charte.qmd")))
})

test_that("a template copies its shared files into the book", {
  dir <- local_book_env()
  suppressMessages(create_book(
    "rapport",
    path_reports = dir,
    title = "Rapport technique",
    author = "Kevin Orlando",
    template = charte_template(),
    chapters = "Introduction"
  ))
  book <- file.path(dir, "rapport")
  expect_true(file.exists(file.path(book, "charte.scss")))
  expect_true(file.exists(file.path(book, "images", "logo.png")))
  expect_true(file.exists(file.path(book, "chapitre_01_introduction.qmd")))
  expect_false(file.exists(file.path(book, "template.yml")))

  config <- read_config(dir, "rapport")
  expect_equal(config$book$title, "Rapport technique")
  expect_true("charte.scss" %in% unlist(config$format$html$theme))
  expect_equal(
    unlist(config$book$chapters),
    c("index.qmd", "chapitre_01_introduction.qmd")
  )

  # A saved template is self-contained: it holds the shared files
  path <- suppressMessages(
    create_template_book("unite", from = charte_template())
  )
  expect_true(file.exists(file.path(path, "images", "logo.png")))
})
