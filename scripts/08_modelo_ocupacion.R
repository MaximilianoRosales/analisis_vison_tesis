# =============================================================================
# 08_modelo_ocupacion.R
# Modelo de ocupación de visón con cámaras trampa (datos SIMULADOS).
#
# Idea: separar dos probabilidades que una detección simple mezcla.
#   psi = probabilidad de que el sitio esté ocupado por visón
#   p   = probabilidad de detectarlo en una visita, SI el sitio está ocupado
# La hipótesis se evalúa sobre psi: ¿disminuye o aumenta con la distancia
# al predio ganadero más cercano?
#
# Entrada : data/clean/vison_muestreo_limpio.csv
# Salidas : figures/ocupacion_ganaderia.png
#           data/resultados/modelo_ocupacion_coef.csv
#           data/resultados/modelo_ocupacion_aic.csv
#
# Requiere: install.packages("unmarked")
# Ejecutar desde la raíz del proyecto:  Rscript scripts/08_modelo_ocupacion.R
# =============================================================================
suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(ggplot2)
  library(unmarked)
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
dir.create("figures", showWarnings = FALSE)
dir.create("data/resultados", showWarnings = FALSE, recursive = TRUE)

limpio <- read_csv("data/clean/vison_muestreo_limpio.csv", show_col_types = FALSE)

# --- 1. Historias de detección: sitios (filas) x visitas (columnas) ---------
# Solo cámaras trampa. La visita de instalación no tiene dato (NA).
cam <- limpio |>
  filter(metodo == "camara_trampa") |>
  select(id_sitio, n_visita, deteccion, dias_camara, dist_euc_ganaderia_m)

hist_det <- cam |>
  select(id_sitio, n_visita, deteccion) |>
  pivot_wider(names_from = n_visita, values_from = deteccion, names_prefix = "v") |>
  arrange(id_sitio)

dias <- cam |>
  select(id_sitio, n_visita, dias_camara) |>
  pivot_wider(names_from = n_visita, values_from = dias_camara, names_prefix = "v") |>
  arrange(id_sitio)

stopifnot(identical(hist_det$id_sitio, dias$id_sitio))

# Quitar visitas sin ningún dato y sitios sin ninguna visita válida
y <- as.matrix(hist_det[, -1])
dias_m <- as.matrix(dias[, -1])
visitas_ok <- colSums(!is.na(y)) > 0
sitios_ok  <- rowSums(!is.na(y)) > 0
y      <- y[sitios_ok, visitas_ok, drop = FALSE]
dias_m <- dias_m[sitios_ok, visitas_ok, drop = FALSE]
ids    <- hist_det$id_sitio[sitios_ok]

# --- 2. Covariables ------------------------------------------------------------
# De sitio (ocupación): distancia a ganadería en km, estandarizada
sitio <- cam |>
  group_by(id_sitio) |>
  summarise(dist_gan_km = first(dist_euc_ganaderia_m) / 1000, .groups = "drop") |>
  filter(id_sitio %in% ids) |>
  arrange(match(id_sitio, ids))

media_d <- mean(sitio$dist_gan_km, na.rm = TRUE)
sd_d    <- sd(sitio$dist_gan_km,   na.rm = TRUE)
sitio$dist_z <- (sitio$dist_gan_km - media_d) / sd_d

# De visita (detección): días de funcionamiento de la cámara, estandarizados
dias_z <- (dias_m - mean(dias_m, na.rm = TRUE)) / sd(dias_m, na.rm = TRUE)

umf <- unmarkedFrameOccu(y = y,
                         siteCovs = data.frame(dist_z = sitio$dist_z),
                         obsCovs  = list(dias_z = dias_z))

# --- 3. Modelos -----------------------------------------------------------------
# Detección: ~ días de cámara. Ocupación: nula vs. distancia a ganadería.
m_nulo <- occu(~ dias_z ~ 1,      data = umf)
m_dist <- occu(~ dias_z ~ dist_z, data = umf)

aic <- fitList("Ocupación constante" = m_nulo,
               "Ocupación ~ distancia a ganadería" = m_dist) |>
  modSel() |>
  (\(x) x@Full)() |>
  as_tibble(rownames = "modelo") |>
  mutate(modelo = if_else(nPars == 3,
                          "Ocupación constante",
                          "Ocupación ~ distancia a ganadería")) |>
  select(modelo, nPars, AIC, delta, AICwt) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))
write_csv(aic, "data/resultados/modelo_ocupacion_aic.csv")

# Coeficientes del modelo con distancia (escala logit)
est <- coef(m_dist)
ee  <- sqrt(diag(vcov(m_dist)))
coefs <- tibble(parametro = names(est),
                estimador = unname(est),
                error_est = unname(ee)) |>
  mutate(z = estimador / error_est,
         p_valor = 2 * pnorm(-abs(z)),
         parametro = recode(parametro,
                            "psi(Int)"    = "Ocupación: intercepto",
                            "psi(dist_z)" = "Ocupación: distancia a ganadería (estandarizada)",
                            "p(Int)"      = "Detección: intercepto",
                            "p(dias_z)"   = "Detección: días de cámara (estandarizados)")) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))
write_csv(coefs, "data/resultados/modelo_ocupacion_coef.csv")

# --- 4. Figura: ocupación predicha según distancia a ganadería ---------------
nd <- tibble(dist_gan_km = seq(min(sitio$dist_gan_km), max(sitio$dist_gan_km),
                               length.out = 100)) |>
  mutate(dist_z = (dist_gan_km - media_d) / sd_d)

pred <- predict(m_dist, type = "state", newdata = nd) |>
  bind_cols(nd)

fig <- ggplot(pred, aes(dist_gan_km, Predicted)) +
  geom_ribbon(aes(ymin = lower, ymax = upper),
              fill = pal[["deteccion"]], alpha = 0.18) +
  geom_line(colour = pal[["deteccion"]], linewidth = 1) +
  # Marcas con la distancia de cada sitio: muestran dónde hay datos
  geom_rug(data = sitio, aes(x = dist_gan_km), inherit.aes = FALSE,
           sides = "b", colour = "grey30", alpha = 0.5) +
  scale_y_continuous(limits = c(0, 1), labels = scales::percent_format(accuracy = 1)) +
  labs(x = "Distancia al predio ganadero más cercano (km)",
       y = "Probabilidad de ocupación (ψ)",
       title = "Ocupación de visón según distancia a ganadería",
       caption = paste0("Línea: ocupación predicha; banda: IC 95 %. ",
                        "Marcas inferiores: sitios de muestreo."))

ggsave("figures/ocupacion_ganaderia.png", fig, width = 7.5, height = 4.5,
       dpi = 300, bg = "white", device = ragg::agg_png)

ggsave("figures/ocupacion_ganaderia.png", fig, width = 7.5, height = 4.5,
       dpi = 300, bg = "white", device = ragg::agg_png)

message("Listo: figures/ocupacion_ganaderia.png y tablas en data/resultados/")
