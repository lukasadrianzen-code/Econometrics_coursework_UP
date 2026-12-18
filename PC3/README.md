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

## Qué se analiza

1. **Literatura.** Por qué es difícil estimar el efecto causal con datos observacionales, qué ha encontrado la literatura con variables instrumentales y por qué sus estimaciones suelen superar a las de MCO, y qué ventajas y críticas tiene usar genética como instrumento.
2. **Descriptivas.** Cuadro resumen y perfil de la muestra final.
3. **Selección.** Por qué exigir tres años de ingreso positivo puede sesgar la estimación y en qué dirección.
4. **MCO.** Ecuación (1) en cuatro especificaciones: (i) sin controles; (ii) con sexo y edad; (iii) más nacido en Lima/Callao y los cinco componentes principales; (iv) más educación de ambos padres y quintil del hogar a los 12 años. Interpretación de $\beta_1$ y qué revela su estabilidad sobre la exogeneidad de la educación.
5. **Heterocedasticidad.** Pruebas de Breusch–Pagan y White sobre la especificación (iv).
6. **MCG factible.** Regresión de $\ln \hat{u}_i^2$ sobre los regresores, $\hat{h}_i = \exp(\hat{g}_i)$ y mínimos cuadrados ponderados con pesos $1/\hat{h}_i$; comparación con MCO.
7. **Autorreporte.** MCO con la educación autorreportada y MC2E usando el autorreporte como instrumento de la educación del registro. Supuesto de validez y si corrige el sesgo por heterogeneidad omitida.
8. **Aleatoriedad del IPE.** Por qué su variación es aleatoria solo condicional al genotipo de los padres, y pruebas de balance: variables predeterminadas regresadas sobre el IPE, con y sin componentes principales.
9. **IPE como instrumento.** Primera etapa, forma reducida y MC2E con el estadístico F, en las cuatro especificaciones. Verificación de que MC2E es el cociente entre la forma reducida y la primera etapa; interpretación y subpoblación a la que corresponde.
10. **Restricción de exclusión.** Amenazas y análisis de sensibilidad suponiendo un efecto directo $\gamma$ del IPE sobre el ingreso: MC2E con $\ln y_i - \gamma\, IPE_i$ sobre una grilla de $\gamma \in [0, 0.08]$. Valores de $\gamma$ en que MC2E iguala a MCO y deja de ser significativo al 5 %, expresados como porcentaje de la forma reducida.
11. **Política pública.** Evaluación crítica de trasladar un retorno por año de educación a la carrera de un becario (por ejemplo, multiplicarlo por cinco años) y recomendaciones para PRONABEC.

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
