# Image of the CI, built by the workflow r-image of kbosirany/kworkflows:
# R release, and the Quarto CLI for the tests that render books and
# presentations. R CMD check, Ubuntu with R release, runs in it; the
# dependencies of the package are installed by the CI job, not here.
FROM rocker/r-ver:latest

# Version of the Quarto CLI. The jobs on macOS and Windows (r-check of
# kworkflows) read this line and install the same version: keep it a
# version number, on one line.
ARG QUARTO_VERSION=1.11.9

# Quarto from its GitHub release (script of the rocker images), then the
# pandoc bundled with Quarto on the PATH, for the vignette (rmarkdown)
RUN /rocker_scripts/install_quarto.sh "${QUARTO_VERSION}" \
  && ln -s /opt/quarto/bin/tools/x86_64/pandoc /usr/local/bin/pandoc \
  && rm -rf /var/lib/apt/lists/*
