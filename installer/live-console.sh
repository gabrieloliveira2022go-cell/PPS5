#!/bin/sh
set -eu

live_home=$(mktemp -d /tmp/pps5-live.XXXXXXXX)
chown nobody "$live_home"
export PPS5_LIVE_HOME="$live_home"

clear
printf '%s\n%s\n%s\n\n' 'PPS5 - Modo Live' \
    'Terminal temporario. Nenhum login ou senha.' \
    'Digite exit para voltar ao menu da ISO.'

# Root may use su -m with the built-in unprivileged account and its locked password.
exec /usr/bin/su -m nobody -c \
    'cd "$PPS5_LIVE_HOME" && exec /usr/bin/env HOME="$PPS5_LIVE_HOME" USER=nobody LOGNAME=nobody /bin/sh -i'
