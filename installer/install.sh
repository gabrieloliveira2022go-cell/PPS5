#!/bin/sh
set -eu

if [ "$(uname -s)" != FreeBSD ] || [ "$(uname -m)" != amd64 ]; then
    printf '%s\n' 'Execute em uma instalação FreeBSD amd64.' >&2
    exit 1
fi
if [ "$(id -u)" -ne 0 ]; then
    printf '%s\n' 'Execute este instalador como root.' >&2
    exit 1
fi

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
for source in PPS5.html pps5 server.py; do
    if [ ! -r "$source_dir/$source" ]; then
        printf 'Arquivo ausente: %s\n' "$source" >&2
        exit 1
    fi
done

env ASSUME_ALWAYS_YES=yes pkg bootstrap
pkg install -y xorg-minimal xf86-video-scfb openbox firefox python3

install -d -m 755 /usr/local/share/pps5
install -m 644 "$source_dir/PPS5.html" /usr/local/share/pps5/PPS5.html
install -m 644 "$source_dir/server.py" /usr/local/share/pps5/server.py
install -m 755 "$source_dir/pps5" /usr/local/bin/pps5

printf '\n%s\n' 'PPS5 instalado. Entre com seu usuário comum e execute pps5.'

