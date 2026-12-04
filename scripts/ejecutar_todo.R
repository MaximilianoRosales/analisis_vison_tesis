# =============================================================================
# ejecutar_todo.R
# Reproduce el proyecto completo: capas base -> simulación -> limpieza ->
# tablas, modelos y figuras -> sitio web.
#
# Ejecutar desde la raíz del proyecto:
#   Rscript scripts/ejecutar_todo.R                    # todo el flujo
#   Rscript scripts/ejecutar_todo.R --sin-simulacion   # omite 01 y 02 (con datos de terreno)
#   Rscript scripts/ejecutar_todo.R --sin-sitio        # omite el render de Quarto
#
# Ojo: los pasos 01 y 02 reescriben data/raw/centros_productivos.csv y
# data/raw/vison_muestreo_raw.csv. Si ya tienes datos reales en esas rutas,
# usa --sin-simulacion para no pisarlos.
# =============================================================================

args           <- commandArgs(trailingOnly = TRUE)
sin_simulacion <- "--sin-simulacion" %in% args
sin_sitio      <- "--sin-sitio" %in% args

# --- 1. Raíz del proyecto ----------------------------------------------------
if (!file.exists("index.qmd") || !dir.exists("scripts")) {
  stop("Ejecuta este script desde la raíz del proyecto (la carpeta donde está index.qmd).")
}

# --- 2. Codificación ---------------------------------------------------------
if (!isTRUE(l10n_info()[["UTF-8"]])) {
  warning("La sesión de R no está en UTF-8; los nombres con tildes (Pucón, Toltén) ",
          "pueden quedar mal escritos. En Linux/Mac: LANG=es_CL.UTF-8 Rscript scripts/ejecutar_todo.R")
}

# --- 3. Paquetes -------------------------------------------------------------
# Lo ideal es restaurar el entorno completo con renv::restore() antes de correr.
paquetes <- c("dplyr", "tidyr", "readr", "stringr", "stringi", "tidyverse",
              "sf", "units", "igraph",
              "ggplot2", "ggimage", "ggtext", "ggspatial", "patchwork", "scales",
              "magick", "ragg", "unmarked", "knitr", "rmarkdown")
faltan <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltan) > 0) {
  stop("Faltan paquetes: ", paste(faltan, collapse = ", "),
       ".\nEjecuta renv::restore() para instalar el entorno del proyecto.", call. = FALSE)
}

# --- 4. Scripts numerados, en orden ------------------------------------------
pasos <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.[Rr]$", full.names = TRUE))
pasos <- pasos[!grepl("ejecutar_todo", basename(pasos))]          # no llamarse a sí mismo
if (sin_simulacion) {
  pasos <- pasos[!grepl("^0[12]_", basename(pasos))]              # omite 01 y 02
  message("Se omiten los pasos de simulación (01 y 02).")
}

for (p in pasos) {
  message("\n==== ", p, " ====")
  t0 <- Sys.time()
  tryCatch(
    source(p, local = new.env(), encoding = "UTF-8"),
    error = function(e) stop("Falló ", p, ":\n", conditionMessage(e), call. = FALSE)
  )
  message(sprintf("(%.0f s)", as.numeric(difftime(Sys.time(), t0, units = "secs"))))
}

# --- 5. Sitio web ------------------------------------------------------------
if (sin_sitio) {
  message("\nSe omite el render del sitio (--sin-sitio).")
} else if (nzchar(Sys.which("quarto"))) {
  message("\n==== quarto render ====")
  estado <- system2("quarto", "render")
  if (estado != 0) stop("quarto render falló (código ", estado, ").", call. = FALSE)
} else {
  message("\nQuarto no está instalado: se omite el render del sitio.")
}

message("\nListo.")