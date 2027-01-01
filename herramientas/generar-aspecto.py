"""Genera el aspecto: fondos, logo, íconos, temas de programas y bordes de ventana.

Se ejecuta dentro del sistema en construcción. Los dibujos salen de SVG y los
temas, de recolorear Orchis: para cambiar un color alcanza con editar este archivo.
"""
import os
import re
import sys

import gi

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf  # noqa: E402

ID = sys.argv[1]

# Un tema completo por cada tono; se eligen en el programa "Apariencia"
TONOS = {"Azul": "#4a8df8", "Celeste": "#74b9f2", "Indigo": "#8296ff"}
PREDETERMINADO = "Azul"
TINTA = "#0b1016"        # texto e íconos sobre el azul
PLATA = "#dfe3e8"        # trazo de los íconos
FONDO, SUPERFICIE = "#1b1e23", "#23272d"   # ventanas y barras de título
RESALTE, BORDE = "#2b3038", "#3a4049"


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
    with open(ruta, "w", encoding="utf-8") as f:
        f.write(contenido)


# --- Fondos de pantalla: luna sobre la cordillera ----------------------------
# cielo, montañas lejanas, montañas cercanas, primer plano

FONDOS = {
    "noche": ("#1a2c47", "#4a5d7a", "#2a3b55", "#172234"),
    "plata": ("#3b4149", "#737c88", "#4d555f", "#2a2f36"),
    "glaciar": ("#17476b", "#5b93b5", "#2c668c", "#123750"),
}


def fondo(cielo, lejos, medio, cerca):
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1366 768" width="1366" height="768">
<rect width="1366" height="769" fill="{cielo}"/>
<circle cx="985" cy="170" r="74" fill="#d5dae1"/>
<path d="M1010 100a74 74 0 1 1-60 135a92 92 0 0 0 60-135z" fill="#aeb6c1"/>
<path d="M0 470L150 350L245 420L420 235L540 370L640 300L790 440L930 290L1080 420L1200 330L1366 450V769H0z" fill="{lejos}"/>
<path d="M420 235L540 370L490 350L455 385L420 330L380 350L345 314zM930 290L1010 360L965 350L935 385L900 345L868 356zM150 350L200 387L155 392L112 380z" fill="#c3cad4"/>
<path d="M0 590L190 450L330 540L520 420L720 570L900 465L1090 590L1240 490L1366 570V769H0z" fill="{medio}"/>
<path d="M0 680C240 600 420 690 690 640S1130 600 1366 660V769H0z" fill="{cerca}"/></svg>"""


for nombre, colores in FONDOS.items():
    png(fondo(*colores), f"/usr/share/backgrounds/{ID}/{nombre}.png", 2560, 1440)
# El que se usa mientras no se elija otro (también al ingresar y al bloquear)
enlace = f"/usr/share/backgrounds/{ID}/fondo.png"
if os.path.lexists(enlace):
    os.remove(enlace)
os.symlink("noche.png", enlace)

# --- Logo --------------------------------------------------------------------


def logo(azul):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">'
            f'<rect x="2" y="2" width="60" height="60" rx="15" fill="{azul}"/>'
            f'<path d="M15 48L32 15l17 33M23 37h18" fill="none" stroke="{TINTA}" stroke-width="6.5" '
            'stroke-linecap="round" stroke-linejoin="round"/></svg>')


iconos = "/usr/share/icons/hicolor/scalable/apps"
propio = logo(TONOS[PREDETERMINADO])
texto(f"{iconos}/{ID}.svg", propio)
texto(f"{iconos}/{ID}-menu.svg", propio)
png(propio, f"/usr/share/icons/hicolor/256x256/apps/{ID}.png", 256)

# Pantalla de arranque: el logo al centro y, debajo, un arco azul que gira
arranque = f"/usr/share/plymouth/themes/{ID}"
png(propio, f"{arranque}/watermark.png", 128)
CUADROS = 30
for n in range(CUADROS):
    png('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40" width="40" height="40">'
        f'<g fill="none" stroke-width="3" stroke-linecap="round" transform="rotate({n * 360 / CUADROS} 20 20)">'
        f'<circle cx="20" cy="20" r="16" stroke="{RESALTE}"/>'
        f'<path d="M20 4a16 16 0 0 1 16 16" stroke="{TONOS[PREDETERMINADO]}"/></g></svg>',
        f"{arranque}/throbber-{n + 1:04d}.png", 40)
if os.path.isdir("/etc/calamares"):       # no está en un sistema ya instalado
    png(propio, "/etc/calamares/branding/sistema/logo.png", 128)

# --- Íconos: trazo plateado con un detalle azul ------------------------------
# nombres separados por espacios: (trazo plateado, detalle azul), en 24 x 24

HOJA = "M6 3h9l4 4v14H6z"
PANTALLA = "M3 4h18v13H3zM8 21h8M12 17v4"
ICONOS = {
    "firefox web-browser org.xfce.webbrowser":
        ("M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18zM12 3c-5 5-5 13 0 18M12 3c5 5 5 13 0 18", "M3.5 12h17"),
    "org.xfce.thunar org.xfce.filemanager system-file-manager": ("M3 19V5h6l2 3h10v11z", "M3 12h18"),
    "org.xfce.terminal org.xfce.terminalemulator utilities-terminal":
        ("M3 4h18v16H3z", "M7 9l3 3l-3 3M13 15h4"),
    "libreoffice-startcenter libreoffice-main": ("M8 6V3h8l4 4v11h-4M4 6h8l4 4v11H4z", "M7.5 13h5M7.5 17h4"),
    "libreoffice-writer": (HOJA, "M9 12h7M9 16h5"),
    "libreoffice-calc": ("M4 4h16v16H4zM4 14.5h16M14.5 9v11", "M4 9h16M9 9v11"),
    "libreoffice-impress": (PANTALLA, "M8 13v-2M12 13V8M16 13v-3"),
    "libreoffice-draw": ("M4 20l1-5L16 4l4 4L9 19z", "M13 7l4 4"),
    "org.gnome.gThumb": ("M3 5h18v14H3zM8 9v.1", "M4 18l6-6l4 4l3-3l4 4"),
    "io.github.celluloid_player.Celluloid": ("M3 5h18v14H3z", "M10 9l5 3l-5 3z"),
    "galculator accessories-calculator":
        ("M5 3h14v18H5zM9 13v.1M12 13v.1M15 13v.1M9 17v.1M12 17v.1M15 17v.1", "M8.5 8h7"),
    "org.gnome.Software": ("M5 8h14l1 13H4z", "M9 11V7a3 3 0 0 1 6 0v4"),
    "org.xfce.settings.manager preferences-system preferences-desktop":
        ("M4 6h5M13 6h7M4 12h10M18 12h2M4 18h3M11 18h9",
         "M11 4a2 2 0 1 0 0 4a2 2 0 0 0 0-4zM16 10a2 2 0 1 0 0 4a2 2 0 0 0 0-4zM9 16a2 2 0 1 0 0 4a2 2 0 0 0 0-4z"),
    "applications-development geany": ("M8 7l-5 5l5 5M16 7l5 5l-5 5", "M13.5 5l-3 14"),
    "gemini": ("M4 4h16v13h-9l-4 4v-4H4z", "M12 7c.5 2.5 1 3 3.5 3.5c-2.5.5-3 1-3.5 3.5c-.5-2.5-1-3-3.5-3.5c2.5-.5 3-1 3.5-3.5z"),
    "opencode": ("M3 4h18v16H3z", "M9 9l-3 3l3 3M15 9l3 3l-3 3M13 8.5l-2 7"),
    "nuevo-programa": ("M14 3H6v18h13V8zM14 3v5h5", "M12.5 11v6M9.5 14h6"),
    "bienvenida": ("M4 20V9l8-6l8 6v11z", "M12 17c-6-4-3-8 0-5c3-3 6 1 0 5z"),
    "actualizar-sistema": ("M20 12a8 8 0 0 1-14 5M4 12a8 8 0 0 1 14-5M18 3v4h-4M6 21v-4h4", "M12 9v6M9.5 12.5l2.5 2.5l2.5-2.5"),
    "controladores": ("M5 7h14v10H5zM8 17v3M12 17v3M16 17v3", "M12 9.5a2.5 2.5 0 1 0 0 5a2.5 2.5 0 0 0 0-5z"),
    "org.gnome.DejaDup": ("M4 5h16v6H4zM4 13h16v6H4z", "M7 8v.1M7 16v.1M11 8h6M11 16h6"),
    "timeshift": ("M4 12a8 8 0 1 0 3-6.200M4 4v4h4", "M12 8v4.500l3 2"),
    "xfce4-clipman-plugin clipman org.xfce.clipman": ("M6 5h12v16H6zM9 3h6v4H9z", "M9 12h6M9 16h4"),
    "atril": (HOJA, "M9 16c3-1 4-5 3-7c-1 3 2 6 4 6c-2-1-5 0-7 1z"),
    "org.xfce.mousepad accessories-text-editor": ("M5 4h14v17H5zM9 2.5v3M15 2.5v3", "M8.5 11h7M8.5 15h4"),
    "org.gnome.FileRoller": ("M4 8h16v12H4zM4 8l2-4h12l2 4", "M12 4.5v7M10 15h4"),
    "org.gnome.SimpleScan": ("M3 13h18v6H3zM5 13l13-8", "M7 16h5"),
    "org.xfce.taskmanager": ("M4 20V4M4 20h16", "M8 17v-5M12 17V7M16 17v-7"),
    "org.xfce.screenshooter": ("M4 8h4l1.5-3h5L16 8h4v11H4z", "M12 10a3 3 0 1 0 0 6a3 3 0 0 0 0-6z"),
    "utilities-system-monitor": ("M3 4h18v13H3zM8 21h8", "M6 11h3l2-4l3 7l1.5-3H18"),
    "apariencia": ("M12 3a9 9 0 1 0 0 18c3 0 1-4 4-4h3c2-6-2-14-7-14z", "M8 9v.1M13 7.5v.1M7.5 14v.1"),
    "org.xfce.settings.appearance": ("M4 19L9.5 5L15 19M6 14.5h7", "M18.5 12a2.5 3 0 1 0 0 6a2.5 3 0 0 0 0-6zM21 12v7"),
    "org.xfce.settings.display": (PANTALLA, "M8 10.5h8"),
    "org.xfce.settings.keyboard": ("M2 6h20v12H2zM6 10v.1M10 10v.1M14 10v.1M18 10v.1", "M8 14h8"),
    "org.xfce.settings.mouse": ("M12 3a6 6 0 0 0-6 6v6a6 6 0 0 0 12 0V9a6 6 0 0 0-6-6z", "M12 7v3"),
    "org.xfce.settings.color": ("M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z", "M9.5 14.5a2.5 2.5 0 0 0 2.5 2.5"),
    "org.xfce.settings.default-applications":
        ("M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4z", "M13.5 17l2.5 2.5l4.5-5"),
    "org.xfce.session": ("M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18z", "M10 8.5l5.5 3.5L10 15.5z"),
    "org.xfce.settings.accessibility preferences-desktop-accessibility":
        ("M5 9l5 1v4l-2 6M19 9l-5 1v4l2 6M10 14h4", "M12 3.5a1.8 1.8 0 1 0 0 3.6a1.8 1.8 0 0 0 0-3.6z"),
    "org.xfce.workspaces": ("M4 4h7v7H4zM13 13h7v7h-7zM4 13h7v7H4z", "M13 4h7v7h-7z"),
    "org.xfce.xfdesktop": ("M3 5h18v14H3z", "M4 17l5-5l4 4l3-3l4 4"),
    "org.xfce.xfwm4": ("M3 5h18v14H3z", "M3 9h18"),
    "org.xfce.panel": ("M3 5h18v14H3z", "M6 8h5M16 8h2"),
    "org.xfce.powermanager": ("M3 8h15v9H3zM21 11v3", "M11 9l-2 3.5h3.5L10 16"),
    "org.xfce.notification": ("M6 17V10a6 6 0 0 1 12 0v7zM4 17h16", "M10.5 20h3"),
    "org.xfce.ScreenSaver": ("M6 11h12v9H6z", "M8.5 11V8a3.5 3.5 0 0 1 7 0v3"),
    "multimedia-volume-control org.pulseaudio.pavucontrol": ("M4 10v4h4l5 4V6L8 10z", "M16.5 9a4 4 0 0 1 0 6"),
    "printer": ("M7 9V3h10v6M4 9h16v8h-3M7 17H4V9", "M7 14h10v7H7z"),
    "blueman bluetooth": ("M12 3v18l5-4.5L7 7.5M7 16.5L17 7.5L12 3", "M4 12v.1M20 12v.1"),
    "preferences-system-network nm-device-wireless":
        ("M3 9a13 13 0 0 1 18 0M6.5 13a8 8 0 0 1 11 0", "M10 17a3 3 0 0 1 4 0"),
    "system-software-install": ("M4 15v5h16v-5", "M12 4v11M8 11l4 4l4-4"),
    "system-lock-screen xfsm-lock": ("M6 11h12v9H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3", "M12 14.5v2"),
    "system-log-out xfsm-logout xfsm-switch-user": ("M10 4H5v16h5", "M10 12h10M16 8l4 4l-4 4"),
    "system-shutdown xfsm-shutdown": ("M7.5 6a8 8 0 1 0 9 0", "M12 3v8"),
    "system-reboot xfsm-reboot": ("M19 12a7 7 0 1 1-2-5", "M17.5 3v4.5H13"),
    "system-suspend xfsm-suspend system-hibernate xfsm-hibernate": ("M19 14A8 8 0 1 1 10 5a6.5 6.5 0 0 0 9 9z", "M16 5v.1M19 8v.1"),
    "computer": (PANTALLA, "M7 13h10"),
    "avatar-default": ("M5 20c0-8 14-8 14 0", "M12 4a4 4 0 1 0 0 8a4 4 0 0 0 0-8z"),
    "user-trash": ("M6 7l1 14h10l1-14M10 7V4h4v3", "M4 7h16"),
    "user-trash-full": ("M6 7l1 14h10l1-14M10 7V4h4v3M10 11v6M14 11v6", "M4 7h16"),
}


def icono(plata, azul, tono):
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 50 50" width="50" height="50">
<rect x="1.5" y="1.5" width="47" height="47" rx="12.5" fill="{RESALTE}" stroke="#4b5360"/>
<g transform="translate(11 11) scale(1.1667)" fill="none" stroke-linecap="round" stroke-linejoin="round">
<path d="{plata}" stroke="{PLATA}" stroke-width="1.7"/>
<path d="{azul}" stroke="{tono}" stroke-width="2.2"/></g></svg>"""


for tono, azul in TONOS.items():
    base = f"/usr/share/icons/Escritorio-{tono}"
    for nombres, trazos in ICONOS.items():
        for nombre in nombres.split():
            texto(f"{base}/scalable/apps/{nombre}.svg", icono(*trazos, azul))
    texto(f"{base}/scalable/apps/{ID}.svg", logo(azul))
    texto(f"{base}/scalable/apps/{ID}-menu.svg", logo(azul))
    texto(f"{base}/index.theme", f"""[Icon Theme]
Name=Escritorio {tono}
Comment=Trazo plateado con detalles de color
Inherits=Papirus-Dark,hicolor
Directories=scalable/apps

[scalable/apps]
Context=Applications
Size=48
MinSize=8
MaxSize=512
Type=Scalable
""")
# Los programas propios se ven bien aunque se elija otro juego de íconos
for nombre in ("apariencia", "nuevo-programa", "gemini", "opencode",
               "bienvenida", "actualizar-sistema", "controladores"):
    texto(f"{iconos}/{nombre}.svg", icono(*ICONOS[nombre], TONOS[PREDETERMINADO]))

# --- Temas de los programas --------------------------------------------------
# Orchis oscuro con nuestros grises y cada tono de azul

ORCHIS = "/usr/share/themes/Orchis-Dark-Compact"
GRISES = {"#212121": FONDO, "#242424": "#1f2227", "#2c2c2c": SUPERFICIE, "#3c3c3c": RESALTE,
          "#404040": "#323842", "#1d1d1d": "#121418"}


def rgb(color):
    return ", ".join(str(int(color[i:i + 2], 16)) for i in (1, 3, 5))


def recolorear(css, azul):
    cambios = {**GRISES, "#3281ea": azul}
    for viejo, nuevo in cambios.items():
        css = re.sub(viejo, nuevo, css, flags=re.I)
        css = css.replace(f"rgba({rgb(viejo)},", f"rgba({rgb(nuevo)},")

    # Sora no tiene grosor intermedio: 500 se vería como negrita
    css = css.replace("font-weight: 500", "font-weight: 400")

    # Sobre el azul, el texto oscuro se lee mejor que el blanco
    def bloque(m):
        cuerpo = m[0]
        if re.search(rf"background(-color)?: {azul}", cuerpo):
            cuerpo = re.sub(r"(?<![-\w])color: white", f"color: {TINTA}", cuerpo)
        return cuerpo
    css = re.sub(r"\{[^{}]*\}", bloque, css)
    return re.sub(r"(@define-color theme(_unfocused)?_selected_fg_color) white", rf"\1 {TINTA}", css)


MENU = """
/* Menú de programas */
window#whiskermenu-window {{ background-color: {fondo}; border: 1px solid {borde}; }}
window#whiskermenu-window > frame > border {{ margin: 0; padding: 8px; border-radius: 0;
  background-color: transparent; box-shadow: none; }}
window#whiskermenu-window entry.search {{ min-height: 38px; border-radius: 8px; background-color: #121418;
  box-shadow: inset 0 0 0 1px {azul}; }}
window#whiskermenu-window entry.search image {{ color: {azul}; }}
window#whiskermenu-window box.categories > button.radio {{ min-height: 32px; padding: 2px 12px;
  border-radius: 8px; color: #e6e9ed; }}
window#whiskermenu-window box.categories > button.radio:hover {{ background-color: {resalte}; }}
window#whiskermenu-window box.categories > button.radio:checked {{ background-color: {azul}; color: {tinta};
  font-weight: 600; }}
window#whiskermenu-window scrolledwindow.frame {{ background-color: transparent; border: none; }}

/* Barra superior */
.xfce4-panel.background {{ background-color: #15171b; color: #e6e9ed; }}
.xfce4-panel.background button, .xfce4-panel.background button.flat {{ color: #e6e9ed; }}
.xfce4-panel.background button:checked {{ background-color: {azul}; color: {tinta}; }}
"""

for tono, azul in TONOS.items():
    base = f"/usr/share/themes/Escritorio-{tono}"
    for gtk in ("gtk-3.0", "gtk-4.0"):
        with open(f"{ORCHIS}/{gtk}/gtk.css", encoding="utf-8") as f:
            css = recolorear(f.read(), azul)
        if gtk == "gtk-3.0":
            css += MENU.format(azul=azul, tinta=TINTA, fondo=FONDO, borde=BORDE, resalte=RESALTE)
        texto(f"{base}/{gtk}/gtk.css", css)
        texto(f"{base}/{gtk}/gtk-dark.css", '@import url("gtk.css");\n')
        if not os.path.lexists(f"{base}/{gtk}/assets"):
            os.symlink(f"{ORCHIS}/{gtk}/assets", f"{base}/{gtk}/assets")
    texto(f"{base}/index.theme", f"""[Desktop Entry]
Type=X-GNOME-Metatheme
Name=Escritorio {tono}

[X-GNOME-Metatheme]
GtkTheme=Escritorio-{tono}
IconTheme=Escritorio-{tono}
CursorTheme=Bibata-Modern-Classic
""")

# --- Bordes de ventana (tema de xfwm4) ---------------------------------------
# Botones a la izquierda, de trazo plateado; se pintan al pasar el puntero.

ALTO, RADIO, MARGEN, PASO = 34, 10, 10, 26
BARRA = {"active": SUPERFICIE, "inactive": FONDO}
LINEA = {"active": BORDE, "inactive": "#2b3038"}
SIMBOLOS = {
    "close": "M9.5 13.5l7 7m0-7l-7 7",
    "hide": "M9 17h8",
    "maximize": "M9.5 13.5h7v7h-7z",
    "maximize-toggled": "M9 15.5h6v6H9zM11.5 15.5v-3h6v6H15",
}


THEMERC = """active_text_color=#e6e9ed
inactive_text_color=#8b93a0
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
shadow_opacity=45
show_frame_shadow=true
"""


def bordes(tema, azul):
    def pieza(nombre, ancho, alto, cuerpo):
        png(f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="{alto}">{cuerpo}</svg>',
            f"{tema}/{nombre}.png")

    for boton, simbolo in SIMBOLOS.items():
        disco = "#f0695f" if boton == "close" else azul
        for estado in ("active", "inactive", "prelight", "pressed"):
            foco = "inactive" if estado == "inactive" else "active"
            c = (f'<rect width="{PASO}" height="{ALTO}" fill="{BARRA[foco]}"/>'
                 f'<rect width="{PASO}" height="1" fill="{LINEA[foco]}"/>')
            trazo = {"active": "#c3cad4", "inactive": "#767e8a"}.get(estado, TINTA)
            if estado in ("prelight", "pressed"):
                c += f'<circle cx="13" cy="17" r="10" fill="{disco}"/>'
            if estado == "pressed":
                c += '<circle cx="13" cy="17" r="10" fill="#000" fill-opacity="0.2"/>'
            c += (f'<path d="{simbolo}" stroke="{trazo}" stroke-width="1.7" '
                  f'stroke-linecap="round" stroke-linejoin="round" fill="none"/>')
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

    texto(f"{tema}/themerc", THEMERC)


for tono, azul in TONOS.items():
    bordes(f"/usr/share/themes/Escritorio-{tono}/xfwm4", azul)
