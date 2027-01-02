"""Parte común de las ventanas que ejecutan algo como administrador."""
import subprocess
import threading

import gi

gi.require_version("Gtk", "3.0")
from gi.repository import GLib, Gtk  # noqa: E402


def en_segundo_plano(funcion, al_terminar):
    """Ejecuta sin congelar la ventana; entrega (resultado, error)."""
    def hilo():
        try:
            r = (funcion(), None)
        except Exception as e:  # cualquier falla se muestra en la ventana
            r = (None, e)
        GLib.idle_add(lambda: al_terminar(*r) and False)
    threading.Thread(target=hilo, daemon=True).start()


class VentanaTarea(Gtk.ApplicationWindow):
    """Ícono, título, explicación, avance y un botón de acción."""

    def __init__(self, app, titulo, icono, accion):
        super().__init__(application=app, title=titulo, icon_name=icono, default_width=480, resizable=False)
        self.set_position(Gtk.WindowPosition.CENTER)
        caja = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14, border_width=24)
        self.add(caja)
        fila = Gtk.Box(spacing=16)
        caja.add(fila)
        fila.add(Gtk.Image(icon_name=icono, pixel_size=56, valign=Gtk.Align.START))
        textos = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6, valign=Gtk.Align.CENTER)
        fila.add(textos)
        self.titulo = Gtk.Label(xalign=0, wrap=True, max_width_chars=40)
        self.detalle = Gtk.Label(xalign=0, wrap=True, max_width_chars=48, selectable=False)
        textos.add(self.titulo)
        textos.add(self.detalle)
        self.barra = Gtk.ProgressBar(no_show_all=True)
        caja.add(self.barra)
        self.boton = Gtk.Button(label=accion, halign=Gtk.Align.END, no_show_all=True)
        self.boton.get_style_context().add_class("suggested-action")
        caja.add(self.boton)
        self.ocupada = False
        self.connect("delete-event", self.al_cerrar)
        caja.show_all()

    def mostrar(self, titulo, detalle="", boton=False):
        self.titulo.set_markup(f"<span size='large' weight='600'>{GLib.markup_escape_text(titulo)}</span>")
        self.detalle.set_text(detalle)
        self.detalle.set_visible(bool(detalle))
        self.boton.set_visible(boton)
        if boton:
            self.boton.grab_focus()

    def esperar(self, si):
        if self.ocupada:
            GLib.source_remove(self.pulso)
        self.ocupada = si
        self.barra.set_visible(si)
        if si:
            self.pulso = GLib.timeout_add(120, lambda: self.barra.pulse() or True)

    def al_cerrar(self, *_):
        # Cerrar a mitad de camino dejaría el sistema a medio cambiar
        if self.ocupada:
            self.iconify()
        return self.ocupada

    def ejecutar(self, programa, titulo, al_terminar):
        """Corre `programa` con pkexec; sus líneas "== texto" son el avance."""
        self.mostrar(titulo, "Esperando la contraseña…")
        self.esperar(True)

        def correr():
            ultima = ""
            with subprocess.Popen(["pkexec", programa], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                  text=True, errors="replace") as p:
                for linea in p.stdout:
                    ultima = linea.strip() or ultima
                    if linea.startswith("== "):
                        GLib.idle_add(self.detalle.set_text, linea[3:].strip())
            return p.returncode, ultima.removeprefix("== ")

        def fin(resultado, error):
            self.esperar(False)
            codigo, ultima = resultado or (1, str(error))
            if codigo in (126, 127):
                self.mostrar(titulo, "No se dio permiso: no se cambió nada.", boton=True)
            else:
                al_terminar(codigo == 0, ultima)
        en_segundo_plano(correr, fin)
