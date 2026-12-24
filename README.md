# Paquetes de KryptoPass

Recetas para las distribuciones. No contienen lógica de instalación: cada
componente ya se instala con su `CMakeLists.txt` y extra-cmake-modules, y las
recetas solo lo llaman con `DESTDIR`. Si un archivo falta o sobra, se corrige en
el CMake del componente, no aquí.

| Paquete | Contenido |
|---------|-----------|
| `kryptopass` | aplicación, pinentry, widget y servicio D-Bus |
| `kryptopass-krunner` | búsqueda desde KRunner |
| `kryptopass-browser` | extensión firmada y su host |

Los tres comparten prefijo: KryptoPass solo confía en los programas instalados
junto a su propio binario. Un paquete nunca escribe en la carpeta personal; la
extensión la activa cada usuario en Ajustes, Navegadores.

## Fuentes

Cada versión publica `kryptopass-{desktop,core,krunner,extension}-VERSIÓN.tar.gz`
y `kryptopass-extension-VERSIÓN.crx`, con sus firmas `.asc` de
`KryptoPass <releases@kryptopass.org>`:

    E41EE4AEA64EE0284EFB6D4FED2A4D81062E971B

La extensión va ya firmada porque los navegadores solo aceptan la clave del
proyecto. `just sources` prepara las fuentes desde los repos hermanos.

## Comprobación

`just check-arch` construye los paquetes en un contenedor limpio, los instala,
comprueba lo instalado, los desinstala y falla si queda algún archivo.
