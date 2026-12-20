# kquarto.r: project context

## Goal

Write reports (Quarto books) and presentations in an R package and
publish them in its pkgdown site, with no tie to an institution: no
visual identity, no forge, no employer infrastructure.

Test of an addition: does it serve to publish in the pkgdown site, or to
run the chapters? If not, first look for what Quarto already does. What
is specific to an institution goes in a package that depends on
`kquarto.r`.

Quality attributes, ranked (taken from `quarto.r` on 2026-12-11,
**to be validated**): ease of maintenance, stability for the packages and
projects that depend on it, portability (Linux, Windows, macOS),
rendering speed.

## Dependents

- `kquarto.r.inrae` (forge INRAE, `kevin.orlando/kquarto.r.inrae`): INRAE
  visual identity (`inrae*` templates), GitLab component `quarto-render`
  and base image of the INRAE projects. It imports `kquarto.r` without
  re-exporting anything: its projects and its component call
  `kquarto.r::kable()`, `kquarto.r::render_site_item()`,
  `kquarto.r::build_site_ci()`... A breaking change here reaches them.

`quarto.r` (`umr-g-eau/quarto.r`), where this code comes from, is not a
dependent: it is the former package, whose projects are to be migrated.

## Decisions in force

- 2026-12-11 (#1): `kquarto.r` is the core, on GitHub, independent of
  INRAE; the INRAE layer depends on it, never the reverse. Imported in one
  commit from `quarto.r@0825fc3` (the history stays on the forge). AGPL
  (>= 3) licence, as `quarto.r`: a fork under the same licence needs no
  relicensing. Reverses the 2026-12-05 decision of `quarto.r` (removal of
  `kquarto.r`).
- 2026-12-12 (#16, kevin.orlando/kquarto.r.inrae#1): the INRAE layer is a
  new package, `kquarto.r.inrae`, not `quarto.r` as planned on 2026-12-11
  (#1). No re-export: the package name changes, so the projects' calls
  change anyway.
- 2026-12-11: first published version 0.1.0; numbering restarts from
  zero, without following that of `quarto.r` (0.8.0 at the import).
- A visual identity is added by another package: `inst/templates/<name>/`,
  shared files in `inst/shared/<name>/` (`shared: <name>` in
  `template.yml`), default template through the `kquarto.r.template`
  option. Tests exercise it with the neutral template of
  `tests/testthat/fixtures/`.
- A folder of `reports/` or `presentations/` whose name starts with `_`
  or `.` is not published (Quarto's rule); the filter is in
  `list_books()` and `list_presentations()`.
- 2026-12-11 (#3, #7, #9; `@v1` on 2026-12-17, #21, #24, #27, #32): the
  CI comes from kpkg.r (`use_kpkg_docker()`, `use_kpkg_github()`) and
  calls its workflows at the major tag `@v1` (kbosirany/kpkg.r#99); a
  major version is adapted by hand (`use_kpkg_github()` would erase the
  `render` job). Check under R release only: a `CI` workflow (image, then
  Ubuntu check and site inside it), macOS and Windows in `R-CMD-check-os`
  on `main` and `dev`, actionlint in `lint`. No coverage (no Codecov
  secret). The `Dockerfile` (R, Quarto, dependencies) sets the Quarto
  version of all jobs (`ARG QUARTO_VERSION`). Rejected: macOS and Windows
  images (job containers require a Linux runner).
- 2026-12-11 (#9): the reusable workflow
  `.github/workflows/quarto-render.yaml` renders each book and
  presentation in its own job, called at the major tag of kquarto.r (see
  below; like the `quarto-render` component of
  `kquarto.r.inrae`: compare both when one changes); `r-pkgdown` from
  kpkg.r receives the renders (`rendered`, kbosirany/kpkg.r#29). Done
  before a GitHub project needed it: it stays exercised by the
  demonstration book `reports/01_demo_fr`, to keep. `items` is maintained
  by hand. `build_site_ci()` reads the CI contract for the
  `dev/build_site.R` scripts, written by `use_site_script()` without
  logic (#18).
- 2026-12-18 (#41, replaces the exact tag of #9): packages call
  `quarto-render` at the moving major tag `vX`, which `release-tag` moves
  at each release `vX.Y.Z`, as in kpkg.r (kbosirany/kpkg.r#99);
  kquarto.r moves to 1.0.0, since `v0` would promise nothing. Price: a
  minor or patch version breaks neither the workflow nor the functions it
  and the projects call (`render_site_item()`, `build_site_ci()`,
  `kable()`, `source_report_setup()`); a test checks that a released
  version cites its own tag in the header of `quarto-render.yaml`.
- 2026-12-14 (#18): `build_site()` removes `AGENTS` and `CLAUDE` (locally
  and in CI).

## Scope

`kable()` and `source_report_setup()` are called in the chapters of the
projects: removing them would break their reports.

## Exceptions to the global rules

- Language: 2026-12-17 (#35), the docs are in English. The demonstration
  book `reports/01_demo_fr` stays in French: it shows a French book.
- The files of `R/` still group several functions.

## Checking a change

Install the package before the tests: the chapters rendered by Quarto
call `kquarto.r::` in another process, which `load_all()` does not cover.

```bash
R CMD INSTALL . && Rscript -e 'devtools::test()'
```
