#!/bin/bash
# Abre la ISO en una máquina virtual, sin tocar la PC.
#
# Uso: herramientas/probar.sh [--uefi] [--disco] [imagen.iso]
#   --uefi    arranca en modo UEFI (por defecto, BIOS)
#   --disco   arranca lo ya instalado en el disco virtual, sin la ISO
# Para probar con poca memoria: MEMORIA=1024 herramientas/probar.sh
# Requiere: sudo apt install qemu-system-x86 qemu-utils ovmf

set -euo pipefail
AQUI="$(cd "$(dirname "$0")/.." && pwd)"
disco="$AQUI/trabajo/disco-prueba.qcow2"
uefi=0 solo_disco=0 iso=""
for a in "$@"; do
    case "$a" in
        --uefi) uefi=1 ;;
        --disco) solo_disco=1 ;;
        *) iso="$a" ;;
    esac
done
[ -n "$iso" ] || iso="$(find "$AQUI/salida" -name '*.iso' 2>/dev/null | sort -V | tail -1 || true)"
mkdir -p "$(dirname "$disco")"
[ -e "$disco" ] || qemu-img create -q -f qcow2 "$disco" 25G

op=(-m "${MEMORIA:-4096}" -smp 2 -vga virtio -usb -device usb-tablet -nic user,model=virtio
    -drive "file=$disco,if=virtio" -audiodev none,id=a -device intel-hda -device "hda-duplex,audiodev=a")
[ -w /dev/kvm ] && op+=(-enable-kvm -cpu host) || op+=(-cpu Nehalem)
if [ $uefi = 1 ]; then
    vars="$AQUI/trabajo/uefi-vars.fd"
    [ -e "$vars" ] || cp /usr/share/OVMF/OVMF_VARS_4M.fd "$vars"
    op+=(-drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd
        -drive "if=pflash,format=raw,file=$vars")
fi
if [ $solo_disco = 0 ]; then
    [ -e "$iso" ] || { echo "No hay ninguna ISO en salida/. Ejecutá antes: sudo ./construir.sh" >&2; exit 1; }
    op+=(-cdrom "$iso" -boot d)
fi
exec qemu-system-x86_64 "${op[@]}"
