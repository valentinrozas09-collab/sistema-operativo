# Cómo cambiar las cosas

Después de cualquier cambio se regenera solo la parte afectada:

| Qué querés cambiar | Dónde | Qué ejecutar |
|---|---|---|
| Nombre, versión, idioma, zona horaria, teclado | `config/sistema.conf` | `personalizar iso` |
| Navegador | `config/sistema.conf` | borrar `trabajo/raiz` y construir todo |
| Agregar programas | `config/paquetes/30-programas.txt` | `paquetes personalizar iso` |
| Quitar programas | `config/paquetes/` | borrar `trabajo/raiz` y construir todo |
| Versión de Blood | `config/sistema.conf` (versión y suma SHA-256) | `paquetes personalizar iso` |
| Versión de OpenCode | `config/sistema.conf` (versión y suma) | `paquetes personalizar iso` |
| Tope de memoria de los asistentes | `sistema/usr/local/bin/gemini` y `opencode` | `personalizar iso` |
| Editor y herramientas para programar | `config/paquetes/35-programacion.txt` y `sistema/usr/share/geany/` | `paquetes personalizar iso` |
| Uso de memoria | `sistema/etc/systemd/zram-generator.conf`, `sistema/etc/sysctl.d/60-memoria.conf` y `sistema/etc/default/earlyoom` | `personalizar iso` |
| Tonos de azul, grises, íconos, fondos y botones de ventana | `herramientas/generar-aspecto.py` | `personalizar iso` |
| Logo | `sistema/usr/local/share/escritorio/`: `logo.svg` (símbolo) y `logo-con-nombre.svg` (arranque e instalador) | `personalizar iso` |
| Opciones de la ventana Apariencia | `sistema/usr/local/bin/apariencia` (mismos tonos y fondos que el anterior) | `personalizar iso` |
| Colores del instalador | `sistema/etc/calamares/branding/sistema/` | `personalizar iso` |
| Colores de la terminal | `xfce4-terminal.xml`, en `sistema/etc/xdg/xdg-escritorio/xfce4/` | `personalizar iso` |
| Íconos del dock | `sistema/etc/skel/.config/plank/` y `sistema/usr/share/glib-2.0/schemas/` | `personalizar iso` |
| Barra superior, atajos, ventanas | `sistema/etc/xdg/xdg-escritorio/xfce4/` | `personalizar iso` |
| Cantidad de escritorios | `workspace_count` en `sistema/etc/xdg/xdg-escritorio/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml` | `personalizar iso` |
| Indicador de la barra y monitor | `sistema/usr/local/bin/recursos-barra` y `monitor-recursos` | `personalizar iso` |
| Cada cuánto se actualizan los programas de Flathub | `sistema/usr/local/lib/systemd/system/actualizar-flathub.timer` | `personalizar iso` |
| Nombres en el menú y programas ocultos | `herramientas/configurar-dentro.sh` | `personalizar iso` |
| Pasos del instalador | `sistema/etc/calamares/` | `personalizar iso` |
| Menú de arranque del USB | `config/grub-iso.cfg` | `iso` |

Por ejemplo:

```bash
sudo ./construir.sh personalizar iso
```

## Cómo está hecho el aspecto

`generar-aspecto.py` arma un tema completo por cada tono (`Escritorio-Azul`,
`Escritorio-Celeste` y `Escritorio-Indigo`): programas, íconos y bordes de
ventana. Parte de Orchis oscuro y le cambia los colores; los íconos que no
dibuja salen de Papirus. No usa transparencias ni desenfoques en los temas,
para no sumar trabajo a equipos modestos.

## Cómo funciona con poca memoria

1. **Memoria comprimida (zram):** lo que no se usa se comprime dentro de la RAM.
2. **Archivo de intercambio de 2 GB:** el instalador lo crea en el disco para lo
   que no entra ni comprimido.
3. **earlyoom:** si igual se agota todo, cierra el programa que más ocupa antes de
   que la PC se cuelgue. Lo que ese programa no haya guardado se pierde.

La sesión desde el USB solo tiene el primer y el tercer punto.

## Publicar una versión nueva

Los sistemas instalados buscan la última versión publicada en GitHub
(`REPOSITORIO` en `config/sistema.conf`).

1. Subir el número de `VERSION` en `config/sistema.conf`.
2. Escribir las novedades en `docs/novedades/<versión>.md`.
3. Subir una etiqueta con ese número: `git tag v0.9 && git push origin v0.9`.

GitHub arma el paquete y lo publica. Se aplica con
`herramientas/aplicar-actualizacion.sh`: instala los programas que falten de
`config/paquetes/`, copia `sistema/` y quita los archivos propios que ya no estén.
Lo que la persona desinstaló no vuelve, salvo lo de `10-base.txt` y
`20-escritorio.txt`. Para saberlo compara con las listas que cada versión deja en
`/usr/local/share/argentum/` (`archivos` y `paquetes`; la segunda, desde la 0.8.1).
No desinstala programas ni actualiza Blood u OpenCode.

Al final anota la versión en `/usr/local/share/argentum/version`. Si algo falla
antes, ese número no cambia y la actualización se vuelve a ofrecer.

La descarga se comprueba con la suma que publica GitHub. Eso detecta archivos
dañados, pero no protege si alguien entra a la cuenta de GitHub: conviene tenerla
con verificación en dos pasos, porque lo publicado llega a todas las PC.

## Cómo está organizado

- `sistema/` se copia tal cual sobre la raíz del sistema. Los textos `@NOMBRE@`,
  `@ID@`, etc. se reemplazan por los valores de `config/sistema.conf`.
- `herramientas/configurar-dentro.sh` hace lo que no se puede resolver copiando
  archivos (activar servicios, generar idiomas, identidad del sistema).
- `trabajo/` y `salida/` se generan y no se guardan en el repositorio.

## Si vas a distribuirlo

La base es Ubuntu. Para uso propio no hay restricciones, pero "Ubuntu" es marca
registrada de Canonical: antes de publicar la imagen hay que revisar su política
de propiedad intelectual. También conviene verificar que el nombre elegido no
esté registrado; "Argentum" no se verificó.
