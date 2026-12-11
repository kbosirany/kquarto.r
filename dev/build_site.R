# Build the pkgdown site, with the demonstration book of `reports/`: called
# by the reusable workflow r-pkgdown of kpkg.r, after the jobs of the
# workflow quarto-render that render the book (see
# .github/workflows/pkgdown.yaml). The CI variables (KPKG_DEST,
# KPKG_RENDERED...) are read by build_site_ci().
#
# Run from the package root, with the package installed:
#   Rscript dev/build_site.R
kquarto.r::build_site_ci(new_process = FALSE)
