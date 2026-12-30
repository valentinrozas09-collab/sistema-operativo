# Cómo cambiar las cosas

Después de cualquier cambio se regenera solo la parte afectada:

| Qué querés cambiar | Dónde | Qué ejecutar |
|---|---|---|
| Nombre, versión, idioma, zona horaria, teclado | `config/brisa.conf` | `personalizar iso` |
| Navegador | `config/brisa.conf` | borrar `trabajo/raiz` y construir todo |
| Agregar programas | `config/paquetes/30-programas.txt` | `paquetes personalizar iso` |
| Quitar programas | `config/paquetes/` | borrar `trabajo/raiz` y construir todo |
| Colores, logo, fondo y botones de ventana | `herramientas/generar-aspecto.py` | `personalizar iso` |
| Íconos del dock | `sistema/etc/skel/.config/plank/` y `sistema/usr/share/glib-2.0/schemas/` | `personalizar iso` |
| Barra superior, atajos, ventanas | `sistema/etc/xdg/xdg-escritorio/xfce4/` | `personalizar iso` |
| Nombres en el menú y programas ocultos | `herramientas/configurar-dentro.sh` | `personalizar iso` |
| Pasos del instalador | `sistema/etc/calamares/` | `personalizar iso` |
| Menú de arranque del USB | `config/grub-iso.cfg` | `iso` |

Por ejemplo:

```bash
sudo ./construir.sh personalizar iso
```

## Cómo está organizado

- `sistema/` se copia tal cual sobre la raíz del sistema. Los textos `@NOMBRE@`,
  `@ID@`, etc. se reemplazan por los valores de `config/brisa.conf`.
- `herramientas/configurar-dentro.sh` hace lo que no se puede resolver copiando
  archivos (activar servicios, generar idiomas, identidad del sistema).
- `trabajo/` y `salida/` se generan y no se guardan en el repositorio.

## Si vas a distribuirlo

La base es Ubuntu. Para uso propio no hay restricciones, pero "Ubuntu" es marca
registrada de Canonical: antes de publicar la imagen hay que revisar su política
de propiedad intelectual. También conviene verificar que el nombre elegido no
esté registrado; "Brisa" es provisorio y no se verificó.
