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
registro="/usr/local/share/$ID/paquetes"
todos="$(lista_paquetes "$AQUI"/config/paquetes/*.txt)"
paquetes="$(lista_paquetes "$AQUI"/config/paquetes/[12]*.txt | grep -vx casper)"   # la base va siempre
for p in $(lista_paquetes "$AQUI"/config/paquetes/[3-9]*.txt); do
    # Si ya venía en la versión anterior y no está, la persona lo desinstaló
    if grep -qsx -- "$p" "$registro" &&
        [ "$(dpkg-query -W -f '${db:Status-Status}' "$p" 2>/dev/null)" != installed ]; then
        echo "$p: desinstalado antes, se deja así"
    else
        paquetes="$paquetes $p"
    fi
done
# Con espera: al prender la PC suelen estar instalándose las de seguridad
apt="apt-get -y -o DPkg::Lock::Timeout=600 -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold"
$apt update
# shellcheck disable=SC2086
$apt install $paquetes

# Lo que solo sirve para el USB no va en un sistema instalado
rm -rf "$AQUI"/sistema/etc/{calamares,casper.conf} \
    "$AQUI"/sistema/usr/local/bin/{instalar-sistema,sesion-en-vivo} \
    "$AQUI/sistema/usr/share/applications/instalar-sistema.desktop" \
    "$AQUI/sistema/etc/xdg/xdg-escritorio/autostart/escritorio-en-vivo.desktop"
copiar_sistema "$AQUI/sistema" /
python3 -I "$AQUI/herramientas/generar-aspecto.py" "$ID"
env ACTUALIZAR=1 ID="$ID" NOMBRE="$NOMBRE" VERSION="$VERSION" IDIOMA="$IDIOMA" \
    ZONA="$ZONA_HORARIA" TECLADO="$TECLADO" bash "$AQUI/herramientas/configurar-dentro.sh"
echo "$todos" > "$registro"
# Lo último, y con todo lo demás ya escrito en el disco: da por hecha la actualización
sync
anotar_version /
