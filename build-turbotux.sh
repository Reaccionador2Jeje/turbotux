#!/usr/bin/env bash
# TurboTux: experimental Debian Live image builder. Run on Debian 13 amd64.
set -Eeuo pipefail

usage() {
  cat <<'HELP'
Uso: sudo bash build-turbotux.sh [amd64]
Genera una ISO live experimental para PCs amd64 en build/amd64/.
Requiere Debian 13 amd64 y los paquetes live-build, debootstrap y xorriso.
El directorio de salida no debe existir. No se borran archivos existentes.
La edición de 32 bits aún no está implementada.
HELP
}

arch=${1:-amd64}
case "$arch" in
  -h|--help) usage; exit 0 ;;
  amd64) ;;
  i386|x86) echo 'Error: la imagen de 32 bits aún no está implementada; Debian 13 no tiene kernel ni instalador i386 oficiales.' >&2; exit 2 ;;
  *) echo "Arquitectura no soportada: $arch" >&2; usage >&2; exit 2 ;;
esac
if (( $# > 1 )); then usage >&2; exit 2; fi
if [[ $EUID -ne 0 ]]; then echo 'Ejecuta el script con sudo en una máquina de compilación Debian 13.' >&2; exit 1; fi
for cmd in lb debootstrap xorriso dpkg; do
  command -v "$cmd" >/dev/null || { echo "Falta $cmd. Instala live-build debootstrap xorriso." >&2; exit 1; }
done
[[ $(dpkg --print-architecture) == amd64 ]] || { echo 'Se necesita un sistema de compilación amd64.' >&2; exit 1; }
if [[ ! -r /etc/os-release ]] || ! grep -qx 'VERSION_CODENAME=trixie' /etc/os-release; then
  echo 'Usa un entorno de compilación Debian 13 (trixie); no se modifica este equipo.' >&2
  exit 1
fi
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
for file in turbotux-packages.list turbotux-wallpaper.svg turbotux-desktop.conf turbotux-info turbotux-health turbotux-boot-smoke turbotux-boot-smoke.service turbotux-info.desktop turbotux-welcome turbotux-welcome.desktop turbotux-logo.svg turbotux-openbox-rc.xml turbotux-openbox-themerc README.md turbotux-installer-setup/turbotux-installer-setup; do
  [[ -f "$root/$file" && -r "$root/$file" ]] || { echo "Falta el archivo del sistema: $file" >&2; exit 1; }
done
out="$root/build/amd64"
if [[ -e "$out" ]]; then echo "Ya existe $out. Muévelo o elimínalo manualmente antes de repetir." >&2; exit 1; fi
mkdir -p "$out"
cd "$out"

lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --archive-areas 'main contrib non-free non-free-firmware' \
  --debian-installer false \
  --bootappend-live 'boot=live components locales=es_CL.UTF-8 keyboard-layouts=latam console=tty0 console=ttyS0,115200n8'

# El perfil del sistema se mantiene como archivos versionados, separado del builder.
mkdir -p config/package-lists \
  config/includes.chroot/usr/share/backgrounds/turbotux \
  config/includes.chroot/etc/skel/.config/pcmanfm-qt/lxqt \
  config/includes.chroot/etc/skel/.config/openbox \
  config/includes.chroot/etc/systemd/system/graphical.target.wants \
  config/includes.chroot/etc/systemd/system \
  config/includes.chroot/usr/share/themes/TurboTux/openbox-3 \
  config/includes.chroot/usr/local/bin \
  config/includes.chroot/usr/share/applications \
  config/includes.chroot/usr/share/pixmaps \
  config/includes.chroot/usr/share/doc/turbotux
install -m 0644 "$root/turbotux-packages.list" config/package-lists/turbotux.list.chroot
install -m 0644 "$root/turbotux-wallpaper.svg" config/includes.chroot/usr/share/backgrounds/turbotux/pista.svg
install -m 0644 "$root/turbotux-desktop.conf" config/includes.chroot/etc/skel/.config/pcmanfm-qt/lxqt/settings.conf
install -m 0644 "$root/turbotux-openbox-rc.xml" config/includes.chroot/etc/skel/.config/openbox/rc.xml
install -m 0644 "$root/turbotux-openbox-themerc" config/includes.chroot/usr/share/themes/TurboTux/openbox-3/themerc
install -m 0755 "$root/turbotux-info" config/includes.chroot/usr/local/bin/turbotux-info
install -m 0755 "$root/turbotux-health" config/includes.chroot/usr/local/bin/turbotux-health
install -m 0755 "$root/turbotux-boot-smoke" config/includes.chroot/usr/local/bin/turbotux-boot-smoke
install -m 0644 "$root/turbotux-boot-smoke.service" config/includes.chroot/etc/systemd/system/turbotux-boot-smoke.service
ln -s /etc/systemd/system/turbotux-boot-smoke.service config/includes.chroot/etc/systemd/system/graphical.target.wants/turbotux-boot-smoke.service
install -m 0755 "$root/turbotux-welcome" config/includes.chroot/usr/local/bin/turbotux-welcome
install -m 0644 "$root/turbotux-info.desktop" config/includes.chroot/usr/share/applications/turbotux-info.desktop
install -m 0644 "$root/turbotux-welcome.desktop" config/includes.chroot/usr/share/applications/turbotux-welcome.desktop
install -m 0644 "$root/turbotux-logo.svg" config/includes.chroot/usr/share/pixmaps/turbotux.svg
install -m 0644 "$root/README.md" config/includes.chroot/usr/share/doc/turbotux/README.md

# Stage Calamares launchers and helpers inside this live-build tree.
bash "$root/turbotux-installer-setup/turbotux-installer-setup" "$out"
printf '%s\n' 'Compilando TurboTux: la descarga y la construcción pueden tardar bastante.'
lb build
printf '\nConstrucción finalizada. Busca la ISO en %s\n' "$out"
