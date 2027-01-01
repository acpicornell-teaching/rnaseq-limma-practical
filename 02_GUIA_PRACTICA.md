# Práctica guiada: expresión diferencial con limma
## ¿Qué distingue, antes de tratarlos, a los tumores que van a responder a la quimioterapia?

**Antes de empezar:** instala los programas y ejecuta el análisis con [01_INSTALACION.md](01_INSTALACION.md)  
**Datos:** ensayo clínico BrighTNess, cáncer de mama triple negativo (públicos: GEO GSE164458)  
**Duración estimada:** 20 minutos de lectura en casa (Parte 2), la clase (Parte 3) y el reto en casa (Parte 4)  
**Nivel:** Máster en Medicina Traslacional. No hace falta saber programar ni estadística

---

## Tabla de contenidos

1. [De qué va esta práctica](#de-qué-va-esta-práctica)
2. Parte 1. Instalar y ejecutar: está en [01_INSTALACION.md](01_INSTALACION.md)
3. [Parte 2. Cinco ideas antes de mirar los resultados](#parte-2-cinco-ideas-antes-de-mirar-los-resultados)
4. [Parte 3. El análisis, etapa por etapa](#parte-3-el-análisis-etapa-por-etapa) (las 16 preguntas)
5. [Parte 4. El reto](#parte-4-el-reto)
6. [Glosario: las palabras nuevas](#glosario-las-palabras-nuevas)
7. [Entrega y soluciones](#entrega-y-soluciones)

---

# De qué va esta práctica

## El problema

El cáncer de mama **triple negativo** (TNBC, por sus siglas en inglés) es el subtipo de cáncer de mama con menos tratamientos dirigidos. Se trata sobre todo con quimioterapia, y a muchas pacientes se les da **antes** de operar. Es lo que se llama tratamiento *neoadyuvante*.

Meses después llega la cirugía, y el patólogo mira al microscopio lo que queda del tumor:

- En unas pacientes **no queda nada**. Es la *respuesta patológica completa*, **pCR**. Estas pacientes suelen tener mejor pronóstico.
- En otras **todavía queda tumor**. Es la *enfermedad residual*, **RD**.

Hoy, cuando una paciente empieza el tratamiento, nadie sabe decirle en cuál de los dos grupos va a acabar.

## La pregunta

> **Antes de empezar el tratamiento, ¿hay ya algo distinto en los tumores que van a desaparecer?**

## Cómo se puede responder

Los investigadores del ensayo clínico **BrighTNess** hicieron algo sencillo de contar y difícil de hacer:

1. Tomaron una **biopsia** del tumor de cada paciente **antes** de tratarla.
2. Midieron en cada biopsia la actividad de **todos los genes** a la vez, con una técnica llamada RNA-seq.
3. Trataron a las pacientes, las operaron y apuntaron quién había tenido pCR y quién RD.
4. Publicaron los datos para que cualquiera pueda analizarlos.

Tú vas a hacer el paso que falta: **comparar los tumores de los dos grupos** y ver en qué se diferencian. Son 359 pacientes y más de 24.000 genes, así que la comparación la hace el ordenador, con el lenguaje de programación R. El ordenador tarda un minuto. Lo difícil, que es mirar los resultados, dudar de ellos e interpretarlos, lo haces tú.

## El plan: cinco etapas

Un análisis de este tipo se hace siempre en el mismo orden. Cada etapa responde a una pregunta, y no se pasa a la siguiente sin haber respondido a la anterior.

| Etapa | La pregunta que responde | Tus preguntas | Carpeta de resultados |
|:--------------------|:------------------------------------|:------|:----------------------|
| **1. Los datos** | ¿Qué tenemos? | 1 y 2 | `out/1_data` |
| **2. Control de calidad** | ¿Se pueden comparar las pacientes entre sí? | 3 a 5 | `out/2_quality_control` |
| **3. Genes** | ¿Qué genes son distintos entre pCR y RD? | 6 a 11 | `out/3_genes` |
| **4. Rutas** | ¿Qué funciones biológicas son distintas? | 12 a 14 | `out/4_pathways` |
| **5. Conclusión** | ¿Qué significa todo esto, y qué no? | 15 y 16 | (la escribes tú) |

El programa, las carpetas de resultados, esta guía y la clase siguen las mismas cinco etapas. **En clase, cada etapa tiene tres momentos:** el profesor explica la idea, tú miras **tus** resultados y respondes a las preguntas de esa etapa, y se comentan entre todos.

## Cómo usar esta guía

| Parte | Qué es | Cuándo |
|:-----------|:---------------------------------------------|:--------------------|
| **Parte 1** | Instalar los programas y ejecutar el análisis: [01_INSTALACION.md](01_INSTALACION.md) | En casa, **antes** de la clase |
| **Parte 2** | Cinco ideas que necesitas para entender los resultados | En casa, antes de la clase (20 minutos de lectura) |
| **Parte 3** | El análisis, etapa por etapa, con las 16 preguntas | En clase, y se termina en casa |
| **Parte 4** | El reto: cambiar el análisis para responder a una pregunta nueva | En casa, después de la clase |

Al final hay un **glosario** con todas las palabras nuevas. Si algo no funciona, la guía de instalación tiene una sección de [problemas y soluciones](01_INSTALACION.md#problemas-y-soluciones).

> **Qué explica la guía y qué no.** La guía explica qué es cada cosa, por qué se hace y cómo se lee cada figura. No dice lo que se ve en **tus** resultados ni lo que significa: eso es lo que se te pregunta.

---

# Parte 2. Cinco ideas antes de mirar los resultados

No necesitas saber biología molecular, estadística ni programación para seguir esta práctica. Necesitas estas cinco ideas. Léelas con calma: todo lo demás se apoya en ellas.

## Idea 1. Un gen «activo» es un gen del que se hacen copias

Todas las células de una persona tienen los mismos genes. Imagina un **libro de recetas** con unas 20.000 recetas: todas las células tienen el libro completo. Lo que distingue a una neurona de una célula de la mama, o a un tumor de otro, es **qué recetas se están usando y cuánto**.

Para usar un gen, la célula no trabaja con el original (el ADN), sino que hace **copias de trabajo** en otra molécula, el **ARN**. Si de un gen hay muchas copias en ARN, ese gen se está usando mucho: se dice que se *expresa* mucho.

> **Expresión de un gen** = cantidad de copias en ARN de ese gen que hay en la muestra. Mucha expresión: gen muy activo. Expresión cero: gen apagado.

## Idea 2. El RNA-seq cuenta las copias de todos los genes a la vez

El RNA-seq es la técnica que mide la expresión. En pocas palabras:

1. Se extrae todo el ARN de la biopsia.
2. Una máquina (el secuenciador) lo lee en millones de trocitos, llamados *lecturas*.
3. Un ordenador averigua de qué gen viene cada lectura.
4. Se cuentan las lecturas de cada gen. **Más lecturas de un gen significa más expresión de ese gen.**

Estos pasos (control de calidad de las lecturas, alineamiento y cuantificación) son los que se explican en la primera parte de la clase. **En esta práctica ya están hechos:** los autores del estudio los hicieron y publicaron el resultado final, que es una tabla de números. Tú empiezas en el último paso: la estadística.

Un detalle que conviene no olvidar: una biopsia no contiene solo células tumorales. Lleva también células de defensa (linfocitos), grasa, vasos sanguíneos y otras. El RNA-seq mide el ARN de **toda la mezcla**.

## Idea 3. Los datos son una tabla enorme

Todo el estudio cabe en dos tablas. La primera, que en R se llama `expr`, tiene **una fila por gen y una columna por paciente**. Este es un trozo real, con siete genes y seis pacientes:

| Gen | 104006 | 104007 | 104008 | 104010 | 105002 | 105003 |
|:------|------:|------:|------:|------:|------:|------:|
| `ESR1` | 1,38 | 1,91 | 0,97 | 3,10 | 3,25 | 1,49 |
| `PGR` | 0,57 | 0,99 | 0,23 | 0,62 | 2,07 | 0,80 |
| `ERBB2` | 5,11 | 3,69 | 4,15 | 5,00 | 4,28 | 4,06 |
| `MKI67` | 3,86 | 3,28 | 5,70 | 2,92 | 3,61 | 3,81 |
| `GZMB` | 4,03 | 1,69 | 3,41 | 0,44 | 1,49 | 1,05 |
| `ACTB` | 9,65 | 8,94 | 9,49 | 9,29 | 9,59 | 9,57 |
| `INS` | 0,00 | 0,00 | 0,00 | 0,00 | 0,15 | 0,00 |

Cada número es la expresión de un gen en el tumor de una paciente. Cuanto más alto, más activo está el gen. La tabla completa tiene 24.613 filas y 359 columnas: casi **nueve millones de números**. Por eso hace falta un ordenador.

Aunque todavía no sepas nada de estos genes, la tabla ya cuenta cosas:

- `ACTB` (actina, parte del «esqueleto» de la célula) está alto en todas las pacientes: todas las células lo necesitan.
- `INS` (insulina) vale cero o casi cero: es una receta que solo se usa en el páncreas. En la mama está apagada.
- `ESR1` y `PGR` son los receptores de estrógenos y de progesterona. Están bajos: junto con `ERBB2` (HER2), que no está aumentado, son los tres marcadores que dan nombre al cáncer *triple negativo*.
- `GZMB` cambia mucho de una paciente a otra. Los genes que cambian entre pacientes son los interesantes.

La segunda tabla, `samples`, dice lo que se sabe de cada paciente. Tiene **una fila por paciente**:

| patient | arm | response |
|:------|:---|:-----|
| 104006 | B | pCR |
| 104007 | A | RD |
| 104008 | A | pCR |
| ... | ... | ... |

`arm` es el *brazo* del ensayo, es decir, el tratamiento que le tocó a la paciente (se explica en la etapa 1). `response` es lo que pasó después: pCR o RD.

> **Todo el análisis consiste en cruzar estas dos tablas:** para cada gen (cada fila de `expr`), comparar los valores de las pacientes con pCR con los de las pacientes con RD (según `samples`).

## Idea 4. La escala log2: sumar 1 es multiplicar por 2

Los valores de la tabla no son el número de copias tal cual. Están en **escala logarítmica en base 2** (log2). No hace falta saber matemáticas para leerla, solo recordar una regla:

> **Una unidad más significa el doble.**

| Diferencia en log2 | Significa | |
|:------------------|:-----------------|:----------------------------|
| 0 | × 1 | igual |
| 0,26 | × 1,2 | un 20 % más |
| 0,58 | × 1,5 | un 50 % más |
| 1 | × 2 | el doble |
| 2 | × 4 | cuatro veces más |
| 3 | × 8 | ocho veces más |
| −1 | × 0,5 | la mitad |

Para pasar de una diferencia en log2 a «veces» se calcula 2 elevado a esa diferencia. En R se escribe así: `2^0.58` da 1,5.

Ejemplo con la tabla de arriba: `ACTB` vale unos 9,5 y `ESR1` unos 1,5. La diferencia es 8, y 2 elevado a 8 es 256. En estos tumores hay unas 256 veces más copias de `ACTB` que de `ESR1`.

**¿Por qué se usa esta escala?** Porque la expresión va desde cero hasta decenas de miles de copias. En escala normal, los pocos genes gigantes no dejarían ver nada más. En log2, pasar de 10 a 20 copias y pasar de 1.000 a 2.000 es el mismo salto: una unidad. Lo que importa es la proporción.

En los resultados verás la palabra **logFC** (*log2 fold change*). Es la diferencia entre la expresión media de un gen en las pacientes con pCR y en las pacientes con RD, en log2. Un logFC de 1 significa el doble en pCR. Un logFC de −1, la mitad.

## Idea 5. R y RStudio en diez minutos

**R** es un programa que hace cálculos con tablas. **RStudio** es la ventana desde la que se usa. Para esta práctica basta con saber esto:

| Panel de RStudio | Para qué sirve |
|:----------------------|:------------------------------------------------------|
| Arriba a la izquierda | El **script**: la lista de órdenes, como una receta. Se ejecuta de arriba abajo |
| Abajo a la izquierda (*Console*) | Donde R responde. También puedes escribir tú una orden después del símbolo `>` y pulsar Intro |
| Arriba a la derecha (*Environment*) | Las tablas que R tiene en memoria en este momento |
| Abajo a la derecha (*Files*) | Los ficheros del proyecto |

### Mirar una tabla sin escribir nada

Cuando el análisis termina, en el panel **Environment** aparecen las tablas principales:

| Tabla | Qué es |
|:-----------------|:--------------------------------------------------------|
| `samples` | Las pacientes: una fila por paciente, con su brazo y su respuesta |
| `expr` | Los datos: una fila por gen, una columna por paciente |
| `expr_filtered` | Lo mismo, sin los genes apagados (etapa 2) |
| `top` | El resultado de la etapa 3: una fila por gen, los más convincentes primero |
| `top_treat` | Lo mismo con la prueba más exigente (etapa 3) |
| `hallmark_camera`, `hallmark_fgsea` | Resultados de la etapa 4 con la colección Hallmark, con dos métodos |
| `reactome_camera`, `reactome_fgsea` | Resultados de la etapa 4 con la colección Reactome, con dos métodos |

**Pulsa el nombre de una tabla** y se abre como una hoja de cálculo. Pulsando el título de una columna, la tabla se ordena por esa columna. Arriba a la derecha de la tabla hay una casilla para buscar, por ejemplo, un gen.

Si las tablas no aparecen, es que has cerrado RStudio después de ejecutar el análisis: pulsa **Source** en `START_HERE.R` otra vez.

### Preguntar a R desde la Console

Escribe la orden después del símbolo `>` y pulsa Intro. Lo que va detrás de `#` es un comentario para ti; no hace falta escribirlo.

```r
nrow(samples)                  # cuántas filas tiene la tabla (cuántas pacientes)
head(samples)                  # las primeras filas
table(samples$arm)             # cuántas pacientes hay en cada brazo
samples[samples$arm == "B", ]  # solo las filas que cumplen una condición
expr["ACTB", 1:5]              # un gen, en las cinco primeras pacientes
top["GZMB", ]                  # el resultado de un gen
sum(top$logFC > 0)             # cuántas filas cumplen una condición
2^0.58                         # de log2 a «veces»
```

Con estas piezas se construye casi todo:

- `tabla$columna` elige una columna.
- `tabla[filas, columnas]` elige filas y columnas. Si dejas vacío un lado de la coma, se toman todas.
- Las condiciones se escriben con `==` (igual), `!=` (distinto), `<`, `>`, y se combinan con `&` (y) y con `|` (o).
- `sum(condición)` cuenta cuántas veces se cumple una condición.
- `abs(x)` quita el signo: sirve para pedir «cambios grandes, hacia arriba o hacia abajo».
- `?nrow` abre la ayuda de una orden.

> **No puedes romper nada.** Lo que escribes en la Console no cambia los datos ni los ficheros. Si algo se lía, pulsa **Source** en `START_HERE.R` y todo vuelve a estar como al principio.

### Cambiar el análisis

El análisis está en el fichero `scripts/01_analysis.R` (pestaña **Files**, carpeta `scripts`). Ábrelo y léelo, aunque no entiendas cada línea: está dividido en las mismas etapas que esta guía, y las líneas que empiezan por `##` son explicaciones.

Para cambiar algo: modifica el fichero, guárdalo (Ctrl + S, o Comando + S en Mac) y pulsa **Source** en `START_HERE.R`. Si te equivocas, deshaz con Ctrl + Z. Y si no hay manera de arreglarlo, vuelve a descomprimir el ZIP: tendrás el original.

# Parte 3. El análisis, etapa por etapa

Cada etapa tiene la misma estructura: **qué hacemos y por qué**, **cómo se leen las figuras**, **dónde están tus resultados** y **las preguntas**.

> **Qué hay que entregar:** un documento con las respuestas a las 16 preguntas, y el reto de la Parte 4.

- Responde en **2 a 5 frases**, con tus propias palabras, salvo que la pregunta diga otra cosa.
- **Apoya cada afirmación** en un número, una figura o un gen de **tus** resultados. «Los grupos son diferentes» no es una respuesta.
- Cuando digas algo de biología que no esté en los resultados, **cita de dónde lo sacas**.
- Si usas un asistente de IA, di para qué. Tienes que poder explicar y defender cada respuesta y cada línea de código.

Muchos de los números que necesitas aparecen en la Console mientras se ejecuta el análisis, debajo del título de cada etapa (`STAGE 1`, `STAGE 2`...). Sube por la Console para encontrarlos.

## Etapa 1. Los datos

*¿Qué tenemos? (Preguntas 1 y 2)*

### Qué hacemos y por qué

Antes de calcular nada hay que saber qué se tiene delante: quiénes son las pacientes, qué se les hizo, qué se midió y cuántas hay en cada grupo. Parece un trámite, pero la mayoría de los errores graves de un análisis nacen aquí, por no haber entendido los datos.

### El estudio en pocas líneas

- **Quiénes:** 359 pacientes con cáncer de mama triple negativo del ensayo clínico internacional **BrighTNess**, en el que participaron 145 hospitales de 15 países. Los datos son públicos: están en el repositorio GEO con el código [GSE164458](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE164458). Los artículos del estudio están citados en [data/README.md](data/README.md).
- **Qué se midió:** el ARN de una biopsia tomada **antes** del tratamiento (RNA-seq). Para cada uno de 24.613 genes hay un valor de expresión, ya normalizado y en escala log2 (ideas 3 y 4).
- **Dos grupos**, según lo que encontró el patólogo en la cirugía, después del tratamiento:
    - **pCR** (196 pacientes): *respuesta patológica completa*, no queda tumor invasivo en la mama ni en los ganglios.
    - **RD** (163 pacientes): *enfermedad residual*, queda algo de tumor.
- **Dos brazos de tratamiento.** En un ensayo clínico, un *brazo* es cada uno de los grupos de tratamiento, y a cada paciente le toca uno por sorteo:
    - **Brazo A** (237 pacientes): paclitaxel + carboplatino + veliparib.
    - **Brazo B** (122 pacientes): paclitaxel + carboplatino.
    - Después, todas recibieron además doxorrubicina y ciclofosfamida.
- **Los fármacos, en una línea:** paclitaxel, doxorrubicina y ciclofosfamida son quimioterapia clásica. El carboplatino es un derivado del platino que daña el ADN. El veliparib dificulta que la célula repare ese daño.

El ensayo tenía un tercer brazo, el C, sin carboplatino. Aquí no se usa: es el reto de la Parte 4.

En todas las figuras los colores de los grupos son los mismos: **naranja, RD; azul, pCR**.

### Tus resultados

| Dónde | Qué hay |
|:--------------------------|:-----------------------------------------------------|
| Console, bloque `STAGE 1` | Número de genes y de pacientes, las primeras pacientes, un trozo de la tabla de datos y cuántas pacientes hay en cada brazo y grupo |
| `out/1_data/patients.txt` | La lista completa de pacientes |
| Tablas `samples` y `expr` | Lo mismo, para mirar en RStudio (idea 5) |

**Pregunta 1.** ¿Por qué se tomó la biopsia *antes* del tratamiento? ¿Qué ya no podrías estudiar si se hubiera tomado en la cirugía?

**Pregunta 2.** Calcula el porcentaje de pCR en cada brazo. Después busca en `scripts/01_analysis.R` la línea que tiene en cuenta el brazo (pista: está en la etapa 3; puedes buscar la palabra `arm` con Ctrl + F, o Comando + F en Mac). ¿Qué error podríamos cometer sin ella si los brazos *no* estuvieran equilibrados?

## Etapa 2. Control de calidad

*¿Se pueden comparar las pacientes entre sí? (Preguntas 3 a 5)*

### Qué hacemos y por qué

Las 359 biopsias se tomaron en hospitales distintos, en días distintos y por personas distintas. Si una muestra se estropeó por el camino (poco ARN, ARN degradado), su tumor parecerá diferente de los demás **por un motivo técnico**, no biológico.

Es como comparar la fiebre de dos grupos de personas: antes de comparar, hay que comprobar que todos los termómetros funcionan. Si no, podrías acabar estudiando los termómetros.

En esta etapa **todavía no se compara pCR con RD**. Solo se comprueba que las medidas son comparables, en tres pasos:

1. **Cada paciente por separado.** ¿Se detecta un número parecido de genes en todas? ¿Se reparten los valores de forma parecida? (Figuras 1, 2 y 3.)
2. **El filtro.** Se quitan los genes que están apagados en casi todas las pacientes, como `INS` en la idea 3. Un gen que nadie expresa no puede distinguir a unas pacientes de otras, y solo añade ruido. (Figura 2.)
3. **Todas las pacientes a la vez.** ¿Hay alguna que no se parezca a ninguna otra? ¿Forman grupos? (Figuras 4, 5 y 6.)

### Cómo leer las figuras

**La curva de densidad (figura 2).** Hay una curva por paciente. El eje horizontal es el nivel de expresión, de apagado (izquierda) a muy activo (derecha). La altura de la curva dice **cuántos genes** de esa paciente tienen ese nivel. Una montaña pegada al cero significa «muchos genes apagados». Si las muestras son comparables, las curvas de todas las pacientes se parecen.

**El diagrama de cajas (figura 3).** Resume muchos valores en un dibujo. En la figura 3 hay una caja por paciente, hecha con todos sus genes.

![Esquema A. Cómo se lee un diagrama de cajas (datos inventados)](docs/images/concept-boxplot.png)

**Esquema A.** Cómo se lee un diagrama de cajas (datos inventados). Volverás a encontrarlo en la etapa 3, comparando dos grupos.

**Los mapas de pacientes (figuras 4 y 5).** Cada paciente es un punto. El ordenador coloca los puntos de modo que **dos tumores con una expresión parecida queden cerca**, y dos muy distintos, lejos. Es como dibujar un mapa de ciudades sabiendo solo las distancias entre ellas. Los ejes no tienen un significado directo; el número entre paréntesis dice qué parte de todas las diferencias entre pacientes cabe en ese eje. MDS y PCA son dos métodos distintos de dibujar el mismo mapa: si cuentan la misma historia, mejor.

![Esquema B. Tres cosas que se podrían ver en un mapa de pacientes (datos inventados)](docs/images/concept-map.png)

**Esquema B.** Tres cosas que se podrían ver en un mapa de pacientes (datos inventados). Cada una significa algo distinto. ¿A cuál se parece el tuyo?

**El mapa de correlaciones (figura 6).** Es una cuadrícula con las pacientes en las filas y, otra vez, en las columnas. Cada casilla compara dos pacientes: **rojo** si sus tumores se parecen mucho, **azul** si se parecen menos. La diagonal es roja porque cada paciente es idéntica a sí misma. El ordenador coloca juntas a las pacientes parecidas (los «árboles» de los bordes muestran ese agrupamiento). Las dos barras de arriba indican el brazo y la respuesta de cada paciente. Una paciente rara se ve como una línea azul que cruza toda la figura.

### Tus resultados

| Figura, en `out/2_quality_control` | Qué es |
|:----------------------|:------------------------------------------------|
| `1_detected_genes.png` | Una barra por paciente, ordenadas: el número de genes con un valor mayor que 1 |
| `2_density.png` | Una curva por paciente. Izquierda, todos los genes; derecha, después del filtro |
| `3_expression_boxplot.png` | Una caja estrecha por paciente, con todos sus genes. Marcas negras: medianas |
| `4_MDS.png`, `5_PCA.png` | Dos mapas de las pacientes, calculados con dos métodos distintos |
| `6_correlation.png` | Cada casilla compara dos pacientes: rojo, muy parecidas; azul, menos parecidas |

En la Console, bloque `STAGE 2`: cuántos genes pasan el filtro, cuántos genes se detectan por paciente y la correlación entre pacientes.

**Pregunta 3.** ¿Se pueden comparar estas pacientes entre sí? Usa las tres primeras figuras. En la figura de densidad, ¿qué elimina el filtro? ¿Tienen todas las pacientes la misma curva?

**Pregunta 4.** ¿Forman los tumores pCR y RD grupos separados en el MDS y en el PCA? ¿Qué te dice eso sobre el TNBC, y sobre lo grandes que van a ser las diferencias entre los grupos?

**Pregunta 5.** La paciente 867002 es la que menos se parece al resto. ¿La eliminarías? Decide, justifica tu decisión y **repite el análisis sin esta paciente** para ver qué cambia. (Entrega la línea de código que has añadido.)

> **Ayuda para la pregunta 5.** En `scripts/01_analysis.R`, al final de la etapa 1, un comentario indica el sitio donde hay que quitar a una paciente. Tiene que desaparecer de las **dos** tablas: de las filas de `samples` y de las columnas de `expr`. Las piezas que necesitas están en la idea 5: una condición con `!=` y los corchetes `[filas, columnas]`. Comprueba el resultado con `nrow(samples)` y `ncol(expr)`: los dos números tienen que coincidir. Cuando termines, deshaz el cambio para seguir con las 359 pacientes.

## Etapa 3. Genes

*¿Qué genes son distintos entre pCR y RD? (Preguntas 6 a 11)*

### Qué hacemos y por qué

Ahora sí se comparan los dos grupos. La idea es sencilla: **para cada gen, se compara su expresión media en las pacientes con pCR con su expresión media en las pacientes con RD.** Y se repite para todos los genes que pasaron el filtro: más de 15.000 comparaciones.

Para entender los resultados hacen falta cinco conceptos.

**1. Una diferencia convence cuando destaca sobre el ruido.** Las pacientes de un mismo grupo no son iguales entre sí: la expresión de cualquier gen varía de una a otra. Una diferencia entre las medias de dos grupos convence cuando es grande **comparada con esa variación**, y cuando hay muchas pacientes. La prueba estadística (aquí, la del paquete *limma*) junta las tres cosas, tamaño de la diferencia, variación y número de pacientes, en un solo número: el P-valor.

**2. El P-valor.** Responde a esta pregunta: *si en realidad no hubiera ninguna diferencia entre los grupos, ¿con qué frecuencia vería, solo por azar, una diferencia tan grande como esta?* Un P-valor pequeño dice que el azar lo explica mal. Por costumbre se llama «pequeño» a lo que está por debajo de 0,05 (1 de cada 20). El P-valor **no** dice si la diferencia es grande ni si es importante.

**3. El problema de preguntar miles de veces.** Un P-valor de 0,05 significa que el azar solo engaña 1 de cada 20 veces. Pero aquí no se pregunta una vez, sino miles. Si se prueban 1.000 genes que no tienen ninguna diferencia, unos 50 tendrán un P-valor menor que 0,05 solo por azar: 50 falsas alarmas. Por eso se calcula un **P-valor ajustado** (columna `adj.P.Val`; el método se llama FDR, *false discovery rate*). Con él la garantía cambia: de todos los genes que se declaran *significativos* (ajustado menor que 0,05), se espera que como mucho un 5 % sean falsas alarmas.

**4. El método depende del tipo de dato.** El RNA-seq produce primero *recuentos*: el número de lecturas de cada gen, que son números enteros (0, 17, 2.345). Con recuentos se usa un método llamado *voom*. Cuando los valores ya vienen normalizados y en escala log2, con decimales, como los de la idea 3, se usa otro, *limma-trend*. Los dos tienen en cuenta que la variación de un gen entre pacientes depende de su nivel de expresión. La figura 1 de esta etapa enseña esa relación: un punto por gen y, en azul, la tendencia.

**5. Dos preguntas distintas sobre cada gen.** La prueba normal pregunta: *¿hay algún cambio, por pequeño que sea?* Una segunda prueba, llamada *treat*, pregunta algo más exigente: *¿se puede demostrar que el cambio es mayor que 1,2 veces?* El análisis hace las dos.

### La tabla de resultados

La tabla `top` (fichero `DE_standard.txt`) tiene una fila por gen, con los más convincentes arriba:

| Columna | Significado |
|:-----------|:------------------------------------------------------|
| `logFC` | Cuánto cambia el gen, en log2 (idea 4). Positivo: más alto en pCR. Negativo: más alto en RD. Un valor de 1 significa el doble; −1, la mitad |
| `AveExpr` | Nivel medio de expresión del gen en todas las pacientes |
| `t` | La diferencia dividida por su incertidumbre. Cuanto más lejos de cero, más convincente |
| `P.Value` | El P-valor de este gen considerado solo |
| `adj.P.Val` | El P-valor ajustado por haber probado miles de genes. **Es el que hay que usar** |
| `B` | Otra forma de expresar la evidencia. No la necesitas |

Un gen se llama *significativo* cuando `adj.P.Val` es menor que 0,05. La tabla `top_treat` (fichero `DE_treat.txt`) tiene las mismas columnas, pero con la prueba exigente del punto 5.

### Cómo leer las figuras

**El volcano plot (figura 2).** Es el resumen de toda la comparación en una imagen. Cada punto es un gen. Hacia la derecha o la izquierda: cuánto cambia. Hacia arriba: cuánta evidencia hay.

![Esquema C. Cómo se lee un volcano plot (datos inventados)](docs/images/concept-volcano.png)

**Esquema C.** Cómo se lee un volcano plot (datos inventados). En el tuyo, la línea discontinua horizontal marca p = 0,05 **sin ajustar**, y las dos verticales marcan un cambio del doble (logFC de 1 y de −1).

**El MA plot (figura 3).** Los mismos genes, vistos de otra manera: el eje horizontal es el nivel medio de expresión del gen, y el vertical, cuánto cambia. Sirve para comprobar que los cambios no aparecen solo en los genes poco expresados (o solo en los muy expresados), lo que haría sospechar un problema técnico.

**Los diagramas de cajas (figura 4).** Los cuatro genes más significativos, con una caja por grupo. Repasa el esquema A: fíjate en cuánto se solapan las cajas.

**El mapa de calor (figura 5).** Los 50 genes más significativos (filas) en todas las pacientes (columnas). El color compara cada valor con la media **de ese gen**: rojo, por encima de su media; azul, por debajo. El ordenador coloca juntos los genes que se comportan igual y las pacientes que se parecen. Las barras de arriba indican el brazo y la respuesta. Los bloques de color son grupos de genes que suben y bajan a la vez.

**¿Qué hace un gen?** Busca su nombre en [GeneCards](https://www.genecards.org) o en [NCBI Gene](https://www.ncbi.nlm.nih.gov/gene) y lee el resumen. Con dos o tres genes de un bloque suele bastar para ver qué tienen en común.

### Tus resultados

| Fichero, en `out/3_genes` | Qué es |
|:----------------------|:------------------------------------------------|
| `DE_standard.txt` | La tabla `top`: una fila por gen |
| `DE_treat.txt` | La tabla `top_treat`: lo mismo con la prueba exigente |
| `1_mean_variance.png` | Un punto por gen: su expresión media y cuánto varía entre pacientes |
| `2_volcano.png` | El volcano plot |
| `3_MA_plot.png` | El MA plot |
| `4_boxplot_top4.png` | Los cuatro genes más significativos |
| `5_heatmap_top50.png` | Los 50 genes más significativos en todas las pacientes |

En la Console, bloque `STAGE 3`: cuántos genes se han probado, cuántos tienen un P-valor menor que 0,05, cuántos son significativos después del ajuste y cuántos pasan la prueba *treat*.

**Pregunta 6.** Muchos análisis de RNA-seq usan *voom*. Este usa *limma-trend*. ¿Por qué? ¿Qué necesitarías para poder usar voom, y por qué no lo tienes? (El fichero [data/README.md](data/README.md) explica qué datos se publicaron.)

**Pregunta 7.** ¿Cuántos genes tienen un P-valor menor que 0,05, y cuántos son significativos después del ajuste? Si no hubiera ninguna diferencia entre pCR y RD, ¿cuántos genes esperarías con un P-valor menor que 0,05?

**Pregunta 8.** Describe el volcano plot. ¿Es simétrico? ¿Qué gen significativo cambia más, y cuántas *veces* cambia? (Cuidado: el eje está en escala log2.)

**Pregunta 9.** Cuenta los genes significativos con un cambio *estimado* mayor que 1,2 veces. Mira ahora cuántos pasan la prueba *treat*. ¿Por qué son tan distintos los dos números? ¿Es lo mismo un cambio significativo que un cambio grande?

**Pregunta 10.** Una empresa quiere vender una prueba que predice la pCR midiendo solo `NUP160`, el gen más significativo. ¿Invertirías en ella? Usa el diagrama de cajas.

**Pregunta 11.** El mapa de calor muestra dos grandes bloques de genes. ¿Qué hace cada bloque? ¿Suben y bajan siempre juntos, y qué significa eso?

> **Ayuda para la pregunta 9.** Un cambio de 1,2 veces es un logFC de 0,26 (idea 4), hacia arriba o hacia abajo. Necesitas contar las filas de `top` que cumplen dos condiciones a la vez: mira en la idea 5 cómo se usan `sum()`, `&` y `abs()`.

## Etapa 4. Rutas

*¿Qué funciones biológicas son distintas? (Preguntas 12 a 14)*

### Qué hacemos y por qué

La etapa 3 deja una lista de cientos de genes. Una lista así no se puede leer, y elegir de ella «los genes que me suenan» es la mejor manera de encontrar solo lo que uno ya esperaba.

La salida es recordar que **los genes no trabajan solos, sino en equipo**. Para dividirse, una célula usa cientos de genes a la vez; para avisar al sistema inmune, otros tantos. En vez de preguntar gen a gen, se pregunta: *los genes de este equipo, ¿se mueven todos en la misma dirección?*

Es como una orquesta. Si un solo violín toca un poco más fuerte, nadie lo nota. Si **todos** los violines tocan un poco más fuerte, se oye perfectamente, aunque ninguno destaque. Muchos cambios pequeños y coordinados dentro de un mismo equipo son más creíbles, y más fáciles de interpretar, que un gen suelto.

- Un **conjunto de genes** (*gene set*) es una lista de genes que comparten una función. Las listas las preparan grupos de investigación y son públicas.
- Aquí se usan dos colecciones de la base de datos MSigDB: **Hallmark**, con 50 conjuntos que resumen los grandes procesos de la célula, y **Reactome**, con rutas mucho más detalladas (se analizan 987).
- Se usan también **dos métodos**, CAMERA y fgsea. Son dos formas distintas de hacer la misma pregunta, como pedir una segunda opinión a otro médico.

![Esquema D. La idea del análisis de conjuntos de genes (datos inventados)](docs/images/concept-genesets.png)

**Esquema D.** La idea del análisis de conjuntos de genes (datos inventados). Primero se ordenan todos los genes, del más aumentado en pCR al más aumentado en RD. Después se mira dónde caen los genes de cada conjunto.

### Cómo leer las tablas y la figura

| Tabla | Columnas importantes |
|:----------------|:-------------------------------------------------|
| `hallmark_camera`, `reactome_camera` (ficheros `camera_*.txt`) | `NGenes`: cuántos genes tiene el conjunto. `Direction`: si está más alto (`Up`) o más bajo (`Down`) en pCR. `FDR`: el P-valor ajustado |
| `hallmark_fgsea`, `reactome_fgsea` (ficheros `fgsea_*.txt`) | `NES`: positivo si el conjunto está más alto en pCR, negativo si está más bajo; cuanto más lejos de cero, más claro. `padj`: el P-valor ajustado. `leadingEdge`: los genes del conjunto que más empujan el resultado |

Los ficheros que terminan en `_all` contienen todos los conjuntos; los que terminan en `_significant`, solo los que tienen un P-valor ajustado menor que 0,05.

**La figura `enrichment_hallmark.png`** muestra los tres conjuntos Hallmark más claros. Es el esquema D con un añadido: una línea verde que recorre los genes de izquierda a derecha, **sube** cada vez que encuentra un gen del conjunto y **baja** cuando no. Si la línea sube muy deprisa al principio, es que los genes del conjunto se acumulan a la izquierda.

**¿Qué contiene un conjunto?** Antes de interpretar el nombre de un conjunto, mira qué genes tiene y de dónde salió: busca el nombre en [MSigDB](https://www.gsea-msigdb.org/gsea/msigdb/human/genesets.jsp) y lee su descripción.

### Tus resultados

Todo está en `out/4_pathways`, y en las cuatro tablas del panel Environment. En la Console, bloque `STAGE 4`: cuántos conjuntos son significativos en cada colección y con cada método.

**Pregunta 12.** Agrupa los conjuntos Hallmark significativos en dos o tres temas biológicos. Uno de ellos es *Allograft rejection* (rechazo de aloinjerto): ¿habían recibido un trasplante estas pacientes?

**Pregunta 13.** CAMERA encuentra varios cientos de conjuntos Reactome significativos. ¿Son varios cientos de descubrimientos? Demuestra tu respuesta comparando los genes `leadingEdge` de dos o tres conjuntos relacionados en la tabla de fgsea.

**Pregunta 14.** CAMERA y fgsea no dan el mismo número de conjuntos Hallmark. ¿Qué conjuntos encuentra solo uno de los dos? ¿Qué escribirías en un artículo?

> **Ayuda para las preguntas 13 y 14.** Estas órdenes sirven para comparar dos listas. En el ejemplo se comparan los genes de los dos primeros conjuntos de la tabla; elige tú los que te interesen.
>
> ```r
> reactome_fgsea$pathway[1:10]      # los nombres de los 10 primeros conjuntos
> a <- strsplit(reactome_fgsea$leadingEdge[1], ",")[[1]]   # genes de la fila 1
> b <- strsplit(reactome_fgsea$leadingEdge[2], ",")[[1]]   # genes de la fila 2
> length(a)                         # cuántos genes hay en a
> intersect(a, b)                   # los que están en las dos listas
> setdiff(a, b)                     # los que están en a y no en b
> ```

## Etapa 5. Conclusión

*¿Qué significa todo esto, y qué no? (Preguntas 15 y 16)*

### Qué hacemos y por qué

Un análisis no termina con una lista de genes ni con una figura. Termina con **una frase que otra persona pueda entender y usar**, acompañada de sus límites. Esta es la etapa que el ordenador no puede hacer.

Una buena conclusión responde, por este orden, a cinco preguntas:

1. **¿A quién se estudió?** Qué pacientes, cuántas, con qué tratamiento.
2. **¿Qué se comparó?** Qué grupos y qué se midió.
3. **¿Qué se encontró?** Temas, no listas: dos o tres ideas.
4. **¿Cómo de grande es?** Con números que se entiendan («veces», porcentajes).
5. **¿Qué no se puede afirmar?** Lo que el estudio no demuestra y lo que habría que hacer para demostrarlo.

Para el punto 5, repasa estas distinciones. Decide cuáles afectan a este estudio.

- **Asociación no es causa.** Que dos cosas aparezcan juntas no dice cuál provoca cuál, ni si una provoca la otra.
- **Una diferencia entre grupos no clasifica a una paciente.** La media de dos grupos puede ser distinta y, aun así, los grupos solaparse casi por completo.
- **Descubrir no es validar.** Un resultado encontrado en unas pacientes hay que confirmarlo en otras pacientes distintas.
- **El grupo de comparación manda.** Solo se puede decir algo sobre lo que se ha comparado.

**Pregunta 15.** Escribe una conclusión para un oncólogo que no sabe estadística (**150 palabras como máximo**): qué has estudiado, qué has encontrado, cómo de grandes son las diferencias y al menos dos limitaciones. Termina respondiendo a esto: ¿se pueden usar hoy estos resultados para decidir qué pacientes deben recibir carboplatino?

**Pregunta 16.** Los investigadores que generaron estos datos publicaron su propio análisis: Filho y colaboradores, *JAMA Oncology* 2021 ([doi:10.1001/jamaoncol.2020.7310](https://doi.org/10.1001/jamaoncol.2020.7310); el resumen es de acceso libre). Lee el resumen. ¿En qué coinciden tus resultados con los suyos? Di una cosa que ellos hicieron y tú no, y una cosa que no puedas comparar.

# Parte 4. El reto

Hasta aquí has interpretado un análisis que ya estaba hecho. Ahora te toca **cambiarlo** para responder a una pregunta nueva.

BrighTNess tenía un tercer brazo, el **C**: paclitaxel **sin** carboplatino (seguido de la misma doxorrubicina y ciclofosfamida). El proyecto lo deja fuera. Recupéralo y responde:

> **¿Es distinta la biología de la respuesta cuando las pacientes no reciben carboplatino?**

## Qué tienes que hacer

1. Prepara los datos con el brazo C. Mira `scripts/00_get_data.R`; no hace falta volver a descargar nada. Guárdalos con **otro nombre de fichero**, para no perder los datos originales.
2. Compara el porcentaje de pCR con y sin carboplatino.
3. Compara pCR con RD en el brazo C y pon los resultados junto a los de los brazos A y B: genes, tamaño y dirección de los cambios, y rutas.
4. Decide si la biología es distinta. **Justifica por qué tu comparación responde de verdad a la pregunta.**

## Qué tienes que entregar

- Tu script. Tiene que ejecutarse de principio a fin en una copia limpia del proyecto.
- **Una** figura, la que mejor apoye tu conclusión.
- Una página como máximo: qué has hecho, qué has encontrado, qué concluyes y qué podría estar mal.

## Pistas

Estas pistas son sobre **cómo trabajar**. Lo que hay que comparar, y por qué, lo decides tú.

- **Trabaja sobre copias.** En la pestaña Files, marca la casilla de un script, pulsa **More** y luego **Copy...**, y dale otro nombre. No cambies los originales: así el análisis de la Parte 3 sigue funcionando.
- **Los datos.** En tu copia de `00_get_data.R` hay que cambiar dos cosas: los brazos que se conservan y el nombre del fichero que se guarda. Al ejecutarla saldrá un aviso de que el número de pacientes no coincide con el de la guía: es lo esperado, porque ahora hay más pacientes.
- **Ejecutar tu script.** Con el proyecto abierto, abre tu script y pulsa **Source**. El fichero de datos que has guardado contiene una lista con las dos tablas de siempre: `expr` y `samples`.
- **El modelo.** Todo el análisis depende de una sola línea, la que empieza por `design <-`. La guía de usuario de limma (escribe `limma::limmaUsersGuide()` en la Console) tiene un capítulo sobre experimentos con dos factores.
- **Antes de comparar dos resultados**, pregúntate si los dos grupos de pacientes son comparables en todo lo que no sea el carboplatino.

> Acertar vale menos que argumentar bien: una conclusión que va más allá de los datos es una respuesta incorrecta.

---

# Glosario: las palabras nuevas

| Palabra | Qué significa |
|:------------------------|:-------------------------------------------------------------|
| **ARN** | La molécula en la que la célula hace las copias de trabajo de un gen |
| **Biopsia** | Trozo pequeño del tumor que se extrae para estudiarlo |
| **Brazo** (*arm*) | Cada uno de los grupos de tratamiento de un ensayo clínico |
| **Conjunto de genes** (*gene set*) | Lista de genes que comparten una función. Una *ruta* (*pathway*) es un conjunto de genes que participan en un mismo proceso |
| **Control de calidad** (QC) | Comprobaciones que se hacen antes de analizar para detectar muestras o medidas defectuosas |
| **Correlación** | Número que mide cuánto se parecen dos series de valores: 1, idénticas; 0, sin relación |
| **Ensayo clínico** | Estudio en el que se asigna un tratamiento a cada paciente, normalmente por sorteo, para comparar tratamientos |
| **Expresión** | Cantidad de copias en ARN de un gen. Mide lo activo que está el gen |
| **FDR, P-valor ajustado** | P-valor corregido por haber hecho miles de pruebas. Es el que se usa para decidir |
| **Filtro** | Paso en el que se quitan los genes que están apagados en casi todas las muestras |
| **logFC** (*log2 fold change*) | Cuánto cambia un gen entre dos grupos, en escala log2: 1 es el doble; −1, la mitad |
| **Mediana** | El valor que deja la mitad de los datos por encima y la mitad por debajo |
| **Neoadyuvante** | Tratamiento que se da antes de la cirugía |
| **Normalizar** | Ajustar las medidas para que las muestras se puedan comparar entre sí |
| **P-valor** | Frecuencia con la que el azar solo produciría una diferencia como la observada. Pequeño: el azar lo explica mal |
| **Paquete** | Conjunto de funciones que se añade a R. *limma* y *fgsea* son paquetes |
| **pCR** | Respuesta patológica completa: en la cirugía ya no queda tumor invasivo |
| **RD** | Enfermedad residual: en la cirugía todavía queda tumor |
| **Recuentos** (*counts*) | Número de lecturas de cada gen, antes de normalizar. Son números enteros |
| **RNA-seq** | Técnica que mide la expresión de todos los genes a la vez, leyendo el ARN |
| **Script** | Fichero de texto con una lista de órdenes para R |
| **Significativo** | Aquí, un gen o un conjunto con un P-valor ajustado menor que 0,05 |
| **TNBC** | Cáncer de mama triple negativo: sin receptores de estrógenos ni de progesterona y sin exceso de HER2 |
| **Valor atípico** (*outlier*) | Valor o muestra que se aparta mucho del resto |

---

# Entrega y soluciones

1. Entrega un documento con tus respuestas a las 16 preguntas, y el reto de la Parte 4, como indique el profesor.
2. Después de la entrega, el profesor te dará las soluciones para que las compares con tus respuestas.

Las soluciones están en `04_SOLUCIONES.md` y en la carpeta `soluciones/`, que en el repositorio se guardan **cifrados**: verlos como ficheros ilegibles es lo esperado. No tienes que descifrar nada.
