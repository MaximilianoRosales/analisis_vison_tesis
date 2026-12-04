# =============================================================================
# 04_mapa_area_estudio.R
# Mapa del área de estudio: comunas, red hídrica, lagos, sitios de muestreo y
# centros productivos (SIMULADOS).
#
# Entrada : data/clean/vison_espacial.gpkg   (generado por 03_limpiar_datos.R)
# Salida  : figures/mapa_area_estudio.png
#
# Ejecutar desde la raíz del proyecto:  Rscript scripts/04_mapa_area_estudio.R
# =============================================================================

suppressPackageStartupMessages({
  library(sf)
  library(dplyr)
  library(ggplot2)
  library(ggimage)
  library(ggtext)
  library(magick)
})

gpkg <- "data/clean/vison_espacial.gpkg"
leer <- function(capa) st_read(gpkg, layer = capa, quiet = TRUE)

comunas <- leer("comunas")
area    <- leer("area_estudio")
rios    <- leer("rios")
lagos   <- leer("lagos")
sitios  <- leer("sitios")
centros <- leer("centros_productivos") |>
  mutate(tipo = recode(tipo,
                       piscicultura = "Piscicultura",
                       ganaderia    = "Ganadería",
                       avicola      = "Avícola"))

col_agua <- "#2C7FB8"

# Simplificar capas para que el dibujo sea rápido (tolerancias en metros)
simplificar <- function(x, tol) st_simplify(x, dTolerance = tol, preserveTopology = TRUE)
comunas <- simplificar(comunas, 100)
lagos   <- simplificar(lagos,   50)
rios    <- simplificar(rios,    30)

# Íconos y colores por tipo de centro
iconos  <- c("Piscicultura" = "figures/iconos/piscicultura.png",
             "Ganadería"    = "figures/iconos/ganaderia.png",
             "Avícola"      = "figures/iconos/avicola.png")
okabe <- palette.colors(palette = "Okabe-Ito")
okabe
colores <- c("Piscicultura" = "#CC79A7",
             "Ganadería"    = "#D55E00",
             "Avícola"      = "#E69F00")

# Teñir cada ícono una sola vez y guardar la versión de color
tenir <- function(entrada, color) {
  salida <- sub("\\.png$", "_okabe.png", entrada)
  image_read(entrada) |>
    image_colorize(opacity = 100, color = color) |>
    image_write(salida, format = "png")
  salida
}
iconos_color <- setNames(mapply(tenir, iconos, colores), names(iconos))

centros_img <- centros |>
  st_drop_geometry() |>
  mutate(icono = unname(iconos_color[tipo]))

# Etiquetas de la leyenda: ícono + nombre
etiquetas <- setNames(
  sprintf("<img src='%s' width='18'/> %s", iconos_color, names(iconos_color)),
  names(iconos_color)
)

mapa <- ggplot() +
  geom_sf(data = comunas, fill = "grey95", colour = "grey55", linewidth = 0.3) +
  geom_sf(data = area, fill = NA, colour = "grey20", linewidth = 0.6, linetype = "solid") +
  geom_sf(data = lagos, fill = col_agua, colour = col_agua, alpha = 0.6) +
  geom_sf(data = rios, colour = col_agua, linewidth = 0.25, alpha = 0.8) +
  # Íconos de los centros en el mapa
  geom_image(data = centros_img,
             aes(x = utm_este, y = utm_norte, image = icono),
             size = 0.03) +
  # Puntos invisibles, solo para generar la leyenda de centros
  geom_point(data = centros_img,
             aes(x = utm_este, y = utm_norte, colour = tipo),
             alpha = 0, size = 0) +
  scale_colour_manual(name = "Centro productivo",
                      values = colores, breaks = names(colores),
                      labels = etiquetas) +
  # Sitios de muestreo
  geom_sf(data = sitios, aes(fill = "Ubicación cámaras trampa"),
          shape = 21, colour = "white", size = 1.8, stroke = 0.3) +
  scale_fill_manual(name = NULL, values = c("Ubicación cámaras trampa" = "#1B1B1B")) +
  guides(colour = guide_legend(order = 1, override.aes = list(alpha = 0, size = 0)),
         fill   = guide_legend(order = 2)) +
  labs(title = "Área de estudio",
       caption = "Proyección UTM huso 19S (EPSG:32719). Fuente de capas base: DGA, chilemapas.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid = element_line(colour = "grey90", linewidth = 0.2),
        legend.position = "bottom",
        legend.box = "vertical",
        legend.text = ggtext::element_markdown(size = 10),
        plot.title = element_text(face = "bold"))

if (requireNamespace("ggspatial", quietly = TRUE)) {
  mapa <- mapa +
    ggspatial::annotation_scale(location = "bl", width_hint = 0.25) +
    ggspatial::annotation_north_arrow(location = "tr", which_north = "true",
                                      style = ggspatial::north_arrow_minimal())
}

dir.create("figures", showWarnings = FALSE)
ggsave("figures/mapa_area_estudio.png", mapa,
       width = 8, height = 6.5, dpi = 300, bg = "white",
       device = ragg::agg_png)
message("Mapa guardado en figures/mapa_area_estudio.png")