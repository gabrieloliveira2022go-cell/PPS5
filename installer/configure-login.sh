#!/bin/sh
set -eu

target=${1:?Diretório de destino ausente}
if [ "$target" = / ] || [ ! -x "$target/bin/sh" ]; then
    exit 1
fi
if ! chroot "$target" /usr/sbin/pw usershow pps5 >/dev/null 2>&1; then
    chroot "$target" /usr/sbin/pw useradd pps5 -m -s /bin/sh -w no -G video -c "PPS5 Console"
fi
chroot "$target" /usr/sbin/pw usermod root -w no
sysrc -f "$target/etc/rc.conf" dbus_enable=YES sshd_enable=NO

if ! grep -Fq 'pps5.Pc|PPS5 local console:' "$target/etc/gettytab"; then
    printf '\npps5.Pc|PPS5 local console:al=pps5:tc=Pc:\n' >> "$target/etc/gettytab"
fi
sed -i '' -E '/^ttyv0[[:blank:]]/s@"/usr/libexec/getty Pc"@"/usr/libexec/getty pps5.Pc"@' "$target/etc/ttys"
grep -Eq '^ttyv0[[:blank:]]+"/usr/libexec/getty pps5\.Pc"' "$target/etc/ttys"

login_source='. /usr/local/share/pps5/console-login.sh'
if ! grep -Fqx "$login_source" "$target/etc/profile"; then
    printf '\n# PPS5 console session\n%s\n' "$login_source" >> "$target/etc/profile"
fi
