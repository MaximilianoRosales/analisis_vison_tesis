# =============================================================================
# 06_deteccion_metodo.R
# Porcentaje de registros con detección de visón, por método de muestreo
# (datos SIMULADOS).
#
# Entrada : data/clean/vison_muestreo_limpio.csv
# Salida  : figures/detecciones_metodo.png
#
# Ejecutar desde la raíz del proyecto:  Rscript scripts/06_deteccion_metodo.R
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
})

# --- Criterios gráficos comunes (mismo bloque en todos los scripts) ----------
pal <- c(
  deteccion     = "#009E73",
  sin_deteccion = "grey85",
  ganaderia     = "#D55E00",
  piscicultura  = "#CC79A7",
  avicola       = "#E69F00",
  agua          = "#5DADE2",
  lago          = "#AED6F1",
  sitio         = "#1B1B1B"
)
theme_set(
  theme_minimal(base_size = 11) +
    theme(plot.title       = element_text(face = "bold"),
          plot.caption     = element_text(colour = "grey30", hjust = 0),
          panel.grid.minor = element_blank())
)

limpio <- read_csv("data/clean/vison_muestreo_limpio.csv", show_col_types = FALSE)

# --- % de detección por método, con IC binomial exacto -----------------------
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
         # coma decimal y sin ceros sobrantes: 28,5 / 26 / 20,5 / 5
         etiqueta = sprintf("%s %% (%d/%d)",
                            formatC(pct, format = "g", digits = 3, decimal.mark = ","),
                            detecciones, n)) |>
  ungroup() |>
  mutate(metodo = reorder(metodo, pct))

fig <- ggplot(por_metodo, aes(x = metodo, y = pct)) +
  geom_pointrange(aes(ymin = inf, ymax = sup),
                  colour = pal[["deteccion"]], linewidth = 0.9, size = 0.8) +
  geom_text(aes(y = sup, label = etiqueta), hjust = -0.15, size = 3.6,
            colour = "grey20") +
  scale_y_continuous(limits = c(0, 50), expand = c(0, 0)) +
  coord_flip() +
  labs(x = NULL, y = "Registros con detección (%)",
       title = "Detección de visón por método de muestreo",
       caption = paste0("Entre paréntesis: detecciones / registros válidos. Barras IC 95 %"))+
  theme(panel.grid.major.y = element_blank())

dir.create("figures", showWarnings = FALSE)
ggsave("figures/detecciones_metodo.png", fig, width = 7.5, height = 4.5,
       dpi = 300, bg = "white", device = ragg::agg_png)
message("Figura guardada en figures/detecciones_metodo.png")