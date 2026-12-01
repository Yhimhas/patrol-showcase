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

test -f "$bundle/frontend/dist/index.html"
test -f "$bundle/frontend/dist/data/projects.json"
install -d -o root -g root -m 0755 "$target/frontend"
backup=$(mktemp -d /data/coolify/backups/patrol-showcase-XXXXXXXX)
chmod 0700 "$backup"
for file in compose.yaml nginx.conf; do
    [[ ! -f "$target/$file" ]] || cp -p "$target/$file" "$backup/$file"
done
staged=$(mktemp -d "$target/frontend/.dist-XXXXXXXX")
cp -a "$bundle/frontend/dist/." "$staged/"
find "$staged" -type d -exec chmod 0755 {} +
find "$staged" -type f -exec chmod 0644 {} +
image=$(docker compose -f "$bundle/compose.yaml" config --images)
docker image inspect "$image" >/dev/null
chmod 0644 "$bundle/nginx.conf"
docker run --rm --network none --read-only --tmpfs /tmp:rw,size=64m \
    --entrypoint nginx -v "$bundle/nginx.conf:/etc/nginx/nginx.conf:ro" \
    -v "$staged:/usr/share/nginx/html:ro" "$image" -t

rollback() {
    status=$?
    trap - ERR
    for file in compose.yaml nginx.conf; do
        [[ ! -f "$backup/$file" ]] || cp -p "$backup/$file" "$target/$file"
    done
    if [[ -d "$backup/frontend-dist" ]]; then
        [[ ! -d "$target/frontend/dist" ]] || mv "$target/frontend/dist" "$backup/failed-frontend-dist"
        mv "$backup/frontend-dist" "$target/frontend/dist"
    fi
    docker compose -f "$target/compose.yaml" up -d --no-build --pull never --force-recreate gateway
    printf '[ROLLED BACK] %s\n' "$backup" >&2
    exit "$status"
}
trap rollback ERR
[[ ! -d "$target/frontend/dist" ]] || mv "$target/frontend/dist" "$backup/frontend-dist"
mv "$staged" "$target/frontend/dist"
for file in compose.yaml nginx.conf; do
    install -o root -g root -m 0644 "$bundle/$file" "$target/$file"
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
"${compose[@]}" up -d --no-build --pull never --force-recreate gateway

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
curl --noproxy '*' -fsS --max-time 5 -H 'Host: pg.talang.team' \
    http://127.0.0.1:22100/data/projects.json | python3 -c \
    'import sys,json; d=json.load(sys.stdin); print("LIVE PROJECTS",sum(x["status"]=="live" for x in d["projects"]))'
curl --noproxy '*' -fsS --max-time 5 -H 'Host: pg.talang.team' \
    http://127.0.0.1:22100/ >/dev/null

if [[ ! -e "$installed_unit" ]]; then
    install -o root -g root -m 0644 "$bundle/$unit" "$installed_unit"
    systemctl daemon-reload
fi
systemctl enable --now "$unit"
systemctl is-active "$unit"
ss -ltnH 'sport = :22100'
systemctl is-active rke2-agent
iptables -S FORWARD | head -n 1
trap - ERR
printf '\n[BACKUP] %s\n' "$backup"
while IFS= read -r unused; do
    [[ "$unused" == /opt/patrol-showcase/frontend/.dist-* && ! -L "$unused" ]]
    rm -rf -- "$unused"
done < <(find "$target/frontend" -mindepth 1 -maxdepth 1 -type d -name '.dist-*')
printf '\n[SHOWCASE WORKER READY]\n'
