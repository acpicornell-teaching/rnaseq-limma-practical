# Cómo descifrar las soluciones

**Si eres alumno, no tienes que hacer nada de esto.** Después de la entrega, el profesor te da las soluciones ya descifradas.

Las respuestas están en `04_SOLUCIONES.md` y en la carpeta `soluciones/`, que se guardan **cifrados** con [git-crypt](https://github.com/AGWA/git-crypt). Sin la clave son ficheros binarios ilegibles, tanto en GitHub como en una copia descargada. Este documento es para el profesor y para quien tenga la clave.

## 1. Instala git-crypt

Hace falta [git](https://git-scm.com) y git-crypt. Con mamba, en un entorno propio:

```bash
mamba create -n gitcrypt -c conda-forge git-crypt
mamba activate gitcrypt
git-crypt --version
```

En Ubuntu o WSL2 también vale `sudo apt install git-crypt`.

## 2. Descarga la práctica con git

Tiene que ser con `git clone`: el ZIP de GitHub no sirve para descifrar.

```bash
cd ~
git clone https://github.com/acpicornell-teaching/rnaseq-limma-practical.git
cd rnaseq-limma-practical
```

## 3. Guarda la clave en un fichero

Guárdala **fuera** de la carpeta del repositorio, por ejemplo en tu carpeta personal.

- Si tienes un fichero, cópialo como `~/clave.key`.
- Si tienes una línea de texto, conviértela en el fichero:

  ```bash
  echo 'TEXTO_RECIBIDO' | base64 --decode > ~/clave.key
  ```

## 4. Descifra

Dentro de la carpeta del repositorio:

```bash
git-crypt unlock ~/clave.key
```

Si todo va bien no imprime nada. Desde ese momento `04_SOLUCIONES.md` y la carpeta `soluciones/` se leen como cualquier otro fichero.

## Si algo falla

| Mensaje | Qué hacer |
|---------|-----------|
| `Error: Working directory not clean.` | Has modificado algún fichero del repositorio. Ejecuta `git stash`, repite `git-crypt unlock ~/clave.key` y recupera tus cambios con `git stash pop` |
| `git-crypt: command not found` | Activa el entorno: `mamba activate gitcrypt` |
| `04_SOLUCIONES.md` sigue ilegible | Comprueba que ejecutas el comando dentro de la carpeta del repositorio y que la clave es la de esta práctica |
