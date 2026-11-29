# =============================================================================
# 06_figuras_resultados.R
# Resultados exploratorios (con datos SIMULADOS):
#   1. Detección de visón por método de muestreo
#   2. Detección en cámaras trampa según distancia al predio ganadero más cercano
#   3. Regresión logística simple (detección ~ distancia), como exploración
#
# Entrada : data/clean/vison_muestreo_limpio.csv
# Salidas : figures/detecciones_metodo.png
#           figures/deteccion_distancia_ganaderia.png
#           data/resultados/modelo_ganaderia.csv
#
# Ejecutar desde la raíz del proyecto:  Rscript scripts/06_figuras_resultados.R
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
})

dir.create("figures", showWarnings = FALSE)
dir.create("data/resultados", showWarnings = FALSE, recursive = TRUE)

limpio <- read_csv("data/clean/vison_muestreo_limpio.csv", show_col_types = FALSE)

# --- Figura 1: % de detección por método -------------------------------------
por_metodo <- limpio |>
  filter(!is.na(deteccion)) |>
  group_by(metodo) |>
  summarise(n = n(), detecciones = sum(deteccion), .groups = "drop") |>
  mutate(metodo = recode(metodo,
                         camara_trampa = "Cámara trampa",
                         huellas       = "Huellas",
                         fecas         = "Fecas",
                         avistamiento  = "Avistamiento")) |>
  rowwise() |>
  mutate(ic  = list(binom.test(detecciones, n)$conf.int),
         pct = 100 * detecciones / n,
         inf = 100 * ic[1],
         sup = 100 * ic[2],
         etiqueta = sprintf("%.0f%% (%d/%d)", pct, detecciones, n)) |>
  ungroup() |>
  mutate(metodo = reorder(metodo, pct),
         destacar = metodo == "Cámara trampa")

fig1 <- ggplot(por_metodo, aes(x = metodo, y = pct, colour = destacar)) +
  geom_pointrange(aes(ymin = inf, ymax = sup), linewidth = 0.9, size = 0.8) +
  geom_text(aes(y = sup, label = etiqueta), hjust = -0.15, size = 3.6,
            colour = "grey20") +
  scale_colour_manual(values = c("TRUE" = "#009E73", "FALSE" = "grey45"),
                      guide = "none") +
  scale_y_continuous(limits = c(0, 50), expand = c(0, 0)) +
  coord_flip() +
  labs(x = NULL, y = "Registros con detección (%)",
       title = "Detección de visón por método de muestreo",,
       caption = "Entre paréntesis: detecciones / registros válidos. En cámaras no se cuenta la visita de instalación.") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.major.y = element_blank(),
        plot.title = element_text(face = "bold"))

dir.create("figures", showWarnings = FALSE)
fig1

ggsave("figures/detecciones_metodo.png", fig1, width = 7.5, height = 4,
       dpi = 300, bg = "white", device = ragg::agg_png)