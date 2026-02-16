# Gaussian Graphical Models for Endogenous Money  
## Interdependencia macrofinanciera México–EE.UU. (2001–2024)

**Metodología principal:** Gaussian Graphical Models (Graphical Lasso con selección vía EBIC)

---

## 1. Motivación

Este proyecto analiza la estructura de interdependencia condicional entre variables monetarias, financieras y reales de México, incorporando variables clave de Estados Unidos.

En lugar de estimar relaciones bivariadas tradicionales, se utiliza un **Modelo Gráfico Gaussiano (GGM)** que permite identificar relaciones de dependencia condicional (correlaciones parciales), es decir, conexiones directas entre variables una vez controladas todas las demás.

---

## 2. Datos

**Periodo:** 2001–2024  
**Frecuencia:** Mensual  

### Variables incluidas

### OM_Mex — Oferta Monetaria de México  
- Fuente: Sistema de Información Económica (SIE), Banco de México.
- Metodología 2018 alineada al *Manual de Estadísticas Monetarias y Financieras* del FMI.

### Crédito Interno (CI)  
- Fuente: SIE – Financiamiento e información financiera de intermediarios financieros.  
- Incluye cartera vigente del sector público y privado.

### IGAE  
- Fuente: Banco de Información Económica (BIE), INEGI.  
- Serie ajustada por estacionalidad.  
- Proxy mensual del PIB.

### INPC  
- Fuente: BIE, INEGI.  
- Índice Nacional de Precios al Consumidor mensual.

### OM_US — Oferta Monetaria de EE.UU.  
- Fuente: FRED (Federal Reserve Bank of St. Louis).  
- Serie semanal promediada a frecuencia mensual.

### i_Mex — Tasa de interés México  
- TIIE 28 días (Banxico).  
- Promedio mensual de datos diarios.

### i_US — Tasa de interés EE.UU.  
- Effective Federal Funds Rate (FRED).  
- Promedio mensual de datos diarios.

### Fx — Tipo de cambio peso–dólar  
- Fuente: Sistema de Información Económica (SIE), Banco de México.
- Promedio mensual de datos diarios.

---

## 3. Preprocesamiento

Los GGM asumen normalidad multivariada.

### Transformaciones aplicadas

- Variables en nivel → Diferencias logarítmicas:

\[
\Delta \log(X_t)
\]

Aproximación a tasas de crecimiento.

- Tasas de interés → Primeras diferencias:

\[
\Delta i_t
\]

Se elimina la primera observación tras la diferenciación.

### Normalidad Multivariada

Se aplica el test de **Mardia**:

- Los datos en diferencias logarítmicas no cumplen normalidad multivariada.
- Se aplica transformación **Nonparanormal (huge.npn)**.
- Tras la transformación, los datos cumplen el supuesto de normalidad multivariada.

---

## 4. Metodología

Se estima un **Gaussian Graphical Model** mediante:

- Matriz de correlaciones de los datos transformados.
- Penalización L1 (Graphical Lasso).
- Selección de hiperparámetro vía **EBICglasso**.
- Parámetro de penalización conservador: γ = 0.5.

El modelo estima la matriz de precisión:

\[
\Theta = \Sigma^{-1}
\]

Una entrada distinta de cero en \(\Theta_{ij}\) implica dependencia condicional entre las variables \(i\) y \(j\).

Las aristas del grafo representan correlaciones parciales.

---

## 5. Resultados Principales

La red estimada muestra:

- Fuerte vínculo entre **i_Mex** y **i_US**.
- Conexión robusta entre **Crédito Interno** y **OM_Mex**.
- Relación significativa entre **Fx** y variables monetarias domésticas.
- Conexión directa entre **OM_US** e **INPC**.
- El **IGAE** presenta menor grado de conectividad directa, sugiriendo que su dinámica está mediada por condiciones financieras.

Estas relaciones representan dependencias condicionales, no causalidad estructural.

---

## 6. Interpretación Económica

El grafo sugiere:

- Evidencia consistente con un sistema monetario endógeno donde el crédito y la oferta monetaria están estrechamente interrelacionados.
- Fuerte transmisión internacional vía tasas de interés.
- El tipo de cambio como nodo de transmisión financiera.
- La política monetaria mexicana condicionada por el entorno externo.

---

## 7. Reproducibilidad

### Paquetes requeridos

```r
install.packages(c("huge", "readxl", "dplyr", "qgraph", "psych"))
```

## 8. Estructura del proyecto

MGG/
│
├── data/
│   └── BASE DE DATOS.xlsx
│
├── mgg.R
├── MGG.Rproj
├── README.md
└── .gitignore
