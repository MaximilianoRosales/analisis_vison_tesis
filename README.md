# ¿Dónde se encuentra el Visón? Proximidad a centros ganaderos productivos como determinante de la presencia o ausencia de Visón Americano (Neogale vison)

Trabajo final del curso **Visualización de datos medioambientales** (profesora: Sara Acevedo), Magíster en Recursos Naturales, Pontificia Universidad Católica de Chile.

> ⚠️ **Los datos de este repositorio son simulados con ayuda de Claude (Opus 5.5 - Alto).** Todavía no se recogen datos de terreno de la tesis, así que se generó una base "tipo" con la estructura esperada. **No son resultados ecológicos reales**.

## 1. Contexto del estudio

Este proyecto se basa en mi tesis de magíster, que estudia la presencia/ausencia de visón americano (*Neovison vison*) en riberas y su relación con la distancia a centros productivos.

![](figures/iconos/neogale_vison.jpg)

- **Área de estudio:** desde las proximidades del Lago Villarrica hasta la cordillera.
- **Comunas:** Villarrica, Pucón y Curarrehue.
- **Ríos:** Trancura, Liucura, Pucón y sus afluentes, más el Toltén aguas abajo del lago.
- **Métodos de detección:** huellas, fecas, cámaras trampa y avistamiento.
- **Coordenadas:** UTM huso 19S (EPSG:32719).

## 2. Preguntas de investigación e hipótesis

1.  ¿Dónde se encuentra el visón americano en el área de estudio?

2.  ¿Cómo se relaciona la distancia al predio ganadero más cercano con la probabilidad de ocupación del visón americano, una vez considerada la probabilidad de detección de las cámaras trampa?

3.  Si existe una relación, ¿en qué sentido y con qué magnitud?

**Hipótesis:** a menor distancia al predio ganadero más cercano, mayor probabilidad de ocupación del visón americano.

**Análisis:** modelo de ocupación de una temporada con el paquete `unmarked` de R, comparado por AIC con un modelo de ocupación constante, más una regresión logística simple como exploración.

## 3. Estructura del repositorio

```         
.
├── README.md
├── index.qmd                    # documento principal (sitio web con los resultados)
├── references.bib               # bibliografía
├── _quarto.yml                  # configuración del sitio Quarto
├── styles.css                   # estilos del sitio
├── analisis_vison_tesis.Rproj   # proyecto de RStudio
├── renv.lock, renv/             # entorno reproducible de paquetes
├── data/
│   ├── raw/                     # datos de entrada (capas DGA reales; centros y muestreo simulados)
│   │   └── espacial/            # comunas, subsubcuencas, red hídrica, lagos, poblados
│   ├── intermedio/              # productos intermedios (capas base, diseño de muestreo)
│   ├── clean/                   # datos limpios y registro de limpieza
│   ├── simulacion/              # parámetros y estado verdadero de la simulación
│   └── resultados/              # tablas de resultados usadas en el sitio
├── scripts/                     # código R, numerado en el orden de ejecución
│   ├── 00_ ... 11_*.R
│   ├── ejecutar_todo.R
│   └── funciones/               # funciones auxiliares
├── figures/                     # gráficos generados por el código
│   └── iconos/                  # íconos y fotografía usados en las figuras
├── documentos/
│   └── diccionario_datos.csv    # diccionario de datos
├── docs/                        # sitio web renderizado (generado por Quarto)
└── _freeze/                     # caché de Quarto (generado automáticamente)
```

## 4. Diccionario de los datos

| variable | categoria | descripcion | tipo | unidad | nivel |
|:-----------|:-----------|:-----------|:-----------|:-----------|:-----------|
| id_registro | 1\. Identificación y diseño | Identificador único de la fila (sitio × visita × método) | entero | NA | registro |
| id_sitio | 1\. Identificación y diseño | Identificador del sitio de muestreo | texto | NA | sitio |
| id_transecto | 1\. Identificación y diseño | Identificador del transecto de 3 km de ribera asociado al sitio | texto | NA | sitio |
| id_visita | 1\. Identificación y diseño | Identificador de la visita (sitio-visita) | texto | NA | visita |
| n_visita | 1\. Identificación y diseño | Número de visita dentro de la temporada | entero | NA | visita |
| id_camara | 1\. Identificación y diseño | Identificador de la cámara trampa del sitio (solo filas con método camara_trampa) | texto | NA | registro |
| utm_este | 1\. Identificación y diseño | Coordenada Este de la cámara trampa / centro del sitio, en la ribera | numérico | m | sitio |
| utm_norte | 1\. Identificación y diseño | Coordenada Norte de la cámara trampa / centro del sitio, en la ribera | numérico | m | sitio |
| utm_este_ini_transecto | 1\. Identificación y diseño | Coordenada Este del extremo inicial del transecto (sobre el eje del cauce) | numérico | m | sitio |
| utm_norte_ini_transecto | 1\. Identificación y diseño | Coordenada Norte del extremo inicial del transecto | numérico | m | sitio |
| utm_este_fin_transecto | 1\. Identificación y diseño | Coordenada Este del extremo final del transecto | numérico | m | sitio |
| utm_norte_fin_transecto | 1\. Identificación y diseño | Coordenada Norte del extremo final del transecto | numérico | m | sitio |
| rio | 1\. Identificación y diseño | Nombre del cauce donde se ubica el sitio (según red hídrica DGA) | texto | NA | sitio |
| cod_cuenca | 1\. Identificación y diseño | Código DGA de la cuenca | texto | NA | sitio |
| nom_cuenca | 1\. Identificación y diseño | Nombre de la cuenca | texto | NA | sitio |
| cod_subcuenca | 1\. Identificación y diseño | Código DGA de la subcuenca | texto | NA | sitio |
| cod_subsubcuenca | 1\. Identificación y diseño | Código DGA de la subsubcuenca | texto | NA | sitio |
| nom_subsubcuenca | 1\. Identificación y diseño | Nombre DGA de la subsubcuenca | texto | NA | sitio |
| comuna | 1\. Identificación y diseño | Comuna donde se ubica el sitio | categórica | NA | sitio |
| fecha | 1\. Identificación y diseño | Fecha de la visita (en filas de cámara: fecha de revisión de la cámara) | fecha | AAAA-MM-DD | visita |
| hora | 1\. Identificación y diseño | Hora de inicio de la visita | hora | HH:MM | visita |
| observador | 1\. Identificación y diseño | Código del observador responsable de la visita | categórica | NA | visita |
| metodo | 1\. Identificación y diseño | Método de detección del registro | categórica | NA | registro |
| fecha_inicio_camara | 1\. Identificación y diseño | Fecha de inicio del periodo de funcionamiento de la cámara que se revisa en esta visita (solo cámara, visitas 2–4) | fecha | AAAA-MM-DD | registro |
| deteccion | 2\. Variable respuesta | Detección de visón (Neogale vison) con el método y visita del registro; NA en instalación de cámara o falla total | binaria | NA | registro |
| tipo_evidencia | 2\. Variable respuesta | Tipo de evidencia registrada cuando hubo detección | categórica | NA | registro |
| confiabilidad | 2\. Variable respuesta | Confiabilidad de la identificación de la evidencia (baja: posible confusión con otra especie) | categórica ordinal | NA | registro |
| n_evidencias | 2\. Variable respuesta | Número de evidencias independientes (huellas, fecas, eventos fotográficos, avistamientos) | entero | NA | registro |
| longitud_tramo_m | 2\. Variable respuesta | Longitud de ribera efectivamente recorrida (métodos de transecto) | numérico | m | registro |
| horas_busqueda | 2\. Variable respuesta | Horas de búsqueda en el transecto (métodos de transecto) | numérico | h | registro |
| dias_camara | 2\. Variable respuesta | Días efectivos de funcionamiento de la cámara en el periodo (solo cámara) | entero | días | registro |
| estado_camara | 2\. Variable respuesta | Estado de la cámara en la revisión (solo cámara) | categórica | NA | registro |
| motivo_falla_camara | 2\. Variable respuesta | Motivo de la falla de la cámara, si la hubo | texto | NA | registro |
| dist_euc_piscicultura_m | 3\. Distancia a centros productivos | Distancia euclidiana (línea recta) a la piscicultura más cercana | numérico | m | sitio |
| dist_euc_avicola_m | 3\. Distancia a centros productivos | Distancia euclidiana a la granja avícola más cercana | numérico | m | sitio |
| dist_euc_ganaderia_m | 3\. Distancia a centros productivos | Distancia euclidiana al predio ganadero más cercano | numérico | m | sitio |
| dist_euc_centro_m | 3\. Distancia a centros productivos | Distancia euclidiana al centro productivo más cercano de cualquier tipo | numérico | m | sitio |
| dist_rio_piscicultura_m | 3\. Distancia a centros productivos | Distancia a lo largo de la red hídrica hasta el punto del cauce más cercano a la piscicultura más cercana | numérico | m | sitio |
| dist_rio_avicola_m | 3\. Distancia a centros productivos | Distancia a lo largo de la red hídrica hasta el punto del cauce más cercano a la granja avícola más cercana (no incluye el tramo terrestre) | numérico | m | sitio |
| dist_rio_ganaderia_m | 3\. Distancia a centros productivos | Distancia a lo largo de la red hídrica hasta el punto del cauce más cercano al predio ganadero más cercano (no incluye el tramo terrestre) | numérico | m | sitio |
| dist_rio_centro_m | 3\. Distancia a centros productivos | Distancia a lo largo de la red hídrica al centro productivo más cercano de cualquier tipo | numérico | m | sitio |
| tipo_centro_cercano | 3\. Distancia a centros productivos | Tipo del centro productivo más cercano (euclidiana) | categórica | NA | sitio |
| id_centro_cercano | 3\. Distancia a centros productivos | Identificador del centro productivo más cercano (euclidiana); ver data/raw/centros_productivos.csv | texto | NA | sitio |
| n_centros_500m | 3\. Distancia a centros productivos | Número de centros productivos (cualquier tipo) a ≤ 500 m | entero | NA | sitio |
| n_centros_1km | 3\. Distancia a centros productivos | Número de centros productivos (cualquier tipo) a ≤ 1 km | entero | NA | sitio |
| n_centros_3km | 3\. Distancia a centros productivos | Número de centros productivos (cualquier tipo) a ≤ 3 km | entero | NA | sitio |
| dens_centros_3km_km2 | 3\. Distancia a centros productivos | Densidad de centros productivos en el buffer de 3 km (n / 28,27 km²) | numérico | centros/km² | sitio |
| n_pisciculturas_3km | 3\. Distancia a centros productivos | Número de pisciculturas a ≤ 3 km | entero | NA | sitio |
| n_avicolas_3km | 3\. Distancia a centros productivos | Número de granjas avícolas a ≤ 3 km | entero | NA | sitio |
| n_ganaderias_3km | 3\. Distancia a centros productivos | Número de predios ganaderos a ≤ 3 km | entero | NA | sitio |
| prod_piscicultura_cercana_ton | 3\. Distancia a centros productivos | Producción anual de la piscicultura más cercana (euclidiana) | numérico | t/año | sitio |
| cabezas_ganaderia_cercana | 3\. Distancia a centros productivos | Número de cabezas del predio ganadero más cercano (euclidiana) | entero | cabezas | sitio |
| aves_avicola_cercana | 3\. Distancia a centros productivos | Número de aves de la granja avícola más cercana (euclidiana) | entero | aves | sitio |
| cob_veg_riberena_pct | 4\. Sitio y ribera | Cobertura de vegetación ribereña en la franja de ribera del transecto | numérico | \% | sitio |
| ancho_franja_riberena_m | 4\. Sitio y ribera | Ancho medio de la franja de vegetación ribereña | numérico | m | sitio |
| densidad_veg | 4\. Sitio y ribera | Densidad de la vegetación ribereña (categoría visual) | categórica ordinal | NA | sitio |
| cob_dosel_pct | 4\. Sitio y ribera | Cobertura de dosel sobre la ribera (densiómetro) | numérico | \% | sitio |
| tipo_ribera | 4\. Sitio y ribera | Grado de intervención de la ribera | categórica | NA | sitio |
| sustrato_ribera | 4\. Sitio y ribera | Sustrato dominante de la ribera | categórica | NA | sitio |
| pendiente_ribera_grados | 4\. Sitio y ribera | Pendiente media de la ribera | numérico | grados | sitio |
| refugio_troncos | 4\. Sitio y ribera | Presencia de troncos o acumulaciones de madera como refugio | binaria | NA | sitio |
| refugio_rocas | 4\. Sitio y ribera | Presencia de rocas o bolones con cavidades como refugio | binaria | NA | sitio |
| refugio_madrigueras | 4\. Sitio y ribera | Presencia de madrigueras o cavidades en raíces | binaria | NA | sitio |
| orden_strahler | 4\. Sitio y ribera | Orden de Strahler del cauce | entero | NA | sitio |
| ancho_cauce_m | 4\. Sitio y ribera | Ancho mojado medio del cauce | numérico | m | sitio |
| caudal_m3s | 4\. Sitio y ribera | Caudal estimado durante la visita | numérico | m³/s | visita |
| permanencia_agua | 4\. Sitio y ribera | Régimen de permanencia del agua | categórica | NA | sitio |
| pct_bosque_nativo_1km | 5\. Paisaje (buffer 1 km) | Porcentaje de bosque nativo en un buffer de 1 km | numérico | \% | sitio |
| pct_plantacion_1km | 5\. Paisaje (buffer 1 km) | Porcentaje de plantaciones forestales en un buffer de 1 km | numérico | \% | sitio |
| pct_agricola_1km | 5\. Paisaje (buffer 1 km) | Porcentaje de uso agrícola y praderas en un buffer de 1 km | numérico | \% | sitio |
| pct_urbano_1km | 5\. Paisaje (buffer 1 km) | Porcentaje de uso urbano / construido en un buffer de 1 km | numérico | \% | sitio |
| pct_otros_1km | 5\. Paisaje (buffer 1 km) | Porcentaje de otras coberturas (matorral, agua, suelo desnudo) en un buffer de 1 km | numérico | \% | sitio |
| dist_poblado_m | 5\. Paisaje (buffer 1 km) | Distancia euclidiana al poblado de referencia más cercano | numérico | m | sitio |
| poblado_cercano | 5\. Paisaje (buffer 1 km) | Nombre del poblado de referencia más cercano | categórica | NA | sitio |
| dist_camino_m | 5\. Paisaje (buffer 1 km) | Distancia al camino más cercano | numérico | m | sitio |
| dens_caminos_1km | 5\. Paisaje (buffer 1 km) | Densidad de caminos en un buffer de 1 km | numérico | km/km² | sitio |
| altitud_msnm | 5\. Paisaje (buffer 1 km) | Altitud del sitio | numérico | m s.n.m. | sitio |
| conectividad_riberena | 5\. Paisaje (buffer 1 km) | Proporción de ribera con vegetación continua 2 km aguas arriba y abajo (0–1) | numérico | proporción | sitio |
| lluvia_48h_mm | 6\. Covariables de detección | Precipitación acumulada en las 48 h previas a la visita | numérico | mm | visita |
| dias_desde_lluvia | 6\. Covariables de detección | Días desde la última lluvia ≥ 1 mm | entero | días | visita |
| temperatura_c | 6\. Covariables de detección | Temperatura del aire al inicio de la visita | numérico | °C | visita |
| nivel_rio | 6\. Covariables de detección | Nivel del río respecto de su nivel típico en la temporada | categórica ordinal | NA | visita |
| sustrato_busqueda | 6\. Covariables de detección | Sustrato predominante donde se buscaron huellas y fecas (solo métodos huellas y fecas) | categórica | NA | registro |
| experiencia_obs_anios | 6\. Covariables de detección | Años de experiencia del observador en rastreo de mamíferos | numérico | años | visita |
| presencia_nutria | 7\. Otras especies y contexto | Registro de nutria / huillín (Lontra provocax) con el método y visita del registro | binaria | NA | registro |
| presencia_zorro | 7\. Otras especies y contexto | Registro de zorro (Lycalopex spp.) con el método y visita del registro | binaria | NA | registro |
| presencia_perro | 7\. Otras especies y contexto | Registro de perros domésticos en la ribera | binaria | NA | registro |
| presencia_ganado_ribera | 7\. Otras especies y contexto | Registro de ganado (o sus signos) en la ribera | binaria | NA | registro |

## 5. Resultados del estudio

<https://maximilianorosales.github.io/analisis_vison_tesis/>\

## 6. Como reproducir el análisis

**Requisitos**

- R 4.6.1 (la versión con que se creó el entorno de `renv`).

- [Quarto](https://quarto.org/) para generar el sitio web.

- Una sesión de R en UTF-8, para que los nombres con tilde (Pucón, Toltén) se lean bien. En Linux o Mac: `LANG=es_CL.UTF-8`.

**Pasos**

1.  Clona el repositorio y abre `analisis_vison_tesis.Rproj` en RStudio (o abre R en la carpeta del proyecto).

2.  Restaura los paquetes con `renv`:

```         
renv::restore()
```

3.  Ejecuta todo el flujo desde la raíz del proyecto:

```         
Rscript scripts/ejecutar_todo.R
```

## 7. Scripts

| Script | Qué hace | Salida principal | Figura en el sitio |
|:-----------------|:-----------------|:-----------------|:-----------------|
| `00_preparar_capas.R` | Prepara las capas espaciales base | `data/intermedio/capas_base.gpkg` |  |
| `01_simular_centros_productivos.R` | Simula pisciculturas, ganaderías y avícolas | `data/raw/centros_productivos.csv` |  |
| `02_simular_muestreo.R` | Simula el muestreo y "ensucia" la planilla | `data/raw/vison_muestreo_raw.csv`, `data/simulacion/` |  |
| `03_limpiar_datos.R` | Limpia la planilla y arma la tabla analizable | `data/clean/` |  |
| `04_mapa_area_estudio.R` | Mapa del área de estudio | `figures/mapa_area_estudio.png` | 2 |
| `05_resumen_datos.R` | Tablas resumen de la base y de la limpieza | `data/resultados/resumen_*.csv`, `detecciones_metodo.csv` |  |
| `06_deteccion_metodo.R` | Porcentaje de detección por método | `figures/detecciones_metodo.png` | 5 |
| `07_mapa_deteccion.R` | Mapa de detección en cámaras trampa | `figures/mapa_deteccion.png` | 3 |
| `08_modelo_ocupacion.R` | Modelo de ocupación y comparación por AIC | `figures/ocupacion_ganaderia.png`, `data/resultados/modelo_ocupacion_*.csv` | 7 |
| `09_glm.R` | Regresión logística simple | `data/resultados/modelo_ganaderia.csv` |  |
| `10_deteccion_metodo_dist.R` | Detección según distancia a ganadería | `figures/deteccion_distancia_ganaderia.png` | 6 |
| `11_heatmap_metodo_dist.R` | Mapa de calor de historias de detección | `figures/heatmap_deteccion.png` | 4 |
| `ejecutar_todo.R` | Corre los pasos anteriores y renderiza el sitio |  |  |

## 8. Declaración de uso de inteligencia artificial

En este proyecto se usaron modelos de inteligencia artificial de Anthropic (Claude) como apoyo. Soy responsable del contenido del repositorio y del sitio web.

| Modelo | Uso |
|:-----------------------------|:------------------------|
| Claude Opus 5.5 (esfuerzo alto) | Generación de los datos simulados, ya que aún no existen datos de terreno de la tesis. |
| Claude Sonnet 5.5 (esfuerzo medio) | Generación de códigos para análisis estadísticos y figuras. Auditoría del repositorio y del sitio web, con retroalimentación sobre errores, figuras, redacción y reproducibilidad (diciembre de 2026). Cifras del texto calculadas con código inline en `index.qmd`, `scripts/ejecutar_todo.R`. |
