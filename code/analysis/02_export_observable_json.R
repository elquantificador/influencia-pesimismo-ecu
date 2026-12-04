# ============================================================
# Datos de los gráficos interactivos del artículo
# Author: Daniel Sánchez Pazmiño
# Purpose: Repetir las estimaciones ponderadas de 01_plot_pesimismo.R
#   (diseño muestral de LAPOP con upm, estratopri y weight1500) y escribir
#   los tres gráficos del artículo en JSON para Observable Plot en el sitio
#   de El Quantificador. Los valores son porcentajes con su intervalo de
#   confianza al 95% (estimación ± 1,96 errores estándar), igual que en las
#   figuras de R.
# Inputs:  data/raw/ab_04_19.csv
# Outputs: outputs/observable/grafico1.json, grafico2.json, grafico3.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(purrr)
library(stringr)
library(survey)

source_script <- "code/analysis/02_export_observable_json.R"
output_dir <- "outputs/observable"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

lapop_source <- paste(
  "Fuente: El Barómetro de las Américas por el Proyecto de Opinión Pública",
  "de América Latina (LAPOP), www.LapopSurveys.org."
)

# 1. Read inputs ----

lapop <- read.csv("data/raw/ab_04_19.csv")

# 2. Prepare data ----

# jc13 y b2 pasan a dicotómicas como en 01_plot_pesimismo.R: justificar un
# golpe (1 = sí) y no respetar las instituciones (b2 menor que 5).

lapop <-
  lapop |>
  mutate(
    jc13 = case_when(jc13 == 1 ~ 1, jc13 == 2 ~ 0, TRUE ~ NA),
    b2 = case_when(b2 < 5 ~ 1, b2 >= 5 ~ 0, TRUE ~ NA)
  )

lapop_design <- svydesign(
  ids = ~upm,
  strata = ~estratopri,
  weights = ~weight1500,
  nest = TRUE,
  na.action = "na.exclude",
  data = lapop
)

# 3. Calculate estimates ----

# Cada fila de indicators toma una columna de svyby: la proporción y su
# error estándar. Los años que el gráfico de R deja fuera se quitan aquí.

indicators <- tribble(
  ~variable, ~estimate, ~series, ~drop_years,
  "ec_eval", "ec_evalWorse",
  "Pesimismo situación económica del país", NULL,
  "econ_sit", "econ_sitWorse",
  "Pesimismo situación económica personal", NULL,
  "pres_aprov_dic", "pres_aprov_dicNo",
  "Desaprueba el trabajo del Presidente", NULL,
  "unem_total", "unem_total",
  "Desempleo", c(2004, 2006),
  "b2", "b2",
  "Falta de respeto por instituciones políticas", NULL,
  "pres_conf_dic", "pres_conf_dicNo",
  "Desconfianza en el Presidente", c(2004, 2006),
  "jc13", "jc13",
  "Justificaría un golpe de Estado frente a mucha corrupción", NULL
)

# svyby nombra el error estándar "se" con una sola columna y
# "se.<estimate>" cuando la variable es un factor.

estimates <-
  indicators |>
  pmap(\(variable, estimate, series, drop_years) {
    table <- svyby(
      formula = as.formula(paste("~", variable)),
      by = ~year,
      design = lapop_design,
      FUN = svymean,
      na.rm = TRUE,
      keep.names = FALSE
    )
    se_column <- if_else(
      paste0("se.", estimate) %in% names(table),
      paste0("se.", estimate),
      "se"
    )
    tibble(
      year = table$year,
      series = series,
      share = table[[estimate]],
      se = table[[se_column]]
    ) |>
      filter(!year %in% drop_years)
  }) |>
  list_rbind() |>
  mutate(
    year = as.character(year),
    value = round(100 * share, 4),
    low = round(100 * (share - 1.96 * se), 4),
    high = round(100 * (share + 1.96 * se), 4)
  ) |>
  select(year, series, value, low, high)

# 4. Write outputs ----

economy_series <- c(
  "Pesimismo situación económica del país",
  "Pesimismo situación económica personal"
)

chart_1 <- list(
  id = "pesimismo-2023-grafico1",
  kind = "line-ci",
  config = list(
    x = "year", y = "value", low = "low", high = "high",
    series = "series", panel = "panel",
    value_format = "percent_points",
    y_domain = c(10, 100), y_ticks = seq(10, 100, 10),
    palette = list(
      "Pesimismo situación económica del país" = "#2E5994",
      "Pesimismo situación económica personal" = "#73A5C6",
      "Desaprueba el trabajo del Presidente" = "#02826b"
    ),
    panels = list(
      list(
        id = "economia",
        title = paste(
          "Porcentaje que opina que la situación económica del país",
          "o su situación personal es peor que hace doce meses"
        )
      ),
      list(
        id = "presidente",
        title = "Porcentaje que desaprueba el trabajo del Presidente de turno",
        hide_legend = TRUE,
        markers = list(list(after = "2006"), list(after = "2016")),
        # Posiciones de annotate() en 01_plot_pesimismo.R, contadas desde 0.
        notes = list(
          list(x_index = 0.48, y = 50, label = "Gob. de Gutiérrez-Palacio"),
          list(x_index = 4, y = 70, label = "Gob. de Correa"),
          list(x_index = 7.05, y = 50, label = "Gob. de Moreno")
        )
      )
    ),
    heading = list(
      title = "Pesimismo económico y político de los ecuatorianos"
    ),
    source_note = str_squish(paste(
      "El % que se ve pesimista ante la situación económica del país se",
      "calcula para quienes consideran que el escenario actual es peor que",
      "hace 12 meses. El % que se ve pesimista ante su situación económica",
      "se calcula para quienes consideran que su economía actual es peor que",
      "hace 12 meses. El % que se ve pesimista ante el trabajo del Ejecutivo",
      "se calcula para quienes consideran que el trabajo del Presidente de",
      "turno es regular, malo o pésimo. Las líneas punteadas en gris",
      "representan los límites inferiores y superiores del intervalo de",
      "confianza al 95%.", lapop_source
    ))
  ),
  source_script = source_script,
  data = estimates |>
    filter(
      series %in% c(economy_series, "Desaprueba el trabajo del Presidente")
    ) |>
    mutate(
      panel = if_else(series %in% economy_series, "economia", "presidente")
    )
)

chart_2 <- list(
  id = "pesimismo-2023-grafico2",
  kind = "line-ci",
  config = list(
    x = "year", y = "value", low = "low", high = "high", series = "series",
    value_format = "percent_points",
    y_domain = c(0, 70), y_ticks = seq(0, 70, 10),
    palette = list(
      "Pesimismo situación económica del país" = "#a7ba42",
      "Desempleo" = "#9DC183"
    ),
    heading = list(
      title = "Pesimismo Económico vs. Desempleo",
      subtitle = paste(
        "Porcentaje de pesimismo ante la economía del país vs.",
        "Porcentaje de desempleo"
      )
    ),
    source_note = str_squish(paste(
      "El % que se ve pesimista ante la situación económica del país se",
      "calcula para quienes consideran que el escenario actual es peor que",
      "hace 12 meses. El % de desempleo se calcula agrupando a las personas",
      "que no tienen trabajo, tanto quienes activamente buscan empleo como",
      "quienes no lo hacen. Las líneas punteadas en gris representan los",
      "límites inferiores y superiores del intervalo de confianza al 95%.",
      lapop_source
    ))
  ),
  source_script = source_script,
  data = estimates |>
    filter(series %in% c("Pesimismo situación económica del país", "Desempleo"))
)

politics_series <- c(
  "Falta de respeto por instituciones políticas",
  "Desconfianza en el Presidente",
  "Justificaría un golpe de Estado frente a mucha corrupción"
)

chart_3 <- list(
  id = "pesimismo-2023-grafico3",
  kind = "line-ci",
  config = list(
    x = "year", y = "value", low = "low", high = "high", series = "series",
    value_format = "percent_points",
    y_domain = c(10, 80), y_ticks = seq(10, 80, 10),
    palette = set_names(as.list(c("#2E5994", "#73A5C6", "#004B57")), politics_series),
    heading = list(
      title = "Desconfianza Política vs. Justificación de un golpe de Estado",
      subtitle = paste(
        "Porcentaje de desconfianza ante la situación política del país vs.",
        "Porcentaje que justificaría un golpe de Estado frente a mucha",
        "corrupción"
      )
    ),
    source_note = str_squish(paste(
      "El % de falta de respeto por las instituciones políticas se calcula",
      "para quienes consideran que no tienen respeto por las instituciones.",
      "El % de desconfianza en el Presidente se calcula para quienes no",
      "confían en el mandatario. El % que justificaría un golpe de Estado se",
      "calcula para quienes consideran que un golpe de Estado es justificable",
      "frente a mucha corrupción. Las líneas punteadas en gris representan",
      "los límites inferiores y superiores del intervalo de confianza al",
      "95%.", lapop_source
    ))
  ),
  source_script = source_script,
  data = estimates |>
    filter(series %in% politics_series)
)

list(chart_1, chart_2, chart_3) |>
  walk2(1:3, \(chart, number) {
    write_json(
      chart,
      paste0(output_dir, "/grafico", number, ".json"),
      auto_unbox = TRUE,
      pretty = TRUE,
      digits = NA
    )
  })
