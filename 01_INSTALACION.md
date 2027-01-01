# Guía de instalación: práctica de limma

Esta es la **Parte 1** de la práctica: instalar dos programas gratuitos, descargar la práctica y ejecutar el análisis con un solo botón. **No necesitas saber programar**, ni usar la terminal, ni tener permisos de administrador.

| Paso | Qué haces | Tiempo |
|:-----|:-------------------------------|:------|
| 1 | Instalar R | 5 min |
| 2 | Instalar RStudio | 5 min |
| 3 | Conseguir y descomprimir el proyecto | 2 min |
| 4 | Abrir el proyecto | 1 min |
| 5 | Pulsar **Source** y esperar | 5-15 min |
| 6 | Localizar los resultados | 1 min |

Si algo no funciona, ve a la sección [Problemas y soluciones](#problemas-y-soluciones), al final.

**Haz esta parte en casa, antes de la clase.** Necesita buena conexión a internet y unos 30 minutos, casi todo de espera. En clase no hay tiempo para instalar.

## Plataformas soportadas

| Sistema | Soporte |
|---------|---------|
| **Windows** | Sí, con RStudio |
| **macOS** | Sí, con RStudio (Apple silicon e Intel) |
| **Linux** | Sí, pero los paquetes de R se compilan: consulta el [README](README.md) |

## Paso 1. Instalar R

R es el programa que hace los cálculos. Instálalo **primero**, antes que RStudio.

### Windows

1. Abre <https://cran.r-project.org/bin/windows/base/>.
2. Pulsa el enlace grande de arriba: **Download R-x.x.x for Windows**.
3. Abre el fichero descargado (está en tu carpeta *Descargas*).
4. Pulsa **Siguiente** en todas las pantallas sin cambiar nada y, al final, **Finalizar**.

> **Sin contraseña de administrador.** Si Windows pide una contraseña de administrador y no la tienes, pulsa **No** o **Cancelar** en esa pregunta. El instalador ofrece entonces instalar R solo para ti. Acepta y continúa.

### Mac

1. Pulsa el menú de la manzana (arriba a la izquierda) y luego **Acerca de este Mac**. Mira la línea **Chip** o **Procesador**:
    - pone **Apple M1, M2, M3...**: tienes un Mac con *Apple silicon*;
    - pone **Intel**: tienes un Mac *Intel*.
2. Abre <https://cran.r-project.org/bin/macosx/>.
3. Descarga el fichero de tu Mac:
    - Apple silicon: `R-x.x.x-arm64.pkg`
    - Intel: `R-x.x.x-x86_64.pkg`
4. Abre el fichero descargado y pulsa **Continuar** e **Instalar** hasta que termine. Pide la contraseña con la que entras en tu Mac.

## Paso 2. Instalar RStudio

RStudio es la ventana que vas a usar de verdad. Necesita que R (paso 1) ya esté instalado.

1. Abre <https://posit.co/download/rstudio-desktop/>.
2. Baja hasta **2: Install RStudio** y pulsa el botón azul **Download RStudio Desktop**.
3. Instálalo:
    - **Windows:** abre el fichero descargado y pulsa **Siguiente** hasta que termine.
    - **Mac:** abre el fichero descargado y arrastra el icono **RStudio** a la carpeta **Aplicaciones**.

> **Windows sin contraseña de administrador.** En esa misma página, más abajo, hay una tabla llamada *Zip/Tarballs*. Descarga el **.zip** de Windows, descomprímelo (el paso 3 explica cómo) y haz doble clic en `rstudio.exe`, que está dentro. No hay que instalar nada.

## Paso 3. Conseguir y descomprimir el proyecto

1. Descarga la práctica. Abre <https://github.com/acpicornell-teaching/rnaseq-limma-practical>, pulsa el botón verde **Code** y luego **Download ZIP**. Se guarda un fichero ZIP en tu carpeta *Descargas*. No hace falta tener cuenta en GitHub. Si la organización del curso te ha enviado el ZIP por correo, guarda el adjunto y usa ese.
2. Descomprímelo:
    - **Windows:** busca el ZIP, púlsalo con el botón **derecho** del ratón, elige **Extraer todo...** y luego **Extraer**. Aparece una carpeta normal.
    - **Mac:** haz doble clic en el ZIP. Aparece una carpeta al lado. (Safari suele hacerlo solo.)
3. Mueve la carpeta nueva (se llama `rnaseq-limma-practical-main`) a tu **Escritorio** para encontrarla después.

> **Importante en Windows.** **No** hagas solo doble clic en el ZIP: eso únicamente mira dentro y nada funcionará. Tienes que usar **Extraer todo...**

## Paso 4. Abrir el proyecto

1. Abre la carpeta que has descomprimido.
2. Haz doble clic en el fichero `tnbc-brightness.Rproj`. Su icono es un cubo azul con una **R**. En Windows puede aparecer solo como `tnbc-brightness`, de tipo *R Project*.
3. Se abre RStudio. Espera unos segundos.

Si el ordenador pregunta con qué programa abrir el fichero, elige **RStudio**.

En Mac: si un mensaje dice que RStudio se ha descargado de internet, pulsa **Abrir**. Si pide permiso para acceder a tu carpeta Escritorio o Documentos, pulsa **Permitir**.

## Paso 5. Ejecutar el análisis

RStudio tiene cuatro paneles. Solo necesitas dos.

1. En el panel de **abajo a la derecha**, pulsa la pestaña **Files**. Ves la lista de ficheros del proyecto.
2. Pulsa `START_HERE.R`. Se abre en el panel de **arriba a la izquierda**. Si no lo ves, baja por la lista: está casi al final.

![Figura 1. RStudio nada más abrir el proyecto](docs/images/rstudio-1-open-start-here.png)

**Figura 1.** RStudio nada más abrir el proyecto. Recuadrados en rojo, abajo a la derecha: la pestaña **Files** y el fichero `START_HERE.R` que tienes que pulsar. En la captura, la lista de ficheros está bajada hasta el final.

3. En el panel de arriba a la izquierda, pulsa el botón **Source** (esquina superior derecha de ese panel).

![Figura 2. START_HERE](docs/images/rstudio-2-source-button.png)

**Figura 2.** `START_HERE.R` abierto en el panel de arriba a la izquierda. Recuadrado en rojo: el botón **Source**, que ejecuta todo el análisis.

4. **Espera.** No cierres RStudio ni pulses nada más.

Mientras trabaja:

- Pasan mucho texto y muchos números por el panel de **abajo a la izquierda** (la *Console*). Es normal.
- **Parte del texto puede salir en rojo. El texto rojo no es un error.** R escribe muchos mensajes corrientes en rojo.
- Una pequeña señal roja de **STOP** arriba a la derecha de la Console significa que sigue trabajando.
- La primera vez descarga los paquetes de R y los datos del estudio (73 MB), y eso tarda de 5 a 15 minutos. Las siguientes veces tarda alrededor de un minuto.

![Figura 3. RStudio mientras se ejecuta el análisis: pasa texto por la Console](docs/images/rstudio-3-working.png)

**Figura 3.** RStudio mientras se ejecuta el análisis: pasa texto por la Console (abajo a la izquierda) y en su esquina superior derecha se ve la señal roja de STOP.

Ha terminado cuando ves esto al final de la Console:

```
FINISHED. Everything worked.
```

![Figura 4. El análisis ha terminado: la Console muestra FINISHED](docs/images/rstudio-4-finished.png)

**Figura 4.** El análisis ha terminado: la Console muestra `FINISHED. Everything worked.` (recuadrado en rojo) y en la pestaña Files ha aparecido una carpeta nueva llamada `out`. Arriba a la derecha, el panel Environment muestra las tablas del análisis; en la captura sus tamaños están difuminados a propósito, los verás en tu pantalla.

Se abre sola una ventana con la carpeta `out`. Esa carpeta contiene todos los resultados.

**La Parte 1 está hecha.** Puedes cerrar RStudio, o dejarlo abierto para seguir con la [Parte 2](02_GUIA_PRACTICA.md#parte-2-cinco-ideas-antes-de-mirar-los-resultados). Si pregunta si quieres guardar algo, responde **Don't Save**.

## Alternativa: ejecutarlo todo de una vez desde una terminal

No lo necesitas si el paso 5 ha funcionado. Hace exactamente lo mismo con una sola orden escrita, sin abrir RStudio. Los pasos 1 y 3 siguen siendo necesarios.

### Mac

1. Abre la aplicación **Terminal**: pulsa Comando + Espacio, escribe `Terminal` y pulsa Intro.
2. Escribe `cd` seguido de un espacio. **No** pulses Intro todavía.
3. Arrastra la carpeta del proyecto desde el Finder y suéltala sobre la ventana de Terminal. Su ubicación se escribe sola. Ahora pulsa Intro.
4. Escribe esto y pulsa Intro:

```
Rscript START_HERE.R
```

### Windows

1. Abre la carpeta del proyecto en el Explorador de archivos.
2. Pulsa en la barra de direcciones, arriba en la ventana (donde aparece la ubicación de la carpeta), escribe `cmd` y pulsa Intro. Se abre una ventana negra, ya situada en la carpeta del proyecto.
3. Escribe esto, **con las comillas**, y pulsa Intro:

```
"C:\Program Files\R\R-4.6.2\bin\Rscript.exe" START_HERE.R
```

Cambia `4.6.2` por la versión de R que hayas instalado. Para verla, abre la carpeta `C:\Program Files\R` en el Explorador: dentro hay una carpeta llamada `R-` seguida del número de versión.

Si instalaste R sin contraseña de administrador, R suele estar en `C:\Users\<tu usuario>\AppData\Local\Programs\R` en lugar de `C:\Program Files\R`.

En los dos sistemas pasa el mismo texto que en RStudio, termina con `FINISHED. Everything worked.` y se abre la carpeta `out`.

## Paso 6. Localizar los resultados

Todo está dentro de la carpeta `out`, que está dentro de la carpeta del proyecto. Hay una carpeta por cada etapa del análisis:

| Carpeta | Etapa | Qué contiene |
|:----------------------|:----------------------|:--------------------------------------------|
| `out/1_data` | 1. Los datos | La lista de pacientes y un trozo de la tabla de datos |
| `out/2_quality_control` | 2. Control de calidad | Seis figuras, numeradas en el orden en que se explican |
| `out/3_genes` | 3. Genes | Dos tablas con una fila por gen y cinco figuras |
| `out/4_pathways` | 4. Rutas | Ocho tablas con una fila por ruta (grupo de genes) y una figura |

- **Las figuras** son imágenes (ficheros `.png`). Se abren con doble clic. Desde RStudio: en la pestaña **Files** (abajo a la derecha) pulsa `out`, luego la carpeta de la etapa y luego la imagen.
- **Las tablas** son ficheros de texto (`.txt`). Lo más cómodo es mirarlas dentro de RStudio, como se explica en la [idea 5 de la Parte 2](02_GUIA_PRACTICA.md#idea-5-r-y-rstudio-en-diez-minutos).

> **Excel.** Evita abrir las tablas con Excel en un ordenador configurado en español: Excel puede leer mal los puntos decimales y mostrar números equivocados.

**Ya está todo instalado y ejecutado. Siguiente paso: la [Parte 2](02_GUIA_PRACTICA.md#parte-2-cinco-ideas-antes-de-mirar-los-resultados).**

---

## Problemas y soluciones

> **Prueba primero esto, que resuelve casi todo:** cierra RStudio, haz doble clic otra vez en `tnbc-brightness.Rproj`, pulsa `START_HERE.R` y pulsa **Source** de nuevo. Ejecutarlo dos veces nunca estropea nada.

| Qué ves | Qué hacer |
|:--------------------------|:--------------------------------------|
| RStudio dice que **R no está instalado**, o te pide elegir una versión de R | Te has saltado el paso 1. Cierra RStudio, instala R (paso 1) y abre RStudio otra vez. |
| `Cannot find the project folder` | Has abierto `START_HERE.R` directamente. Cierra RStudio y abre `tnbc-brightness.Rproj` (paso 4). En Windows, comprueba que de verdad usaste **Extraer todo...** (paso 3). |
| `Could not download ... from GEO` | Ha fallado la descarga de los datos. Comprueba la conexión y pulsa **Source** otra vez. Si sigue fallando, pídele al profesor el fichero `brightness_ab.rds` y ponlo en la carpeta `data` del proyecto. |
| `The R packages could not be installed`, o `MISSING` junto al nombre de un paquete | Ha fallado la conexión a internet. Comprueba que estás conectado y pulsa **Source** otra vez: solo reintenta lo que falta. La wifi de la universidad o del hospital suele bloquear descargas; prueba en casa o compartiendo la conexión del móvil. |
| Un aviso de que tu **versión de R es antigua** | Instala el R actual (paso 1) encima del antiguo y vuelve a abrir el proyecto. |
| Parece que no pasa nada durante varios minutos | Busca la señal roja de **STOP** en la Console. Si está, sigue trabajando: espera hasta 15 minutos. |
| La Console muestra texto en rojo | El texto rojo es normal. Solo hay un problema de verdad si las últimas líneas dicen `ERROR` o `FINISHED WITH ERRORS`. |
| `FINISHED WITH ERRORS` | Pulsa **Source** una vez más. Si se repite, copia las últimas 20 líneas de la Console y envíaselas al profesor. |
| Una barra amarilla en la parte superior de un fichero dice que faltan paquetes por instalar | No le hagas caso y ejecuta `START_HERE.R`: los instala él. |
| Terminal de Windows: `El sistema no puede encontrar la ruta especificada` | El número de versión de la orden no es el que instalaste. Mira en `C:\Program Files\R` cuál es el correcto. |
| Windows: nada funciona y tu nombre de usuario o la carpeta tienen tildes o `ñ` (por ejemplo `C:\Users\María`) | Mueve la carpeta del proyecto a `C:\tnbc` y empieza de nuevo desde el paso 4. |
| Windows: el proyecto está dentro de **OneDrive** y va muy lento o falla | Mueve la carpeta del proyecto a `C:\tnbc` y empieza de nuevo desde el paso 4. |
| Mac: `No se puede abrir RStudio porque Apple no puede comprobarlo` | En *Aplicaciones*, pulsa RStudio con el botón derecho (o Control + clic), elige **Abrir** y luego **Abrir** otra vez. |
| No puedes instalar nada en tu portátil (portátil del trabajo, tableta, Chromebook) | Avísale al profesor antes de la clase. Puedes seguir la sesión con un compañero. |

### Qué enviar al profesor si necesitas ayuda

1. Una foto o captura de toda la ventana de RStudio.
2. Qué ordenador tienes: Windows o Mac (Apple silicon o Intel).
3. Las últimas 20 líneas de la Console (panel de abajo a la izquierda).

### Lista de comprobación antes de la clase

- [ ] R está instalado
- [ ] RStudio está instalado y se abre
- [ ] La carpeta del proyecto está descomprimida en mi Escritorio
- [ ] He pulsado **Source** en `START_HERE.R` y he visto `FINISHED. Everything worked.`
- [ ] La carpeta `out` tiene cuatro carpetas dentro, y hay imágenes en `2_quality_control`
- [ ] He leído las cinco ideas de la [Parte 2](02_GUIA_PRACTICA.md#parte-2-cinco-ideas-antes-de-mirar-los-resultados)
- [ ] Llevo el portátil cargado y el cargador

---

## Plan B: usar Docker

Solo si los paquetes de R no se instalan en tu ordenador y [Problemas y soluciones](#problemas-y-soluciones) no lo arregla. **Avisa antes al profesor:** este camino sí usa la terminal, y no se usa RStudio.

Tendrás el mismo R y los mismos paquetes, pero dentro de un contenedor de Docker. El análisis se ejecuta con una orden, y las figuras y las tablas aparecen igualmente en la carpeta `out` de la práctica.

1. Instala [Docker Desktop](https://docs.docker.com/get-started/get-docker/) y ábrelo.
2. Abre una terminal **situada en la carpeta de la práctica**, como se explica en [Alternativa: ejecutarlo todo de una vez desde una terminal](#alternativa-ejecutarlo-todo-de-una-vez-desde-una-terminal). En Windows, escribe `powershell` en lugar de `cmd`.
3. Descarga la imagen (unos 430 MB). Se hace una sola vez:

   ```bash
   docker pull --platform linux/amd64 ghcr.io/acpicornell-teaching/rnaseq-limma-practical
   docker tag ghcr.io/acpicornell-teaching/rnaseq-limma-practical limma-practical
   ```

   Si la descarga falla, puedes construirla tú en su lugar (unos minutos):
   `docker build --platform linux/amd64 -t limma-practical .`

4. Ejecuta el análisis.

   **Mac y Linux:**
   ```bash
   docker run --rm --platform linux/amd64 --user "$(id -u):$(id -g)" \
       -v "$PWD":/practical limma-practical Rscript START_HERE.R
   ```

   **Windows (PowerShell):**
   ```powershell
   docker run --rm --platform linux/amd64 -v "${PWD}:/practical" limma-practical Rscript START_HERE.R
   ```

   Pasa el mismo texto que en RStudio y termina con `FINISHED. Everything worked.` La carpeta `out` aparece dentro de la carpeta de la práctica; ábrela desde el Finder o el Explorador de archivos.

Para escribir órdenes de R (Parte 2, idea 5), abre R dentro del contenedor y ejecuta el análisis desde ahí:

```bash
docker run --rm -it --platform linux/amd64 --user "$(id -u):$(id -g)" \
    -v "$PWD":/practical limma-practical
```

En Windows, quita `--user "$(id -u):$(id -g)"` y escribe `"${PWD}:/practical"`. Ya dentro de R:

```r
source("START_HERE.R")
head(top)
```

Aquí no hay panel *Environment*: para ver una tabla, escribe su nombre dentro de `head()`. Para salir de R, escribe `q()`.

En un Mac con Apple silicon va algo más lento que la instalación normal.
