# Brisa

Sistema operativo liviano y fácil de usar para la casa, en español. Se prueba
desde un USB sin tocar la PC y se instala desde el mismo USB.

*"Brisa" es un nombre provisorio: se cambia en `config/brisa.conf`.*

- **Base:** Ubuntu 26.04 LTS, sin snaps
- **Escritorio:** Xfce, con barra arriba, dock abajo y botones de ventana a la izquierda
- **Incluye:** Firefox, documentos y planillas (LibreOffice), PDF, fotos, videos,
  impresoras, escáner y tienda de programas
- **Se cuida solo:** actualizaciones de seguridad automáticas y firewall activado
- **Requisitos:** PC de 64 bits, 4 GB de memoria y 15 GB de disco. Arranca en
  equipos con BIOS y con UEFI, incluido Secure Boot

## Descargar la imagen

GitHub la construye sola cada vez que cambia la receta:

1. Iniciar sesión en GitHub y abrir la pestaña **Actions** de este repositorio.
2. Entrar en la última ejecución de **Construir ISO** con tilde verde.
3. Abajo de todo, en **Artifacts**, descargar `brisa-iso`.
4. Descomprimir el `.zip`: adentro está el archivo `.iso`.

Cada descarga se conserva 14 días. Si venció, se vuelve a generar con
**Re-run all jobs** (hasta 30 días después) o con cualquier cambio en la receta.

## Construir la imagen a mano

Hace falta Ubuntu o Debian (puede ser una máquina virtual), internet y unos
15 GB libres.

```bash
sudo apt install debootstrap squashfs-tools xorriso dosfstools mtools curl gpg
```

```bash
sudo ./construir.sh
```

El resultado queda en `salida/`.

## Probarla sin instalar nada

```bash
sudo apt install qemu-system-x86 qemu-utils ovmf
```

```bash
sudo herramientas/probar.sh
```

También se puede abrir la ISO en VirtualBox: tipo Linux, Ubuntu de 64 bits,
4 GB de memoria.

## Pasarla a un USB

Con [balenaEtcher](https://etcher.balena.io) o Rufus (en modo "imagen DD").
**Se borra todo lo que tenga el USB.** Después se reinicia la PC eligiendo el
USB en el menú de arranque (suele ser F12, F9 o Esc).

> Instalar con "Borrar todo el disco" elimina Windows y los archivos de esa PC.
> Hacé una copia de seguridad antes.

## Modificarla

Ver [docs/personalizar.md](docs/personalizar.md).
