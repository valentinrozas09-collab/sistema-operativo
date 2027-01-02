#!/bin/bash
# Arma en salida/ el paquete que descargan los sistemas ya instalados.
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=/dev/null
. config/sistema.conf
# shellcheck source=herramientas/copiar-sistema.sh
. herramientas/copiar-sistema.sh
comprobar_config
mkdir -p salida
archivo="$ID-actualizacion-$VERSION.tar.gz"
tar -czf "salida/$archivo" --owner=0 --group=0 config sistema herramientas/copiar-sistema.sh \
    herramientas/aplicar-actualizacion.sh herramientas/generar-aspecto.py herramientas/configurar-dentro.sh
(cd salida && sha256sum "$archivo" > "$archivo.sha256")
echo "salida/$archivo"
