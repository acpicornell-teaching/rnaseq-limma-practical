# Práctica RNA-seq: Expresión Diferencial con limma

¿Qué tienen de distinto, **antes del tratamiento**, los tumores de mama triple negativos que van a desaparecer con la quimioterapia? Análisis de expresión diferencial y de rutas biológicas con los datos públicos del ensayo clínico BrighTNess.

Está pensada para quien empieza de cero: no hace falta saber programar, ni estadística, ni usar la terminal. El análisis se ejecuta con un botón desde RStudio; lo que se pide al alumno es interpretarlo.

## Empieza aquí

Sigue los documentos en este orden, de arriba abajo:

| Paso | Qué haces | Documento |
|------|-----------|-----------|
| 1 | **Instalar** R y RStudio, descargar la práctica y **ejecutar** el análisis (en casa, antes de la clase) | [01_INSTALACION.md](01_INSTALACION.md) |
| 2 | **Hacer la práctica**: leer las cinco ideas previas, responder a las 16 preguntas y resolver el reto | [02_GUIA_PRACTICA.md](02_GUIA_PRACTICA.md) |
| 3 | **Entregar** tus respuestas al profesor | |
| 4 | **Comparar** tus respuestas con las soluciones, que el profesor reparte después de la entrega | |

`04_SOLUCIONES.md` y la carpeta `soluciones/` están cifrados: se ven como ficheros ilegibles. Es lo esperado, y no tienes que descifrar nada.

¿Los paquetes de R del paso 1 no se instalan en tu ordenador? La guía de instalación tiene un
[plan B con Docker](01_INSTALACION.md#plan-b-usar-docker).

## Requisitos

- **Windows** o **macOS**, con [R](https://cran.r-project.org) y [RStudio](https://posit.co/download/rstudio-desktop/) (gratuitos). No hacen falta permisos de administrador
- 4 GB de RAM y 2 GB de espacio en disco
- Conexión a internet la primera vez: se descargan los paquetes de R y los datos (73 MB)

En Linux también funciona, pero los paquetes de R se compilan: hacen falta un compilador de C++ y de Fortran y las bibliotecas de desarrollo de curl, OpenSSL, libxml2, libpng, freetype y fontconfig.

## Los datos

| | |
|---|---|
| **Estudio** | Ensayo clínico BrighTNess ([NCT02032277](https://clinicaltrials.gov/study/NCT02032277)): Loibl *et al.*, *Lancet Oncol* 2018; Filho *et al.*, *JAMA Oncol* 2021. GEO [GSE164458](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE164458) |
| **Pacientes** | 359 con cáncer de mama triple negativo, tratadas con quimioterapia con carboplatino antes de la cirugía: 196 con respuesta patológica completa (pCR) y 163 con enfermedad residual (RD) |
| **Qué se midió** | RNA-seq de una biopsia tomada antes del tratamiento: 24.613 genes, valores ya normalizados y en escala log2 |
| **Punto de partida** | La tabla de expresión que publicaron los autores. **No está en el repositorio**: el análisis la descarga de GEO la primera vez |

Las fuentes, las licencias y los artículos que hay que citar están en [data/README.md](data/README.md).

## Qué hace el análisis

Un solo script, `scripts/01_analysis.R`, que se lanza desde `START_HERE.R` con el botón **Source** de RStudio y tarda alrededor de un minuto. Sigue las mismas etapas que la guía y que la clase:

| Etapa | La pregunta que responde | Resultado en `out/` |
|-------|--------------------------|---------------------|
| 1. Los datos | ¿Qué tenemos? | `1_data/`: la lista de pacientes y un trozo de la tabla |
| 2. Control de calidad | ¿Se pueden comparar las pacientes entre sí? | `2_quality_control/`: genes detectados, densidades, diagramas de cajas, MDS, PCA y correlaciones |
| 3. Genes | ¿Qué genes son distintos entre pCR y RD? | `3_genes/`: tablas de limma (`DE_standard.txt`, `DE_treat.txt`), volcano plot, MA plot, diagramas de cajas y mapa de calor |
| 4. Rutas | ¿Qué funciones biológicas son distintas? | `4_pathways/`: conjuntos Hallmark y Reactome con CAMERA y fgsea |
| 5. Conclusión | ¿Qué significa todo esto, y qué no? | La escribe el alumno |

Se usa *limma-trend* y no *voom* porque los datos crudos del estudio no son públicos: solo hay valores normalizados en log2, y voom necesita los recuentos.

## Estructura

```
rnaseq-limma-practical/
├── 01_ … 04_ *.md           # Los documentos de arriba
├── START_HERE.R             # Lo ejecuta todo: paquetes, datos y análisis
├── tnbc-brightness.Rproj    # El proyecto de RStudio: se abre con doble clic
├── scripts/                 # Instalación de paquetes, descarga de datos y análisis
├── data/                    # Conjuntos de genes (MSigDB); aquí se guardan los datos descargados
├── docs/images/             # Capturas y esquemas de las guías
├── renv.lock                # Versiones exactas de los paquetes de R
├── Dockerfile               # Plan B: el mismo R y los mismos paquetes en un contenedor de Docker
├── soluciones/              # Material del profesor y solución del reto (cifrado)
├── tools/                   # Comprobaciones del repositorio
└── out/                     # Resultados (se crea al ejecutar el análisis)
```

## Cómo saber que ha funcionado

La última línea de la Console es `FINISHED. Everything worked.` y dentro de `out/` hay cuatro carpetas con figuras y tablas. Los resultados no están en este repositorio: los obtiene cada alumno al ejecutar el análisis.

Por defecto se instala la versión actual de cada paquete. Para instalar exactamente las versiones de `renv.lock` (R 4.5, Bioconductor 3.22), escribe `Sys.setenv(TNBC_SETUP_MODE = "exact")` en la Console antes de ejecutar `START_HERE.R`.

## Para el profesor

- **La práctica va intercalada con la clase.** El script, las carpetas de resultados y la guía siguen las mismas cinco etapas: en cada una se explica la idea, los alumnos miran sus propios resultados y responden a las preguntas de esa etapa, y se comentan. El plan de la clase y los criterios de corrección están en `soluciones/` (cifrado).
- **Aulas con mala conexión.** Ejecuta la práctica una vez y copia `data/brightness_ab.rds` a la carpeta `data` de cada ordenador: no se descargará nada de GEO. Los paquetes de R siguen necesitando internet.
- **Las soluciones** se guardan cifradas con git-crypt. [03_DESCIFRAR_SOLUCIONES.md](03_DESCIFRAR_SOLUCIONES.md) explica cómo abrirlas con la clave.
- Desde una terminal, todo se ejecuta con `Rscript START_HERE.R`.

## Métodos

- Ritchie ME, *et al.* limma powers differential expression analyses for RNA-sequencing and microarray studies. *Nucleic Acids Res* 2015;43(7):e47
- Law CW, *et al.* voom: precision weights unlock linear model analysis tools for RNA-seq read counts. *Genome Biol* 2014;15:R29 (también describe limma-trend)
- McCarthy DJ, Smyth GK. Testing significance relative to a fold-change threshold is a TREAT. *Bioinformatics* 2009;25(6):765-771
- Wu D, Smyth GK. Camera: a competitive gene set test accounting for inter-gene correlation. *Nucleic Acids Res* 2012;40(17):e133
- Korotkevich G, *et al.* Fast gene set enrichment analysis. *bioRxiv* 2021 (fgsea)

## Autor y licencia

Antonio C. Picornell. El código se distribuye con [licencia MIT](LICENSE). Los datos y los conjuntos de genes tienen sus propias condiciones: ver [data/README.md](data/README.md).

Es material docente. No tiene relación con los investigadores de BrighTNess y no debe usarse para tomar decisiones clínicas.
