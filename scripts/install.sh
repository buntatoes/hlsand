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
      echo "Installs hlsand, its man page, and its desktop launcher into PREFIX (default: \$HOME/.local) on Linux and FreeBSD."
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

case "$PREFIX" in
  /) BIN_PATH="/bin/hlsand" ;;
  *)
    PREFIX="${PREFIX%/}"
    BIN_PATH="$PREFIX/bin/hlsand"
    ;;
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

cp "$SRC_DIR/build/hlsand" "$BIN_PATH"
chmod 755 "$BIN_PATH"
cp "$SRC_DIR/man/man1/hlsand.1" "$PREFIX/share/man/man1/hlsand.1"
chmod 644 "$PREFIX/share/man/man1/hlsand.1"

is_dir_writable() {
  d="$1"
  while [ ! -e "$d" ]; do
    parent="$(dirname -- "$d")"
    [ "$parent" = "$d" ] && return 1
    d="$parent"
  done
  [ -d "$d" ] && [ -w "$d" ]
}

install_svg() {
  dst_svg="$1"
  mkdir -p "$(dirname -- "$dst_svg")"
  if [ -f "$SRC_DIR/assets/hlsand.svg" ]; then
    cp "$SRC_DIR/assets/hlsand.svg" "$dst_svg"
  else
    cat > "$dst_svg" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#141926"/>
      <stop offset="100%" stop-color="#0b0d14"/>
    </linearGradient>
    <linearGradient id="sand" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#fbd36d"/>
      <stop offset="55%" stop-color="#e5a93b"/>
      <stop offset="100%" stop-color="#b8731b"/>
    </linearGradient>
    <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#4dd2ff"/>
      <stop offset="100%" stop-color="#0e74b8"/>
    </linearGradient>
    <linearGradient id="ember" x1="0" y1="1" x2="0" y2="0">
      <stop offset="0%" stop-color="#e04318"/>
      <stop offset="60%" stop-color="#ff7a28"/>
      <stop offset="100%" stop-color="#ffd166"/>
    </linearGradient>
  </defs>
  <rect x="8" y="8" width="112" height="112" rx="24" fill="url(#bg)" stroke="#2d364d" stroke-width="4"/>
  <path d="M18 92 Q44 60 66 76 Q84 90 110 80 L110 98 Q110 108 100 108 L28 108 Q18 108 18 98 Z" fill="url(#sand)"/>
  <path d="M68 88 Q88 80 110 84 L110 98 Q110 108 100 108 L64 108 Q64 95 68 88 Z" fill="url(#water)" opacity="0.92"/>
  <path d="M26 108 Q32 90 44 92 Q54 94 58 108 Z" fill="url(#ember)"/>
  <rect x="59" y="24" width="10" height="10" rx="2" fill="#fbd36d"/>
  <rect x="60" y="38" width="8" height="8" rx="2" fill="#f3bd52"/>
  <rect x="54" y="49" width="7" height="7" rx="1.5" fill="#e5a93b"/>
  <rect x="66" y="48" width="7" height="7" rx="1.5" fill="#fbd36d"/>
  <rect x="60" y="59" width="8" height="8" rx="2" fill="#e5a93b"/>
  <rect x="46" y="58" width="6" height="6" rx="1.5" fill="#ff7a28"/>
  <rect x="78" y="62" width="6" height="6" rx="1.5" fill="#4dd2ff"/>
  <rect x="38" y="40" width="5" height="5" rx="1.5" fill="#ffd166" opacity="0.85"/>
  <rect x="85" y="44" width="5" height="5" rx="1.5" fill="#ff7a28" opacity="0.85"/>
  <rect x="34" y="72" width="5" height="5" rx="1.5" fill="#ffd166"/>
  <rect x="88" y="73" width="5" height="5" rx="1.5" fill="#4dd2ff"/>
</svg>
EOF
  fi
  chmod 644 "$dst_svg"
}

install_desktop() {
  dst_desktop="$1"
  mkdir -p "$(dirname -- "$dst_desktop")"
  if [ -f "$SRC_DIR/assets/hlsand.desktop" ] && command -v awk >/dev/null 2>&1; then
    awk -v bin="$BIN_PATH" '
      /^TryExec=/ { print "TryExec=" bin; next }
      /^Exec=/ { print "Exec=" bin; next }
      { print }
    ' "$SRC_DIR/assets/hlsand.desktop" > "$dst_desktop"
  else
    cat > "$dst_desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=hlsand
GenericName=Falling-Sand Sandbox
Comment=Multi-threaded falling-sand thermodynamics sandbox written in H
TryExec=${BIN_PATH}
Exec=${BIN_PATH}
Icon=hlsand
Terminal=false
Categories=Game;Simulation;
Keywords=sand;physics;simulation;sandbox;cellular;
StartupWMClass=hlsand
StartupNotify=true
EOF
  fi
  chmod 644 "$dst_desktop"
}

refresh_desktop_caches() {
  apps_dir="$1"
  icon_root="$2"
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$apps_dir" >/dev/null 2>&1 || true
  fi
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$icon_root" >/dev/null 2>&1 || true
  fi
}

echo "Installed hlsand to $BIN_PATH"
echo "Installed man page to $PREFIX/share/man/man1/hlsand.1"

USER_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
USER_DATA_DIR="${USER_DATA_DIR%/}"
USER_APPS_DIR="$USER_DATA_DIR/applications"
USER_ICON_ROOT="$USER_DATA_DIR/icons/hicolor"
USER_ICONS_DIR="$USER_ICON_ROOT/scalable/apps"

if is_dir_writable "$USER_APPS_DIR" && is_dir_writable "$USER_ICONS_DIR"; then
  install_svg "$USER_ICONS_DIR/hlsand.svg"
  install_desktop "$USER_APPS_DIR/hlsand.desktop"
  refresh_desktop_caches "$USER_APPS_DIR" "$USER_ICON_ROOT"
  echo "Installed desktop launcher to $USER_APPS_DIR/hlsand.desktop"
  echo "Installed icon to $USER_ICONS_DIR/hlsand.svg"
else
  echo "Note: skipped user desktop registration ($USER_DATA_DIR is not writable)." >&2
fi

SYS_DATA_DIR=""
case "$PREFIX" in
  /usr/local|/usr/local/*) SYS_DATA_DIR="/usr/local/share" ;;
  /usr|/usr/*) SYS_DATA_DIR="/usr/share" ;;
esac

if [ -n "$SYS_DATA_DIR" ] && [ "$SYS_DATA_DIR" != "$USER_DATA_DIR" ]; then
  SYS_APPS_DIR="$SYS_DATA_DIR/applications"
  SYS_ICON_ROOT="$SYS_DATA_DIR/icons/hicolor"
  SYS_ICONS_DIR="$SYS_ICON_ROOT/scalable/apps"
  if is_dir_writable "$SYS_APPS_DIR" && is_dir_writable "$SYS_ICONS_DIR"; then
    install_svg "$SYS_ICONS_DIR/hlsand.svg"
    install_desktop "$SYS_APPS_DIR/hlsand.desktop"
    refresh_desktop_caches "$SYS_APPS_DIR" "$SYS_ICON_ROOT"
    echo "Installed system desktop launcher to $SYS_APPS_DIR/hlsand.desktop"
  fi
fi

if [ "$RUN_AFTER" -eq 1 ]; then
  exec "$BIN_PATH"
fi

echo "Run '$BIN_PATH' (or 'hlsand' if $PREFIX/bin is in PATH) to start."
