# Changelog

## kquarto.r (development version)

## kquarto.r 1.0.0

- The lifecycle is stable: a minor or patch version breaks neither the
  workflow `quarto-render` nor
  [`render_site_item()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_site_item.md),
  [`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md),
  [`kable()`](https://kbosirany.github.io/kquarto.r/dev/reference/kable.md)
  and
  [`source_report_setup()`](https://kbosirany.github.io/kquarto.r/dev/reference/source_report_setup.md)
  ([\#41](https://github.com/kbosirany/kquarto.r/issues/41)).

- The reusable workflow `quarto-render` is called at the moving major
  tag `v1` (`quarto-render.yaml@v1`), moved to each release by the new
  workflow `release-tag`, as in kpkg.r: minor and patch versions arrive
  without changing the callers’ workflows. Hence version 1.0.0
  ([\#41](https://github.com/kbosirany/kquarto.r/issues/41)).

- The vignette is renamed `kquarto-r.Rmd` so that pkgdown shows it as
  “Get started”; its page moves from `articles/kquarto.r.html` to
  `articles/kquarto-r.html`
  ([\#43](https://github.com/kbosirany/kquarto.r/issues/43)).

- [`update_pkgdown_yml()`](https://kbosirany.github.io/kquarto.r/dev/reference/update_pkgdown_yml.md),
  and so
  [`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
  and
  [`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md),
  keep the default navbar entries of pkgdown (“Get started”,
  “Reference”, “Articles”, “Changelog”) when `_pkgdown.yml` has no
  `navbar: structure: left`; they only showed “Reports” and
  “Presentations”
  ([\#45](https://github.com/kbosirany/kquarto.r/issues/45)). A `left`
  written by a former version stays as it is: remove it from
  `_pkgdown.yml` to get the defaults back.

## kquarto.r 0.2.4

- `README.md`, `NEWS.md`, `AGENTS.md` and the vignette are in English,
  as are the section titles of the pkgdown reference; the site’s
  language is English
  ([\#35](https://github.com/kbosirany/kquarto.r/issues/35)).

- CI from kpkg.r 1.0.0: the workflows call kpkg.r at the major tag `v1`,
  no longer at an exact version; its minor and patch versions arrive
  without changing them
  ([\#32](https://github.com/kbosirany/kquarto.r/issues/32)).

- The README has the badges of `kpkg.r::use_kpkg_badges()` (kpkg.r
  0.10.3): CI, lifecycle and licence, without coverage (`CI` does not
  compute it). They show on GitHub and in the sidebar of the `/dev`
  site; `README.md` is now generated from `README.Rmd`
  ([\#30](https://github.com/kbosirany/kquarto.r/issues/30)).

## kquarto.r 0.2.3

- CI from kpkg.r 0.10.2: the site deploys by branch, without force
  pushing, and `CI` no longer runs on a release, which duplicated the
  merge into `main`
  ([\#27](https://github.com/kbosirany/kquarto.r/issues/27)).

## kquarto.r 0.2.2

- CI from kpkg.r 0.10.0: the `lint` workflow checks the workflows with
  actionlint; kpkg.r workflows called at `v0.10.0`
  ([\#24](https://github.com/kbosirany/kquarto.r/issues/24)).

## kquarto.r 0.2.1

- CI from kpkg.r 0.9.1: workflows called at `v0.9.1`, `Dockerfile`
  rewritten by `use_kpkg_docker()` (the image gains `curl` and `gpg`,
  kpkg.r#66) ([\#21](https://github.com/kbosirany/kquarto.r/issues/21)).

## kquarto.r 0.2.0

- [`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
  removes from the site the pages pkgdown builds from `AGENTS.md` and
  `CLAUDE.md` (instructions for coding agents), and their entries in the
  search index and in `sitemap.xml`. The package files are not changed
  ([\#18](https://github.com/kbosirany/kquarto.r/issues/18)).
- [`use_site_script()`](https://kbosirany.github.io/kquarto.r/dev/reference/use_site_script.md)
  writes `dev/build_site.R`, the script the CI runs to build the site:
  it installs the package and calls
  [`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)
  ([\#18](https://github.com/kbosirany/kquarto.r/issues/18)).
- The `quarto-render` workflow moves to `upload-artifact@v7`, on Node
  24: GitHub removes Node 20 from its runners. CI from kpkg.r 0.9.0
  ([\#14](https://github.com/kbosirany/kquarto.r/issues/14)).

## kquarto.r 0.1.0

- [`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)
  builds the pkgdown site in a CI job: it reads `KPKG_DEST`,
  `KPKG_OUTPUT_FORMAT`, `KPKG_RENDERED` and `CI_PAGES_URL`, which each
  `dev/build_site.R` used to read in its own way. A package’s script
  comes down to
  [`kquarto.r::build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)
  ([\#9](https://github.com/kbosirany/kquarto.r/issues/9)).
- Reusable GitHub workflow `quarto-render`: each book and each
  presentation is rendered in its own job, in parallel, then `r-pkgdown`
  from kpkg.r (input `rendered`, kpkg.r#29) builds the site without
  rendering them again. Equivalent of the GitLab component of
  `quarto.r`. The CI of kquarto.r exercises it on a demonstration book
  (`reports/`), published on its site
  ([\#9](https://github.com/kbosirany/kquarto.r/issues/9)).
- First import: the core of `quarto.r` 0.8.0 (forge INRAE,
  `umr-g-eau/quarto.r@0825fc3`), without the INRAE visual identity, the
  pkgdown template, the GitLab component `quarto-render` or the Docker
  image, which stay in `quarto.r`. Options become `kquarto.r.*` and the
  folder of user templates `tools::R_user_dir("kquarto.r", "data")`
  ([\#1](https://github.com/kbosirany/kquarto.r/issues/1)).
- CI: the reusable workflows of kpkg.r 0.8.0
  ([\#3](https://github.com/kbosirany/kquarto.r/issues/3),
  [\#7](https://github.com/kbosirany/kquarto.r/issues/7),
  [\#9](https://github.com/kbosirany/kquarto.r/issues/9)). A single
  workflow, `CI`: the image of the `Dockerfile` (R, Quarto,
  dependencies), then the Ubuntu check and the site inside it, the
  demonstration book rendered separately. macOS and Windows in
  `R-CMD-check-os`, on `main` and `dev` only, with the same version of
  Quarto. `image-cleanup` cleans ghcr.io every week; `.devcontainer`
  opens the package in the image, to test before a push.
