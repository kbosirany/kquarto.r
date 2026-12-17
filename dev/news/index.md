# Changements

## kquarto.r (development version)

- CI de kpkg.r 1.0.0 : les workflows appellent kpkg.r au tag majeur
  `v1`, plus à une version exacte ; ses versions mineures et correctives
  arrivent sans les modifier
  ([\#32](https://github.com/kbosirany/kquarto.r/issues/32)).

- Le README a les badges de `kpkg.r::use_kpkg_badges()` (kpkg.r 0.10.3)
  : CI, cycle de vie et licence, sans couverture (`CI` n’en calcule
  pas). Ils s’affichent sur GitHub et dans la barre latérale du site
  `/dev` ; `README.md` est désormais généré depuis `README.Rmd`
  ([\#30](https://github.com/kbosirany/kquarto.r/issues/30)).

## kquarto.r 0.2.3

- CI de kpkg.r 0.10.2 : le site se déploie par branche, sans pousser de
  force, et `CI` ne se déclenche plus sur une release, qui doublait la
  fusion dans `main`
  ([\#27](https://github.com/kbosirany/kquarto.r/issues/27)).

## kquarto.r 0.2.2

- CI de kpkg.r 0.10.0 : le workflow `lint` vérifie les workflows avec
  actionlint ; workflows de kpkg.r appelés à `v0.10.0`
  ([\#24](https://github.com/kbosirany/kquarto.r/issues/24)).

## kquarto.r 0.2.1

- CI de kpkg.r 0.9.1 : workflows appelés à `v0.9.1`, `Dockerfile`
  réécrit par `use_kpkg_docker()` (l’image gagne `curl` et `gpg`,
  kpkg.r#66) ([\#21](https://github.com/kbosirany/kquarto.r/issues/21)).

## kquarto.r 0.2.0

- [`build_site()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site.md)
  retire du site les pages que pkgdown tire de `AGENTS.md` et de
  `CLAUDE.md` (instructions des agents de code), ainsi que leurs entrées
  dans la recherche et dans `sitemap.xml`. Les fichiers du package ne
  sont pas modifiés
  ([\#18](https://github.com/kbosirany/kquarto.r/issues/18)).
- [`use_site_script()`](https://kbosirany.github.io/kquarto.r/dev/reference/use_site_script.md)
  écrit `dev/build_site.R`, le script que la CI lance pour construire le
  site : il installe le package et appelle
  [`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)
  ([\#18](https://github.com/kbosirany/kquarto.r/issues/18)).
- Le workflow `quarto-render` passe à `upload-artifact@v7`, sur Node 24
  : GitHub retire Node 20 des runners. CI de kpkg.r 0.9.0
  ([\#14](https://github.com/kbosirany/kquarto.r/issues/14)).

## kquarto.r 0.1.0

- [`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)
  construit le site pkgdown dans un job de CI : elle lit `KPKG_DEST`,
  `KPKG_OUTPUT_FORMAT`, `KPKG_RENDERED` et `CI_PAGES_URL`, que chaque
  `dev/build_site.R` relisait à sa façon. Le script d’un package se
  réduit à
  [`kquarto.r::build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)
  ([\#9](https://github.com/kbosirany/kquarto.r/issues/9)).
- Workflow GitHub réutilisable `quarto-render` : chaque livre et chaque
  présentation est rendu dans son propre job, en parallèle, puis
  `r-pkgdown` de kpkg.r (entrée `rendered`, kpkg.r#29) construit le site
  sans les rendre à nouveau. Équivalent du composant GitLab de
  `quarto.r`. La CI de kquarto.r l’exerce sur un livre de démonstration
  (`reports/`), publié sur son site
  ([\#9](https://github.com/kbosirany/kquarto.r/issues/9)).
- Premier import : le cœur de `quarto.r` 0.8.0 (forge INRAE,
  `umr-g-eau/quarto.r@0825fc3`), sans la charte INRAE, le template
  pkgdown, le composant GitLab `quarto-render` ni l’image Docker, qui
  restent dans `quarto.r`. Les options deviennent `kquarto.r.*` et le
  dossier des templates utilisateur
  `tools::R_user_dir("kquarto.r", "data")`
  ([\#1](https://github.com/kbosirany/kquarto.r/issues/1)).
- CI : les workflows réutilisables de kpkg.r 0.8.0
  ([\#3](https://github.com/kbosirany/kquarto.r/issues/3),
  [\#7](https://github.com/kbosirany/kquarto.r/issues/7),
  [\#9](https://github.com/kbosirany/kquarto.r/issues/9)). Un seul
  workflow, `CI` : l’image du `Dockerfile` (R, Quarto, dépendances),
  puis le check Ubuntu et le site dedans, le livre de démonstration
  rendu à part. macOS et Windows dans `R-CMD-check-os`, sur `main` et
  `dev` seulement, avec la même version de Quarto. `image-cleanup`
  nettoie ghcr.io chaque semaine ; `.devcontainer` ouvre le package dans
  l’image, pour tester avant un push.
