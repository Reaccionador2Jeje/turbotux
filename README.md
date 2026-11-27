# TurboTux 🏁

Una distro de AtDev para dar otra vuelta a PCs antiguos, con una estética original de carreras. Este repositorio es un **prototipo en desarrollo**, no una versión lista para instalar.

## Primera vuelta: live experimental de 64 bits

El script prepara una imagen Debian Live 13 (trixie), con LXQt, Openbox, LightDM, NetworkManager y Firefox ESR. El perfil incluye un fondo SVG original, preferencias iniciales de PCManFM-Qt y el tema de ventanas Openbox “TurboTux”; falta probarlos dentro de una sesión arrancada. También incluye `turbotux-info` para consultar el kernel, procesador, arquitectura y memoria, y el menú local TurboTux Pit Stop, que incluye una revisión de memoria, discos, espacio de la sesión y estado de red sin modificar el sistema. La imagen es **live**, sin instalador: no se puede instalar en disco.

**Estado:** el perfil pasa comprobaciones estáticas y pruebas locales de sus herramientas. La ISO aún no se ha compilado ni arrancado; el workflow manual intenta construirla y verificar el arranque en una VM desechable. Rendimiento y compatibilidad con equipos antiguos siguen sin verificarse.

### Compilar

En una máquina o máquina virtual de compilación **Debian 13 amd64** con conexión a internet, espacio suficiente y privilegios de administrador:

```bash
sudo apt update
sudo apt install live-build debootstrap xorriso
git clone https://github.com/Reaccionador2Jeje/turbotux.git
cd turbotux
sudo bash build-turbotux.sh amd64
```

El resultado debería quedar en `build/amd64/` si la compilación termina correctamente. El script no sobrescribe ese directorio: hay que moverlo o eliminarlo manualmente antes de volver a compilar. `live-build` usa privilegios elevados y puede montar sistemas de archivos; usa preferentemente una VM dedicada. Prueba la ISO en una VM antes de escribirla en un USB. No se ha validado la persistencia de datos.

## ¿Y los 32 bits?

TurboTux de **64 bits seguirá basado en Debian**. Solo para la edición de 32 bits proponemos **antiX 26.1**, que ofrece imágenes de 32 bits y una edición Core mínima. Es una propuesta aún no implementada ni probada; hay que verificar compatibilidad, actualizaciones, licencias y construcción antes de distribuirla. Debian 13 no incluye kernel ni instalador oficiales para PCs exclusivamente i386: su soporte i386 está dirigido a equipos amd64. [Información oficial de Debian](https://www.debian.org/ports/i386/) · [Descargas oficiales de antiX](https://antixlinux.com/download/).

## Código del sistema

- `turbotux-packages.list`: paquetes para el sistema Debian amd64.
- `turbotux-wallpaper.svg`, `turbotux-logo.svg` y `turbotux-desktop.conf`: arte y preferencias iniciales de escritorio.
- `turbotux-openbox-themerc` y `turbotux-openbox-rc.xml`: tema visual original y selección predeterminada para Openbox.
- `turbotux-info`, `turbotux-health`, `turbotux-welcome` y sus lanzadores: diagnóstico local y menú Pit Stop. El servicio `turbotux-boot-smoke` verifica en una VM que los archivos principales estén incluidos y que LightDM se active; la señal no sustituye la revisión visual de la sesión. `turbotux-health` es de solo lectura, no guarda datos ni verifica conexión a Internet; en una sesión live, el espacio de `/` puede ser temporal.
- `build-turbotux.sh`: integra esos archivos al construir la imagen live.

La comprobación estática se ejecuta con `bash check-profile.sh`; las pruebas locales del diagnóstico se ejecutan con `python3 test-health.py`. Ninguna instala nada ni genera una ISO. El workflow manual `.github/workflows/turbotux-image.yml` construye la imagen en un contenedor Debian 13 desechable, la arranca con QEMU y solo publica el artefacto si la comprobación de arranque termina correctamente. Esta es una primera capa de personalización sobre Debian y componentes existentes, no un kernel o sistema escrito desde cero. Los cambios aún no se han probado dentro de un sistema arrancado.

## Siguientes pasos

- Construir la primera ISO y pasar la verificación de arranque en QEMU.
- Verificar visualmente la sesión LXQt, fondo y tema, porque el arranque automatizado no prueba su apariencia.
- Medir memoria y rendimiento en hardware real; reducir paquetes según resultados.
- Diseñar e integrar una instalación segura a disco y probarla en VM antes de publicar una versión instalable.
- Evaluar antiX de 32 bits y probar esa edición por separado.

La identidad gráfica será original; el proyecto no está asociado oficialmente a marcas de carreras o juguetes.
