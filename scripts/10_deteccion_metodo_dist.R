# =============================================================================
# 10_deteccion_metodo_dist.R
# Detección en cámaras trampa según distancia al predio ganadero más cercano
# (datos SIMULADOS). Un punto por sitio y curva de regresión logística simple.
#
# Entrada : data/clean/vison_muestreo_limpio.csv
# Salida  : figures/deteccion_distancia_ganaderia.png
#
# Ejecutar desde la raíz del proyecto:  Rscript scripts/10_deteccion_metodo_dist.R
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

# --- Una fila por sitio: ¿hubo alguna detección en sus cámaras trampa? -------
camaras <- limpio |>
  filter(metodo == "camara_trampa", !is.na(deteccion)) |>
  group_by(id_sitio) |>
  summarise(deteccion_camara = as.integer(any(deteccion == 1)),
            dist_ganaderia_km = first(dist_euc_ganaderia_m) / 1000,
            .groups = "drop") |>
  filter(!is.na(dist_ganaderia_km))

# --- Figura ------------------------------------------------------------------
fig <- ggplot(camaras, aes(dist_ganaderia_km, deteccion_camara)) +
  geom_point(position = position_jitter(width = 0, height = 0.04, seed = 1),
             alpha = 0.6, size = 2, colour = pal[["deteccion"]]) +
  geom_smooth(method = "glm", method.args = list(family = binomial),
              colour = pal[["deteccion"]], fill = pal[["deteccion"]], alpha = 0.15) +
  scale_y_continuous(breaks = c(0, 1), labels = c("No detectado", "Detectado")) +
  labs(x = "Distancia al predio ganadero más cercano (km)", y = NULL,
       title = "Detección en cámaras trampa según distancia a ganadería")

dir.create("figures", showWarnings = FALSE)
ggsave("figures/deteccion_distancia_ganaderia.png", fig,
       width = 7.5, height = 4.5, dpi = 300, bg = "white",
       device = ragg::agg_png)
message("Figura guardada en figures/deteccion_distancia_ganaderia.png")