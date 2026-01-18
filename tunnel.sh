#!/data/data/com.termux/files/usr/bin/bash

TOR_BIN="/data/data/com.termux/files/usr/bin/tor"
TOR_DIR="$HOME/.tor"
TORRC="$TOR_DIR/torrc"

# ساخت torrc صحیح
setup() {
    mkdir -p "$TOR_DIR"
    cat > "$TORRC" << 'EOF'
UseBridges 1
ClientTransportPlugin snowflake exec /data/data/com.termux/files/usr/bin/tor
Bridge snowflake 0

SocksPort 127.0.0.1:9050
ControlPort 127.0.0.1:9051
CookieAuthentication 1

AvoidDiskWrites 1
NewCircuitPeriod 45
CircuitBuildTimeout 60
KeepalivePeriod 60
EOF
}

# اجرای Tor و مدیریت Space stop
start_tor() {
    clear
    echo "=============================="
    echo "      TOR PANEL - TERMUX      "
    echo "=============================="
    echo "Press SPACE to stop"
    echo

    setup

    while true; do
        "$TOR_BIN" -f "$TORRC" &
        PID=$!

        while kill -0 "$PID" 2>/dev/null; do
            read -rsn1 -t 1 key
            if [[ "$key" == " " ]]; then
                kill "$PID"
                echo
                echo "[✓] Tor stopped"
                sleep 1
                return
            fi
        done

        echo "[!] Tor crashed, restarting in 3s..."
        sleep 3
    done
}

# منوی اصلی
while true; do
    clear
    echo "=============================="
    echo "      TOR PANEL - TERMUX      "
    echo "=============================="
    echo
    echo "1) Start Tor"
    echo "0) Exit"
    echo
    echo -n "> "
    read -r choice

    case "$choice" in
        1) start_tor ;;
        0) exit 0 ;;
        *) echo "Invalid option"; sleep 1 ;;
    esac
done
