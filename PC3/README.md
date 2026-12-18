# Retornos a la educación y la lotería genética (Perú)

Trabajo del curso Econometría I (Universidad del Pacífico, 2026-II). Estima cuánto aumenta el ingreso laboral por cada año adicional de educación en el Perú. Compara MCO con variables instrumentales y evalúa si un índice poligénico de educación (IPE) es un instrumento creíble. El caso se plantea como una consultoría para PRONABEC, que evalúa ampliar sus becas de educación superior.

## Contexto

- **El problema de MCO.** La regresión clásica de Mincer puede estar sesgada: la habilidad, la motivación y el entorno familiar afectan tanto los años de estudio como el ingreso, y la educación suele medirse con error. Las estimaciones internacionales por MCO rondan 8–9 % por año adicional, pero no está claro cuánto de eso es causal.
- **La lotería genética.** Dentro de una familia, cada hijo hereda al azar variantes genéticas distintas de sus padres, por lo que su predisposición a estudiar varía de forma aleatoria entre hermanos. El IPE resume esa predisposición como un promedio ponderado de cientos de variantes asociadas al logro educativo. Usarlo como instrumento se conoce como aleatorización mendeliana.
- **Riesgos del instrumento.** Efectos dinásticos (el IPE se parece al de los padres), estratificación poblacional, pleiotropía (las variantes podrían afectar el ingreso por otras vías) y menor poder predictivo en poblaciones no europeas, porque los pesos del índice provienen sobre todo de estudios en ascendencia europea.
- **Hipótesis.** Un año adicional de educación tiene un efecto positivo y estadísticamente significativo sobre el ingreso laboral.

## Datos

Cuatro archivos de la Cohorte Peruana de Genética y Desarrollo (CPGD), exportados tal como salen del sistema del estudio. **No se incluyen en este repositorio**: los entregó el curso.

| Archivo | Contenido |
|---|---|
| `participantes.xlsx` | Sexo, fecha y departamento de nacimiento, años de educación de la madre y del padre, quintil de ingreso del hogar a los 12 años |
| `genotipo.csv` | IPE sin estandarizar, cinco componentes principales genéticos, lote de procesamiento y resultado del control de calidad (PASS/FAIL) |
| `educacion.csv` | Nivel educativo máximo (registro administrativo), último año aprobado y años de estudio autorreportados en una encuesta de 2015 |
| `ingresos.xlsx` | Ingreso laboral anual 2021–2025 en soles corrientes e IPC (2021 = 100) |

Códigos de no respuesta: 98 = no responde y 99 = no sabe (educación de los padres); 99 en el último año aprobado y en el autorreporte; en el ingreso, 0 = no trabajó, −999 = no responde y 9 999 999 = no sabe.

## Construcción de la base de análisis

1. Personas nacidas entre 1978 y 1990 (edad calculada a 2025).
2. Solo genotipos que pasan el control de calidad.
3. Años de educación según la regla de la tabla siguiente.
4. Ingreso = promedio de los tres mayores ingresos anuales de 2021–2025, en soles de 2025, usando solo años con ingreso válido y positivo y exigiendo al menos tres de ellos. La variable dependiente es su logaritmo.
5. Solo observaciones con información completa en todas las variables del análisis.
6. IPE estandarizado (media 0, desviación estándar 1) en la muestra final.

**Regla para los años de educación**

| Nivel alcanzado | Años base | Último año válido | Si el último año es 99 (no sabe) |
|---|---|---|---|
| Sin nivel | 0 | – | – |
| Primaria incompleta | 0 | 1–5 | 3 |
| Primaria completa | 6 | – | – |
| Secundaria incompleta | 6 | 1–4 | 8.5 |
| Secundaria completa | 11 | – | – |
| Superior no universitaria incompleta | 11 | 1–2 | 12.5 |
| Superior no universitaria completa | 14 | – | – |
| Superior universitaria incompleta | 11 | 1–4 | 13.5 |
| Superior universitaria completa | 16 | – | – |
| Posgrado | 16 | 1–2 | 17.5 |

En niveles incompletos y posgrado, años = años base + último año aprobado; si ese año cae fuera del rango válido, se reemplaza por el extremo más cercano. En niveles completos no se usa el último año. Si el nivel falta, la educación se trata como valor perdido.

## Especificaciones

$$\ln y_i = \beta_0 + \beta_1\, Educ_i + X_i'\gamma + u_i \quad (1)$$

$$Educ_i = \pi_0 + \pi_1\, IPE_i + X_i'\delta + v_i \quad (2)$$

$$\ln y_i = \beta_0 + \beta_1\, \widehat{Educ}_i + X_i'\gamma + \varepsilon_i \quad (3)$$

donde $y_i$ es el ingreso laboral, $Educ_i$ los años de educación del registro administrativo, $X_i$ los controles y $\widehat{Educ}_i$ la educación predicha por la primera etapa (2).

## Preguntas del caso

### Revisión de literatura y construcción de la muestra

1. **Literatura.** Revisa al menos tres papers distintos a los de la bibliografía base. ¿Por qué es difícil estimar con datos observacionales el efecto causal de la educación sobre el ingreso? ¿Qué ha encontrado la literatura con variables instrumentales y por qué sus estimaciones suelen superar a las de MCO? ¿Qué ventajas y críticas tiene usar información genética como instrumento?
2. **Descriptivas.** Presenta un cuadro con las principales estadísticas descriptivas de la muestra final para las variables del análisis. ¿Cómo es el perfil de la muestra?
3. **Selección.** La base exige que cada persona tenga al menos tres años con ingreso laboral positivo. ¿Por qué este criterio podría introducir sesgo de selección en el retorno a la educación y en qué dirección sesgaría el estimador?

### Retornos a la educación por MCO

Salvo que se indique lo contrario, se usan errores estándar robustos.

4. Estima la ecuación (1) en cuatro especificaciones y preséntalas en una sola tabla: (i) sin controles; (ii) con sexo y edad; (iii) con además una dummy de nacimiento en Lima o Callao y los cinco componentes principales genéticos; (iv) con además la educación de ambos padres y el quintil del hogar a los 12 años. ¿Cómo se interpreta $\beta_1$ en la especificación (iv)? ¿Cambia sustancialmente al incluir los controles? ¿Qué sugiere esto sobre la exogeneidad de la educación?

### Heterocedasticidad y MCG

PRONABEC sospecha que la dispersión de los ingresos varía según el nivel educativo. Se trabaja con la especificación (iv).

5. Aplica las pruebas de Breusch–Pagan y de White. Para cada una, indica la regresión auxiliar, las hipótesis nula y alternativa y el estadístico utilizado. ¿Qué se concluye? ¿Qué variable parece explicar la varianza de los errores?
6. Estima la especificación (iv) por MCG factible: regresa $\ln \hat{u}_i^2$ sobre los regresores de (1), calcula $\hat{h}_i = \exp(\hat{g}_i)$ a partir de los valores ajustados y estima por mínimos cuadrados ponderados con pesos $1/\hat{h}_i$. ¿Cómo se comparan los coeficientes y errores estándar con los de MCO? ¿Qué ganancia se obtiene?

### Variables instrumentales

7. **Autorreporte.** Estima la especificación (iv) usando los años de estudio autorreportados en 2015 en lugar de la educación del registro. Luego estima por MC2E usando el autorreporte como instrumento de la educación del registro, y presenta los tres resultados en una sola tabla. ¿A qué se deben las diferencias entre los coeficientes? ¿Qué supuesto debe cumplirse para que el autorreporte sea un instrumento válido? ¿Corrige el sesgo por heterogeneidad omitida?
8. **IPE y aleatoriedad.** ¿Por qué la segregación mendeliana genera variación aleatoria en el IPE solo condicional al genotipo de los padres, y qué implica esto al comparar personas de distintas familias? Evalúa el balance del IPE: regresa cada variable predeterminada (sexo, edad, nacimiento en Lima o Callao, educación de la madre, educación del padre y quintil del hogar a los 12 años) sobre el IPE estandarizado, primero sin controles y luego controlando por los componentes principales. ¿Está balanceado el IPE? ¿Qué problema revela cada patrón encontrado?
9. **IPE como instrumento.** Estima las ecuaciones (2) y (3) para las cuatro especificaciones de la pregunta 4, reportando el estadístico F del IPE en la primera etapa. Para la especificación (iv), presenta en una sola tabla: (i) MCO, (ii) primera etapa, (iii) forma reducida y (iv) MC2E. ¿Coincide el estimador de MC2E con el cociente entre la forma reducida y la primera etapa? ¿Cómo se interpreta el coeficiente de MC2E y a qué subpoblación corresponde? ¿Por qué cambia según los controles incluidos?
10. **Restricción de exclusión.** ¿Cuáles son las principales amenazas a la restricción de exclusión del IPE? Supón que el IPE tiene un efecto directo $\gamma$ sobre el log del ingreso y reestima (3) por MC2E con $\ln y_i - \gamma\, IPE_i$ como variable dependiente, para una grilla de $\gamma$ entre 0 y 0.08. ¿Desde qué valor de $\gamma$ el MC2E se iguala al de MCO? ¿Desde cuál deja de ser significativo al 5 %? Expresa ambos valores como porcentaje de la forma reducida.

### Recomendaciones de política

11. El director de PRONABEC sostiene que, según los resultados, cada año de educación eleva el ingreso en 12 %, que una carrera universitaria de cinco años lo elevaría en 60 % y que eso justifica plenamente ampliar Beca 18. Evalúa críticamente esta afirmación a la luz de los resultados. Discute al menos tres razones por las que el efecto estimado podría no trasladarse directamente a los becarios del programa y plantea dos recomendaciones de política coherentes con la evidencia y con sus limitaciones.

## Reproducibilidad

- El do-file construye la base desde los archivos originales y corre de principio a fin cambiando solo la ruta de la carpeta de datos.
- Las tablas se generan con `outreg` o `estout`.
- Los datos originales no se distribuyen; deben colocarse en la carpeta de datos.

## Referencias base

- Card, D. (2001). *Estimating the return to schooling: Progress on some persistent econometric problems.* Econometrica, 69(5).
- Mincer, J. (1974). *Schooling, Experience, and Earnings.* NBER.
- Okbay, A. et al. (2022). *Polygenic prediction of educational attainment within and between families from genome-wide association analyses in 3 million individuals.* Nature Genetics, 54.
- Psacharopoulos, G. y Patrinos, H. A. (2018). *Returns to investment in education: A decennial review of the global literature.* Education Economics, 26(5).
- Widding-Havneraas, T. et al. (2026). *Estimating returns to education using the genetic lottery.* PNAS, 123(15).
