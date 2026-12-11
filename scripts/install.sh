#!/usr/bin/env sh
set -eu

PREFIX="${PREFIX:-$HOME/.local}"
REPO_URL="${HLSAND_REPO:-https://github.com/buntatoes/hlsand.git}"
HLC_FLAGS="${HLC_FLAGS:-}"

for arg in "$@"; do
  case "$arg" in
    --prefix=*) PREFIX="${arg#--prefix=}" ;;
    --offline) HLC_FLAGS="$HLC_FLAGS --offline" ;;
    -h|--help)
      echo "Usage: install.sh [--prefix=<dir>] [--offline]"
      echo "Installs hlsand binary and man page into PREFIX (default: \$HOME/.local)."
      exit 0
      ;;
  esac
done

if ! command -v hlc >/dev/null 2>&1; then
  echo "hlsand: 'hlc' was not found in PATH." >&2
  echo "Install the H toolchain first: https://github.com/buntatoes/h-lang" >&2
  exit 1
fi

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_CAND="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
TMP_CLONE=""

cleanup() {
  if [ -n "$TMP_CLONE" ] && [ -d "$TMP_CLONE" ]; then
    rm -rf "$TMP_CLONE"
  fi
}
trap cleanup EXIT INT TERM

if [ -f "$ROOT_CAND/h.toml" ] && [ -f "$ROOT_CAND/src/hlsand.hln" ]; then
  SRC_DIR="$ROOT_CAND"
else
  if ! command -v git >/dev/null 2>&1; then
    echo "hlsand: 'git' is required to fetch $REPO_URL" >&2
    exit 1
  fi
  TMP_CLONE="$(mktemp -d)"
  echo "Cloning hlsand from $REPO_URL..."
  git clone --depth 1 "$REPO_URL" "$TMP_CLONE/hlsand"
  SRC_DIR="$TMP_CLONE/hlsand"
fi

CPU_FLAGS=""
if [ "$(uname -m)" = "x86_64" ]; then
  CPU_FLAGS="--cpu x86-64-v2"
fi

mkdir -p "$SRC_DIR/build" "$PREFIX/bin" "$PREFIX/share/man/man1"
(
  cd "$SRC_DIR"
  case " $HLC_FLAGS " in
    *" --offline "*) ;;
    *)
      if command -v hlpkg >/dev/null 2>&1 && [ -f h.lock ]; then
        hlpkg sync --locked >/dev/null 2>&1 || true
      fi
      ;;
  esac
  # shellcheck disable=SC2086
  hlc build -O3 $CPU_FLAGS $HLC_FLAGS -o build/hlsand
)

cp "$SRC_DIR/build/hlsand" "$PREFIX/bin/hlsand"
chmod +x "$PREFIX/bin/hlsand"
cp "$SRC_DIR/man/man1/hlsand.1" "$PREFIX/share/man/man1/hlsand.1"

echo "Installed hlsand to $PREFIX/bin/hlsand"
echo "Installed man page to $PREFIX/share/man/man1/hlsand.1"
echo "Run 'hlsand --help' to get started."
