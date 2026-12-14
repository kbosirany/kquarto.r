# Builds the pkgdown site with the Quarto books and presentations, in the CI
# or locally, from the root of the package:
#   Rscript dev/build_site.R
# Environment variables: see ?kquarto.r::build_site_ci.

# The reports may load the package with library(): install the working tree,
# else a local run would render an old version
install.packages(".", repos = NULL, type = "source", quiet = TRUE)

kquarto.r::build_site_ci()
