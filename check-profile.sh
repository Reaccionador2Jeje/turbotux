#!/usr/bin/env bash
# Static checks only. Does not install packages or build an ISO.
set -Eeuo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
for file in build-turbotux.sh turbotux-info turbotux-health turbotux-boot-smoke turbotux-welcome; do
  bash -n "$root/$file" || fail "sintaxis de $file"
done
for package in live-boot live-config lxqt-core pcmanfm-qt openbox lightdm network-manager firefox-esr lxterminal; do
  grep -Fxq "$package" "$root/turbotux-packages.list" || fail "falta paquete $package"
done
grep -Fq 'Wallpaper=/usr/share/backgrounds/turbotux/pista.svg' "$root/turbotux-desktop.conf" || fail 'ruta de fondo'
grep -Fq 'BgColor=' "$root/turbotux-desktop.conf" || fail 'clave de color de PCManFM-Qt'
grep -Fq 'window.active.title.bg.color: #20285a' "$root/turbotux-openbox-themerc" || fail 'paleta del tema Openbox'
grep -Fq 'Exec=lxterminal --title=TurboTux-Pit-Stop -e turbotux-welcome' "$root/turbotux-welcome.desktop" || fail 'lanzador del menú'
grep -Fq 'turbotux-welcome' "$root/build-turbotux.sh" || fail 'integración del menú en el builder'
grep -Fq 'turbotux-health' "$root/build-turbotux.sh" || fail 'integración del diagnóstico en el builder'
grep -Fq 'turbotux-health' "$root/turbotux-welcome" || fail 'diagnóstico en Pit Stop'
grep -Fq 'TURBOTUX_BOOT_SMOKE_OK' "$root/turbotux-boot-smoke" || fail 'marca de prueba de arranque'
grep -Fq '/dev/ttyS0' "$root/turbotux-boot-smoke" || fail 'salida de prueba por consola serie'
grep -Fq 'graphical.target.wants/turbotux-boot-smoke.service' "$root/build-turbotux.sh" || fail 'servicio de prueba integrado en graphical.target'
grep -Fq 'WantedBy=graphical.target' "$root/turbotux-boot-smoke.service" || fail 'unidad de prueba vinculada a graphical.target'
if grep -Fq 'multi-user.target.wants/turbotux-boot-smoke.service' "$root/build-turbotux.sh"; then fail 'servicio de prueba no debe bloquear multi-user.target'; fi
grep -Fq 'turbotux-boot-smoke.service' "$root/build-turbotux.sh" || fail 'unidad de prueba instalada'
grep -Fq 'console=ttyS0,115200n8' "$root/build-turbotux.sh" || fail 'consola serie para QEMU'
if command -v python3 >/dev/null 2>&1; then
  python3 - "$root" <<'PYTEST'
import sys, xml.etree.ElementTree as ET
from pathlib import Path
root=Path(sys.argv[1])
tree=ET.parse(root/'turbotux-openbox-rc.xml')
ns={'o':'http://openbox.org/3.4/rc'}
assert tree.find('./o:theme/o:name', ns).text == 'TurboTux'
for name in ('turbotux-wallpaper.svg','turbotux-logo.svg'):
    ET.parse(root/name)
PYTEST
fi
printf 'OK: perfil, configuración, SVG y scripts; no se construyó ninguna ISO.\n'
