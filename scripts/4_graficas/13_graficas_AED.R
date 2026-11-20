#########################################################################
# Proyecto Breathe Cities - Producto 1.3, morbilidad
# Gráficas exploratorias de doble eje: contaminante escalado y casos diarios
# Script original: Astrid Berena Herrera López (Graficas AED_29_9_2026 Copiar.R)
#########################################################################

library(readxl); library(ggplot2); library(dplyr); library(scales)

rm(list = ls())

# Rutas y base (ajustar)
ruta_datos      <- "datos"
ruta_resultados <- "resultados/figuras"
base            <- "all_hosppre.xlsx"   # el original usaba all_hospF.xlsx
dir.create(ruta_resultados, showWarnings = FALSE, recursive = TRUE)

all_hospF <- read_excel(file.path(ruta_datos, base))

# Contaminantes escalados (igual que en los modelos)
all_hospF$PM25C  <- all_hospF$PM25  / 5
all_hospF$PM10C  <- all_hospF$PM10  / 15
all_hospF$NO2C   <- all_hospF$NO2   / 10
all_hospF$ozonoC <- all_hospF$OZONO / 19
all_hospF$SO2C   <- all_hospF$SO2   / 3.5
all_hospF$COC    <- all_hospF$CO    / 417

# 1. Asegurar formato de Fecha
all_hospF$Fecha <- as.Date(all_hospF$Fecha)

# 2. Definir los contaminantes centrados que terminan en C
contaminantes_c <- c("PM25C", "PM10C", "NO2C", "ozonoC", "SO2C", "COC")

# ==============================================================================
# FUNCIÓN REUTILIZABLE CON DOBLE EJE Y
# Escalado automático de ejes para visualizar ambas variables juntas
# ==============================================================================

crear_grafico_doble_eje <- function(df, var_contaminante, var_casos, titulo_casos) {
  
  # Calcular factor de escala para alinear ambos ejes Y correctamente
  max_cont <- max(df[[var_contaminante]], na.rm = TRUE)
  max_casos <- max(df[[var_casos]], na.rm = TRUE)
  
  # Evitar división por cero si hay valores faltantes o constantes
  scale_factor <- ifelse(max_cont > 0, max_casos / max_cont, 1)
  
  # Crear gráfica con doble eje Y
  p <- ggplot(df, aes(x = Fecha)) +
    # Línea de contaminante (Eje Y Izquierdo - Rojo)
    geom_line(aes(y = .data[[var_contaminante]], color = "Contaminante Centrado"), linewidth = 0.8) +
    # Línea de casos escalada (Eje Y Derecho - Azul)
    geom_line(aes(y = .data[[var_casos]] / scale_factor, color = "Casos de Salud"), linewidth = 0.8) +
    # Configuración de los ejes Y primario y secundario
    scale_y_continuous(
      name = paste("Concentración:", var_contaminante),
      sec.axis = sec_axis(~ . * scale_factor, name = paste("N° de", titulo_casos))
    ) +
    # Paleta de colores para la leyenda
    scale_color_manual(
      name = "Variable",
      values = c("Contaminante Centrado" = "#d95f02", "Casos de Salud" = "#7570b3")
    ) +
    labs(
      title = paste("Relación entre", var_contaminante, "y", titulo_casos),
      x = "Fecha"
    ) +
    theme_bw() +
    theme(
      legend.position = "top",
      plot.title = element_text(face = "bold", size = 12),
      axis.title.y.left = element_text(color = "#d95f02", face = "bold"),
      axis.title.y.right = element_text(color = "#7570b3", face = "bold")
    )
  
  return(p)
}


# ==============================================================================
# OPCIÓN A: Bucle para generar y guardar las gráficas de CASOS RESPIRATORIOS
# ==============================================================================

for (cont in contaminantes_c) {
  grafico <- crear_grafico_doble_eje(
    df = all_hospF, 
    var_contaminante = cont, 
    var_casos = "casos_resp", 
    titulo_casos = "Casos Respiratorios"
  )
  
  # Guardar en archivo PNG
  nombre_png <- paste0("doble_eje_", cont, "_vs_casos_resp.png")
  ggsave(file.path(ruta_resultados, nombre_png), plot = grafico, width = 10, height = 5, dpi = 300)
}


# ==============================================================================
# OPCIÓN B: Bucle para generar y guardar las gráficas de CASOS CIRCULATORIOS
# ==============================================================================

for (cont in contaminantes_c) {
  grafico <- crear_grafico_doble_eje(
    df = all_hospF, 
    var_contaminante = cont, 
    var_casos = "casos_circul", 
    titulo_casos = "Casos Circulatorios"
  )
  
  # Guardar en archivo PNG
  nombre_png <- paste0("doble_eje_", cont, "_vs_casos_circul.png")
  ggsave(file.path(ruta_resultados, nombre_png), plot = grafico, width = 10, height = 5, dpi = 300)
}


# ==============================================================================
# EJEMPLO DE USO RÁPIDO EN RSTUDIO (Ver directamente en consola/Viewer)
# ==============================================================================

# Ver PM2.5 Centrado vs Casos Respiratorios directamente:
crear_grafico_doble_eje(all_hospF, "PM25C", "casos_resp", "Casos Respiratorios")

# Ver NO2 Centrado vs Casos Circulatorios directamente:
crear_grafico_doble_eje(all_hospF, "NO2C", "casos_circul", "Casos Circulatorios")



