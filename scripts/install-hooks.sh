#!/bin/sh
# Pasang git hook pencegah rahasia. Jalankan sekali setelah clone:
#   sh scripts/install-hooks.sh
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
HOOK="$ROOT/.git/hooks/pre-commit"
[ -d "$ROOT/.git" ] || { echo "bukan git repo: $ROOT"; exit 1; }
cat > "$HOOK" <<'EOF'
#!/bin/sh
# Diblokir kalau ada rahasia di file yang di-stage. Repo ini PUBLIC.
exec sh "$(git rev-parse --show-toplevel)/scripts/scan-secrets.sh" --staged
EOF
chmod +x "$HOOK"
chmod +x "$ROOT/scripts/scan-secrets.sh" 2>/dev/null || true
echo "hook terpasang: $HOOK"
