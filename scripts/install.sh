#!/usr/bin/env sh
set -eu

PREFIX="${PREFIX:-$HOME/.local}"
REPO_URL="${HLSAND_REPO:-https://github.com/buntatoes/hlsand.git}"
TARBALL_URL="${HLSAND_TARBALL:-https://github.com/buntatoes/hlsand/archive/refs/heads/main.tar.gz}"
H_INSTALL_URL="https://h-lang.dev/install.sh"
HLC_FLAGS="${HLC_FLAGS:-}"
RUN_AFTER=0

for arg in "$@"; do
  case "$arg" in
    --prefix=*) PREFIX="${arg#--prefix=}" ;;
    --offline) HLC_FLAGS="$HLC_FLAGS --offline" ;;
    --run) RUN_AFTER=1 ;;
    -h|--help)
      echo "Usage: install.sh [--prefix=<dir>] [--offline] [--run]"
      echo "Installs hlsand and its man page into PREFIX (default: \$HOME/.local) on Linux and FreeBSD."
      exit 0
      ;;
  esac
done

fetch_url() {
  url="$1"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url"
  elif command -v fetch >/dev/null 2>&1; then
    fetch -qo - "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$url"
  else
    echo "hlsand: curl, fetch, or wget is required to download files." >&2
    exit 1
  fi
}

export PATH="$PREFIX/bin:$HOME/.local/bin:$PATH"

if ! command -v hlc >/dev/null 2>&1; then
  case " $HLC_FLAGS " in
    *" --offline "*)
      echo "hlsand: 'hlc' was not found in PATH (and --offline was set)." >&2
      exit 1
      ;;
  esac
  echo "Installing H toolchain (hlc)..."
  fetch_url "$H_INSTALL_URL" | sh
  export PATH="$HOME/.local/bin:$PATH"
  if ! command -v hlc >/dev/null 2>&1; then
    echo "hlsand: 'hlc' was not found after installing H." >&2
    exit 1
  fi
fi

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_CAND="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
TMP_DIR=""

cleanup() {
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
  fi
}
trap cleanup EXIT INT TERM

if [ -f "$ROOT_CAND/h.toml" ] && [ -f "$ROOT_CAND/src/hlsand.hln" ]; then
  SRC_DIR="$ROOT_CAND"
else
  TMP_DIR="$(mktemp -d)"
  if command -v git >/dev/null 2>&1; then
    echo "Cloning hlsand from $REPO_URL..."
    git clone --depth 1 "$REPO_URL" "$TMP_DIR/hlsand"
    SRC_DIR="$TMP_DIR/hlsand"
  else
    echo "Downloading hlsand source archive..."
    fetch_url "$TARBALL_URL" | tar -xz -C "$TMP_DIR"
    SRC_DIR="$TMP_DIR/hlsand-main"
  fi
fi

CPU_FLAGS=""
case "$(uname -m)" in
  x86_64|amd64) CPU_FLAGS="--cpu x86-64-v2" ;;
esac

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

if [ "$RUN_AFTER" -eq 1 ]; then
  exec "$PREFIX/bin/hlsand"
fi

echo "Run '$PREFIX/bin/hlsand' (or 'hlsand' if $PREFIX/bin is in PATH) to start."
