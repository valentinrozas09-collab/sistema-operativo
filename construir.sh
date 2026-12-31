#!/bin/bash
# Construye la imagen ISO instalable.
#
# Uso:  sudo ./construir.sh [etapa ...]
#
# Etapas, en orden (sin argumentos se ejecutan todas):
#   base          sistema mínimo de Ubuntu
#   paquetes      instala lo listado en config/paquetes/
#   personalizar  aplica el escritorio, el idioma y la configuración de sistema/
#   iso           comprime todo y genera la imagen en salida/
#
# Cada etapa se puede repetir sin rehacer las anteriores.

set -euo pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=config/sistema.conf
. "$AQUI/config/sistema.conf"

TRABAJO="${TRABAJO:-$AQUI/trabajo}"
SALIDA="${SALIDA:-$AQUI/salida}"
RAIZ="$TRABAJO/raiz"

# Huella publicada por Mozilla en su guía de instalación para Debian y Ubuntu
HUELLA_MOZILLA="35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3"

aviso() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
error() { printf '\033[1;31mError: %s\033[0m\n' "$*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || error "hay que ejecutarlo como administrador (sudo)."

falta=""
for h in debootstrap mksquashfs xorriso mkfs.vfat mcopy curl gpg openssl; do
    command -v "$h" >/dev/null || falta="$falta $h"
done
[ -z "$falta" ] || error "faltan herramientas:$falta
Instalalas con: sudo apt install debootstrap squashfs-tools xorriso dosfstools mtools curl gpg openssl"

# --- Entrar y salir del sistema en construcción ------------------------------

montar() {
    mountpoint -q "$RAIZ/proc" || mount -t proc proc "$RAIZ/proc"
    mountpoint -q "$RAIZ/sys" || mount -t sysfs -o ro sysfs "$RAIZ/sys"
    mountpoint -q "$RAIZ/dev" || mount --bind /dev "$RAIZ/dev"
    mountpoint -q "$RAIZ/dev/pts" || mount --bind /dev/pts "$RAIZ/dev/pts"
    mountpoint -q "$RAIZ/run" || mount -t tmpfs tmpfs "$RAIZ/run"
    # Evita que los servicios arranquen dentro de la construcción
    printf '#!/bin/sh\nexit 101\n' > "$RAIZ/usr/sbin/policy-rc.d"
    chmod +x "$RAIZ/usr/sbin/policy-rc.d"
    rm -f "$RAIZ/etc/resolv.conf"
    cp -L /etc/resolv.conf "$RAIZ/etc/resolv.conf"
}

desmontar() {
    for m in run dev/pts dev sys proc; do
        if mountpoint -q "$RAIZ/$m"; then umount "$RAIZ/$m" || umount -l "$RAIZ/$m"; fi
    done
    rm -f "$RAIZ/usr/sbin/policy-rc.d"
}
trap desmontar EXIT

dentro() {
    local extra=()
    # Si esta máquina sale a internet por un proxy, se usa también adentro.
    # El certificado va a /run, que es temporal: no queda en el sistema final.
    [ -z "${https_proxy:-}" ] || extra+=("https_proxy=$https_proxy")
    if [ -n "${SSL_CERT_FILE:-}" ] && mountpoint -q "$RAIZ/run"; then
        cp -L "$SSL_CERT_FILE" "$RAIZ/run/certificados.crt"
        echo 'Acquire::https::CaInfo "/run/certificados.crt";' > "$RAIZ/run/apt.conf"
        extra+=("APT_CONFIG=/run/apt.conf")
    fi
    env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin HOME=/root LANG=C.UTF-8 \
        DEBIAN_FRONTEND=noninteractive "${extra[@]}" chroot "$RAIZ" "$@"
}

lista_paquetes() { cat "$AQUI"/config/paquetes/*.txt | sed 's/#.*//' | xargs; }

# --- Etapas ------------------------------------------------------------------

etapa_base() {
    aviso "Sistema mínimo ($SUITE)"
    [ ! -e "$RAIZ" ] || error "ya existe $RAIZ. Para empezar de cero, borrala antes."
    mkdir -p "$TRABAJO"
    local guion=()
    # Un debootstrap anterior a la versión elegida no la conoce; todas las de
    # Ubuntu usan el mismo guion.
    [ -e "/usr/share/debootstrap/scripts/$SUITE" ] || guion=(/usr/share/debootstrap/scripts/gutsy)
    debootstrap --arch=amd64 --variant=minbase --components="${COMPONENTES// /,}" \
        --include=ca-certificates "$SUITE" "$RAIZ" "$ESPEJO" "${guion[@]}"
}

etapa_paquetes() {
    aviso "Programas"
    montar
    rm -f "$RAIZ/etc/apt/sources.list"
    cat > "$RAIZ/etc/apt/sources.list.d/ubuntu.sources" <<FIN
Types: deb
URIs: $ESPEJO
Suites: $SUITE $SUITE-updates
Components: $COMPONENTES
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: $ESPEJO_SEGURIDAD
Suites: $SUITE-security
Components: $COMPONENTES
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
FIN
    # Sin snaps: consumen memoria y demoran el inicio
    cat > "$RAIZ/etc/apt/preferences.d/sin-snap" <<FIN
Package: snapd
Pin: release *
Pin-Priority: -1
FIN
    # Solo lo indispensable de cada programa, también en el sistema final
    echo 'APT::Install-Recommends "false";' > "$RAIZ/etc/apt/apt.conf.d/90sistema"

    # Archivos que ningún equipo hogareño usa (unos 500 MB)
    cat > "$RAIZ/etc/dpkg/dpkg.cfg.d/90livianos" <<FIN
# Cursores alternativos
path-exclude=/usr/share/icons/Bibata-Original-*
path-exclude=/usr/share/icons/Bibata-Modern-Amber/*
path-exclude=/usr/share/icons/Bibata-Modern-Ice/*
# Grosores de la letra que no se usan
path-exclude=/usr/share/fonts/opentype/sora/Sora-*Light.otf
path-exclude=/usr/share/fonts/opentype/sora/Sora-Thin.otf
path-exclude=/usr/share/fonts/opentype/sora/Sora-ExtraBold.otf
# Firmware de equipos de red de centros de datos y de procesadores ARM
path-exclude=/usr/lib/firmware/mellanox/*
path-exclude=/usr/lib/firmware/mrvl/prestera/*
path-exclude=/usr/lib/firmware/netronome/*
path-exclude=/usr/lib/firmware/qcom/*
FIN

    dentro apt-get update
    dentro apt-get -y full-upgrade
    # shellcheck disable=SC2046
    dentro apt-get -y install $(lista_paquetes)
    navegador
    blood
    asistente gemini @google/gemini-cli "$GEMINI_VERSION" "$GEMINI_SUMA"
    asistente opencode opencode-linux-x64-baseline "$OPENCODE_VERSION" "$OPENCODE_SUMA"
    dentro apt-get clean
}

blood() {
    local destino="$RAIZ/opt/blood" paquete="$TRABAJO/blood-$BLOOD_VERSION.tar.gz"
    [ "$(cat "$destino/.archive-sha256" 2>/dev/null)" != "$BLOOD_SHA256" ] || return 0
    curl -fsSL --retry 3 -o "$paquete" \
        "https://github.com/anomalyco/blood/releases/download/v$BLOOD_VERSION/blood-$BLOOD_VERSION-linux-x86_64.tar.gz"
    echo "$BLOOD_SHA256  $paquete" | sha256sum --check --quiet ||
        error "la descarga de Blood no coincide con BLOOD_SHA256."
    rm -rf "$destino"
    mkdir -p "$destino"
    # Conserva las fechas: Blood las usa para saber si su biblioteca cambió
    tar -xzf "$paquete" -C "$destino" --no-same-owner
    echo "$BLOOD_SHA256" > "$destino/.archive-sha256"
    rm -f "$paquete"
}

asistente() { # nombre paquete versión suma
    local destino="$RAIZ/opt/asistentes/$1" archivo="$TRABAJO/$1-$3.tgz"
    [ "$(cat "$destino/.suma" 2>/dev/null)" != "$4" ] || return 0
    curl -fsSL --retry 3 -o "$archivo" "https://registry.npmjs.org/$2/-/${2##*/}-$3.tgz"
    [ "sha512-$(openssl dgst -sha512 -binary "$archivo" | base64 -w0)" = "$4" ] ||
        error "la descarga de $1 no coincide con su suma."
    rm -rf "$destino"
    mkdir -p "$destino"
    tar -xzf "$archivo" -C "$destino" --strip-components=1 --no-same-owner
    chmod -R u=rwX,go=rX "$destino"
    echo "$4" > "$destino/.suma"
    rm -f "$archivo"
}

navegador() {
    case "$NAVEGADOR" in
        epiphany)
            dentro apt-get -y install epiphany-browser ;;
        firefox)
            curl -fsS --retry 3 https://packages.mozilla.org/apt/repo-signing-key.gpg \
                -o "$RAIZ/usr/share/keyrings/packages.mozilla.org.asc"
            gpg --show-keys --with-colons "$RAIZ/usr/share/keyrings/packages.mozilla.org.asc" |
                grep -q "^fpr:.*:$HUELLA_MOZILLA:" || error "la clave de Mozilla no es la esperada."
            cat > "$RAIZ/etc/apt/sources.list.d/mozilla.sources" <<FIN
Types: deb
URIs: https://packages.mozilla.org/apt
Suites: mozilla
Components: main
Signed-By: /usr/share/keyrings/packages.mozilla.org.asc
FIN
            cat > "$RAIZ/etc/apt/preferences.d/mozilla" <<FIN
Package: *
Pin: origin packages.mozilla.org
Pin-Priority: 1000
FIN
            dentro apt-get update
            dentro apt-get -y install firefox firefox-l10n-es-ar
            # Seguir el idioma del sistema y no preguntar por el navegador predeterminado
            mkdir -p "$RAIZ/usr/lib/firefox/defaults/pref"
            cat > "$RAIZ/usr/lib/firefox/defaults/pref/sistema.js" <<FIN
pref("intl.locale.requested", "");
pref("browser.shell.checkDefaultBrowser", false);
// Menos memoria: un proceso por sitio (no por pestaña), sin procesos de reserva,
// y si falta memoria descarga las pestañas que no se están mirando
pref("dom.ipc.processCount", 4);
pref("dom.ipc.processCount.webIsolated", 1);
pref("dom.ipc.processPrelaunch.enabled", false);
pref("browser.sessionhistory.max_total_viewers", 2);
pref("browser.tabs.unloadOnLowMemory", true);
FIN
            ;;
        *) error "NAVEGADOR=\"$NAVEGADOR\" no es válido (epiphany o firefox)." ;;
    esac
}

etapa_personalizar() {
    aviso "Escritorio y configuración"
    montar
    cp -a --no-preserve=ownership "$AQUI/sistema/." "$RAIZ/"

    # Reemplaza @NOMBRE@, @ID@, etc. en los archivos copiados desde sistema/
    local nav_escritorio
    case "$NAVEGADOR" in
        epiphany) nav_escritorio="org.gnome.Epiphany.desktop" ;;
        firefox) nav_escritorio="firefox.desktop" ;;
    esac
    (cd "$AQUI/sistema" && find . -type f -exec grep -lZ '@[A-Z_]\+@' {} +) | while IFS= read -r -d '' f; do
        sed -i -e "s|@NOMBRE@|$NOMBRE|g" -e "s|@ID@|$ID|g" -e "s|@VERSION@|$VERSION|g" \
            -e "s|@IDIOMA@|$IDIOMA|g" -e "s|@TECLADO@|$TECLADO|g" \
            -e "s|@ZONA_REGION@|${ZONA_HORARIA%%/*}|g" -e "s|@ZONA_CIUDAD@|${ZONA_HORARIA#*/}|g" \
            -e "s|@NAVEGADOR_ESCRITORIO@|$nav_escritorio|g" "$RAIZ/$f"
    done

    cp "$AQUI/herramientas/generar-aspecto.py" "$RAIZ/tmp/aspecto.py"
    dentro python3 -I /tmp/aspecto.py "$ID"
    cp "$AQUI/herramientas/configurar-dentro.sh" "$RAIZ/tmp/configurar.sh"
    dentro env ID="$ID" NOMBRE="$NOMBRE" VERSION="$VERSION" IDIOMA="$IDIOMA" ZONA="$ZONA_HORARIA" \
        TECLADO="$TECLADO" bash /tmp/configurar.sh
    rm -f "$RAIZ/tmp/configurar.sh" "$RAIZ/tmp/aspecto.py"
}

etapa_iso() {
    aviso "Imagen ISO"
    montar
    local iso="$TRABAJO/iso" nucleo archivo etiqueta
    archivo="$SALIDA/$ID-$VERSION-amd64.iso"
    etiqueta="$(echo "$ID" | tr '[:lower:]' '[:upper:]')_${VERSION//./_}"
    rm -rf "$iso"
    mkdir -p "$iso"/{casper,.disk,boot/grub,EFI/boot} "$SALIDA"

    nucleo="$(basename "$(find "$RAIZ/boot" -name 'vmlinuz-*' | sort -V | tail -1)")"
    nucleo="${nucleo#vmlinuz-}"
    install -m 644 "$RAIZ/boot/vmlinuz-$nucleo" "$iso/casper/vmlinuz"
    cp "$RAIZ/boot/initrd.img-$nucleo" "$iso/casper/initrd"
    # shellcheck disable=SC2016
    dentro dpkg-query -W --showformat='${Package} ${Version}\n' > "$iso/casper/filesystem.manifest"
    echo "$NOMBRE $VERSION ($(date -u +%Y%m%d))" > "$iso/.disk/info"

    # Arranque UEFI, con los binarios firmados para Secure Boot
    cp "$RAIZ/usr/lib/shim/shimx64.efi.signed.latest" "$iso/EFI/boot/bootx64.efi"
    cp "$RAIZ/usr/lib/shim/mmx64.efi" "$iso/EFI/boot/mmx64.efi"
    cp "$RAIZ/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed" "$iso/EFI/boot/grubx64.efi"
    cp -r "$RAIZ/usr/lib/grub/x86_64-efi" "$iso/boot/grub/"
    rm -f "$TRABAJO/efi.img"
    truncate -s 12M "$TRABAJO/efi.img"
    mkfs.vfat -n EFI "$TRABAJO/efi.img" >/dev/null
    mcopy -s -i "$TRABAJO/efi.img" "$iso/EFI" ::/

    # Arranque BIOS
    mkdir -p "$iso/boot/grub/i386-pc"
    cp "$RAIZ"/usr/lib/grub/i386-pc/*.{mod,lst} "$iso/boot/grub/i386-pc/"
    dentro grub-mkimage -O i386-pc-eltorito -p /boot/grub -o /tmp/eltorito.img \
        biosdisk iso9660 part_gpt part_msdos normal linux search configfile
    mv "$RAIZ/tmp/eltorito.img" "$iso/boot/grub/i386-pc/eltorito.img"

    sed -e "s|@NOMBRE@|$NOMBRE|g" -e "s|@IDIOMA@|$IDIOMA|g" -e "s|@TECLADO@|$TECLADO|g" \
        "$AQUI/config/grub-iso.cfg" > "$iso/boot/grub/grub.cfg"
    mkdir -p "$iso/boot/grub/fonts"
    cp "$RAIZ/usr/share/grub/unicode.pf2" "$iso/boot/grub/fonts/"

    desmontar
    ln -sfn ../run/systemd/resolve/stub-resolv.conf "$RAIZ/etc/resolv.conf"

    local opciones=(-comp zstd -Xcompression-level 6)
    [ "$COMPRESION" = xz ] && opciones=(-comp xz -b 1M -Xbcj x86)
    # El initrd de la sesión en vivo no va: el instalador genera uno para cada PC
    mksquashfs "$RAIZ" "$iso/casper/filesystem.squashfs" -noappend -no-progress \
        "${opciones[@]}" -wildcards -e 'boot/initrd.img-*' 'tmp/*' 'run/*' \
        'var/lib/apt/lists/*' 'var/cache/apt/*.bin' 'root/.*'
    du -sx --block-size=1 "$RAIZ" | cut -f1 > "$iso/casper/filesystem.size"

    (cd "$iso" && find . -type f ! -path './boot/grub/i386-pc/eltorito.img' \
        -print0 | xargs -0 md5sum) > "$TRABAJO/md5sum.txt"
    mv "$TRABAJO/md5sum.txt" "$iso/md5sum.txt"

    xorriso -as mkisofs -r -V "$etiqueta" -J -joliet-long -l -iso-level 3 \
        -partition_offset 16 --grub2-mbr "$RAIZ/usr/lib/grub/i386-pc/boot_hybrid.img" \
        --mbr-force-bootable -append_partition 2 0xEF "$TRABAJO/efi.img" -appended_part_as_gpt \
        -c /boot.catalog -b /boot/grub/i386-pc/eltorito.img -no-emul-boot \
        -boot-load-size 4 -boot-info-table --grub2-boot-info \
        -eltorito-alt-boot -e '--interval:appended_partition_2:all::' -no-emul-boot \
        -o "$archivo" "$iso" 2>&1 | tail -3
    (cd "$SALIDA" && sha256sum "$(basename "$archivo")" > "$(basename "$archivo").sha256")
    aviso "Lista: $archivo ($(du -h "$archivo" | cut -f1))"
}

[ $# -gt 0 ] || set -- base paquetes personalizar iso
for etapa in "$@"; do
    case "$etapa" in
        base|paquetes|personalizar|iso) "etapa_$etapa" ;;
        *) error "etapa desconocida: $etapa" ;;
    esac
done
