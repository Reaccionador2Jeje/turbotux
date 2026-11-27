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
  --bootappend-live 'boot=live components locales=es_CL.UTF-8 keyboard-layouts=latam'

mkdir -p config/package-lists config/includes.chroot/usr/share/backgrounds/turbotux
cat > config/package-lists/turbotux.list.chroot <<'PACKAGES'
live-boot
live-config
systemd-sysv
lxqt-core
openbox
lightdm
xserver-xorg
network-manager
network-manager-gnome
firefox-esr
firmware-linux-free
PACKAGES

# Arte vectorial original: pista naranja, velocidad y noche de neón.
cat > config/includes.chroot/usr/share/backgrounds/turbotux/pista.svg <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">
<defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="#080d27"/><stop offset="1" stop-color="#252659"/></linearGradient><linearGradient id="track" x2="1" y2="0"><stop stop-color="#fc710a"/><stop offset=".5" stop-color="#ffca30"/><stop offset="1" stop-color="#ed460b"/></linearGradient></defs>
<rect width="1920" height="1080" fill="url(#sky)"/><circle cx="1490" cy="250" r="130" fill="#ffb833" opacity=".9"/><path d="M0 760 L340 430 580 670 840 350 1160 730 1440 480 1920 770 V1080 H0Z" fill="#131735"/><path d="M-100 1120 C450 650 650 1050 1050 680 S1620 480 2020 320" fill="none" stroke="#1d1e27" stroke-width="190"/><path d="M-100 1120 C450 650 650 1050 1050 680 S1620 480 2020 320" fill="none" stroke="url(#track)" stroke-width="130"/><path d="M-100 1120 C450 650 650 1050 1050 680 S1620 480 2020 320" fill="none" stroke="#fff0b4" stroke-width="5" stroke-dasharray="32 28"/><text x="120" y="220" fill="#fff" font-family="sans-serif" font-size="100" font-weight="bold" letter-spacing="12">TURBOTUX</text><text x="125" y="275" fill="#5ce1e6" font-family="sans-serif" font-size="26" letter-spacing="6">LISTO PARA OTRA VUELTA</text></svg>
SVG

printf '%s\n' 'Compilando TurboTux: la descarga y la construcción pueden tardar bastante.'
lb build
printf '\nConstrucción finalizada. Busca la ISO en %s\n' "$out"
