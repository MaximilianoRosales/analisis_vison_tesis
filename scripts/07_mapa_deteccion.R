library(tidyverse)   # readr, dplyr, ggplot2
library(sf)          # datos espaciales
library(ggimage)
library(ggtext)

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

area    <- st_read(ruta_gpkg, layer = "area_estudio", quiet = TRUE)
comunas <- st_read(ruta_gpkg, layer = "comunas",      quiet = TRUE)
lagos   <- st_read(ruta_gpkg, layer = "lagos",        quiet = TRUE)
rios    <- st_read(ruta_gpkg, layer = "rios",         quiet = TRUE) |>
  filter(en_area)   # solo los tramos dentro del área de estudio

detectadas <- camaras |>
  filter(resultado == "Visón detectado") |>
  mutate(icono = "figures/iconos/vison.png")

# Etiquetas: un punto dentro de cada polígono
etiq_comunas <- comunas |> st_point_on_surface()
etiq_lago    <- lagos |>
  filter(nombre_lago == "Lago Villarrica") |>
  st_point_on_surface()

etiquetas_leyenda <- c(
  "Visón detectado" = "<img src='figures/iconos/vison.png' width='16'/> Visón detectado",
  "Sin detección"   = "Sin detección"
)
colores_resultado <- c("Visón detectado" = "white", "Sin detección" = "#C0392B")
mapa_camaras <- ggplot() +
  geom_sf(data = comunas, fill = "grey97", colour = "grey60", linewidth = 0.4) +
  geom_sf(data = rios, aes(linewidth = strahler), colour = "#5DADE2",
          show.legend = FALSE) +
  scale_linewidth(range = c(0.15, 1)) +
  geom_sf(data = lagos, fill = "#AED6F1", colour = "#5DADE2", linewidth = 0.2) +
  geom_sf(data = area, fill = NA, colour = "grey20", linewidth = 0.6) +
  geom_sf(data = camaras_sf, aes(fill = resultado),
          shape = 21, size = 2.8, colour = "white", stroke = 0.6) +
  geom_image(data = detectadas,
             aes(x = utm_este, y = utm_norte, image = icono),
             size = 0.045) +
  scale_fill_manual(values = colores_resultado,
                    labels = etiquetas_leyenda,
                    name   = "Cámara trampa") +
  geom_sf_text(data = etiq_comunas, aes(label = toupper(comuna)),
               size = 3.2, colour = "grey35", fontface = "bold") +
  geom_sf_text(data = etiq_lago, aes(label = nombre_lago),
               size = 3, colour = "#1F618D", fontface = "italic") +
  coord_sf(crs = crs_utm, datum = 4326, expand = FALSE) +
  labs(
    title = "Detección de visón en cámaras trampa",
    caption = "Fuente: https://github.com/MaximilianoRosales",
    x = NULL, y = NULL
  ) +
  theme_minimal(base_size = 11) +
  theme(
    legend.position = "bottom",
    panel.grid = element_line(colour = "grey90", linewidth = 0.2),
    plot.title = element_text(face = "bold"),
    legend.text = ggtext::element_markdown(size = 10)
  )

dir.create("figures", showWarnings = FALSE)

ggsave("figures/mapa_deteccion.png", mapa_camaras,
       width = 7, height = 6, dpi = 300, bg = "white",
       device = ragg::agg_png)