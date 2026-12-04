# Analysis

## Propósito

Cálculos y figuras del artículo.

## Contenido

- `01_plot_pesimismo.R`: declara el diseño muestral, estima los porcentajes ponderados por año con `survey` y guarda las cinco figuras en `outputs/graphs/`.
- `02_export_observable_json.R`: repite las estimaciones de los tres
  gráficos del artículo con su intervalo de confianza y las escribe en
  `outputs/observable/` en JSON para la versión interactiva (Observable
  Plot) del artículo en el sitio de El Quantificador.

## Convención de nombres

`NN_verbo_descripcion.R`.

## Dependencias

Lee `data/raw/ab_04_19.csv`.
