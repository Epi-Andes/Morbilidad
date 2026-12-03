# Análisis de efectos a corto plazo de la contaminación del aire sobre la morbilidad 

Scripts del componente de morbilidad del Producto 1.3 (Breathe Cities). Estiman la asociación de corto plazo entre PM2.5, PM10, NO2, O3, SO2 y CO y las personas atendidas por causas respiratorias y circulatorias en consulta externa (CE), urgencias (URG) y hospitalización (HOSP), 2010-2023 sin 2020-2021. Son los scripts originales de Astrid Berena Herrera López, con rutas relativas y comentarios.

Cada script ajusta un GLM cuasi-Poisson con rezago distribuido (paquete dlnm) para 6 contaminantes y rezagos acumulados de 0-3, 0-7, 0-15, 0-21 y 0-28 días:

- Modelo 1: contaminante + temperatura + humedad (o precipitación) + día de la semana + spline del tiempo (7 gl/año).
- Modelo 2: contaminante + día de la semana + spline del tiempo (+ precipitación). Es el que se reporta en el informe.

El RR es por incremento de 5 µg/m³ de PM2.5, 15 de PM10, 10 de NO2, 19 de O3, 3,5 de SO2 y 417 de CO.

## Scripts

```
scripts/
├── 1_generales/       modelos por servicio y causa (Tablas 30-33)
├── 2_precipitacion/   respiratorias ajustadas por precipitación (Tablas 37-38)
├── 3_mayores_60/      circulatorias en 60 años y más (Tablas 35-36)
└── 4_graficas/        gráficas exploratorias de doble eje (Figura 22)
```

| Carpeta | Script | Base | Desenlace | Población |
|---|---|---|---|---|
| 1_generales | 01_CE_CIRC.R | all_ce | circulatorias | todas las edades |
| | 02_CE_RESP.R | all_ce | respiratorias | todas las edades |
| | 03_HOSP_CIRC.R | all_hosp | circulatorias | 60 años y más |
| | 04_HOSP_RESP.R | all_hosp | respiratorias | 60 años y más |
| | 05_URG_CIRC.R | all_urg | circulatorias | 60 años y más |
| | 06_URG_RESP.R | all_urg | respiratorias | 60 años y más |
| 2_precipitacion | 07_CE_RESP_PREC.R | all_cepre | respiratorias | todas las edades |
| | 08_HOSP_RESP_PREC.R | all_hosppre | respiratorias | todas las edades |
| | 09_URG_RESP_PREC.R | all_urgpre | respiratorias | todas las edades |
| 3_mayores_60 | 10_CE_CIRC_60.R | all_ce_60SL | circulatorias | 60 años y más |
| | 11_HOSP_CIRC_60.R | all_hosp_60SL | circulatorias | 60 años y más |
| | 12_URG_CIRC_60.R | all_urg_60SL | circulatorias | 60 años y más |
| 4_graficas | 13_graficas_AED.R | cualquiera (se elige al inicio) | | |


## Bases

Todas son series diarias de ciudad (4.382 días) y comparten las mismas variables de exposición y meteorología. Se diferencian en:

| Base | Qué tiene de diferente |
|---|---|
| all_ce | Consulta externa, todas las edades |
| all_cepre | Igual a all_ce, más precipitación y número de estaciones |
| all_ce_60SL | Consulta externa, 60 años y más |
| all_hosp, all_hosp_60SL | Hospitalización, 60 años y más (idénticas) |
| all_hosppre | Hospitalización, todas las edades, más precipitación (sin columnas escaladas) |
| all_urg, all_urg_60SL | Urgencias, 60 años y más (idénticas) |
| all_urgpre | Urgencias, todas las edades, más precipitación y número de estaciones |

Variables que usan los scripts:

| Variable | Descripción |
|---|---|
| Fecha | Día (sin repetidos) |
| anio | Año; define los gl del spline del tiempo |
| tiempo | Días desde 2010-01-01 (+1), conservando el hueco 2020-2021 |
| dia_semana | lun, mar, mié, jue, vie, sáb, dom (referencia: dom) |
| casos_resp, casos_circul | Personas atendidas por día |
| PM25, PM10, NO2, OZONO, SO2, CO | Promedio diario de ciudad (µg/m³) |
| Temperatura, Humedad_Relativa | Promedio diario (°C, %) |
| preci | Precipitación diaria (solo en las bases terminadas en pre) |

## Cómo replicar

1. Instalar R (4.4 o superior) y los paquetes de requirements.txt:

```
Rscript -e 'install.packages(c("dlnm","readxl","openxlsx","dplyr","ggplot2","scales"))'
```

2. Crear la carpeta datos en la raíz del repositorio y copiar allí las bases .xlsx (no se versionan).
3. Desde la raíz, correr cada script, por ejemplo:

```
Rscript scripts/1_generales/02_CE_RESP.R
```

Si los datos están en otra carpeta, cambiar ruta_datos al inicio del script.

Cada script guarda un Excel en la carpeta resultados con las hojas Resumen_general (RR, IC95 % y QAIC por contaminante, rezago y modelo), Resumen_dia_semana y una hoja por contaminante.
