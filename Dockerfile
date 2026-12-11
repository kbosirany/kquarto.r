# Template kpkg.r 0.8.0: docker/Dockerfile
# Image of the CI of kquarto.r, built by the workflow r-image of kpkg.r
# (see vignette("ci", package = "kpkg.r")). The jobs that run in it do not
# install the dependencies: keep the lines that install them below.
FROM rocker/r-ver:latest

# pandoc, for the vignettes and the README (rmarkdown). The package of
# Ubuntu, not /rocker_scripts/install_pandoc.sh: the script asks the GitHub
# API for the latest version, which often refuses the runners (rate limit)
RUN apt-get update -qq \
  && apt-get install -y -qq --no-install-recommends pandoc \
  && rm -rf /var/lib/apt/lists/*

# Version of the Quarto CLI. The jobs on macOS and Windows (r-check of
# kpkg.r) read this line and install the same version: keep it a version
# number, on one line.
ARG QUARTO_VERSION=1.11.9

# Quarto from its GitHub release (script of the rocker images)
RUN /rocker_scripts/install_quarto.sh "${QUARTO_VERSION}" \
  && rm -rf /var/lib/apt/lists/*

RUN R -q -e "install.packages('pak')"

WORKDIR /opt/kquarto.r

# r-image passes the hash of the commits of the remotes of DESCRIPTION: a
# new commit installs the dependencies again
ARG REMOTES_SHA

# Copy only the file needed for the dependencies (see .dockerignore)
COPY DESCRIPTION ./

# The dependencies, with Suggests and Config/Needs (e.g. website for pkgdown)
RUN R -q -e "Sys.setenv(PAK_VERBOSE = 'true'); \
    pak::local_install_dev_deps(dependencies = TRUE)"

# Packages of the CI jobs (not in DESCRIPTION): rcmdcheck (check), covr and
# xml2 (coverage, xml2 is needed by covr::to_cobertura()), pkgdown (site)
RUN R -q -e "pak::pkg_install(c('rcmdcheck', 'covr', 'xml2', 'pkgdown'))"
