#' Add the books to the navbar of a pkgdown site
#'
#' Writes a menu entry for each book into the `_pkgdown.yml` file, so that
#' [pkgdown::build_site()] links to the rendered books (see [build_site()]).
#' The books form one navbar menu, `reports`. Each book has a category:
#' `package` (the reference material about the package functions) when its
#' folder name starts with a number (`01_...`), `others` otherwise (project
#' report, meeting...); a `category: package` or `category: others` key in
#' its `_quarto.yml` overrides it. With both categories, the menu has a
#' header by category (`Package`, `Others`), suffixed by the language
#' (`[en]`, `[fr]`, the `_en`/`_fr` suffix of the folder name) when there
#' are several languages. With a single category, the menu has a header by
#' language (`English`, `Français`) when there are several languages, none
#' otherwise. The `package` items are sorted by folder name, the `others`
#' items by date (folder name starting with `YYYYMMDD`), most recent first,
#' then by folder name. The components `reports_en` and `reports_fr` written
#' by former versions are removed.
#'
#' @param dirname_reports Book folder names, relative to `path_reports`. By
#'   default, every book found in `path_reports` (see [list_books()]).
#' @param path_reports Folder containing the book folders.
#' @param titles Optional titles, as a character vector (or list) the same
#'   length as `dirname_reports`, possibly named by book folder. By default,
#'   the `book: title` of each `_quarto.yml`.
#' @param pkgdown_file Path to the pkgdown configuration file.
#' @param subdir_reports Folder of the pkgdown site (relative to its root)
#'   where the books are rendered, used to build the links.
#' @param add_to_navbar Whether to add the components to
#'   `navbar: structure: left`. Without such an entry, it starts from the
#'   default of pkgdown (`intro`, `reference`, `articles`, `tutorials`,
#'   `news`), so that the site keeps these entries.
#' @param dirname_presentations Presentation folder names, relative to
#'   `path_presentations`. By default, every presentation found in
#'   `path_presentations` (see [list_presentations()]). They form the
#'   navbar menu `presentations`, titled after the `title` of their slides,
#'   with headers by category and language as the books (the `category` key
#'   overriding the category is in the YAML header of the slides); without
#'   any presentation, the menu is removed.
#' @param path_presentations Folder containing the presentation folders.
#' @param subdir_presentations Folder of the pkgdown site (relative to its
#'   root) where the presentations are rendered, used to build the links.
#'
#' @return The YAML list written to `pkgdown_file`, invisibly.
#' @export
#'
#' @examples
#' \dontrun{
#' update_pkgdown_yml()
#' update_pkgdown_yml("rapport_fr", titles = "Mon rapport")
#' }
update_pkgdown_yml <- function(dirname_reports = NULL,
                               path_reports = "reports",
                               titles = NULL,
                               pkgdown_file = "_pkgdown.yml",
                               subdir_reports = "reports",
                               add_to_navbar = TRUE,
                               dirname_presentations = NULL,
                               path_presentations = "presentations",
                               subdir_presentations = "presentations") {
  presentations <- dirname_presentations
  if (is.null(dirname_reports)) {
    dirname_reports <- list_books(path_reports)
  }
  if (is.null(presentations)) {
    presentations <- list_presentations(path_presentations)
  }
  if (length(dirname_reports) == 0 && length(presentations) == 0) {
    stop("No Quarto book found in: ", path_reports, call. = FALSE)
  }
  if (length(dirname_reports) > 0) check_dirnames(dirname_reports)
  if (length(presentations) > 0) check_dirnames(presentations)

  configs <- lapply(dirname_reports, function(d) {
    yml <- file.path(path_reports, d, "_quarto.yml")
    if (file.exists(yml)) yaml::read_yaml(yml) else list()
  })
  titles <- if (is.null(titles)) {
    vapply(seq_along(dirname_reports), function(i) {
      title <- configs[[i]]$book$title
      if (is.null(title)) dirname_reports[[i]] else as.character(title)
    }, character(1))
  } else {
    resolve_titles(unlist(titles), dirname_reports)
  }
  titles <- unname(titles)
  category <- menu_category(
    dirname_reports, lapply(configs, function(x) x$category)
  )

  config <- list()
  if (file.exists(pkgdown_file)) {
    config <- yaml::read_yaml(pkgdown_file)
  }

  lang <- menu_lang(dirname_reports)

  # a `left` written here replaces the default one of pkgdown: start from
  # the default, so that the menus are added to it (#45)
  if (isTRUE(add_to_navbar) && is.null(config$navbar$structure$left)) {
    config$navbar$structure$left <- pkgdown_navbar_left
  }

  # former components, one by language
  old <- paste0("reports_", c("en", "fr"))
  config$navbar$components[old] <- NULL
  if (length(config$navbar$components) == 0) {
    config$navbar$components <- NULL
  }
  config$navbar$structure$left <- setdiff(config$navbar$structure$left, old)

  if (length(dirname_reports) > 0) {
    if (isTRUE(add_to_navbar)) {
      config$navbar$structure$left <- unique(c(
        config$navbar$structure$left,
        "reports"
      ))
    }

    config$navbar$components$reports <- list(
      text = "Reports",
      menu = reports_menu(
        lang,
        titles,
        file.path(subdir_reports, dirname_reports, "index.html"),
        category = category,
        dirnames = dirname_reports
      )
    )
  }

  config <- set_presentations_menu(
    config, presentations, path_presentations, subdir_presentations,
    add_to_navbar
  )
  yaml::write_yaml(config, pkgdown_file)
  invisible(config)
}

# The default left part of the pkgdown navbar, as `navbar_structure()` of
# pkgdown 2.2.1 (internal, hence copied): check it when pkgdown changes.
pkgdown_navbar_left <- c("intro", "reference", "articles", "tutorials", "news")

# The navbar menu of the presentations (titles from the YAML header of the
# slides). Removed when there is no presentation.
set_presentations_menu <- function(config, presentations, path, site_subdir,
                                   add_to_navbar) {
  if (length(presentations) == 0) {
    config$navbar$components$presentations <- NULL
    if (length(config$navbar$components) == 0) {
      config$navbar$components <- NULL
    }
    config$navbar$structure$left <- setdiff(
      config$navbar$structure$left, "presentations"
    )
    return(config)
  }

  headers <- lapply(presentations, function(d) {
    file <- file.path(path, d, paste0(d, ".qmd"))
    tryCatch(read_slides(file)$header, error = function(e) list())
  })
  titles <- vapply(seq_along(presentations), function(i) {
    title <- headers[[i]]$title
    if (is.null(title)) presentations[[i]] else as.character(title)
  }, character(1))
  category <- menu_category(
    presentations, lapply(headers, function(x) x$category)
  )

  if (isTRUE(add_to_navbar)) {
    config$navbar$structure$left <- unique(c(
      config$navbar$structure$left,
      "presentations"
    ))
  }
  # headers by category and language, as the books
  config$navbar$components$presentations <- list(
    text = "Presentations",
    menu = reports_menu(
      menu_lang(presentations),
      unname(titles),
      file.path(site_subdir, presentations, "index.html"),
      category = category,
      dirnames = presentations
    )
  )
  config
}

# The language of the books or presentations: the `_en`/`_fr` suffix of
# their folder name (or `-en`/`-fr`, former naming), "" without suffix.
menu_lang <- function(dirnames) {
  ifelse(
    grepl("[-_](fr|en)$", dirnames),
    sub(".*[-_](fr|en)$", "\\1", dirnames),
    ""
  )
}

# The category of the books or presentations: `package` when the folder name
# starts with a short number (`01_`, or `01-`), `others` otherwise, unless
# `values` (the `category` key of each one, possibly NULL) says otherwise.
menu_category <- function(dirnames, values = NULL) {
  category <- ifelse(
    grepl("^[0-9]{1,4}[-_]", dirnames), "package", "others"
  )
  for (i in seq_along(values)) {
    value <- values[[i]]
    if (is.null(value)) next
    value <- tolower(as.character(value)[[1]])
    if (!value %in% c("package", "others")) {
      stop(
        "The category must be 'package' or 'others', not '", value,
        "': ", dirnames[[i]],
        call. = FALSE
      )
    }
    category[[i]] <- value
  }
  unname(category)
}

# The order of the items of a category: by folder name for `package`; by date
# (folder name starting with `YYYYMMDD`), most recent first, then by folder
# name for `others`.
menu_order <- function(dirnames, category) {
  if (category == "package") {
    return(order(dirnames))
  }
  date <- ifelse(
    grepl("^[0-9]{8}", dirnames), substr(dirnames, 1, 8), ""
  )
  order(date == "", -rank(date), dirnames)
}

# The menu of the books or presentations: with both categories (`package`,
# `others`), a header by category, suffixed by the language when there are
# several; with a single category, a header by language when there are
# several languages (English, then French, then without language), none
# otherwise.
reports_menu <- function(lang, titles, hrefs, category = NULL,
                         dirnames = NULL) {
  if (is.null(category)) category <- rep("others", length(lang))
  if (is.null(dirnames)) dirnames <- as.character(seq_along(lang))
  items <- function(i) {
    i <- i[menu_order(dirnames[i], category[[i[[1]]]])]
    lapply(i, function(k) list(text = titles[[k]], href = hrefs[[k]]))
  }
  categories <- c(package = "Package", others = "Others")
  languages <- c(en = "English", fr = "Fran\u00e7ais")
  lang_order <- c("en", "fr", "")
  present_lang <- intersect(lang_order, unique(lang))
  present_cat <- intersect(names(categories), unique(category))

  groups <- list()
  if (length(present_cat) == 1) {
    if (length(present_lang) == 1) {
      return(items(seq_along(lang)))
    }
    for (l in present_lang) {
      header <- if (l == "") "Other" else languages[[l]]
      groups[[header]] <- which(lang == l)
    }
  } else {
    for (cat in present_cat) {
      for (l in present_lang) {
        i <- which(category == cat & lang == l)
        if (length(i) == 0) next
        header <- categories[[cat]]
        if (length(present_lang) > 1 && l != "") {
          header <- paste0(header, " [", l, "]")
        }
        groups[[header]] <- i
      }
    }
  }
  menu <- list()
  for (header in names(groups)) {
    if (length(menu) > 0) {
      menu <- c(menu, list(list(text = "---------")))
    }
    menu <- c(menu, list(list(text = header)), items(groups[[header]]))
  }
  menu
}
