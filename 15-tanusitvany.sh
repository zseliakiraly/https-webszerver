#!/bin/sh
# Önaláírt tanúsítvány készítése induláskor, ha nincs saját.
# Saját tanúsítvány: csatold be a /etc/nginx/cert mappába server.crt és server.key néven.
set -e

CERT_DIR=/etc/nginx/cert
CRT="$CERT_DIR/server.crt"
KEY="$CERT_DIR/server.key"

if [ -f "$CRT" ] && [ -f "$KEY" ]; then
    echo "[tanúsítvány] Meglévő tanúsítvány: $CRT"
    exit 0
fi

mkdir -p "$CERT_DIR" 2>/dev/null || true
if ! [ -w "$CERT_DIR" ]; then
    echo "[tanúsítvány] HIBA: a $CERT_DIR mappa nem írható, és nincs benne server.crt + server.key." >&2
    echo "[tanúsítvány] Csatold be a saját tanúsítványodat, vagy ne csatold be a mappát :ro módban." >&2
    exit 1
fi

NAME="${SERVER_NAME:-webszerver}"
SAN="DNS:localhost,IP:127.0.0.1"
if echo "$NAME" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'; then
    SAN="$SAN,IP:$NAME"
else
    SAN="$SAN,DNS:$NAME"
fi

echo "[tanúsítvány] Önaláírt tanúsítvány készül: CN=$NAME ($SAN)"
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$KEY" -out "$CRT" \
    -subj "/CN=$NAME" -addext "subjectAltName=$SAN" 2>/dev/null
chmod 600 "$KEY"
