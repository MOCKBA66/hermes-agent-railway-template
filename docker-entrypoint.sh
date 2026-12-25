
#!/bin/sh
set -eu

dashboard_username="${HERMES_DASHBOARD_BASIC_AUTH_USERNAME:-${ADMIN_USERNAME:-admin}}"
dashboard_password="${HERMES_DASHBOARD_BASIC_AUTH_PASSWORD:-${ADMIN_PASSWORD:-}}"

if [ -z "$dashboard_password" ]; then
    dashboard_password="$(python -c 'import secrets; print(secrets.token_urlsafe(16))')"
    echo "Generated admin password: $dashboard_password"
fi

dashboard_secret="${HERMES_DASHBOARD_BASIC_AUTH_SECRET:-}"
if [ -z "$dashboard_secret" ]; then
    dashboard_secret="$(
        ADMIN_PASSWORD="$dashboard_password" python -c \
            'import base64, hashlib, os; print(base64.b64encode(hashlib.sha256(("hermes-dashboard-session:" + os.environ["ADMIN_PASSWORD"]).encode()).digest()).decode())'
    )"
fi

export HERMES_DASHBOARD_PORT="${HERMES_DASHBOARD_PORT:-${PORT:-8080}}"
export HERMES_DASHBOARD_BASIC_AUTH_USERNAME="$dashboard_username"
export HERMES_DASHBOARD_BASIC_AUTH_PASSWORD="$dashboard_password"
export HERMES_DASHBOARD_BASIC_AUTH_SECRET="$dashboard_secret"

# Prepare the temporary UV cache outside the persistent Railway volume.
uv_cache_dir="/data/.hermes/cache/uv"
uv_cache_target="/tmp/hermes-uv-cache"

mkdir -p "$uv_cache_target"
chown 10000:10000 "$uv_cache_target"
mkdir -p "$(dirname "$uv_cache_dir")"

if [ -L "$uv_cache_dir" ]; then
    current_target="$(readlink "$uv_cache_dir")"
    if [ "$current_target" != "$uv_cache_target" ]; then
        echo "[railway] ERROR: Unexpected UV cache symlink: $current_target" >&2
        exit 1
    fi
elif [ -e "$uv_cache_dir" ]; then
    echo "[railway] ERROR: UV cache exists but is not a symlink; refusing to modify it." >&2
    exit 1
else
    ln -s "$uv_cache_target" "$uv_cache_dir"
fi

echo "[railway] UV cache path prepared: $uv_cache_dir -> $uv_cache_target"

exec /opt/hermes/docker/entrypoint-dispatch.sh "$@"
