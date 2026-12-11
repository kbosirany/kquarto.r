# 1  Un tableau

# 1  Un tableau

Un chapitre exécute du code R et appelle les fonctions du package, ici
`kquarto.r::kable()` :

``` r
kquarto.r::kable(head(mtcars[, 1:4]), title = "Premières lignes de mtcars")
```

|                   |  mpg | cyl | disp |  hp |
|:------------------|-----:|----:|-----:|----:|
| Mazda RX4         | 21.0 |   6 |  160 | 110 |
| Mazda RX4 Wag     | 21.0 |   6 |  160 | 110 |
| Datsun 710        | 22.8 |   4 |  108 |  93 |
| Hornet 4 Drive    | 21.4 |   6 |  258 | 110 |
| Hornet Sportabout | 18.7 |   8 |  360 | 175 |
| Valiant           | 18.1 |   6 |  225 | 105 |

Premières lignes de mtcars
