# Argentum

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="sistema/usr/local/share/escritorio/logo-con-nombre.svg">
  <img src="docs/logo.svg" alt="Logo de Argentum OS" width="260">
</picture>

Sistema operativo liviano y fácil de usar para la casa, en español. Se prueba
desde un USB sin tocar la PC y se instala desde el mismo USB.

- **Base:** Ubuntu 26.04 LTS, sin snaps
- **Escritorio:** Xfce oscuro con detalles azules, con barra arriba, dock abajo y botones de ventana a la izquierda
- **Incluye:** Firefox, documentos y planillas (LibreOffice), PDF, fotos, videos,
  impresoras, escáner y tienda de programas
- **Para programar:** editor Geany con Python y [Blood](https://github.com/anomalyco/blood)
- **Se cuida solo:** actualizaciones de seguridad automáticas, firewall activado y
  copias de seguridad
- **Requisitos:** PC de 64 bits, 1 GB de memoria (4 GB para usar cómodo Firefox
  o LibreOffice) y 15 GB de disco. Arranca en equipos con BIOS y con UEFI,
  incluido Secure Boot

## Descargar la imagen

GitHub la construye sola cada vez que cambia la receta:

1. Iniciar sesión en GitHub y abrir la pestaña **Actions** de este repositorio.
2. Entrar en la última ejecución de **Construir ISO** con tilde verde.
3. Abajo de todo, en **Artifacts**, descargar `argentum-iso`.
4. Descomprimir el `.zip`: adentro está el archivo `.iso`.

Cada descarga se conserva 14 días. Si venció, se vuelve a generar con
**Re-run all jobs** (hasta 30 días después) o con cualquier cambio en la receta.

## Construir la imagen a mano

Hace falta Ubuntu o Debian (puede ser una máquina virtual), internet y unos
15 GB libres.

```bash
sudo apt install debootstrap squashfs-tools xorriso dosfstools mtools curl gpg openssl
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

## Programar

Abrí **Nuevo programa** desde el menú, elegí un nombre y el lenguaje. Se crea en
`Documentos/Programas` y se abre en el editor:

| Tecla | Qué hace |
|---|---|
| F5 | Ejecuta el programa |
| F8 | Comprueba si tiene errores |
| F9 | Corre las pruebas (Blood) |

- **Python** es estable y funciona en cualquier PC.
- **Blood** es experimental: sus autores avisan que cambia sin mantener
  compatibilidad y que no es para producción. Necesita un procesador con AVX2
  (la mayoría de los fabricados desde 2013-2015).

## Asistentes de IA

Vienen instalados, sin cuenta ni clave: cada persona conecta la suya.

| En el menú | Qué es | Qué cuenta usa |
|---|---|---|
| **Gemini** | El chat de Google, en su propia ventana | Cuenta de Google personal |
| **OpenCode** | Asistente para programar, en la terminal | La que elijas, con `/connect` |

Google no ofrece una aplicación de Gemini para Linux: esta ventana es la página
oficial, abierta con Firefox y con una sesión separada de la del navegador. Solo
muestra el botón para volver y la dirección, para saber siempre en qué sitio se
está antes de escribir una contraseña.

Cada uno puede usar hasta 2 GB de RAM; si lo supera se cierra solo ese programa.
Conviene una PC con 2 GB o más: con menos andan, pero apoyándose en el
intercambio. OpenCode trabaja en `Documentos/Programas` y no se actualiza solo:
para bajar la última versión, `actualizar-asistentes`.

## Apariencia

El sistema es oscuro, con detalles azules. En **Ajustes → Apariencia** se elige
el tono (azul, celeste o índigo) y el fondo de pantalla (Noche, Plata, Glaciar o
una imagen propia). El cambio se ve al instante.

En la misma ventana está la **luz nocturna**: colores cálidos de 20 a 7 h.

## Actualizar Argentum

Cuando hay una versión nueva aparece un aviso, como mucho una vez por día. Se
instala desde **Ajustes → Actualizar Argentum**, con la contraseña, y se
conservan documentos, programas y preferencias; lo que hayas desinstalado no
vuelve. Antes se guarda un punto para volver atrás, si hay lugar en el disco
(ocupa como el sistema y 1,3 GB más). Si se corta a mitad de camino, la misma
ventana la vuelve a ofrecer.

Sirve desde la 0.8. Para pasar de una anterior hay que instalar de nuevo.

## Copias de seguridad

- **Copias de seguridad** guarda tus documentos en un disco externo o en la red,
  a mano o en forma automática.
- **Volver atrás el sistema** recupera el sistema como estaba en una fecha. No
  incluye documentos ni crea puntos por su cuenta, salvo el de cada actualización.

## Más programas

La **Tienda** ofrece los de Ubuntu y los de Flathub. Los de Flathub suelen ser
más nuevos, pero ocupan más: el primero baja además una base común. Se actualizan
solos una vez por día, salvo con una conexión medida (por ejemplo, la de un
celular).

## Atajos útiles

| Teclas | Qué hace |
|---|---|
| Super | Abre Programas |
| Super + V | Historial de lo copiado (se borra al cerrar la sesión) |
| Super + E | Archivos |
| Super + L | Bloquea la pantalla |

## Escritorios

Hay cuatro, para separar las ventanas por tema. Se eligen con los números de la
barra de arriba o con el teclado:

| Teclas | Qué hace |
|---|---|
| Ctrl + Alt + ← o → | Cambia de escritorio |
| Ctrl + Alt + Shift + ← o → | Lleva la ventana actual al de al lado |

La cantidad se cambia en **Ajustes → Escritorios**.

## Ver el uso del equipo

La barra de arriba muestra procesador, memoria y temperatura; se ponen en rojo
al llegar al límite. Con un clic se abre el **Monitor del sistema**, que suma
internet, batería y los programas abiertos, con un botón para cerrarlos.

La temperatura depende de que la PC tenga un sensor compatible. En una máquina
virtual no aparece.

## Pasarla a un USB

Con [balenaEtcher](https://etcher.balena.io) o Rufus (en modo "imagen DD").
**Se borra todo lo que tenga el USB.** Después se reinicia la PC eligiendo el
USB en el menú de arranque (suele ser F12, F9 o Esc).

> Instalar con "Borrar todo el disco" elimina Windows y los archivos de esa PC.
> Hacé una copia de seguridad antes.

## Modificarla

Ver [docs/personalizar.md](docs/personalizar.md).
