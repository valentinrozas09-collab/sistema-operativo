"""Dibuja el fondo de pantalla, el logo y los bordes de ventana.

Se ejecuta dentro del sistema en construcción. Todo se genera desde SVG,
así que para cambiar colores o formas alcanza con editar este archivo.
"""
import math
import os
import sys

import gi

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf  # noqa: E402

ID = sys.argv[1]


def png(svg, ruta, ancho=None, alto=None):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    c = GdkPixbuf.PixbufLoader.new_with_type("svg")
    if ancho:
        c.set_size(ancho, alto or ancho)
    c.write(svg.encode())
    c.close()
    c.get_pixbuf().savev(ruta, "png", [], [])


def texto(ruta, contenido):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    with open(ruta, "w") as f:
        f.write(contenido)


# --- Fondo de pantalla -------------------------------------------------------

def onda(y, amplitud, fase, color, opacidad, ancho=3840, alto=2160):
    puntos = []
    for i in range(0, 65):
        x = ancho * i / 64
        t = i / 64 * 2 * math.pi
        v = y + amplitud * (math.sin(t * 0.9 + fase) + 0.35 * math.sin(t * 2.1 + fase * 1.7))
        puntos.append(f"{x:.0f},{v:.0f}")
    return (f'<polygon points="0,{alto} {" ".join(puntos)} {ancho},{alto}" '
            f'fill="{color}" fill-opacity="{opacidad}"/>')


capas = [
    (980, 170, 0.3, "#5cc4cf", 0.55),
    (1180, 190, 1.4, "#3aa3bd", 0.55),
    (1400, 170, 2.5, "#2a7fa8", 0.60),
    (1620, 150, 3.7, "#1f5f8f", 0.65),
    (1850, 120, 5.0, "#1a4674", 0.75),
]
fondo = f"""<svg xmlns="http://www.w3.org/2000/svg" width="3840" height="2160">
<defs><linearGradient id="c" x1="0" y1="0" x2="0.35" y2="1">
<stop offset="0" stop-color="#f7dfc4"/><stop offset="0.35" stop-color="#cfe6df"/>
<stop offset="1" stop-color="#6cc3cf"/></linearGradient></defs>
<rect width="3840" height="2160" fill="url(#c)"/>
{"".join(onda(*c) for c in capas)}</svg>"""
png(fondo, f"/usr/share/backgrounds/{ID}/fondo.png", 2560, 1440)

# --- Logo: tres ráfagas ------------------------------------------------------

TRAZOS = ('<path d="M14 25h25a6 6 0 1 0-6-6"/><path d="M10 33h38a6 6 0 1 1-6 6"/>'
          '<path d="M18 41h14a5 5 0 1 1-5 5"/>')


def logo(trazo, disco=None):
    base = f'<rect x="2" y="2" width="60" height="60" rx="15" fill="{disco}"/>' if disco else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">'
            f'{base}<g fill="none" stroke="{trazo}" stroke-width="4.5" stroke-linecap="round">'
            f'{TRAZOS}</g></svg>')


iconos = "/usr/share/icons/hicolor/scalable/apps"
texto(f"{iconos}/{ID}.svg", logo("#ffffff", "#2a7fa8"))
texto(f"{iconos}/{ID}-menu.svg", logo("#2b3440"))
png(logo("#ffffff", "#2a7fa8"), f"/usr/share/icons/hicolor/256x256/apps/{ID}.png", 256)
png(logo("#ffffff", "#2a7fa8"), f"/usr/share/plymouth/themes/{ID}/logo.png", 128)
png(logo("#ffffff", "#2a7fa8"), "/etc/calamares/branding/sistema/logo.png", 128)

# --- Bordes de ventana (tema de xfwm4) ---------------------------------------
# Botones redondos a la izquierda. El símbolo aparece al pasar el puntero.

TEMA = "/usr/share/themes/Escritorio/xfwm4"
ALTO, RADIO, MARGEN, PASO = 32, 10, 12, 22
BARRA = {"active": "#f2f2f3", "inactive": "#fafafa"}
LINEA = {"active": "#dcdce0", "inactive": "#e6e6e9"}
SIMBOLOS = {
    "close": "M8.2 13.2l5.6 5.6m0-5.6l-5.6 5.6",
    "hide": "M7.6 16h6.8",
    "maximize": "M11 12.4v7.2M7.4 16h7.2",
    "maximize-toggled": "M7.6 14.4h6.8m-6.8 3.2h6.8",
}
COLORES = {"close": "#ee6a5f", "hide": "#f2b544", "maximize": "#58bf65",
           "maximize-toggled": "#58bf65"}
ESTADOS = {"active": (1, False, 0), "inactive": (0, False, 0),
           "prelight": (1, True, 0), "pressed": (1, True, 0.18)}


def pieza(nombre, ancho, alto, cuerpo):
    png(f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="{alto}">{cuerpo}</svg>',
        f"{TEMA}/{nombre}.png")


for boton, simbolo in SIMBOLOS.items():
    for estado, (con_color, con_simbolo, sombra) in ESTADOS.items():
        fondo_barra = BARRA["inactive" if estado == "inactive" else "active"]
        linea = LINEA["inactive" if estado == "inactive" else "active"]
        color = COLORES[boton] if con_color else "#d3d3d7"
        c = (f'<rect width="{PASO}" height="{ALTO}" fill="{fondo_barra}"/>'
             f'<rect width="{PASO}" height="1" fill="{linea}"/>'
             f'<circle cx="11" cy="16" r="7" fill="{color}"/>')
        if sombra:
            c += f'<circle cx="11" cy="16" r="7" fill="#000" fill-opacity="{sombra}"/>'
        if con_simbolo:
            c += (f'<path d="{simbolo}" stroke="#000" stroke-opacity="0.6" stroke-width="1.5" '
                  f'stroke-linecap="round" fill="none"/>')
        pieza(f"{boton}-{estado}", PASO, ALTO, c)

for estado in ("active", "inactive"):
    b, l = BARRA[estado], LINEA[estado]
    for n in range(1, 6):
        pieza(f"title-{n}-{estado}", 1, ALTO,
              f'<rect width="1" height="{ALTO}" fill="{b}"/><rect width="1" height="1" fill="{l}"/>')
    r, m = RADIO, MARGEN
    izquierda = (f'<path d="M0 {ALTO}V{r}A{r} {r} 0 0 1 {r} 0H{m}V{ALTO}z" fill="{b}"/>'
                 f'<path d="M.5 {ALTO}V{r}A{r - .5} {r - .5} 0 0 1 {r} .5H{m}" fill="none" stroke="{l}"/>')
    pieza(f"top-left-{estado}", m, ALTO, izquierda)
    pieza(f"top-right-{estado}", m, ALTO,
          f'<g transform="translate({m} 0) scale(-1 1)">{izquierda}</g>')
    for lado in ("left", "right", "bottom"):
        pieza(f"{lado}-{estado}", 1, 1, f'<rect width="1" height="1" fill="{l}"/>')
    # Esquinas inferiores más altas que el borde: facilitan cambiar el tamaño
    pieza(f"bottom-left-{estado}", 16, 1, f'<rect width="16" height="1" fill="{l}"/>')
    pieza(f"bottom-right-{estado}", 16, 1, f'<rect width="16" height="1" fill="{l}"/>')

texto(f"{TEMA}/themerc", """active_text_color=#2b3440
inactive_text_color=#9a9aa2
button_offset=0
button_spacing=0
full_width_title=true
maximized_offset=0
title_horizontal_offset=0
title_shadow_active=false
title_shadow_inactive=false
title_vertical_offset_active=0
title_vertical_offset_inactive=0
shadow_delta_height=2
shadow_delta_width=0
shadow_delta_x=0
shadow_delta_y=-4
shadow_opacity=38
show_frame_shadow=true
""")
