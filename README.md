# TurboTux 🏁

Una distro de AtDev para dar otra vuelta a PCs antiguos, con una estética original de carreras. Este repositorio es un **prototipo en desarrollo**, no una versión lista para instalar.

## Primera vuelta: live experimental de 64 bits

El script prepara una imagen Debian Live 13 (trixie), con LXQt, Openbox, LightDM, NetworkManager y Firefox ESR. Incluye un fondo SVG original en `/usr/share/backgrounds/turbotux/pista.svg`; aún hay que seleccionarlo manualmente en el escritorio. La imagen es **live**, sin instalador: no está lista para instalarse en disco.

**Estado:** la sintaxis del script se ha revisado, pero todavía no se ha compilado ni arrancado la ISO. El rendimiento y la compatibilidad con equipos antiguos no están verificados.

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

Son una meta del proyecto, pero aún no hay imagen de 32 bits. Debian 13 no incluye kernel ni instalador oficiales para PCs exclusivamente i386: su soporte i386 es para ejecutar software de 32 bits en máquinas amd64. Evaluaremos una base alternativa mantenida para esos equipos antes de implementar esa edición. [Información oficial de Debian](https://www.debian.org/ports/i386/).

## Siguientes pasos

- Compilar la primera ISO y arrancarla en una VM.
- Medir memoria y rendimiento en hardware real; reducir paquetes según los resultados.
- Aplicar el fondo y diseñar el tema visual, iconos y pantalla de inicio.
- Investigar una base mantenida para equipos i386 y probarla por separado.
- Diseñar y probar una opción de instalación, antes de prometer soporte de instalación.

La identidad gráfica será original; el proyecto no está asociado oficialmente a marcas de carreras o juguetes.
