# ==============================================================================
# PC2 - Caso de estudio: Eficiencia energetica y consumo electrico en hogares
# Econometria I - 2026-II
# ------------------------------------------------------------------------------

#instalar los paquetes "modelsummary" y "car"

# install.packages("modelsummary")
# install.packages("car")

library(readxl)
library(dplyr)
library(stringr)
library(haven)
library(modelsummary)
library(car)

# Ajuste esta ruta a donde tenga guardado el archivo
rm(list = ls())
setwd("ruta/a/tu/carpeta")
ruta_datos <- "base_hogares_2026II.xlsx"

# La base (base_hogares_2026II.xlsx) fue provista por el curso y no se puede redistribuir.
# colócala en el directorio de trabajo para correr el script.

datos <- read_excel(ruta_datos)

n0 <- nrow(datos)

# ==============================================================================
# PREGUNTA 2: DEPURACION DE LA BASE DE DATOS
# ==============================================================================

# ---- (A) PROBLEMAS DE FORMATO / CODIFICACION (no eliminan observaciones) ----

# A.1 "region": inconsistencias de mayusculas/minusculas y espacios en blanco
#     (ej. "COSTA", "costa ", "Costa") -> se estandariza a formato Titulo
datos <- datos |>
  mutate(region = str_to_title(str_trim(region)))

# A.2 "area": la variable llega mezclada como texto ("urbano"/"rural", con
#     distintas mayusculas) y como codigo numerico (1 = urbano, 0 = rural).
#     Se estandariza y se construye la dummy "urbano" pedida en el enunciado.
datos <- datos |>
  mutate(
    area_std = str_to_lower(str_trim(as.character(area))),
    urbano = case_when(
      area_std %in% c("1", "urbano") ~ 1,
      area_std %in% c("0", "rural")  ~ 0,
      TRUE ~ NA_real_
    )
  )

# A.3 "ingreso": llega como texto, con separador de miles (coma) y espacios
#     (ej. " 1,419 "). Se limpia y se convierte a numerico.
datos <- datos |>
  mutate(
    ingreso = as.numeric(str_replace_all(str_trim(ingreso), ",", ""))
  )

# A.4 "kwh": un subconjunto de observaciones (154) tiene valores menores a 1
#     (ej. 0.0388), incompatibles con un consumo mensual de electricidad.
#     Al multiplicarlos por 1000 caen exactamente dentro del rango normal de
#     la variable (17 - 249 kWh), lo que indica un error de formato en el
#     punto decimal (no un valor faltante ni un dato imposible de recuperar).
#     Se corrige el formato en vez de eliminar estas observaciones.
datos <- datos |>
  mutate(kwh_original = kwh,
         kwh = ifelse(kwh < 1, kwh * 1000, kwh))

# ---- (B) PROBLEMAS QUE SI OBLIGAN A ELIMINAR OBSERVACIONES ----
# La nota del enunciado advierte que la no respuesta se codifica con valores
# convencionales (98, 99, 9999, 999999) que no son valores reales de la
# variable. Estos codigos, y los hogares duplicados, deben eliminarse porque
# no hay forma defendible de "corregirlos": no representan informacion real.

flujo <- list()
flujo[["Base de datos original"]] <- c(eliminadas = 0, n = nrow(datos))

# B.1 Duplicados: un mismo id_hogar aparece dos veces con datos identicos
#     (tras estandarizar formato). Corresponde al mismo hogar registrado por
#     duplicado -> se elimina la copia adicional, se conserva una sola vez.
n_antes <- nrow(datos)

datos_antes <- datos #usado para testear el código

datos <- datos |> distinct(id_hogar, .keep_all = TRUE)

flujo[["Hogares duplicados"]] <- c(eliminadas = n_antes - nrow(datos), n = nrow(datos))

# B.2 miembros == 99: codigo de no respuesta / no aplicable
n_antes <- nrow(datos)
datos <- datos |> filter(miembros != 99)
flujo[["Codigo de no respuesta en miembros (99)"]] <- c(eliminadas = n_antes - nrow(datos), n = nrow(datos))

# B.3 educ_jefe == 98: codigo de no respuesta / no aplicable
n_antes <- nrow(datos)
datos <- datos |> filter(educ_jefe != 98)
flujo[["Codigo de no respuesta en educ_jefe (98)"]] <- c(eliminadas = n_antes - nrow(datos), n = nrow(datos))

# B.4 ingreso == 999999: codigo de no respuesta / no aplicable
n_antes <- nrow(datos)
datos <- datos |> filter(ingreso != 999999)
flujo[["Codigo de no respuesta en ingreso (999,999)"]] <- c(eliminadas = n_antes - nrow(datos), n = nrow(datos))

# B.5 kwh_original == 9999: codigo de no respuesta / no aplicable
#     (se aplica sobre la variable original, antes de la correccion de
#      formato del paso A.4, para no confundir el codigo de no respuesta
#      con los valores que si eran corregibles)
n_antes <- nrow(datos)
datos <- datos |> filter(kwh_original != 9999)
flujo[["Codigo de no respuesta en kwh (9999)"]] <- c(eliminadas = n_antes - nrow(datos), n = nrow(datos))

# B.6 art_efic > art_total: inconsistencia logica. El numero de artefactos
#     etiquetados no puede exceder el numero total de artefactos del hogar.
#     No es posible determinar de forma defendible cual de las dos variables
#     esta mal registrada, por lo que se elimina la observacion.
n_antes <- nrow(datos)
datos <- datos |> filter(art_efic <= art_total)
flujo[["Inconsistencia logica: art_efic > art_total"]] <- c(eliminadas = n_antes - nrow(datos), n = nrow(datos))

# ---- Cuadro de flujo muestral (para el Anexo) ----
cuadro_flujo <- do.call(rbind, flujo) |> as.data.frame()
cuadro_flujo$criterio <- rownames(cuadro_flujo)
cuadro_flujo <- cuadro_flujo[, c("criterio", "eliminadas", "n")]
rownames(cuadro_flujo) <- NULL
print(cuadro_flujo)

n_final <- nrow(datos)
cat("\nTamano muestral final:", n_final, "de", n0, "observaciones originales\n")

write.csv(cuadro_flujo, "cuadro_flujo_muestral.csv", row.names = FALSE)

# ---- Variables adicionales para la estimacion ----
datos <- datos |>
  mutate(ln_ingreso = log(ingreso))

# ---- Exportar base depurada en formato .dta (para la entrega) ----
write_dta(datos, "base_hogares_depurada.dta")

# ==============================================================================
# PREGUNTA 3 (primera parte): ESTADISTICAS DESCRIPTIVAS
# ==============================================================================

desc <- datos |>
  select(
    `Consumo electrico (kWh)`    = kwh,
    `Total de artefactos`        = art_total,
    `Artefactos etiquetados`     = art_efic,
    `Miembros del hogar`         = miembros,
    `Ingreso`                    = ingreso,
    `Educacion del jefe (anios)` = educ_jefe,
    `Antiguedad de la vivienda`  = antiguedad
  )

datasummary(
  All(desc) ~ N + Mean + SD + Min + Max,
  data   = desc,
  fmt    = 2,
  title  = "Estadisticas descriptivas",
  output = "cuadro_descriptivas.tex"
)


tex_desc <- readLines("cuadro_descriptivas.tex")
tex_desc <- sub("(caption=\\{.*\\},)",
                "\\1\nlabel={tab:descriptivas},",
                tex_desc)
writeLines(tex_desc, "cuadro_descriptivas.tex")

#Checkeo de tabla

sapply(desc, function(x)
  c(N = length(x), Media = mean(x), DE = sd(x), Min = min(x), Max = max(x))) |> t() |> round(2)

# ==============================================================================
# PREGUNTA 3 (segunda parte) y 4: ESTIMACION DE LAS TRES ESPECIFICACIONES
# ==============================================================================

datos <- datos |>
  mutate(ln_ingreso = log(ingreso))

modelo1 <- lm(kwh ~ art_efic, data = datos)
modelo2 <- lm(kwh ~ art_efic + art_total, data = datos)
modelo3 <- lm(kwh ~ art_efic + art_total + ln_ingreso + miembros + urbano +
                educ_jefe + antiguedad, data = datos)

summary(modelo1)
summary(modelo2)
summary(modelo3)

#Checkeo de datos

sapply(list(modelo1, modelo2, modelo3), nobs)   # debería dar 3000 3000 3000
colSums(is.na(datos))                           # todo en 0

#Lista de datos para presentación

modelos <- list("(1)" = modelo1, "(2)" = modelo2, "(3)" = modelo3)

nombres_coef <- c(
  "art_efic"   = "Artefactos etiquetados (art\\_efic)",
  "art_total"  = "Total de artefactos (art\\_total)",
  "ln_ingreso" = "Log(ingreso)",
  "miembros"   = "Miembros del hogar",
  "urbano"     = "Urbano (1 = si)",
  "educ_jefe"  = "Educacion del jefe (anios)",
  "antiguedad" = "Antiguedad de la vivienda",
  "(Intercept)"= "Constante"
)

modelsummary(
  modelos,
  coef_map = nombres_coef,
  stars = c('*' = .1, '**' = .05, '***' = .01),
  gof_map = c("nobs", "r.squared"),
  title = "Determinantes del consumo electrico del hogar (variable dependiente: kwh)",
  output = "cuadro_regresiones.tex"
)

tex_desc <- readLines("cuadro_regresiones.tex")
tex_desc <- sub("(caption=\\{.*\\},)",
                "\\1\nlabel={tab:regresiones},",
                tex_desc)
writeLines(tex_desc, "cuadro_regresiones.tex")

# ==============================================================================
# Fin del script. Archivos generados en el directorio de trabajo:
#   - base_hogares_depurada.dta   (base depurada, para la entrega)
#   - cuadro_flujo_muestral.csv   (insumo para el Anexo)
#   - cuadro_descriptivas.tex     (Pregunta 3, insumo LaTeX)
#   - cuadro_regresiones.tex      (Pregunta 4, insumo LaTeX)
# ==============================================================================


##PREGUNTA 6

# Regresion auxiliar: variable omitida (art_total) sobre la incluida en la corta (art_efic)
aux   <- lm(art_total ~ art_efic, data = datos)
delta <- unname(coef(aux)["art_efic"])

delta

b1_corta <- unname(coef(modelo1)["art_efic"])
b1_larga <- unname(coef(modelo2)["art_efic"])
b2_larga <- unname(coef(modelo2)["art_total"])

sesgo <- b2_larga * delta
c(b1_corta = b1_corta, b1_larga = b1_larga, delta = delta,
  sesgo = sesgo, reconstruido = b1_larga + sesgo)
all.equal(b1_corta, b1_larga + sesgo)      # TRUE



##Pregunta 7

## ==============================================================================
## PREGUNTA 7: VERIFICACION POR FRISCH-WAUGH-LOVELL
## ==============================================================================
## Requiere que ya se haya corrido el script principal hasta el modelo3
## (Pregunta 4), sobre la base "datos" ya depurada (N = 3000).

# Paso 1: regresion auxiliar de art_efic sobre los demas regresores de (3)
aux_efic <- lm(art_efic ~ art_total + ln_ingreso + miembros + urbano +
                 educ_jefe + antiguedad, data = datos)

# Paso 2: residuos de esa regresion (la parte de art_efic que no explican
# los demas regresores de (3))
datos$resid_efic <- resid(aux_efic)

# Paso 3: regresion de kwh sobre esos residuos
modelo_fwl <- lm(kwh ~ resid_efic, data = datos)

# --- Comparacion ---
b1_modelo3 <- unname(coef(modelo3)["art_efic"])
b1_fwl     <- unname(coef(modelo_fwl)["resid_efic"])

se_modelo3 <- summary(modelo3)$coefficients["art_efic", "Std. Error"]
se_fwl_directo <- summary(modelo_fwl)$coefficients["resid_efic", "Std. Error"]

# El error estandar "directo" de la 2a etapa no coincide con el de (3), porque
# usa el sigma^2 de esa regresion simple (mucho mayor R2 residual) en vez del
# sigma^2 de la regresion multiple (3). El error estandar exacto de FWL se
# reconstruye con el sigma^2 de (3) y la SCR de la regresion auxiliar:
SCR_aux    <- sum(resid(aux_efic)^2)
sigma2_m3  <- summary(modelo3)$sigma^2
se_fwl_exacto <- sqrt(sigma2_m3 / SCR_aux)

#como el tamaño de muestra es grande "se deprecia" alguna división en este caso

cat("\n== Verificacion Frisch-Waugh-Lovell ==\n")
cat("beta1 en modelo (3):          ", round(b1_modelo3, 6), "\n")
cat("beta1 via FWL (2 etapas):     ", round(b1_fwl, 6), "\n")
cat("Diferencia:                   ", format(b1_modelo3 - b1_fwl, scientific = TRUE), "\n\n")
cat("se(art_efic) en modelo (3):   ", round(se_modelo3, 6), "\n")
cat("se directo de la 2a etapa:    ", round(se_fwl_directo, 6), " (NO coincide, es esperado)\n")
cat("se exacto reconstruido:       ", round(se_fwl_exacto, 6), " (coincide con el de (3))\n\n")

all.equal(b1_modelo3, b1_fwl)              # TRUE
all.equal(se_modelo3, se_fwl_exacto)       # TRUE

# Chequeo adicional: los residuos de la auxiliar son ortogonales a todos los
# regresores usados en ella (por construccion de MCO)
sapply(list(art_total = datos$art_total, ln_ingreso = datos$ln_ingreso,
            miembros = datos$miembros, urbano = datos$urbano,
            educ_jefe = datos$educ_jefe, antiguedad = datos$antiguedad),
       function(x) cor(x, datos$resid_efic))   # todos ~0

#Se comprueba que los residuos son aproximadente 0. (que sean números pequeños,
# es un tema de métodos numéricos)


## ==============================================================================
## PREGUNTA 9: FORMAS ALTERNATIVAS DE MEDIR LA PRESENCIA DE ARTEFACTOS ETIQUETADOS
## ==============================================================================

datos <- datos |>
  mutate(
    efic_dummy = as.numeric(art_efic >= 1),          # (ii) al menos uno etiquetado
    pct_efic   = 100 * art_efic / art_total           # (iii) % del parque etiquetado
  )

modelo9_num   <- lm(kwh ~ art_efic   + art_total + ln_ingreso + miembros + urbano +
                      educ_jefe + antiguedad, data = datos)
modelo9_dummy <- lm(kwh ~ efic_dummy + art_total + ln_ingreso + miembros + urbano +
                      educ_jefe + antiguedad, data = datos)
modelo9_pct   <- lm(kwh ~ pct_efic   + art_total + ln_ingreso + miembros + urbano +
                      educ_jefe + antiguedad, data = datos)

summary(modelo9_num)
summary(modelo9_dummy)
summary(modelo9_pct)

modelos9 <- list("(i) Numero" = modelo9_num,
                 "(ii) Dummy" = modelo9_dummy,
                 "(iii) Pct"  = modelo9_pct)

nombres_coef9 <- c(
  "art_efic"    = "Artefactos etiquetados (numero)",
  "efic_dummy"  = "Al menos 1 etiquetado (dummy)",
  "pct_efic"    = "Porcentaje de artefactos etiquetados",
  "art_total"   = "Total de artefactos (art\\_total)",
  "ln_ingreso"  = "Log(ingreso)",
  "miembros"    = "Miembros del hogar",
  "urbano"      = "Urbano (1 = si)",
  "educ_jefe"   = "Educacion del jefe (anios)",
  "antiguedad"  = "Antiguedad de la vivienda",
  "(Intercept)" = "Constante"
)

modelsummary(
  modelos9,
  coef_map = nombres_coef9,
  stars = c('*' = .1, '**' = .05, '***' = .01),
  gof_map = c("nobs", "r.squared"),
  title = "Formas alternativas de medir la presencia de artefactos etiquetados",
  output = "cuadro_pregunta9.tex"
)

tex_p9 <- readLines("cuadro_pregunta9.tex")
tex_p9 <- sub("(caption=\\{.*\\},)", "\\1\nlabel={tab:pregunta9},", tex_p9)
tex_p9 <- sub("\\\\begin\\{table\\}", "\\\\begin{table}[H]", tex_p9)
writeLines(tex_p9, "cuadro_pregunta9.tex")


## ==============================================================================
## PREGUNTA 10: NO LINEALIDAD EN "miembros" (dummies de tramos vs. modelo lineal)
## ==============================================================================
## Requiere la base "datos" ya depurada (N = 3000), como en el resto del script.

# ---- Construccion de las dummies D1..D6 ----
datos <- datos |>
  mutate(
    D1 = as.integer(miembros == 1),
    D2 = as.integer(miembros == 2),
    D3 = as.integer(miembros == 3),
    D4 = as.integer(miembros == 4),
    D5 = as.integer(miembros == 5),
    D6 = as.integer(miembros >= 6)
  )

stopifnot(all(datos$D1 + datos$D2 + datos$D3 + datos$D4 + datos$D5 + datos$D6 == 1))

# ---- Modelo NO RESTRINGIDO: (3) con miembros reemplazada por D2..D6 ----
# D1 (hogares unipersonales) es la categoria base y queda fuera de la regresion.
modelo_nr <- lm(kwh ~ art_efic + art_total + ln_ingreso + D2 + D3 + D4 + D5 + D6 +
                  urbano + educ_jefe + antiguedad, data = datos)
summary(modelo_nr)

# ---- Modelo RESTRINGIDO: (3) con miembros truncada en 6 ----
datos <- datos |> mutate(miembros_trunc = pmin(miembros, 6))
modelo_r <- lm(kwh ~ art_efic + art_total + ln_ingreso + miembros_trunc + urbano +
                 educ_jefe + antiguedad, data = datos)
summary(modelo_r)

# ---- F a mano ----
SCR_nr <- sum(resid(modelo_nr)^2)
SCR_r  <- sum(resid(modelo_r)^2)
n      <- nobs(modelo_nr)
k_nr   <- length(coef(modelo_nr))     # incluye constante = 12
q      <- k_nr - length(coef(modelo_r))  # = 4 restricciones

F_manual <- ((SCR_r - SCR_nr) / q) / (SCR_nr / (n - k_nr))
p_manual <- pf(F_manual, df1 = q, df2 = n - k_nr, lower.tail = FALSE)
Fcrit_5  <- qf(0.95, df1 = q, df2 = n - k_nr)

cat("\n== F a mano ==\n")
cat("SCR restringido:     ", round(SCR_r, 3), "\n")
cat("SCR no restringido:  ", round(SCR_nr, 3), "\n")
cat("n =", n, " | k_nr =", k_nr, " | q =", q, " | gl denom =", n - k_nr, "\n")
cat("F =", round(F_manual, 4), " | F critico (5%) =", round(Fcrit_5, 4),
    " | p-value =", format(p_manual, scientific = TRUE), "\n")

# ---- Contraste con el comando test (paquete car::linearHypothesis en R;
#      equivalente al `test` de Stata) sobre el modelo no restringido ----
# H0: los 5 incrementos entre tramos consecutivos son iguales entre si
# (D1 = 0 por ser la base), lo que equivale a Dk = (k-1) * D2 para k = 3..6.

test_F <- linearHypothesis(modelo_nr,
                           c("D3 - 2*D2 = 0",
                             "D4 - 3*D2 = 0",
                             "D5 - 4*D2 = 0",
                             "D6 - 5*D2 = 0"))
print(test_F)

# ---- Incrementos estimados entre tramos consecutivos ----
b <- coef(modelo_nr)
incrementos <- c(
  "D2-D1" = unname(b["D2"]),
  "D3-D2" = unname(b["D3"] - b["D2"]),
  "D4-D3" = unname(b["D4"] - b["D3"]),
  "D5-D4" = unname(b["D5"] - b["D4"]),
  "D6-D5" = unname(b["D6"] - b["D5"])
)
cat("\n== Incrementos entre tramos consecutivos (kWh por miembro adicional) ==\n")
print(round(incrementos, 3))