# kquarto.r : contexte du projet

Ce que le code et git ne disent pas : le but, les décisions en vigueur,
les questions ouvertes. Mettre ce fichier à jour dans la même PR que le
changement : remplacer la ligne périmée, dater, citer l’issue. Rester
sous 100 lignes ; l’historique va dans `NEWS.md` et les issues.

## But

Rédiger des rapports (books Quarto) et des présentations dans un package
R et les publier dans son site pkgdown, sans lien avec une institution :
pas de charte, pas de forge, pas d’infrastructure d’un employeur.

Test d’un ajout : sert-il à publier dans le site pkgdown, ou à exécuter
les chapitres ? Sinon, chercher d’abord ce que Quarto fait déjà. Ce qui
est propre à une institution va dans un package qui dépend de
`kquarto.r`.

Attributs de qualité, par ordre (repris de `quarto.r` le 2026-12-11, **à
valider**) : simplicité de maintenance, stabilité pour les packages et
projets qui en dépendent, portabilité (Linux, Windows, macOS), vitesse
de rendu.

## Dépendants

- `kquarto.r.inrae` (forge INRAE, `kevin.orlando/kquarto.r.inrae`) :
  charte INRAE (templates `inrae*`), composant GitLab `quarto-render` et
  image de base des projets INRAE. Il importe `kquarto.r` sans rien
  ré-exporter : ses projets et son composant appellent
  [`kquarto.r::kable()`](https://kbosirany.github.io/kquarto.r/dev/reference/kable.md),
  [`kquarto.r::render_site_item()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_site_item.md),
  [`kquarto.r::build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)…
  Un changement cassant ici les atteint.

`quarto.r` (`umr-g-eau/quarto.r`), d’où vient ce code, n’est pas un
dépendant : c’est l’ancien package, dont les projets sont à migrer.

## Décisions en vigueur

- 2026-12-11 (#1) : `kquarto.r` est le cœur, sur GitHub, indépendant
  d’INRAE ; la couche INRAE en dépend, jamais l’inverse. Import en un
  commit depuis `quarto.r@0825fc3` (l’historique reste sur la forge).
  Licence AGPL (\>= 3), comme `quarto.r` : un fork sous la même licence
  ne demande pas de relicencier. Revient sur la décision du 2026-12-05
  de `quarto.r` (suppression de `kquarto.r`).
- 2026-12-12 (#16, kevin.orlando/kquarto.r.inrae#1) : la couche INRAE
  est un nouveau package, `kquarto.r.inrae`, et non `quarto.r` comme
  prévu le 2026-12-11 (#1). Pas de ré-export : le nom du package change,
  donc les appels des projets changent de toute façon.
- 2026-12-11 : première version publiée 0.1.0 ; la numérotation repart
  de zéro, sans suivre celle de `quarto.r` (0.8.0 à l’import).
- Une charte s’ajoute par un autre package : `inst/templates/<nom>/`,
  fichiers communs dans `inst/shared/<nom>/` (`shared: <nom>` dans
  `template.yml`), template par défaut par l’option
  `kquarto.r.template`. Les tests l’exercent avec le template neutre de
  `tests/testthat/fixtures/`.
- Un dossier de `reports/` ou `presentations/` dont le nom commence par
  `_` ou `.` n’est pas publié (règle de Quarto) ; le filtre est dans
  [`list_books()`](https://kbosirany.github.io/kquarto.r/dev/reference/list_books.md)
  et
  [`list_presentations()`](https://kbosirany.github.io/kquarto.r/dev/reference/list_presentations.md).
- 2026-12-11 (#3, \#7, \#9) : la CI vient de kpkg.r
  (`use_kpkg_docker()`, `use_kpkg_github()`, kpkg.r 0.9.0) et appelle
  ses workflows réutilisables. Check sous R release seulement : un
  workflow `CI` (image puis check Ubuntu et site dedans), macOS et
  Windows dans `R-CMD-check-os` sur `main` et `dev`. Pas de couverture
  (pas de secret Codecov). Le `Dockerfile` (R, Quarto, dépendances) fixe
  la version de Quarto de tous les jobs (`ARG QUARTO_VERSION`). Écarté :
  des images macOS et Windows (les conteneurs de job exigent un runner
  Linux).
- 2026-12-11 (#9) : le workflow réutilisable
  `.github/workflows/quarto-render.yaml` rend chaque livre et
  présentation dans son job, appelé au tag de kquarto.r (même version
  que
  [`render_site_item()`](https://kbosirany.github.io/kquarto.r/dev/reference/render_site_item.md),
  comme le composant `quarto-render` de `kquarto.r.inrae` : comparer les
  deux quand l’un change) ; `r-pkgdown` de kpkg.r reçoit les rendus
  (`rendered`, kbosirany/kpkg.r#29). Fait avant qu’un projet GitHub en
  ait besoin : il reste exercé par le livre de démonstration
  `reports/01_demo_fr`, à garder. `items` se tient à la main.
  [`build_site_ci()`](https://kbosirany.github.io/kquarto.r/dev/reference/build_site_ci.md)
  lit le contrat de la CI pour les `dev/build_site.R`.

## Périmètre

[`kable()`](https://kbosirany.github.io/kquarto.r/dev/reference/kable.md)
et
[`source_report_setup()`](https://kbosirany.github.io/kquarto.r/dev/reference/source_report_setup.md)
sont appelés dans les chapitres des projets : les retirer casserait
leurs rapports.

## Conventions

- Code, commentaires, roxygen et commits (`feat:`, `fix:`…) en anglais ;
  `README.md` et `NEWS.md` en français. 80 caractères par ligne.
- Une fonction par fichier est la règle ; les fichiers actuels
  regroupent plusieurs fonctions.
- Branches : issue, branche depuis `dev`, PR en brouillon vers `dev` ;
  `dev` va dans `main` pour une version.

## Vérifier un changement

Installer le package avant les tests : les chapitres rendus par Quarto
appellent `kquarto.r::` dans un autre processus, que `load_all()` ne
couvre pas.

``` bash
R CMD INSTALL . && Rscript -e 'devtools::test()'
```
