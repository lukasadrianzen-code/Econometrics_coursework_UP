# PC2 — Caso de estudio: ¿Ahorran electricidad los artefactos etiquetados?

### Eficiencia energética en los hogares peruanos

**Universidad del Pacífico · Econometría I · Ciclo 2026-II**

> **Nota:** este documento es una versión parafraseada y resumida del enunciado del caso. Conserva su estructura, su contexto y las preguntas, pero no reproduce el texto original, cuyos derechos pertenecen a los docentes del curso. La solución incluida en este repositorio es de elaboración propia. Asimismo, la base de datos de la pc2 no está subida por derechos de autoría de parte de los docentes.

---

## 1. Introducción y contexto

En la economía de la energía se discute mucho la llamada **brecha de eficiencia energética**: los hogares tienden a adoptar equipos eficientes en menor medida de lo que sugeriría un cálculo simple de costo y beneficio, incluso cuando el ahorro esperado en el recibo de luz compensa de sobra el mayor precio del equipo (Allcott y Greenstone, 2012). Los gobiernos han respondido con dos tipos de instrumentos:

1. **Programas subsidiados de reemplazo de electrodomésticos.** La evaluación del caso mexicano encontró ahorros bastante menores a los que preveía el diseño del programa (Davis, Fuchs y Gertler, 2014).
2. **Esquemas de información obligatoria**, que buscan reducir el desconocimiento del consumidor en el momento de la compra. Esta vía es especialmente relevante en economías emergentes, donde el aumento del ingreso acelera la adquisición de bienes que consumen mucha energía (Gertler, Shelef, Wolfram y Fuchs, 2016).

Desde abril de 2018, Perú cuenta con un reglamento técnico de etiquetado de eficiencia energética (D.S. N.° 009-2017-EM). La norma exige una etiqueta con una escala de siete letras, de la A a la G, en nueve familias de equipos: refrigeradoras, lavadoras, secadoras de ropa, calentadores de agua, aire acondicionado, lámparas de uso doméstico, balastos para lámparas fluorescentes, motores eléctricos y calderas. Las clases A, B y C corresponden a los equipos de menor consumo. En julio de 2026, el Ministerio de Energía y Minas presentó un proyecto de decreto que extendería la obligación a televisores, ventiladores y microondas, entre otros equipos de uso masivo. De fondo queda la pregunta de política: ¿el etiquetado realmente se traduce en un menor consumo eléctrico en los hogares?

Este caso propone evaluar esa relación de manera empírica. Se busca estimar cuánto cambia el consumo mensual de electricidad de un hogar cuando una mayor parte de sus artefactos cuenta con etiqueta de eficiencia. La hipótesis central es que, a igual número total de artefactos, los hogares con más equipos etiquetados en las categorías más eficientes consumen menos electricidad.

Para ello se entrega una **base de datos simulada**, construida a partir de la estructura del módulo de Equipamiento del Hogar (módulo 612) de la Encuesta Nacional de Hogares (ENAHO) del INEI, con las siguientes variables:

| Variable | Descripción |
| --- | --- |
| `id_hogar` | Identificador único del hogar |
| `region` | Región natural de la vivienda (Costa, Sierra o Selva) |
| `area` | Área de residencia (urbano o rural). En el registro aparece como texto o como código numérico (1 = urbano, 0 = rural); para estimar, se debe construir la dicotómica `urbano` (1 = urbano, 0 = rural) |
| `miembros` | Número de miembros del hogar |
| `educ_jefe` | Años de educación del jefe del hogar |
| `ingreso` | Ingreso mensual del hogar (soles corrientes) |
| `antiguedad` | Antigüedad de la vivienda (años) |
| `art_total` | Número total de artefactos eléctricos del hogar |
| `art_efic` | Número de artefactos del hogar con etiqueta de eficiencia energética en las categorías A, B o C |
| `kwh` | Consumo mensual de electricidad del hogar (kWh) |

> **Importante:** la base corresponde a un registro administrativo **sin depurar**. Como suele ocurrir en este tipo de fuentes, la no respuesta y los valores no aplicables se registran con códigos convencionales (por ejemplo 98, 99, 9999 y 999999) que no son valores reales de la variable.

### Indicaciones generales

1. El trabajo se desarrolla en **grupos de dos personas**.
2. La entrega es virtual, en un archivo comprimido con la solución del caso, el *do-file* utilizado y la base depurada en formato `.dta`. Hay una penalización de 1 punto por cada minuto de retraso.
3. Extensión máxima de **8 páginas** (más anexos), en Times New Roman 11, interlineado 1.15 y márgenes predeterminados.
4. Aunque el caso se divide en preguntas, la redacción debe parecerse a la de un trabajo de investigación formal: las respuestas se integran a lo largo del texto, sin enumerarlas una por una (se pueden usar secciones para organizar). No se deben pegar resultados de pantalla de Stata; las tablas se construyen con `outreg` o `estout` y con formato profesional.
5. El incumplimiento de estas indicaciones se penaliza. La copia o intento de copia entre grupos anula los trabajos de todos los grupos involucrados.

---

## 2. El caso

Usted es analista de la Dirección General de Eficiencia Energética del Ministerio de Energía y Minas y debe evaluar la relación entre el etiquetado de eficiencia energética y el consumo eléctrico residencial. Con la información descrita y la base de datos entregada, elabore un informe que responda lo siguiente:

**1. [1.00 punto]** Haga una breve revisión de la literatura sobre la relación entre la eficiencia energética de los equipos del hogar y el consumo de energía. Discuta como mínimo **3 artículos académicos** distintos de los citados en este documento, resumiendo sus principales hallazgos, las metodologías empleadas y los mecanismos a través de los cuales opera la relación.

**2. [1.00 punto]** Antes de estimar, depure la base de datos. Identifique los problemas de calidad del archivo y distinga entre los que obligan a eliminar observaciones y los que solo requieren corregir el formato o la codificación de una variable. Incluya en el anexo un **cuadro de flujo muestral** con el número de filas del archivo original, las observaciones eliminadas según cada criterio y el tamaño de la muestra final. Justifique brevemente cada criterio: solo debe eliminarse una observación cuando exista una razón defendible.

**3. [0.50 puntos]** Presente un cuadro de estadísticas descriptivas (número de observaciones, promedio, desviación estándar, mínimo y máximo) de `kwh`, `art_total`, `art_efic`, `miembros`, `ingreso`, `educ_jefe` y `antiguedad`. Comente brevemente el contexto bajo estudio.

A continuación se estiman las siguientes especificaciones, donde el subíndice $h$ identifica al hogar:

```math
\text{kwh}_h = \beta_0 + \beta_1\,\text{art\_efic}_h + u_h \qquad (1)
```

```math
\text{kwh}_h = \beta_0 + \beta_1\,\text{art\_efic}_h + \beta_2\,\text{art\_total}_h + u_h \qquad (2)
```

```math
\text{kwh}_h = \beta_0 + \beta_1\,\text{art\_efic}_h + \beta_2\,\text{art\_total}_h + \mathbf{X}_h'\boldsymbol{\gamma} + u_h \qquad (3)
```

donde $\mathbf{X}_h$ es un vector de características del hogar y de la vivienda que contiene: el logaritmo del ingreso mensual, el número de miembros, la dicotómica `urbano` (1 = urbano, 0 = rural), los años de educación del jefe del hogar y la antigüedad de la vivienda.

**4. [0.75 puntos]** Estime las tres especificaciones y presente los resultados en una sola tabla, siguiendo el formato del Cuadro 1 del anexo. Las tres deben estimarse sobre **la misma muestra depurada**, de modo que los coeficientes sean comparables.

**5. [1.00 punto]** Interprete los coeficientes de la tercera especificación en términos de tamaño, signo y significancia estadística. Preste especial atención al coeficiente de `art_efic` una vez incluido `art_total`: ¿qué comparación entre hogares captura ese coeficiente?

**6. [1.50 puntos]** Compare la estimación de $\beta_1$ en las tres especificaciones. El coeficiente cambia de signo entre la primera y la segunda. Explique formalmente a qué se debe, apoyándose en la expresión del sesgo por omisión de variable relevante. Estime la regresión auxiliar necesaria para descomponer la diferencia y verifique numéricamente que la descomposición reproduce el coeficiente de la especificación corta. ¿Cuál de las dos estimaciones se acerca más al efecto relevante para la política pública, y por qué?

**7. [0.75 puntos]** Verifique el resultado anterior por otra vía. Estime la regresión de `art_efic` sobre todos los demás regresores de la especificación (3), guarde los residuos y estime luego la regresión de `kwh` sobre esos residuos. Compare el coeficiente obtenido con el de `art_efic` en la especificación (3). Explique por qué coinciden y qué revela ese resultado sobre lo que significa «controlar por» una variable en el modelo lineal general.

**8. [1.00 punto]** Considere nuevamente la especificación (3). Condicional al número total de artefactos y a las demás variables incluidas, ¿es válido concluir que `art_efic` cumple el supuesto de media condicional cero? Discuta al menos **dos razones concretas** por las que el supuesto podría fallar en este contexto e indique, para cada una, en qué dirección esperaría que se sesgue la estimación de $\beta_1$. No se pide corregir el problema, sino argumentar sobre su existencia y su signo.

**9. [1.00 punto]** Tomando como base la especificación (3), modifíquela para explorar tres maneras alternativas de medir la presencia de artefactos etiquetados en el hogar: (i) el número de artefactos etiquetados; (ii) una dicotómica que indique si el hogar tiene al menos un artefacto etiquetado; y (iii) el porcentaje de artefactos etiquetados sobre el total de artefactos del hogar. Reporte las tres especificaciones en una sola tabla y determine cuál es la más adecuada para responder la pregunta de política. Sustente su elección: no basta con comparar el ajuste de los modelos.

**10. [1.00 punto]** Se sospecha que el efecto del tamaño del hogar sobre el consumo eléctrico no es constante, sino que cada miembro adicional aporta un incremento cada vez menor. Para evaluarlo:

- **Modelo no restringido:** estime la especificación (3) reemplazando `miembros` por variables dicotómicas por tramos (1, 2, 3, 4, 5 y 6 o más miembros). Construya $D_1, \dots, D_6$, donde $D_k = 1$ si el hogar tiene $k$ miembros ($k = 1, \dots, 5$) y $D_6 = 1$ si tiene 6 o más. Incluya $D_2$ a $D_6$ en la regresión, de modo que los hogares unipersonales ($D_1$) sean la categoría base.
- **Modelo restringido:** estime la especificación (3) con `miembros` acotada en 6 (es decir, asignando el valor 6 a los hogares con más de 6 miembros), de modo que ambos modelos estén anidados.
- Plantee formalmente la hipótesis nula de linealidad en términos de los coeficientes de $D_2$ a $D_6$, calcule **a mano** el estadístico $F$ a partir de las sumas de residuos al cuadrado de ambos modelos y contraste el resultado con el del comando `test` de Stata (use errores estándar convencionales en ambos modelos).
- Concluya si la hipótesis de linealidad es válida y si los incrementos estimados entre tramos consecutivos respaldan la sospecha inicial.

**11. [0.50 puntos]** Con base en el análisis realizado, exponga brevemente sus principales conclusiones. Señale las limitaciones de su análisis y plantee al menos una implicancia de política pública, considerando la ampliación del etiquetado obligatorio actualmente en discusión.

---

## 3. Bibliografía

- Allcott, H., y Greenstone, M. (2012). Is there an energy efficiency gap? *Journal of Economic Perspectives*, 26(1), 3–28.
- Davis, L. W., Fuchs, A., y Gertler, P. (2014). Cash for coolers: Evaluating a large-scale appliance replacement program in Mexico. *American Economic Journal: Economic Policy*, 6(4), 207–238.
- Gertler, P. J., Shelef, O., Wolfram, C. D., y Fuchs, A. (2016). The demand for energy-using assets among the world's rising middle classes. *American Economic Review*, 106(6), 1366–1401.
- Ministerio de Energía y Minas (2017). Reglamento Técnico sobre el Etiquetado de Eficiencia Energética para Equipos Energéticos. Decreto Supremo N.° 009-2017-EM.

---

## 4. Anexos

### Cuadro 1. Formato de tabla de resultados (modelo)

|  | (1) | (2) | (3) |
| --- | :---: | :---: | :---: |
|  | Variable dependiente | Variable dependiente | Variable dependiente |
| Variable explicativa 1 | coef. | coef. | coef. |
|  | (EE) | (EE) | (EE) |
| Variable explicativa 2 |  | coef. | coef. |
|  |  | (EE) | (EE) |
| Variable explicativa 3 |  |  | coef. |
|  |  |  | (EE) |
| N | — | — | — |
| R² | — | — | — |

*Errores estándar entre paréntesis. \*\*\* p<0.01, \*\* p<0.05, \* p<0.1*
