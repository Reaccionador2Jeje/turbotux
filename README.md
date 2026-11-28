# TurboTux 🏁

Una distro experimental de AtDev para dar otra vuelta a PCs antiguos, con una estética original de carreras. Este repositorio es un **prototipo en desarrollo**, no una versión lista para uso cotidiano.

> **Instalador experimental, aún NO verificado.** La rama `experimental/calamares-installer` integra Calamares, pero no se debe presentar ni usar como una distribución instalable confiable hasta verificar en máquinas virtuales desechables una instalación completa y el reinicio posterior, tanto en BIOS como UEFI. **No pruebes en hardware real ni en discos que contengan datos:** seleccionar un disco en Calamares puede reparticionarlo o borrar irreversiblemente sus datos. Haz pruebas solo en una VM aislada con un disco virtual nuevo, creado exclusivamente para ese ensayo. Necesita internet durante la instalación para obtener paquetes, incluido GRUB. El repositorio de paquetes del ISO no se asume presente.

## Estado actual de la rama experimental

El perfil amd64 añade Calamares y un lanzador gráfico de escritorio/menú. El script `turbotux-installer-setup` coloca el lanzador y sustituye el helper Debian `sources-media`: configura fuentes HTTPS oficiales de Debian Trixie y ejecuta `apt-get update` dentro del sistema destino. Esto evita dar por hecho que `file:/run/live/medium` contiene un índice APT o los paquetes GRUB. Los pasos de Debian `bootloader-config` instalan `grub-pc` o `grub-efi` desde APT según el firmware; requieren red y deben probarse en cada modo.

La integración es **experimental y pendiente de pruebas de instalación reales en VM**. Una comprobación de arranque de LightDM no demuestra que Calamares pueda particionar, configurar usuarios, obtener paquetes, instalar el cargador, limpiar la configuración live y reiniciar correctamente. No hay que considerar ningún artefacto ISO como verificado para instalación basándose solo en un smoke test. No se ha comprobado todavía la autenticación del lanzador/polkit, la limpieza de toda configuración live del destino ni el reinicio desde disco instalado.

## Live amd64 y compilación

La imagen Debian Live 13 (trixie) usa LXQt, Openbox, LightDM, NetworkManager y Firefox ESR. El perfil también incluye fondos y tema TurboTux, `turbotux-info` para consultar kernel/procesador/arquitectura/memoria y un menú local Pit Stop que revisa memoria, discos, espacio de sesión y red sin modificar el sistema.

En una máquina o VM de compilación **Debian 13 amd64**, con conexión, espacio suficiente y privilegios de administrador:

```bash
sudo apt update
sudo apt install live-build debootstrap xorriso
git clone https://github.com/Reaccionador2Jeje/turbotux.git
cd turbotux
git switch experimental/calamares-installer
sudo bash build-turbotux.sh amd64
```

El resultado se guarda en `build/amd64/`. El script no sobrescribe ese directorio: muévelo o elimínalo manualmente antes de compilar otra vez. `live-build` requiere privilegios elevados y puede montar sistemas de archivos, por lo que se recomienda una VM dedicada. Prueba las imágenes solamente en VMs con discos virtuales desechables; no escribas la ISO en USB/disco real para ensayar el instalador.

El workflow manual `.github/workflows/turbotux-image.yml` compila en Debian 13 y comprueba el arranque de la sesión en QEMU. **Ese control de arranque es solo smoke test y no prueba una instalación.** Para validar Calamares se necesita instalar en un disco virtual nuevo protegido contra cualquier disco del host, apagar y volver a arrancar desde ese disco, recogiendo registros y resultados diferenciados para BIOS y UEFI. Hasta entonces, los fallos o bloqueos de instalación están pendientes.

## Arquitectura de 32 bits

La integración Calamares actual es **solo amd64**. La edición de 32 bits no cambia con este trabajo. Para i386 se ha propuesto antiX 26.1, pero sigue sin implementarse ni probarse; Debian 13 no incluye kernel ni instalador oficial para equipos exclusivamente i386. [Información oficial de Debian](https://www.debian.org/ports/i386/) · [Descargas oficiales de antiX](https://antixlinux.com/download/).

## Archivos y controles

- `turbotux-packages.list`: paquetes Debian incluidos en la live amd64, entre ellos Calamares.
- `turbotux-installer-setup`: integra el lanzador y el helper de fuentes de red en el sistema live.
- `build-turbotux.sh`: construye la imagen Debian Live e integra los archivos del perfil.
- `turbotux-wallpaper.svg`, `turbotux-logo.svg` y `turbotux-desktop.conf`: arte y preferencias del escritorio.
- `turbotux-openbox-themerc` y `turbotux-openbox-rc.xml`: tema visual de Openbox.
- `turbotux-info`, `turbotux-health`, `turbotux-welcome` y lanzadores: diagnóstico local. El servicio `turbotux-boot-smoke` solo comprueba archivos y que LightDM se active; no certifica instalación.
- `bash check-profile.sh` comprueba estáticamente el perfil; `python3 test-health.py` ejecuta pruebas locales del diagnóstico. Ninguna prueba instala el sistema ni produce una ISO.

La identidad gráfica es original; el proyecto no está asociado oficialmente a marcas de carreras o juguetes.
