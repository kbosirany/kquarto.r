# Changelog

## kquarto.r (development version)

- Premier import : le cœur de `quarto.r` 0.8.0 (forge INRAE,
  `umr-g-eau/quarto.r@0825fc3`), sans la charte INRAE, le template
  pkgdown, le composant GitLab `quarto-render` ni l’image Docker, qui
  restent dans `quarto.r`. Les options deviennent `kquarto.r.*` et le
  dossier des templates utilisateur
  `tools::R_user_dir("kquarto.r", "data")`
  ([\#1](https://github.com/kbosirany/kquarto.r/issues/1)).
- CI : les workflows réutilisables de kpkg.r 0.3.0
  ([\#3](https://github.com/kbosirany/kquarto.r/issues/3),
  [\#7](https://github.com/kbosirany/kquarto.r/issues/7)). Check sous R
  release (macOS, Windows, Ubuntu dans l’image du `Dockerfile`), avec la
  même version de Quarto partout
  ([\#3](https://github.com/kbosirany/kquarto.r/issues/3)).
