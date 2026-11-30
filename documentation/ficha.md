# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** Pesimismo y desconfianza: ¿Cómo afectan a la situación económica y política del país?
- **Autoría:** Romina Estévez
- **Fecha de publicación:** 2023-10-13
- **Artículo publicado:** https://elquantificador.org/post/economia/2023-10-13-pesimismo-y-desconfianza/
- **Categoría:** Economía (el sitio lo clasifica también en Valores y
  comportamiento)
- **Edición:** Septiembre 2023 - Marzo 2024

## Estado

Publicado el 2023-10-13. El texto publicado está en `article/index.md` y su PDF
en `pdf/articulos/2023-10-13-pesimismo.pdf`. En 2026 el repositorio se adaptó a
la estructura de la plantilla: `Rscript MASTER.R` corre de punta a punta con los
datos versionados y reproduce las cifras del texto y los tres gráficos del
artículo. El artículo del sitio no declara `repository_url`; la vinculación con
este repositorio se hizo por título, autora y gráficos.

## Pregunta y alcance

El artículo pregunta cómo se relacionan el pesimismo y la desconfianza de los
ecuatorianos con la situación económica y política del país. Usa las rondas
2004 a 2019 del Barómetro de las Américas de LAPOP para Ecuador y estima, por
año, porcentajes ponderados con el diseño muestral (`svydesign` con `upm`,
`estratopri` y `weight1500`): pesimismo sobre la economía del país y la
personal, desaprobación del Presidente, desempleo, desconfianza en el
Presidente, falta de respeto por las instituciones y justificación de un golpe
de Estado frente a mucha corrupción. Los gráficos muestran intervalos de
confianza al 95 %. La unidad de análisis es la persona encuestada. Es un
análisis descriptivo: las relaciones entre series no se interpretan como
causales.

## Requisitos

- R 4.5.2 (versión con la que se verificó la corrida en 2026).
- Paquetes de R: dplyr, ggplot2, here, patchwork, purrr, survey, tidyverse.
  Para el texto archivado en R Markdown también knitr y rmarkdown.
- `code/analysis/01_plot_pesimismo.R` conserva el bloque original del autor que
  instala con `install.packages()` los paquetes que falten; con los paquetes ya
  instalados solo los carga.
- No se requieren pasos manuales: la base viene versionada en `data/raw/`.

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Barómetro de las Américas (AmericasBarometer), base de Ecuador preparada por LIDE | LAPOP, Vanderbilt University | Rondas 2004, 2006, 2008, 2010, 2012, 2014, 2016 y 2019 | Descarga manual desde LAPOP Lab (https://www.vanderbilt.edu/center-for-global-democracy/data/); no se redistribuye. La descarga desde `laboratoriolide/americas-barometer` solo corre si falta el archivo y requiere acceso a ese repositorio privado | `code/cleaning/00_download_americas_barometer.R` |

Las bases del Barómetro de las Américas (AmericasBarometer) no se incluyen en
este repositorio. El acuerdo de uso de LAPOP Lab no permite distribuir,
compartir ni publicar los datos en ninguna forma; solo permite compartir el
código de replicación. Descárgalas gratis desde el sitio oficial de LAPOP Lab,
en el Center for Global Democracy de Vanderbilt University:
https://www.vanderbilt.edu/center-for-global-democracy/data/
Al entrar aceptas su acuerdo de uso. Toda publicación que use estos datos debe
incluir la nota: "These data were supplied by LAPOP Lab at Vanderbilt
University, which takes no responsibility for any interpretation of the data."

`data/raw/ab_04_19.csv` es el subconjunto de Ecuador, rondas 2004 a 2019
(17.992 filas), del archivo combinado de LAPOP (Grand Merge). Para
reproducirlo, descarga el Grand Merge desde el sitio de LAPOP Lab, filtra
Ecuador y las rondas 2004 a 2019 y guárdalo como `data/raw/ab_04_19.csv`.

## Salidas

- `outputs/graphs/grafico_conjunto.png`: panel de pesimismo económico (país y
  personal) y desaprobación del Presidente. Es la figura 1 del artículo
  (`article/images/grafico_conjunto.png`).
- `outputs/graphs/grafico_pesimismo_vs_desempleo.png`: pesimismo económico
  frente a desempleo. Figura 2 del artículo.
- `outputs/graphs/grafico_desconfianza_politica.png`: desconfianza política
  frente a justificación de un golpe de Estado. Figura 3 del artículo.
- `outputs/graphs/grafico_pesimismo_econ.png` y
  `outputs/graphs/grafico_desaprobacion_presidente.png`: los dos subgráficos
  del panel, por separado.
- `outputs/tables/session_info.txt`: registro de la corrida.

Las figuras de `outputs/graphs/` se versionan, como en el repositorio original.
`MASTER.R` no copia figuras a `article/images/`: esas son las publicadas.

## Archivo

`documentation/archive/report/` guarda el texto original del artículo en R
Markdown (`report.Rmd`, con su HTML, bibliografía y estilo de citas). Las rutas
de ese Rmd apuntan a la antigua carpeta `figures/` y no se actualizaron.

## README anterior

Texto del README de este repositorio antes de adoptar el README estándar,
conservado sin cambios de contenido para no perder información.

### Pesimismo y desconfianza: ¿Cómo afectan a la situación económica y política del país?

Este repositorio almacena todos los archivos necesarios para el análisis de actitudes sobre pesimismo y desconfianza en Ecuador utilizando la encuesta de LAPOP.

#### Estructura del proyecto

- `code/` - Scripts de R para el análisis de datos y generación de gráficos
- `data/` - Datos de la encuesta LAPOP
- `figures/` - Gráficos generados para el reporte
- `report/` - Archivos del reporte (documento principal, bibliografía)
  - `report.Rmd` - Documento principal del reporte en R Markdown
  - `report.html` - Versión HTML del reporte
  - `refs.bib` - Referencias bibliográficas
  - `style.csl` - Estilo de citación

#### Cómo replicar el análisis

Se tienen dos opciones para replicar el análisis:

- Clonar el repositorio utilizando Git y GitHub y ejecutar los scripts.

- Descargar un archivo comprimido desde la página web del repositorio y ejecutar los scripts en la carpeta `code`.

Los scripts en `code/` generarán automáticamente las figuras en `figures/` que son utilizadas por el reporte principal.
