suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
})

dir.create("figures", showWarnings = FALSE)
dir.create("data/resultados", showWarnings = FALSE, recursive = TRUE)

limpio <- read_csv("data/clean/vison_muestreo_limpio.csv", show_col_types = FALSE)

# --- Una fila por sitio: ¿hubo alguna detección en sus cámaras trampa? -------
camaras <- limpio |>
  filter(metodo == "camara_trampa", !is.na(deteccion)) |>
  group_by(id_sitio) |>
  summarise(deteccion_camara = as.integer(any(deteccion == 1)),
            dist_ganaderia_km = first(dist_euc_ganaderia_m) / 1000,
            .groups = "drop") |>
  filter(!is.na(dist_ganaderia_km))

# --- Figura: detección según distancia a ganadería ---------------------------
fig2 <- ggplot(camaras, aes(dist_ganaderia_km, deteccion_camara)) +
  geom_jitter(height = 0.04, width = 0, alpha = 0.6, size = 2, colour = "#8C510A") +
  geom_smooth(method = "glm", method.args = list(family = binomial),
              colour = "#8C510A", fill = "#8C510A", alpha = 0.15) +
  scale_y_continuous(breaks = c(0, 1), labels = c("No detectado", "Detectado")) +
  labs(x = "Distancia al predio ganadero más cercano (km)", y = NULL,
       title = "Detección en cámaras trampa según distancia a ganadería")+
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

  ggsave("figures/deteccion_distancia_ganaderia.png", fig2,
         width = 7.5, height = 4.5, dpi = 300, bg = "white",
         device = ragg::agg_png)