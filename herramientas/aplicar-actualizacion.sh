#!/bin/bash
# Lleva un sistema ya instalado a la versión de este paquete. Lo ejecuta, como
# administrador, "instalar-actualizacion". No toca documentos ni preferencias.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive
AQUI="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=/dev/null
. "$AQUI/config/sistema.conf"
# shellcheck source=/dev/null
. "$AQUI/herramientas/copiar-sistema.sh"

# Primero los programas: si falla la descarga, todavía no cambió nada propio
rm -f "$AQUI"/config/paquetes/*instalador*.txt
paquetes="$(cat "$AQUI"/config/paquetes/*.txt | sed 's/#.*//' | xargs -n1 | grep -vx casper | xargs)"
apt-get update
# shellcheck disable=SC2086
apt-get -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold install $paquetes

# Lo que solo sirve para el USB no va en un sistema instalado
rm -rf "$AQUI"/sistema/etc/{calamares,casper.conf} \
    "$AQUI"/sistema/usr/local/bin/{instalar-sistema,sesion-en-vivo} \
    "$AQUI/sistema/usr/share/applications/instalar-sistema.desktop" \
    "$AQUI/sistema/etc/xdg/xdg-escritorio/autostart/escritorio-en-vivo.desktop"
copiar_sistema "$AQUI/sistema" /
python3 -I "$AQUI/herramientas/generar-aspecto.py" "$ID"
env ACTUALIZAR=1 ID="$ID" NOMBRE="$NOMBRE" VERSION="$VERSION" IDIOMA="$IDIOMA" \
    ZONA="$ZONA_HORARIA" TECLADO="$TECLADO" bash "$AQUI/herramientas/configurar-dentro.sh"
