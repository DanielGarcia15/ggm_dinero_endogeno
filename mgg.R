# ==============================================================================
# PROYECTO: Modelos Gráficos Gaussianos - Dinero Endógeno
# AUTOR: Alberto Daniel García Acuña
# DESCRIPCIÓN: Análisis de interdependencia de variables monetarias usando GLASSO
# ==============================================================================

# 1. Cargar librerías necesarias -----------------------------------------------
# Si no las tienes instaladas, descomenta la línea siguiente:
# install.packages(c("readxl", "dplyr", "qgraph", "psych", "huge))
library(huge)
library(readxl)
library(dplyr)
library(qgraph)
library(psych)

# 2. Carga de Datos ------------------------------------------------------------
# Al usar RProject, la ruta parte desde la carpeta raíz
if (file.exists("data/BASE DE DATOS.xlsx")) {
  raw_data <- read_excel("data/BASE DE DATOS.xlsx")
} else {
  stop("El archivo no se encuentra. Asegúrate de abrir el proyecto desde el archivo .Rproj")
}

# 3. Pre-procesamiento ---------------------------------------------------------
# Los GGM requieren datos estacionarios y asumen normalidad multivariada.
# Transformamos niveles a tasas de crecimiento (Diferencias Logarítmicas)
# y tasas a primeras diferencias.

data_clean <- raw_data %>%
  arrange(Periodo) %>% # Asegurar orden temporal
  transmute(
    # Variables de Nivel -> Log-returns (Crecimiento porcentual aprox)
    d_OM    = c(NA, diff(log(OM))),
    d_IGAE  = c(NA, diff(log(IGAE))),
    d_CI    = c(NA, diff(log(CI))),
    d_OM_US = c(NA, diff(log(OM_US))),
    d_INF   = c(NA, diff(log(inpc))),
    d_Fx   = c(NA, diff(log(Fx))),
    #Variables de Tasa -> Primeras diferencias (Cambio en puntos base/tasa)
    d_i     = c(NA, diff(i)),
    d_i_US  = c(NA, diff(i_US))
  ) %>%
  na.omit() # Eliminar la primera fila que queda vacía por la diferenciación

#   3.1 Prueba de Normalidad Multivariada
# El Test de Mardia evalúa la asimetría (skew) y curtosis multivariada.
# plot = TRUE genera automáticamente el gráfico Q-Q.
# Interpretación rápida:
# - Si los p-values (b1p y b2p) son < 0.05, rechazamos normalidad multivariada.
# - En el gráfico: Puntos lejos de la diagonal indican "no normalidad".

mardia_result <- mardia(data_clean, plot = TRUE)
# los datos en diferencias logarítmicas
# no pasan normalidad multivariada
print(mardia_result)

# 4. Transformación Non-paranormal ---------------------------------------------
# Esta función aplica la transformación de rango (marginalmente) para que 
# cada variable siga una normal estándar en el espacio latente.
# data_npn será nuestra base de datos "gaussianizada"
data_npn <- huge.npn(data_clean)

# test de nuevo
mardia_result_new <- mardia(data_npn, plot = TRUE)
print(mardia_result_new)

# 5. Aplicación del Modelo Gráfico Gaussiano (GLASSO) --------------------------
# Usamos EBICglasso para seleccionar el modelo óptimo (la mejor lambda).
# 'gamma = 0.5' es un valor estándar para penalización conservadora.
# 'sampleSize' es vital para el cálculo del EBIC.

# Nota: qgraph tiene una función wrapper "EBICglasso" que facilita esto.

# Nombres amigables para el gráfico
node_labels <- c("OM_Mex",
                 "IGAE",
                 "Crédito\nInterno",
                 "OM_US",
                 "INPC",
                 "Fx",
                 "i_Mex",
                 "i_US")

# Generación del Gráfico
# graph = "glasso" instruye a qgraph a usar el algoritmo graphical lasso
# sampleSize = nrow(data_clean) es necesario para calcular la regularización correcta
# Generar el grafo con los datos transformados
R_matrix_npn <- cor(data_npn)
MGG_Result <- qgraph(
  R_matrix_npn,
  graph = "glasso",
  sampleSize = nrow(data_npn),
  layout = "spring",
  tuning = 0.5,
  theme = "classic",
  vsize = 10,
  label.cex = 1,
  label.scale = FALSE,
  label.font = 1,
  color = "gray",
  borders = FALSE,
  labels = node_labels,
  details = FALSE
)

# 6. Matriz de Precisión y Relaciones Parciales --------------------------------
# Usamos la función getWmat para extraer la matriz de pesos del objeto qgraph
partial_corr_matrix <- getWmat(MGG_Result)

# Matriz de Correlaciones Parciales (Pesos de las aristas)
# Redondeamos a 3 decimales para facilitar la lectura
print(round(partial_corr_matrix, 3))
