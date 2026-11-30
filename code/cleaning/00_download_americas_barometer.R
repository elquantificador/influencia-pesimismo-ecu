# ============================================================
# Descargar el Barómetro de las Américas para Ecuador
# Author: Romina Estévez
# Purpose: Bajar la base 2004-2019 que preparó LIDE solo si falta la copia
#   local en data/raw/ (LAPOP no permite redistribuirla; ver
#   documentation/ficha.md). Código movido sin cambios desde
#   code/pesimismo.R. El repositorio de origen es privado: sin acceso,
#   descarga la base desde LAPOP Lab.
# Inputs:  laboratoriolide/americas-barometer, output/csv/ab_04_09.csv
# Outputs: data/raw/ab_04_19.csv
# ============================================================

# 0. Setup ----

url <- "https://raw.githubusercontent.com/laboratoriolide/americas-barometer/main/output/csv/ab_04_09.csv"

# 1. Download ----

# En el repositorio de LIDE el archivo se llama ab_04_09.csv, pero contiene
# las rondas 2004 a 2019 (verificado). Se descarga solo si falta la copia local
# de data/raw/, para no sobrescribir la copia local.

if (!file.exists("data/raw/ab_04_19.csv")) {
  dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
  download.file(url, "data/raw/ab_04_19.csv", mode = "wb")
}
