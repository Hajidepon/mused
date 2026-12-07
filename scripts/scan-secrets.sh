#!/bin/sh
# Pemindai rahasia untuk repo PUBLIC ini.
# Dipakai dua tempat: .git/hooks/pre-commit dan job CI "secret-scan".
# Exit 1 = ada temuan keras (push harus diblokir). Exit 0 = bersih.
#
# Pemakaian:
#   sh scripts/scan-secrets.sh --staged     # file yang sudah di-stage
#   sh scripts/scan-secrets.sh --tracked    # semua file yang dilacak git
#   sh scripts/scan-secrets.sh file1 file2  # file tertentu

set -u

FILES=""
MODE="tracked"
if [ $# -gt 0 ]; then
  case "$1" in
    --staged)  MODE="staged";  FILES=$(git diff --cached --name-only --diff-filter=ACM) ;;
    --tracked) MODE="tracked"; FILES=$(git ls-files) ;;
    *)         MODE="args";    FILES="$*" ;;
  esac
fi
[ -z "$FILES" ] && exit 0

HARD=0
WARN=0

report() { printf '  [%s] %s: %s\n' "$1" "$2" "$3"; }

# ---------- 1. nama file terlarang ----------
for f in $FILES; do
  base=$(basename "$f")
  case "$base" in
    .env|.env.*|auth.json|credentials|credentials.*|*.pem|*.p12|*.pfx|*.cer|*.key|*.p8|*.jks|*.keystore|*.mobileprovision|*.provisionprofile|GoogleService-Info.plist)
      if [ "$base" = ".env.example" ]; then :; else
        report FAIL "$f" "nama file terlarang (rahasia/sertifikat)"; HARD=1
      fi ;;
  esac
done

# ---------- 2. pola isi berisiko tinggi ----------
PATTERNS='
BEGIN (RSA |EC |OPENSSH |PGP )?PRIVATE KEY
ibk_[A-Za-z0-9]{16,}
sk-[A-Za-z0-9_-]{20,}
gh[pousr]_[A-Za-z0-9]{20,}
github_pat_[A-Za-z0-9_]{20,}
AKIA[0-9A-Z]{16}
xox[baprs]-[A-Za-z0-9-]{10,}
AIza[0-9A-Za-z_-]{30,}
[0-9]{8,12}:AA[A-Za-z0-9_-]{30,}
'

for f in $FILES; do
  [ -f "$f" ] || continue
  case "$f" in *.png|*.jpg|*.jpeg|*.gif|*.pdf|*.zip|*.ipa|*.dSYM/*) continue ;; esac
  echo "$PATTERNS" | while IFS= read -r pat; do
    [ -z "$pat" ] && continue
    hit=$(grep -nE -- "$pat" "$f" 2>/dev/null | head -3)
    if [ -n "$hit" ]; then
      printf '  [FAIL] %s: pola rahasia /%s/\n' "$f" "$pat"
      printf '%s\n' "$hit" | sed 's/^/         /' | cut -c1-160
      echo "HARDHIT" >> /tmp/.scan-secrets.$$ 2>/dev/null || true
    fi
  done
done
if [ -f "/tmp/.scan-secrets.$$" ]; then HARD=1; rm -f "/tmp/.scan-secrets.$$"; fi

# ---------- 3. penugasan mirip kredensial (peringatan saja) ----------
SOFT='(password|passwd|api[_-]?key|apikey|secret|access[_-]?token|auth[_-]?token)[[:space:]]*[:=][[:space:]]*["'\''][^"'\'']{12,}'
for f in $FILES; do
  [ -f "$f" ] || continue
  case "$f" in *.png|*.jpg|*.jpeg|*.gif|*.pdf|*.zip) continue ;; esac
  hit=$(grep -nEi -- "$SOFT" "$f" 2>/dev/null | grep -viE 'placeholder|example|dummy|YOUR_|xxx|<.*>|process\.env|Environment|os\.environ' | head -3)
  if [ -n "$hit" ]; then
    printf '  [WARN] %s: penugasan mirip kredensial (periksa manual)\n' "$f"
    printf '%s\n' "$hit" | sed 's/^/         /' | cut -c1-160
    WARN=1
  fi
done

if [ "$HARD" -eq 1 ]; then
  printf '\nBLOKIR: ada rahasia di file yang akan di-push. Repo ini PUBLIC.\n'
  printf 'Hapus nilainya, pindahkan ke environment, lalu stage ulang.\n'
  exit 1
fi
if [ "$WARN" -eq 1 ]; then
  printf '\nLolos, tapi ada peringatan di atas. Pastikan itu bukan kredensial asli.\n'
fi
exit 0
