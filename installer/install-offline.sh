#!/bin/sh
set -eu

target=${1:?Diretório de destino ausente}
media=${2:-/pps5/packages}
bundle=/var/cache/pps5-media
scratch=$(mktemp -d "$target/tmp/pps5-packages.XXXXXXXX")
inside_scratch=${scratch#"$target"}
mounted=no
cleanup() {
    if [ "$mounted" = yes ]; then umount "$target$bundle" || :; fi
    rm -f "$scratch/pkg-static" "$scratch/installed"
    rmdir "$scratch"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

install -d -m 755 "$target$bundle"
mount -t nullfs -o ro "$media" "$target$bundle"
mounted=yes
IFS= read -r pkg_archive < "$media/install-order"
tar -xOf "$media/$pkg_archive" /usr/local/sbin/pkg-static > "$scratch/pkg-static"
chmod 755 "$scratch/pkg-static"
if [ -x "$target/usr/local/sbin/pkg-static" ]; then
    chroot "$target" "$inside_scratch/pkg-static" query -a '%n-%v.pkg' > "$scratch/installed"
else
    : > "$scratch/installed"
fi

set --
while IFS= read -r package; do
    if ! grep -Fqx "$package" "$scratch/installed"; then
        set -- "$@" "$bundle/$package"
    fi
done < "$media/install-order"
if [ "$#" -gt 0 ]; then
    chroot "$target" /usr/bin/env \
        PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/sbin:/usr/local/bin \
        ASSUME_ALWAYS_YES=yes "$inside_scratch/pkg-static" add -q "$@"
fi
chroot "$target" /usr/local/sbin/pkg check -adn
