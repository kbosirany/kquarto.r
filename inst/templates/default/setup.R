# Shared setup of the chapters of the book, sourced by the first chunk of each
# chapter with `kquarto.r::source_report_setup("<book>")`, which finds this
# file from any working directory (quarto render, RStudio, VS Code...).
#
# Load the package of the project here, with library() or devtools::load_all().

knitr::opts_chunk$set(
  message = FALSE,
  warning = FALSE
)
