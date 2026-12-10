# Start PPS5 from an interactive sh login on the primary video console.
case "$-" in
    *i*)
        if [ -z "${DISPLAY:-}" ] && [ -z "${PPS5_LOGIN_STARTED:-}" ] &&
            [ "$(id -u)" -ne 0 ] && [ "$(tty)" = /dev/ttyv0 ] &&
            [ -x /usr/local/bin/pps5 ]; then
            export PPS5_LOGIN_STARTED=1
            /usr/local/bin/pps5
        fi
        ;;
esac
