# shellcheck shell=bash
# Copia sistema/ sobre una raíz y reemplaza @NOMBRE@, @ID@, etc. Lo usan
# construir.sh y aplicar-actualizacion.sh, con config/sistema.conf ya leído.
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
    # Lo que era de la versión anterior y ya no existe, se quita
    if [ -e "$registro" ]; then
        (cd "$lista" && find . -type f | sort) | comm -13 - "$registro" | while IFS= read -r f; do
            rm -f "$raiz/$f"
        done
    fi
    mkdir -p "$(dirname "$registro")"
    (cd "$lista" && find . -type f | sort) > "$registro"
    # Un archivo en uso (este mismo actualizador) se reemplaza, no se reescribe
    cp -a --no-preserve=ownership --remove-destination "$lista/." "$raiz/"
    rm -rf "$lista"
}
