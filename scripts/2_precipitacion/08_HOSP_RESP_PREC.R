#########################################################################
# Proyecto Breathe Cities - Producto 1.3, morbilidad
# Atenciones por causas respiratorias en hospitalización, todas las edades, con precipitación
# Modelo DLNM cuasi-Poisson, rezagos acumulados 0-3, 0-7, 0-15, 0-21 y 0-28
# Base: all_hosppre.xlsx
# Script original: Astrid Berena Herrera López (Model_DLNM_all_HOSP_RESP_15_10_2026_lag3to28_ALL_FIGURES_centrado_OMS_SINLOCPRECEV.R)
#########################################################################

library(dplyr); library(dlnm); library(readxl); library(splines); library(openxlsx)

rm(list = ls())

# Rutas (ajustar a la carpeta local)
ruta_datos      <- "datos"        # carpeta con las bases .xlsx
ruta_resultados <- "resultados"   # carpeta de salida
dir.create(ruta_resultados, showWarnings = FALSE)

all_hosppre <- read_excel(file.path(ruta_datos, "all_hosppre.xlsx"))
all_hosppre <- all_hosppre %>% arrange(Fecha)

# Numero de anios disponibles, para fijar los gdl de la tendencia temporal

n_anios <- length(unique(all_hosppre$anio))

summary(all_hosppre)

# Escalado de los contaminantes: el RR se interpreta por incremento de
# 5 (PM2.5), 15 (PM10) y 10 (NO2) µg/m³, guías anuales OMS, y por el
# rango intercuartílico de O3 (19), SO2 (3.5) y CO (417).

all_hosppre$PM25C  <- (all_hosppre$PM25  / 5)
all_hosppre$PM10C  <- (all_hosppre$PM10  / 15)
all_hosppre$NO2C   <- (all_hosppre$NO2   / 10)
all_hosppre$ozonoC <- (all_hosppre$OZONO / 19)
all_hosppre$SO2C   <- (all_hosppre$SO2   / 3.5)
all_hosppre$COC    <- (all_hosppre$CO    / 417)

# ========================================================================
# matrices Lag 0-3
# ========================================================================

cb_lag3.PM25 <- crossbasis(all_hosppre$PM25C, lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.PM10 <- crossbasis(all_hosppre$PM10C, lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.SO2  <- crossbasis(all_hosppre$SO2C,  lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.CO   <- crossbasis(all_hosppre$COC,   lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.NO   <- crossbasis(all_hosppre$NO2C,  lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.OZ   <- crossbasis(all_hosppre$ozonoC, lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

#Temperatura (ajuste de corto plazo, lag fijo)

cb_lag3.temp <- crossbasis(all_hosppre$Temperatura, lag = 3,
                           argvar = list(df = 5),

                           arglag = list(fun = "strata", breaks = 1))

#Humedad relativa (no entra en estos modelos; ventana igual a la del bloque, 0-3)

cb_lag3.HR <- crossbasis(all_hosppre$Humedad_Relativa, lag = c(0, 3),
                         argvar = list(fun = "lin"),
                         arglag = list(fun = "strata", breaks = 1))

cb_lag3.PR <- crossbasis(all_hosppre$preci, lag = c(0, 3),
                         argvar = list(fun = "lin"),
                         arglag = list(fun = "strata", breaks = 1))

# ========================================================================
# matrices Lag 0-7
# ========================================================================
cb_lag7.PM25 <- crossbasis(all_hosppre$PM25C, lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.PM10 <- crossbasis(all_hosppre$PM10C, lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.SO2  <- crossbasis(all_hosppre$SO2C,  lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.CO   <- crossbasis(all_hosppre$COC,   lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.NO   <- crossbasis(all_hosppre$NO2C,  lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.OZ   <- crossbasis(all_hosppre$ozonoC, lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

#Temperatura (ajuste de corto plazo, lag fijo)

cb_lag7.temp <- crossbasis(all_hosppre$Temperatura, lag = 3,
                           argvar = list(df = 5),
                           arglag = list(fun = "strata", breaks = 1))

#Humedad relativa (no entra en estos modelos; ventana igual a la del bloque, 0-7)

cb_lag7.HR <- crossbasis(all_hosppre$Humedad_Relativa, lag = c(0, 7),
                         argvar = list(fun = "lin"),
                         arglag = list(fun = "strata", breaks = 1))

cb_lag7.PR <- crossbasis(all_hosppre$preci, lag = c(0, 7),
                         argvar = list(fun = "lin"),
                         arglag = list(fun = "strata", breaks = 1))

# ========================================================================
# matrices Lag 0-15
# ========================================================================

cb_lag15.PM25 <- crossbasis(all_hosppre$PM25C, lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.PM10 <- crossbasis(all_hosppre$PM10C, lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.SO2  <- crossbasis(all_hosppre$SO2C,  lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.CO   <- crossbasis(all_hosppre$COC,   lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.NO   <- crossbasis(all_hosppre$NO2C,  lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.OZ   <- crossbasis(all_hosppre$ozonoC, lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

#Temperatura (ajuste de corto plazo, lag fijo)

cb_lag15.temp <- crossbasis(all_hosppre$Temperatura, lag = 3,
                            argvar = list(df = 5),
                            arglag = list(fun = "strata", breaks = 1))

#Humedad relativa (no entra en estos modelos; ventana igual a la del bloque, 0-15)

cb_lag15.HR <- crossbasis(all_hosppre$Humedad_Relativa, lag = c(0, 15),
                          argvar = list(fun = "lin"),
                          arglag = list(fun = "strata", breaks = 1))

cb_lag15.PR <- crossbasis(all_hosppre$preci, lag = c(0, 15),
                          argvar = list(fun = "lin"),
                          arglag = list(fun = "strata", breaks = 1))

# ========================================================================
# matrices Lag 0-21
# ========================================================================

cb_lag21.PM25 <- crossbasis(all_hosppre$PM25C, lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.PM10 <- crossbasis(all_hosppre$PM10C, lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.SO2  <- crossbasis(all_hosppre$SO2C,  lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.CO   <- crossbasis(all_hosppre$COC,   lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.NO   <- crossbasis(all_hosppre$NO2C,  lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.OZ   <- crossbasis(all_hosppre$ozonoC, lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

#Temperatura (ajuste de corto plazo, lag fijo)

cb_lag21.temp <- crossbasis(all_hosppre$Temperatura, lag = 3,
                            argvar = list(df = 5),
                            arglag = list(fun = "strata", breaks = 1))

#Humedad relativa (no entra en estos modelos; ventana igual a la del bloque, 0-21)

cb_lag21.HR <- crossbasis(all_hosppre$Humedad_Relativa, lag = c(0, 21),
                          argvar = list(fun = "lin"),
                          arglag = list(fun = "strata", breaks = 1))

cb_lag21.PR <- crossbasis(all_hosppre$preci, lag = c(0, 21),
                          argvar = list(fun = "lin"),
                          arglag = list(fun = "strata", breaks = 1))

# ========================================================================
# matrices Lag 0-28
# ========================================================================

cb_lag28.PM25 <- crossbasis(all_hosppre$PM25C, lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.PM10 <- crossbasis(all_hosppre$PM10C, lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.SO2  <- crossbasis(all_hosppre$SO2C,  lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.CO   <- crossbasis(all_hosppre$COC,   lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.NO   <- crossbasis(all_hosppre$NO2C,  lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.OZ   <- crossbasis(all_hosppre$ozonoC, lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

#Temperatura (ajuste de corto plazo, lag fijo)

cb_lag28.temp <- crossbasis(all_hosppre$Temperatura, lag = 3,
                            argvar = list(df = 5),
                            arglag = list(fun = "strata", breaks = 1))

#Humedad relativa (no entra en estos modelos; ventana igual a la del bloque, 0-28)

cb_lag28.HR <- crossbasis(all_hosppre$Humedad_Relativa, lag = c(0, 28),
                          argvar = list(fun = "lin"),
                          arglag = list(fun = "strata", breaks = 1))

cb_lag28.PR <- crossbasis(all_hosppre$preci, lag = c(0, 28),
                          argvar = list(fun = "lin"),
                          arglag = list(fun = "strata", breaks = 1))

# ========================================================================
# MODELOS: un modelo por contaminante y por rezago (Modelo 1 y Modelo 2)
# ========================================================================

# FUNCTION TO COMPUTE THE Q-AIC IN QUASI-POISSON MODELS

fqaic <- function(model) {
  loglik <- sum(dpois(model$y, model$fitted.values, log = TRUE))
  phi <- summary(model)$dispersion
  qaic <- -2 * loglik + 2 * summary(model)$df[3] * phi
  return(qaic)

}

# FUNCTION TO BUILD A RESULTS DATA FRAME (RR, IC 95%) PARA EXPORTAR

fresults <- function(RR, lower, upper) {
  data.frame(RR = as.numeric(RR), IC95_inf = as.numeric(lower),
             IC95_sup = as.numeric(upper), row.names = NULL)

}

# FUNCTION TO EXTRACT RR/IC95% FOR A FACTOR COVARIATE (e.g. dia_semana)

ffactor_results <- function(model, pattern) {
  coefs <- summary(model)$coefficients
  idx <- grep(pattern, rownames(coefs))
  if (length(idx) == 0) {
    return(data.frame(Predictor = character(), RR = numeric(),
                      IC95_inf = numeric(), IC95_sup = numeric()))
  }

  est <- coefs[idx, "Estimate"]; se <- coefs[idx, "Std. Error"]
  data.frame(Predictor = rownames(coefs)[idx], RR = exp(est),
             IC95_inf = exp(est - 1.96 * se), IC95_sup = exp(est + 1.96 * se),
             row.names = NULL)

}

lags_info <- list(
  "0-3"  = list(bylag = 3,  temp = cb_lag3.temp,  HR = cb_lag3.HR, PR = cb_lag3.PR,
                cb = list(PM25 = cb_lag3.PM25,  PM10 = cb_lag3.PM10,
                          SO2  = cb_lag3.SO2,   CO   = cb_lag3.CO,
                          NO2  = cb_lag3.NO,    OZONO = cb_lag3.OZ)),
  "0-7"  = list(bylag = 7,  temp = cb_lag7.temp,  HR = cb_lag7.HR, PR = cb_lag7.PR,
                cb = list(PM25 = cb_lag7.PM25,  PM10 = cb_lag7.PM10,
                          SO2  = cb_lag7.SO2,   CO   = cb_lag7.CO,
                          NO2  = cb_lag7.NO,    OZONO = cb_lag7.OZ)),
  "0-15" = list(bylag = 15, temp = cb_lag15.temp, HR = cb_lag15.HR, PR = cb_lag15.PR,
                cb = list(PM25 = cb_lag15.PM25, PM10 = cb_lag15.PM10,
                          SO2  = cb_lag15.SO2,  CO   = cb_lag15.CO,
                          NO2  = cb_lag15.NO,   OZONO = cb_lag15.OZ)),
  "0-21" = list(bylag = 21, temp = cb_lag21.temp, HR = cb_lag21.HR, PR = cb_lag21.PR,
                cb = list(PM25 = cb_lag21.PM25, PM10 = cb_lag21.PM10,
                          SO2  = cb_lag21.SO2,  CO   = cb_lag21.CO,
                          NO2  = cb_lag21.NO,   OZONO = cb_lag21.OZ)),
  "0-28" = list(bylag = 28, temp = cb_lag28.temp, HR = cb_lag28.HR, PR = cb_lag28.PR,
                cb = list(PM25 = cb_lag28.PM25, PM10 = cb_lag28.PM10,
                          SO2  = cb_lag28.SO2,  CO   = cb_lag28.CO,
                          NO2  = cb_lag28.NO,   OZONO = cb_lag28.OZ))
)

resultados_modelos <- list()   # RR globales de cada contaminante (Modelo 1 y 2)
resultados_dow     <- list()   # RR del dia de la semana
modelos_lista       <- list()  # modelos glm guardados, para graficar despues
combos_fallidos     <- character(0)  # registro de combinaciones poll/lag que fallaron

for (lag_name in names(lags_info)) {
  li <- lags_info[[lag_name]]
  for (poll in names(li$cb)) {
    cb_curr <- li$cb[[poll]]

    resultado_iter <- tryCatch({

      ## Modelo 1: contaminante + temperatura + precipitación + día de la semana + ns(tiempo)
      model1 <- glm(casos_resp ~ cb_curr + li$temp + li$PR + dia_semana
                    + ns(tiempo, n_anios * 7),
                    family = quasipoisson(), all_hosppre)

      red1 <- crossreduce(cb_curr, model1, type = "overall", bylag = 1)
      coef1 <- coef(red1); vcov_1 <- vcov(red1)
      RR1 <- exp(coef1); SE1 <- sqrt(diag(vcov_1))
      tab1 <- fresults(RR1, exp(coef1 - 1.96 * SE1), exp(coef1 + 1.96 * SE1))
      tab1$Contaminante <- poll; tab1$Rezago <- lag_name; tab1$Modelo <- "Modelo1_ajustado"
      tab1$QAIC <- fqaic(model1)

      ## Modelo 2: contaminante + día de la semana + precipitación + ns(tiempo); es el que se reporta en el informe
      model2 <- glm(casos_resp ~ cb_curr + dia_semana +li$PR
                    + ns(tiempo, n_anios * 7),
                    family = quasipoisson(), all_hosppre)
      red2 <- crossreduce(cb_curr, model2, type = "overall", bylag = 1)
      coef2 <- coef(red2); vcov_2 <- vcov(red2)
      RR2 <- exp(coef2); SE2 <- sqrt(diag(vcov_2))
      tab2 <- fresults(RR2, exp(coef2 - 1.96 * SE2), exp(coef2 + 1.96 * SE2))
      tab2$Contaminante <- poll; tab2$Rezago <- lag_name; tab2$Modelo <- "Modelo2_sin_meteo"
      tab2$QAIC <- fqaic(model2)

      ## RR del dia de la semana en cada modelo
      dow1 <- ffactor_results(model1, "dia_semana")
      dow1$Contaminante <- poll; dow1$Rezago <- lag_name; dow1$Modelo <- "Modelo1_ajustado"
      dow2 <- ffactor_results(model2, "dia_semana")
      dow2$Contaminante <- poll; dow2$Rezago <- lag_name; dow2$Modelo <- "Modelo2_sin_meteo"

      list(model1 = model1, model2 = model2, tab1 = tab1, tab2 = tab2,
           dow1 = dow1, dow2 = dow2)

    }, error = function(e) {
      cat("FALLO en", poll, lag_name, "->", conditionMessage(e), "\n")
      combos_fallidos <<- c(combos_fallidos, paste(poll, lag_name))
      NULL
    })

    if (is.null(resultado_iter)) next  # combinacion fallida, se salta

    resultados_modelos[[paste(poll, lag_name, "M1")]] <- resultado_iter$tab1
    resultados_modelos[[paste(poll, lag_name, "M2")]] <- resultado_iter$tab2

    modelos_lista[[paste(poll, lag_name, "M1")]] <- list(model = resultado_iter$model1, cb = cb_curr, bylag = li$bylag)
    modelos_lista[[paste(poll, lag_name, "M2")]] <- list(model = resultado_iter$model2, cb = cb_curr, bylag = li$bylag)

    resultados_dow[[paste(poll, lag_name, "M1")]] <- resultado_iter$dow1
    resultados_dow[[paste(poll, lag_name, "M2")]] <- resultado_iter$dow2
  }

  cat("Listo:", lag_name, "\n")
}

if (length(combos_fallidos) > 0) {
  cat("\nCombinaciones que fallaron y se omitieron:\n")
  print(combos_fallidos)
}

resumen_general <- do.call(rbind, resultados_modelos)
resumen_dow     <- do.call(rbind, resultados_dow)
resumen_general <- resumen_general[, c("Contaminante", "Rezago", "Modelo",
                                       "RR", "IC95_inf", "IC95_sup", "QAIC")]
resumen_dow <- resumen_dow[, c("Contaminante", "Rezago", "Modelo",
                               "Predictor", "RR", "IC95_inf", "IC95_sup")]

# ========================================================================
# Exportar resultados a Excel
# ========================================================================

wb <- createWorkbook()
addWorksheet(wb, "Resumen_general")
writeData(wb, "Resumen_general", resumen_general)
addWorksheet(wb, "Resumen_dia_semana")
writeData(wb, "Resumen_dia_semana", resumen_dow)

# Una hoja por contaminante (todos los rezagos y modelos juntos)
for (poll in unique(resumen_general$Contaminante)) {
  hoja <- paste0("Cont_", poll)
  addWorksheet(wb, hoja)
  writeData(wb, hoja, resumen_general[resumen_general$Contaminante == poll, ])
}

for (hoja in names(wb)) {
  setColWidths(wb, hoja, cols = 1:8, widths = "auto")

}
saveWorkbook(wb, file.path(ruta_resultados, "resultados_DLNM_HOSP_RESP_PREC.xlsx"), overwrite = TRUE)

# ========================================================================
