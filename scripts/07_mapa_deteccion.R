# =============================================================================
# 07_mapa_deteccion.R
# Mapa de detección de visón en cámaras trampa (datos SIMULADOS).
#
# Entrada : data/clean/vison_muestreo_limpio.csv
#           data/clean/vison_espacial.gpkg
# Salida  : figures/mapa_deteccion.png
#
# Ejecutar desde la raíz del proyecto:  Rscript scripts/07_mapa_deteccion.R
# =============================================================================

library(tidyverse)   # readr, dplyr, ggplot2
library(sf)          # datos espaciales
library(ggimage)
library(ggtext)
library(magick)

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

# --- Datos -------------------------------------------------------------------
ruta_tabla <- "data/clean/vison_muestreo_limpio.csv"
ruta_gpkg  <- "data/clean/vison_espacial.gpkg"
crs_utm    <- 32719

vison <- read_csv(ruta_tabla, show_col_types = FALSE)

camaras_visitas <- vison |>
  filter(metodo == "camara_trampa")

camaras <- camaras_visitas |>
  group_by(id_camara, id_sitio, comuna, rio, utm_este, utm_norte) |>
  summarise(
    visitas_con_dato = sum(!is.na(deteccion)),
    n_detecciones    = sum(deteccion, na.rm = TRUE),
    dias_operativos  = sum(dias_camara, na.rm = TRUE),
    n_fallas         = sum(estado_camara %in% c("falla_parcial", "falla_total")),
    .groups = "drop"
  ) |>
  mutate(
    resultado = if_else(n_detecciones > 0, "Visón detectado", "Sin detección"),
    resultado = factor(resultado, levels = c("Visón detectado", "Sin detección"))
  )
camaras_sf <- camaras |>
  st_as_sf(coords = c("utm_este", "utm_norte"), crs = crs_utm, remove = FALSE)

# Cifras para el título (calculadas, no escritas a mano)
n_cam <- nrow(camaras)
n_det <- sum(camaras$n_detecciones > 0)

area    <- st_read(ruta_gpkg, layer = "area_estudio", quiet = TRUE)
comunas <- st_read(ruta_gpkg, layer = "comunas",      quiet = TRUE)
lagos   <- st_read(ruta_gpkg, layer = "lagos",        quiet = TRUE)
rios    <- st_read(ruta_gpkg, layer = "rios",         quiet = TRUE) |>
  filter(en_area)   # solo los tramos dentro del área de estudio

# Rótulo del lago: un punto dentro del polígono
etiq_lago <- lagos |>
  filter(nombre_lago == "Lago Villarrica") |>
  st_point_on_surface()

# --- Ícono de visón en verde y con fondo transparente ------------------------
icono_vison <- "figures/iconos/vison_okabe.png"
image_read("figures/iconos/vison.png") |>
  image_transparent("white", fuzz = 20) |>
  image_colorize(opacity = 100, color = pal[["deteccion"]]) |>
  image_write(icono_vison, format = "png")

detectadas <- camaras |>
  filter(resultado == "Visón detectado") |>
  mutate(icono = icono_vison)

etiquetas_leyenda <- c(
  "Visón detectado" = sprintf("<img src='%s' width='16'/> Visón detectado", icono_vison),
  "Sin detección"   = "Sin detección"
)
# Detectado: círculo blanco bajo el ícono. Sin detección: gris (más oscuro que
# el de los mapas de calor para que se vea sobre el fondo claro del mapa).
colores_resultado <- c("Visón detectado" = "white", "Sin detección" = "grey55")

# --- Mapa --------------------------------------------------------------------
mapa_camaras <- ggplot() +
  # Base común de los mapas
  geom_sf(data = comunas, fill = "grey97", colour = "grey60", linewidth = 0.4) +
  geom_sf(data = area, fill = "white", colour = "grey20", linewidth = 0.6) +
  geom_sf(data = rios, aes(linewidth = strahler), colour = pal[["agua"]],
          show.legend = FALSE) +
  scale_linewidth(range = c(0.15, 1)) +
  geom_sf(data = lagos, fill = pal[["lago"]], colour = pal[["agua"]], linewidth = 0.2) +
  geom_sf_text(data = etiq_lago, aes(label = nombre_lago),
               size = 3, colour = "#1F618D", fontface = "italic") +
  # Cámaras trampa
  geom_sf(data = camaras_sf, aes(fill = resultado),
          shape = 21, size = 2.8, colour = "white", stroke = 0.6) +
  geom_image(data = detectadas,
             aes(x = utm_este, y = utm_norte, image = icono),
             size = 0.045) +
  scale_fill_manual(values = colores_resultado,
                    labels = etiquetas_leyenda,
                    name   = "Cámara trampa") +
  coord_sf(crs = crs_utm, datum = 4326, expand = FALSE) +
  labs(
    title = sprintf("Visón detectado en %d de %d cámaras trampa", n_det, n_cam),
    caption = paste("Datos simulados.",
                    "Proyección UTM huso 19S (EPSG:32719).",
                    "Capas base: DGA, chilemapas."),
    x = NULL, y = NULL
  ) +
  theme(
    legend.position = "bottom",
    legend.text = ggtext::element_markdown(size = 10)
  )

dir.create("figures", showWarnings = FALSE)

ggsave("figures/mapa_deteccion.png", mapa_camaras,
       width = 7, height = 6.5, dpi = 300, bg = "white",
       device = ragg::agg_png)
message("Mapa guardado en figures/mapa_deteccion.png")