#!/bin/sh
set -eu

target=${1:?Diretório de destino ausente}
payload=${2:-/pps5}
if [ "$target" = / ] || [ ! -x "$target/bin/sh" ]; then
    printf '%s\n' 'O PPS5 não encontrou o sistema de destino.' >&2
    exit 1
fi

location="$target/usr/local/share/pps5"
staged="$target/usr/local/share/pps5-setup"
commands="$target/usr/local/bin"
install -d -m 755 "$location" "$staged" "$commands"
install -m 644 "$payload/PPS5.html" "$payload/server.py" "$payload/console-login.sh" "$location/"
install -m 644 "$payload/install.sh" "$payload/pps5" "$payload/PPS5.html" "$payload/server.py" "$staged/"
install -m 644 "$payload/deploy-video.sh" "$payload/pps5-video" "$payload/pps5_video" \
    "$payload/pps5-safe-efi.conf" "$payload/pps5-safe-bios.conf" "$payload/pps5-nvidia.conf" "$staged/"
sh "$payload/deploy-video.sh" "$target" "$payload"
install -m 755 "$payload/pps5-setup" "$commands/"
install -m 644 "$payload/pps5-steam" "$payload/pps5-steam-setup" "$staged/"
install -m 755 "$payload/pps5-steam" "$payload/pps5-steam-setup" "$commands/"
install -m 644 /boot/lua/local.lua "$target/boot/lua/local.lua"
install -d -m 755 "$target/boot/pps5-logo"
install -m 644 /boot/pps5-logo/text.lua "$target/boot/pps5-logo/"
sh "$payload/configure-login.sh" "$target"

if ! sh "$payload/install-offline.sh" "$target" "$payload/packages"; then
    bsddialog --title "PPS5" --msgbox "The offline graphics packages could not be installed. After reboot, connect to the Internet and run pps5-setup as root." 0 0
    exit 1
fi

install -m 755 "$payload/pps5" "$commands/"
