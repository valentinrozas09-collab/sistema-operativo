#!/bin/bash
# Ajustes que se aplican dentro del sistema en construcción (los llama
# construir.sh en la etapa "personalizar"). Se puede ejecutar más de una vez.
# Variables recibidas: ID NOMBRE VERSION IDIOMA ZONA TECLADO
# Con ACTUALIZAR=1 respeta lo que cada persona eligió al instalar o cambió
# después: idioma, teclado, nombre del equipo, red, firewall y servicios.

set -euo pipefail

if [ -z "${ACTUALIZAR:-}" ]; then
# --- Idioma, hora y teclado ---
sed -i -E "s/^# *($IDIOMA|en_US.UTF-8|es_ES.UTF-8) /\1 /" /etc/locale.gen
locale-gen
printf 'LANG=%s\n' "$IDIOMA" > /etc/default/locale
ln -sf "/usr/share/zoneinfo/$ZONA" /etc/localtime
echo "$ZONA" > /etc/timezone
sed -i "s/^XKBLAYOUT=.*/XKBLAYOUT=\"$TECLADO\"/" /etc/default/keyboard
fi

# --- Identidad ---
# Guarda el original como .distrib; las actualizaciones de Ubuntu escriben ahí
# y no pisan el nuestro. (Sin --rename: estos archivos no pueden faltar nunca.)
desviar() {
    [ -e "$1.distrib" ] || cp -a "$1" "$1.distrib"
    dpkg-divert --quiet --local --no-rename --add "$1" >/dev/null
}

desviar /usr/lib/os-release
# shellcheck disable=SC1091
codigo="$(. /usr/lib/os-release.distrib; echo "$VERSION_CODENAME")"
cat > /usr/lib/os-release <<FIN
PRETTY_NAME="$NOMBRE $VERSION"
NAME="$NOMBRE"
VERSION_ID="$VERSION"
VERSION="$VERSION"
VERSION_CODENAME=$codigo
UBUNTU_CODENAME=$codigo
ID=$ID
ID_LIKE="ubuntu debian"
LOGO=$ID
FIN
desviar /etc/issue
printf '%s %s \\n \\l\n\n' "$NOMBRE" "$VERSION" > /etc/issue
if [ -z "${ACTUALIZAR:-}" ]; then
echo "$ID" > /etc/hostname
printf '127.0.0.1\tlocalhost\n127.0.1.1\t%s\n' "$ID" > /etc/hosts
fi

if [ -z "${ACTUALIZAR:-}" ]; then
# --- Red ---
# NetworkManager administra todas las conexiones
mkdir -p /etc/netplan
cat > /etc/netplan/01-network-manager-all.yaml <<FIN
network:
  version: 2
  renderer: NetworkManager
FIN
chmod 600 /etc/netplan/01-network-manager-all.yaml
fi

# --- Fondo de pantalla ---
# Xfce guarda el fondo por monitor. En Ubuntu usa esta imagen cuando no hay
# nada elegido, así que apuntarla a la nuestra sirve para cualquier pantalla.
mkdir -p /usr/share/xfce4/backdrops
ln -sf "/usr/share/backgrounds/$ID/fondo.png" /usr/share/xfce4/backdrops/xubuntu-wallpaper.png
# La pantalla de bloqueo no usa la misma: toma la original de Xfce.
desviar /usr/share/backgrounds/xfce/xfce-x.svg
ln -sf "/usr/share/backgrounds/$ID/fondo.png" /usr/share/backgrounds/xfce/xfce-x.svg

# --- Pantalla de arranque ---
# Parte del tema de Ubuntu (que trae los cuadros para la clave del disco) y
# cambia los colores y la posición; los dibujos salen de generar-aspecto.py.
base=/usr/share/plymouth/themes/spinner
tema="/usr/share/plymouth/themes/$ID"
cp "$base"/{bullet,capslock,entry,keyboard,keymap-render,lock}.png "$tema/"
sed -e "s|^ImageDir=.*|ImageDir=$tema|" -e "s|^Name=.*|Name=$NOMBRE|" -e '/^Name\[/d' \
    -e 's/^Background\(Start\|End\)Color=.*/Background\1Color=0x15171b/' \
    -e 's/^WatermarkVerticalAlignment=.*/WatermarkVerticalAlignment=.36/' \
    -e 's/^\(Dialog\|Title\)VerticalAlignment=.*/\1VerticalAlignment=.76/' \
    -e 's/^VerticalAlignment=.*/VerticalAlignment=.76/' \
    "$base/spinner.plymouth" > "$tema/$ID.plymouth"
update-alternatives --quiet --install /usr/share/plymouth/themes/default.plymouth \
    default.plymouth "$tema/$ID.plymouth" 200

# --- Menú de programas ---
# Las copias en /usr/local tienen prioridad y sobreviven a las actualizaciones.
propios=/usr/local/share/applications
mkdir -p "$propios"

# Ocultar lo que no usa una persona en casa (se puede seguir abriendo igual)
for a in calamares plank blueman-adapters thunar-bulk-rename thunar-settings \
    thunar-volman-settings xfce4-file-manager xfce4-mail-reader xfce4-web-browser \
    xfce4-terminal-emulator xfce4-settings-editor xfce-wmtweaks-settings \
    org.xfce.mousepad-settings xfce4-terminal-settings \
    xfce4-clipman-settings panel-preferences python3.14 org.gnome.gThumb.Import libreoffice-xsltfilter; do
    [ -e "/usr/share/applications/$a.desktop" ] || continue
    awk '/^\[Desktop Entry\]/{print; print "NoDisplay=true"; next} !/^NoDisplay=/' \
        "/usr/share/applications/$a.desktop" > "$propios/$a.desktop"
done

# Nombres por lo que hace cada programa, no por su marca
renombrar() {
    [ -e "/usr/share/applications/$1.desktop" ] || return 0
    awk -v n="$2" '/^\[/{e = ($0 == "[Desktop Entry]")}
        e && /^(Name|GenericName)(\[.*\])?=/{next}
        {print} /^\[Desktop Entry\]/{print "Name=" n}' \
        "/usr/share/applications/$1.desktop" > "$propios/$1.desktop"
}
# Ajusta una copia ya renombrada; si la persona desinstaló el programa, no está
cambiar() { [ ! -e "$propios/$1.desktop" ] || sed -i "$2" "$propios/$1.desktop"; }
renombrar thunar "Archivos"
renombrar org.gnome.Epiphany "Internet"
renombrar firefox "Internet (Firefox)"
renombrar org.gnome.gThumb "Fotos"
renombrar io.github.celluloid_player.Celluloid "Videos y música"
renombrar org.gnome.Software "Tienda"
renombrar xfce-settings-manager "Ajustes"
renombrar xfce-workspaces-settings "Escritorios"
renombrar galculator "Calculadora"
renombrar geany "Programar"
cambiar geany "s/^Icon=.*/Icon=applications-development/"
renombrar atril "Lector de PDF"
renombrar org.xfce.mousepad "Bloc de notas"
renombrar libreoffice-startcenter "Documentos"
renombrar libreoffice-writer "Textos (Writer)"
renombrar libreoffice-calc "Planillas (Calc)"
renombrar libreoffice-impress "Presentaciones (Impress)"
renombrar org.gnome.FileRoller "Archivos comprimidos"
renombrar simple-scan "Escáner"
renombrar xfce-ui-settings "Temas y letras"
renombrar xfce4-taskmanager "Administrador de tareas"
renombrar xfce4-screenshooter "Captura de pantalla"
renombrar org.gnome.DejaDup "Copias de seguridad"
renombrar timeshift-gtk "Volver atrás el sistema"
renombrar xfce4-clipman "Historial de lo copiado"
cambiar xfce4-clipman "s/^Exec=.*/Exec=historial-copiado/"

# --- Programación ---
# Blood busca estos programas por su nombre sin versión
for h in clang ld.lld wasm-ld; do ln -sf "/usr/lib/llvm-22/bin/$h" "/usr/local/bin/$h"; done
update-mime-database /usr/share/mime

# --- Mantenimiento automático ---
cat > /etc/apt/apt.conf.d/20auto-upgrades <<FIN
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
FIN
# La configuración de Ubuntu arma los orígenes con el nombre del sistema y, al
# llamarse distinto, no encontraría ninguna actualización. Se indican a mano.
cat > /etc/apt/apt.conf.d/52origenes <<FIN
Unattended-Upgrade::Origins-Pattern {
    "origin=Ubuntu,archive=$codigo-security";
    "origin=Ubuntu,archive=$codigo-updates";
    "site=packages.mozilla.org";
};
FIN
if [ -z "${ACTUALIZAR:-}" ]; then
sed -i 's/^ENABLED=no/ENABLED=yes/' /etc/ufw/ufw.conf
systemctl enable NetworkManager lightdm ufw systemd-resolved systemd-timesyncd \
    cups.socket fstrim.timer >/dev/null 2>&1
# No demorar el inicio esperando a que haya internet
systemctl disable NetworkManager-wait-online.service >/dev/null 2>&1 || true
systemctl mask systemd-networkd-wait-online.service >/dev/null 2>&1
systemctl set-default graphical.target >/dev/null 2>&1
echo /usr/sbin/lightdm > /etc/X11/default-display-manager
fi

# Programas de Flathub al día. Se activa al construir la imagen y en la primera
# actualización que lo trae (antes de la 0.8.2 no se anotaba la versión); después
# se respeta si la persona lo desactivó.
[ -e "/usr/local/share/$ID/version" ] || systemctl enable actualizar-flathub.timer

# Las disqueteras inexistentes que anuncian algunas PC generan demoras y errores
echo "blacklist floppy" > /etc/modprobe.d/sin-disquetera.conf

if [ -z "${ACTUALIZAR:-}" ]; then
# --- Datos que deben ser únicos en cada PC ---
: > /etc/machine-id
rm -f /var/lib/dbus/machine-id /etc/ssh/ssh_host_*
fi

# --- Índices ---
glib-compile-schemas /usr/share/glib-2.0/schemas
fc-cache -f   # el de las letras se armó antes de copiar la corrección de Sora
gtk-update-icon-cache -qf /usr/share/icons/hicolor || true
# El de programas también es anterior a los nuestros: sin esto el dock no los
# reconoce. Si justo se está instalando algo, queda pendiente y se hace después.
dpkg-trigger --by-package=bamfdaemon --no-await /usr/share/applications
dpkg --triggers-only --pending || true
update-initramfs -u -k all
