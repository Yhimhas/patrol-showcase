#!/bin/sh
set -eu

cd /etc/frp
config=frpc.toml
route=patrol-showcase
scratch=$(mktemp .patrol-showcase.XXXXXXXX)
candidate=$scratch.toml
mv -- "$scratch" "$candidate"
trap 'rm -f -- "$candidate"' EXIT

if grep -Fq '"pg.talang.team"' "$config"; then
    if frpc status -c "$config" | grep -E '^patrol-showcase[[:space:]]+running[[:space:]]+10\.180\.244\.10:22100.*pg\.talang\.team:8081'; then
        exit 0
    fi
    printf 'Existing pg.talang.team route requires inspection\n' >&2
    exit 1
fi
if grep -Fq '"patrol-showcase"' "$config"; then
    printf 'Existing patrol-showcase name requires inspection\n' >&2
    exit 1
fi

cp -p -- "$config" "$candidate"
awk '
    /^start[[:space:]]*=[[:space:]]*\[.*\][[:space:]]*$/ {
        sub(/\][[:space:]]*$/, ",\"patrol-showcase\"]")
        found++
    }
    { print }
    END { if (found != 1) exit 1 }
' "$config" > "$candidate"
cat >> "$candidate" <<'ROUTE'

[[proxies]]
name = "patrol-showcase"
type = "http"
localIP = "10.180.244.10"
localPort = 22100
customDomains = ["pg.talang.team"]
ROUTE
frpc verify -c "$candidate"
backup=$(mktemp "backups/frpc.toml.pre-$route.XXXXXXXX")
cp -p -- "$config" "$backup"
mv -- "$candidate" "$config"

if frpc reload --api-timeout 10s -c "$config"; then
    for attempt in 1 2 3 4 5; do
        if frpc status -c "$config" | grep -E '^patrol-showcase[[:space:]]+running[[:space:]]+10\.180\.244\.10:22100.*pg\.talang\.team:8081'; then
            printf 'FRP backup: /etc/frp/%s\n' "$backup"
            exit 0
        fi
        sleep 1
    done
fi

printf 'FRP route did not come up. Restoring the previous configuration.\n' >&2
cp -p -- "$backup" "$candidate"
mv -- "$candidate" "$config"
frpc reload --api-timeout 10s -c "$config"
exit 1
