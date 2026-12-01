#!/usr/bin/env bash
set -Eeuo pipefail

[[ $EUID -eq 0 ]]
bundle=${1:?Missing verified bundle directory}
target=/opt/patrol-showcase
unit=patrol-showcase-origin.service
installed_unit=/etc/systemd/system/$unit

getent passwd patrol-demo-origin >/dev/null
test -x /usr/bin/socat
ip -o -4 addr show | awk '{print $4}' | cut -d/ -f1 | grep -Fxq 10.180.244.10
curl --noproxy '*' -fsS --max-time 5 http://127.0.0.1:22105/api/v1/health

install -d -o root -g root -m 0755 "$target"
for file in compose.yaml nginx.conf index.html; do
    if [[ -e "$target/$file" ]]; then
        cmp -- "$bundle/$file" "$target/$file"
    else
        install -o root -g root -m 0644 "$bundle/$file" "$target/$file"
    fi
done
if [[ -e "$installed_unit" ]]; then
    cmp -- "$bundle/$unit" "$installed_unit"
else
    systemd-analyze verify "$bundle/$unit"
fi

compose=(docker compose -f "$target/compose.yaml")
image=$("${compose[@]}" config --images)
if ! docker image inspect "$image" >/dev/null 2>&1; then
    "${compose[@]}" pull gateway
fi
"${compose[@]}" run --rm --no-deps --pull never --entrypoint nginx gateway -t
"${compose[@]}" up -d --no-build --pull never

passed=false
for attempt in {1..12}; do
    if curl --noproxy '*' -fsS --max-time 4 -H 'Host: pg.talang.team' \
        http://127.0.0.1:22100/g/05/api/v1/health; then
        passed=true
        break
    fi
    sleep 1
done
[[ $passed == true ]]

if [[ ! -e "$installed_unit" ]]; then
    install -o root -g root -m 0644 "$bundle/$unit" "$installed_unit"
    systemctl daemon-reload
fi
systemctl enable --now "$unit"
systemctl is-active "$unit"
ss -ltnH 'sport = :22100'
printf '\n[SHOWCASE WORKER READY]\n'
