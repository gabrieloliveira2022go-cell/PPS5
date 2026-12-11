#!/bin/sh
set -eu

target=${1:?Destino ausente}
source_dir=${2:?Arquivos de origem ausentes}
prefix="${target%/}/usr/local"
xorg="$prefix/etc/X11"

install -d -m 755 "$prefix/bin" "$prefix/etc/rc.d" "$xorg"
install -m 755 "$source_dir/pps5-video" "$prefix/bin/pps5-video"
install -m 755 "$source_dir/pps5_video" "$prefix/etc/rc.d/pps5_video"
install -m 644 "$source_dir/pps5-safe-efi.conf" "$source_dir/pps5-safe-bios.conf" \
    "$source_dir/pps5-nvidia.conf" "$xorg/"
