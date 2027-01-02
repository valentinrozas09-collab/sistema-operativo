# shellcheck shell=bash
# Lo que comparten construir.sh y aplicar-actualizacion.sh, con
# config/sistema.conf ya leído.

lista_paquetes() { cat "$@" | sed 's/#.*//' | xargs -n1; } # archivos de config/paquetes/

# Estos valores se insertan en archivos de varios formatos: un "&" los rompería.
# El actualizador compara versiones por sus números: "1.0-rc1" parecería mayor que "1.0".
comprobar_config() {
    case "$NOMBRE$ID$REPOSITORIO$IDIOMA$TECLADO$ZONA_HORARIA" in
        *[\&\|\<\>\"\\]*) echo "config/sistema.conf: no se pueden usar & | < > \" ni \\" >&2; exit 1 ;;
    esac
    [[ "$VERSION" =~ ^[0-9]+(\.[0-9]+)+$ ]] ||
        { echo "config/sistema.conf: VERSION tiene que ser como 0.9 o 1.0.2, no \"$VERSION\"" >&2; exit 1; }
}

# Deja constancia de la versión completa: la lee versiones.py
anotar_version() { # raíz
    local archivo="$1/usr/local/share/$ID/version"
    echo "$VERSION" > "$archivo.nuevo"
    sync "$archivo.nuevo"
    mv "$archivo.nuevo" "$archivo"
}

# Copia sistema/ sobre una raíz y reemplaza @NOMBRE@, @ID@, etc.
copiar_sistema() { # origen raíz
    local origen="$1" raiz="$2" nav_escritorio lista registro
    registro="$raiz/usr/local/share/$ID/archivos"
    case "$NAVEGADOR" in
        epiphany) nav_escritorio="org.gnome.Epiphany.desktop" ;;
        *) nav_escritorio="firefox.desktop" ;;
    esac
    # Se prepara aparte: un archivo a medio reemplazar nunca llega al sistema
    lista="$(mktemp -d)"
    cp -a --no-preserve=ownership "$origen/." "$lista/"
    (cd "$lista" && find . -type f -exec grep -lZ '@[A-Z_]\+@' {} +) | while IFS= read -r -d '' f; do
        sed -i -e "s|@NOMBRE@|$NOMBRE|g" -e "s|@ID@|$ID|g" -e "s|@VERSION@|$VERSION|g" \
            -e "s|@REPOSITORIO@|$REPOSITORIO|g" \
            -e "s|@IDIOMA@|$IDIOMA|g" -e "s|@TECLADO@|$TECLADO|g" \
            -e "s|@ZONA_REGION@|${ZONA_HORARIA%%/*}|g" -e "s|@ZONA_CIUDAD@|${ZONA_HORARIA#*/}|g" \
            -e "s|@NAVEGADOR_ESCRITORIO@|$nav_escritorio|g" "$lista/$f"
    done
    # Un archivo en uso (este mismo actualizador) se reemplaza, no se reescribe
    cp -a --no-preserve=ownership --remove-destination "$lista/." "$raiz/"
    # Lo que era de la versión anterior y ya no existe, se quita. El orden de las
    # listas depende del idioma de cada PC: LC_ALL=C lo hace igual en todas.
    mkdir -p "$(dirname "$registro")"
    (cd "$lista" && find . -type f | LC_ALL=C sort) > "$registro.nuevo"
    if [ -e "$registro" ]; then
        LC_ALL=C sort "$registro" | LC_ALL=C comm -13 "$registro.nuevo" - | while IFS= read -r f; do
            rm -f "$raiz/$f"
        done
    fi
    mv "$registro.nuevo" "$registro"
    rm -rf "$lista"
}
