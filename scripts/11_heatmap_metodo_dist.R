# =============================================================================
# 11_heatmap_deteccion.R
# Mapa de calor de historias de detección (datos SIMULADOS).
# Una celda por registro: sitio x visita x método (50 x 4 x 4 = 800).
# Los sitios van ordenados por distancia al predio ganadero más cercano.
#
# Entrada : data/clean/vison_muestreo_limpio.csv
# Salida  : figures/heatmap_deteccion.png
#
# Ejecutar desde la raíz del proyecto:  Rscript scripts/10_heatmap_deteccion.R
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
})

dir.create("figures", showWarnings = FALSE)

limpio <- read_csv("data/clean/vison_muestreo_limpio.csv", show_col_types = FALSE)

# --- Orden de los sitios: de más cerca a más lejos de un predio ganadero -----
orden_sitios <- limpio |>
  group_by(id_sitio) |>
  summarise(dist = min(dist_euc_ganaderia_m, na.rm = TRUE), .groups = "drop") |>
  arrange(dist) |>
  pull(id_sitio)

# --- Una fila por sitio x visita x método, con el estado de cada celda --------
celdas <- limpio |>
  select(id_sitio, n_visita, metodo, deteccion) |>
  complete(id_sitio, n_visita, metodo) |>        # celdas faltantes quedan como NA
  mutate(
    estado = case_when(
      is.na(deteccion) ~ "Sin dato",
      deteccion == 1   ~ "Detectado",
      TRUE             ~ "No detectado"
    ),
    estado = factor(estado, levels = c("Detectado", "No detectado", "Sin dato")),
    metodo = factor(metodo,
                    levels = c("camara_trampa", "huellas", "fecas", "avistamiento"),
                    labels = c("Cámara trampa", "Huellas", "Fecas", "Avistamiento")),
    id_sitio = factor(id_sitio, levels = rev(orden_sitios)),   # el más cercano arriba
    n_visita = factor(n_visita)
  )

colores <- c("Detectado"    = "#009E73",
             "No detectado" = "grey85",
             "Sin dato"     = "#FFF3C4")

fig <- ggplot(celdas, aes(n_visita, id_sitio, fill = estado)) +
  geom_tile(colour = "grey70", linewidth = 0.2) +
  facet_wrap(~ metodo, nrow = 1) +
  scale_fill_manual(values = colores, name = NULL, drop = FALSE) +
  labs(x = "Visita",
       y = "Sitios\n(más cerca arriba, más lejos abajo)",
       title = "Historias de detección de visón por método",) +
  theme_minimal(base_size = 11) +
  theme(axis.text.y = element_blank(),
        panel.grid = element_blank(),
        legend.position = "bottom",
        strip.text = element_text(face = "bold"),
        plot.title = element_text(face = "bold"))
fig
#ggsave("figures/heatmap_deteccion.png", fig, width = 8, height = 7, dpi = 300, bg = "white",device = ragg::agg_png)

message("Figura guardada en figures/heatmap_deteccion.png")

library(patchwork)
library(ggtext)

# --- Panel izquierdo: distancia a ganadería de cada sitio -----------------------
dist_sitios <- limpio |>
  group_by(id_sitio) |>
  summarise(dist_km = min(dist_euc_ganaderia_m, na.rm = TRUE) / 1000,
            .groups = "drop") |>
  mutate(id_sitio = factor(id_sitio, levels = rev(orden_sitios)),
         panel = "<img src='figures/iconos/ganaderia_color.png' width='14'/> Distancia (km)")

p_dist <- ggplot(dist_sitios, aes(dist_km, id_sitio)) +
  geom_col(fill = "#D55E00", width = 0.9) +
  facet_wrap(~ panel) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.05))) +
  labs(x = "km", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(axis.text.y = element_blank(),
        panel.grid = element_blank(),
        strip.text = ggtext::element_markdown(face = "bold"))

library(ggimage)

p_flecha <- ggplot() +
  # Ícono del predio ganadero, sobre "Cerca"
  geom_image(data = data.frame(x = 0, y = 0.945,
                               img = "figures/iconos/ganaderia_color.png"),
             aes(x, y, image = img), size = 0.1) +
  annotate("text", x = 0, y = 0.865, label = "Cerca", fontface = "bold",
           colour = "grey25", size = 3.8, vjust = 1) +
  annotate("segment", x = 0, xend = 0, y = 0.78, yend = 0.10,
           colour = "grey25", linewidth = 0.9,
           arrow = arrow(length = unit(0.28, "cm"), type = "closed")) +
  annotate("text", x = 0, y = 0.02, label = "Lejos", fontface = "bold",
           colour = "grey25", size = 3.8, vjust = 0) +
  coord_cartesian(xlim = c(-1, 1), ylim = c(0, 1), expand = FALSE) +
  theme_void()
# --- Panel derecho: mapa de calor de historias de detección --------------------
p_heat <- ggplot(celdas, aes(n_visita, id_sitio, fill = estado)) +
  geom_tile(colour = "grey70", linewidth = 0.2) +
  facet_wrap(~ metodo, nrow = 1) +
  scale_fill_manual(values = colores, name = NULL, drop = FALSE) +
  labs(x = "Visita", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(axis.text.y = element_blank(),
        panel.grid = element_blank(),
        legend.position = "bottom",
        strip.text = element_text(face = "bold"))

# --- Unir los dos paneles --------------------------------------------------------
fig <- p_flecha + p_heat +
  plot_layout(widths = c(0.5, 6)) +
  plot_annotation(
    title = "Historias de detección de visón por método",
    theme = theme(plot.title = element_text(face = "bold", size = 14))
  )
fig
ggsave("figures/heatmap_deteccion.png", fig,
       width = 9, height = 7, dpi = 300, bg = "white",
       device = ragg::agg_png)
