"""Consulta la última versión publicada de @NOMBRE@ en GitHub."""
import json
import os
import re
import urllib.error
import urllib.request

# Se anota al terminar de instalar: si una actualización queda a medias, este
# número sigue siendo el anterior (o falta) y se puede volver a intentar.
try:
    with open("/usr/local/share/@ID@/version", encoding="utf-8") as f:
        INSTALADA = f.read().strip()
except OSError:
    INSTALADA = "0"
FUENTE = os.environ.get("FUENTE_VERSIONES", "https://api.github.com/repos/@REPOSITORIO@/releases/latest") \
    if os.geteuid() else "https://api.github.com/repos/@REPOSITORIO@/releases/latest"


def numero(version):
    return tuple(int(n) for n in re.findall(r"\d+", version))


def en_vivo():
    """La sesión desde el USB no se puede actualizar: al apagar se pierde."""
    return os.path.exists("/cdrom/casper/filesystem.squashfs")


def nueva(fuente=FUENTE):
    """Datos de la versión publicada si es posterior a la instalada; si no, None."""
    pedido = urllib.request.Request(fuente, headers={"Accept": "application/vnd.github+json"})
    try:
        with urllib.request.urlopen(pedido, timeout=20) as r:
            datos = json.load(r)
    except urllib.error.HTTPError as e:
        if e.code == 404:       # todavía no se publicó ninguna
            return None
        raise
    version = datos["tag_name"].lstrip("v")
    if numero(version) <= numero(INSTALADA):
        return None
    nombre = f"@ID@-actualizacion-{version}.tar.gz"
    archivo = next((a for a in datos["assets"] if a["name"] == nombre), None)
    if not archivo:             # se publicó sin paquete: no se puede instalar así
        return None
    return {"version": version, "notas": datos.get("body") or "", "url": archivo["browser_download_url"],
            "suma": (archivo.get("digest") or "").removeprefix("sha256:")}
