suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
})

dir.create("figures", showWarnings = FALSE)
dir.create("data/resultados", showWarnings = FALSE, recursive = TRUE)

limpio <- read_csv("data/clean/vison_muestreo_limpio.csv", show_col_types = FALSE)
# --- Modelo logístico simple ---------------------------------------------------
camaras <- limpio |>
  filter(metodo == "camara_trampa", !is.na(deteccion)) |>
  group_by(id_sitio) |>
  summarise(deteccion_camara = as.integer(any(deteccion == 1)),
            dist_ganaderia_km = first(dist_euc_ganaderia_m) / 1000,
            .groups = "drop") |>
  filter(!is.na(dist_ganaderia_km))

m <- glm(deteccion_camara ~ dist_ganaderia_km, data = camaras, family = binomial)
coef <- summary(m)$coefficients
ic   <- confint.default(m)

modelo <- tibble(
  termino     = rownames(coef),
  estimador   = coef[, "Estimate"],
  error_est   = coef[, "Std. Error"],
  p_valor     = coef[, "Pr(>|z|)"],
  razon_odds  = exp(coef[, "Estimate"]),
  or_ic_inf   = exp(ic[, 1]),
  or_ic_sup   = exp(ic[, 2]),
  n_sitios    = nrow(camaras)
) |>
  mutate(across(where(is.numeric), \(x) round(x, 3)))

write_csv(modelo, "data/resultados/modelo_ganaderia.csv")
message("Figuras en figures/ y modelo en data/resultados/modelo_ganaderia.csv")
