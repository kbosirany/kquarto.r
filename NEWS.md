# kquarto.r (development version)

# kquarto.r 1.0.0

* The lifecycle is stable: a minor or patch version breaks neither the
  workflow `quarto-render` nor `render_site_item()`, `build_site_ci()`,
  `kable()` and `source_report_setup()` (#41).

* The reusable workflow `quarto-render` is called at the moving major tag
  `v1` (`quarto-render.yaml@v1`), moved to each release by the new
  workflow `release-tag`, as in kpkg.r: minor and patch versions arrive
  without changing the callers' workflows. Hence version 1.0.0
  (#41).

* The vignette is renamed `kquarto-r.Rmd` so that pkgdown shows it as
  "Get started"; its page moves from `articles/kquarto.r.html` to
  `articles/kquarto-r.html` (#43).

* `update_pkgdown_yml()`, and so `build_site()` and `build_site_ci()`, keep
  the default navbar entries of pkgdown ("Get started", "Reference",
  "Articles", "Changelog") when `_pkgdown.yml` has no
  `navbar: structure: left`; they only showed "Reports" and
  "Presentations" (#45). A `left` written by a former version stays as it
  is: remove it from `_pkgdown.yml` to get the defaults back.

# kquarto.r 0.2.4

* `README.md`, `NEWS.md`, `AGENTS.md` and the vignette are in English, as
  are the section titles of the pkgdown reference; the site's language is
  English (#35).

* CI from kpkg.r 1.0.0: the workflows call kpkg.r at the major tag `v1`,
  no longer at an exact version; its minor and patch versions arrive
  without changing them (#32).

* The README has the badges of `kpkg.r::use_kpkg_badges()` (kpkg.r
  0.10.3): CI, lifecycle and licence, without coverage (`CI` does not
  compute it). They show on GitHub and in the sidebar of the `/dev` site;
  `README.md` is now generated from `README.Rmd` (#30).

# kquarto.r 0.2.3

* CI from kpkg.r 0.10.2: the site deploys by branch, without force
  pushing, and `CI` no longer runs on a release, which duplicated the
  merge into `main` (#27).

# kquarto.r 0.2.2

* CI from kpkg.r 0.10.0: the `lint` workflow checks the workflows with
  actionlint; kpkg.r workflows called at `v0.10.0` (#24).

# kquarto.r 0.2.1

* CI from kpkg.r 0.9.1: workflows called at `v0.9.1`, `Dockerfile`
  rewritten by `use_kpkg_docker()` (the image gains `curl` and `gpg`,
  kpkg.r#66) (#21).

# kquarto.r 0.2.0

* `build_site()` removes from the site the pages pkgdown builds from
  `AGENTS.md` and `CLAUDE.md` (instructions for coding agents), and their
  entries in the search index and in `sitemap.xml`. The package files are
  not changed (#18).
* `use_site_script()` writes `dev/build_site.R`, the script the CI runs to
  build the site: it installs the package and calls `build_site_ci()`
  (#18).
* The `quarto-render` workflow moves to `upload-artifact@v7`, on Node 24:
  GitHub removes Node 20 from its runners. CI from kpkg.r 0.9.0 (#14).

# kquarto.r 0.1.0

* `build_site_ci()` builds the pkgdown site in a CI job: it reads
  `KPKG_DEST`, `KPKG_OUTPUT_FORMAT`, `KPKG_RENDERED` and `CI_PAGES_URL`,
  which each `dev/build_site.R` used to read in its own way. A package's
  script comes down to `kquarto.r::build_site_ci()` (#9).
* Reusable GitHub workflow `quarto-render`: each book and each
  presentation is rendered in its own job, in parallel, then `r-pkgdown`
  from kpkg.r (input `rendered`, kpkg.r#29) builds the site without
  rendering them again. Equivalent of the GitLab component of `quarto.r`.
  The CI of kquarto.r exercises it on a demonstration book (`reports/`),
  published on its site (#9).
* First import: the core of `quarto.r` 0.8.0 (forge INRAE,
  `umr-g-eau/quarto.r@0825fc3`), without the INRAE visual identity, the
  pkgdown template, the GitLab component `quarto-render` or the Docker
  image, which stay in `quarto.r`. Options become `kquarto.r.*` and the
  folder of user templates `tools::R_user_dir("kquarto.r", "data")` (#1).
* CI: the reusable workflows of kpkg.r 0.8.0 (#3, #7, #9). A single
  workflow, `CI`: the image of the `Dockerfile` (R, Quarto, dependencies),
  then the Ubuntu check and the site inside it, the demonstration book
  rendered separately. macOS and Windows in `R-CMD-check-os`, on `main`
  and `dev` only, with the same version of Quarto. `image-cleanup` cleans
  ghcr.io every week; `.devcontainer` opens the package in the image, to
  test before a push.
