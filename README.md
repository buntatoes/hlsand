# hlsand

[![License: BSD-3-Clause](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](LICENSE)

A multi-threaded 2M-pixel falling-sand and thermodynamics sandbox written in **H** (`src/hlsand.hln`), using [`hlwin`](https://github.com/buntatoes/hllibs/tree/main/hlwin) for Wayland/X11 windowing and [`hlgraphics`](https://github.com/buntatoes/hllibs/tree/main/hlgraphics) for the HUD overlay.

Paint, ignite, dissolve, zoom, and reshape procedurally generated worlds across a default `1920x1080` grid (`2,073,600` cells) rendered on CPU with zero garbage collection in the simulation and render loops (`@[nogc]`).

> [!WARNING]
> Linux and FreeBSD (`x86_64` / `amd64`, Wayland or X11/XWayland). Results and compatibility on different hardware or desktop setups may vary.

> [!NOTE]
> **Developer's Note:** AI was used throughout this project for coding/development.

## Try It Now

Install and run immediately in one command (installs the [H toolchain](https://github.com/buntatoes/h-lang) automatically if it is not already in `PATH`):

**Linux:**
```sh
curl -fsSL https://raw.githubusercontent.com/buntatoes/hlsand/main/scripts/install.sh | sh && ~/.local/bin/hlsand
```

**FreeBSD:**
```sh
fetch -qo - https://raw.githubusercontent.com/buntatoes/hlsand/main/scripts/install.sh | sh && ~/.local/bin/hlsand
```

Start in a window instead of fullscreen by adding `--windowed` at the end (for example, `... && ~/.local/bin/hlsand --windowed`).

## Other Install Options

### Install only (custom prefix supported via `PREFIX=/usr/local sh`)

```sh
curl -fsSL https://raw.githubusercontent.com/buntatoes/hlsand/main/scripts/install.sh | sh
```

### `hlpkg` package manager

```sh
hlpkg install buntatoes/hlsand --name hlsand
```

### Build from source

```sh
git clone https://github.com/buntatoes/hlsand.git
cd hlsand
make build
make test
make install
```

This installs `hlsand` to `~/.local/bin/hlsand` and the manual page to `~/.local/share/man/man1/hlsand.1` (`man 1 hlsand`).

## Quick Start

Launch a fresh procedurally generated world fullscreen (prefers Wayland `wl_shm`, falls back to X11/XWayland):

```sh
hlsand
```

Start windowed, with a reproducible seed, classic symmetric castle arena, X11 fallback, or capped threads:

```sh
hlsand --windowed --width 1280 --height 720
hlsand --seed 1337
hlsand --castle
hlsand --x11 --threads 8
```

Run the headless `1920x1080` simulation + pixel render benchmark without opening a window:

```sh
hlsand --bench -n 240
```

## Controls

- **Mouse Wheel:** Zoom in and out (`1.0x` to `12.0x`) centered on the cursor (`Shift` + wheel or `[` / `]` resizes brush)
- **Middle-Drag / `Alt` + Drag:** Pan camera when zoomed in (short middle-click acts as eyedropper; `Ctrl` + middle-click blasts)
- **`Z`:** Reset camera zoom to `1.0x`
- **Left Mouse Button:** Pick HUD element/tool, paint strokes (`Shift` + drag to erase), place and drag **Tornado** (`T`), **Vortex** (`V`), **Black Hole** (`B`), and **Repulsor** (`G`) forces, or trigger **Meteor** (`M`), **Lightning** (`L`), and **Eruption** (`K`) strikes (`Ctrl` reverses Tornado/Vortex spin; `P` returns to Paint)
- **Right Mouse Button:** Detonate blast at cursor (`Shift` + drag erases; `Ctrl` + right-click deletes nearest force anomaly, triggering a supernova on fed Black Holes)
- **`1`–`9`, `0`, `-`, `=`:** Pick Sand, Water, Oil, Fire, Acid, Smoke, Gunpowder, Stone, Wood, Lava, Steam, or Empty
- **`Space`:** Pause / resume
- **`R`:** Reset everything and generate a new procedural world (`X` / `Backspace` clears to empty air; `C` builds classic castle; `N` clears active forces)
- **`E`:** Drop burning gunpowder charges from above
- **`F11` / `F`:** Toggle fullscreen mode
- **`H`:** Toggle HUD bars, force markers, and crosshair
- **`Q` / `Esc`:** Quit

## Design

- **4-phase checkerboard chunk pool:** The grid is divided into `32x32` chunks with active/dirty tracking (`dirty_cur` / `dirty_next`) and border wake halos. A persistent worker pool steps `(cx & 1, cy & 1)` checkerboard phases without locking on individual cells, then renders native or 16.16 fixed-point zoomed ARGB8888 scanlines in parallel.
- **Procedural multi-biome terrain:** Each seed builds alpine dunes, lakes, volcano craters with magma pipes, underground caverns with oil, acid, water, lava, and gunpowder veins, forested hills, sky islands, and an integrated citadel.
- **Thermodynamics, chemistry, and chaos forces:** 11 non-empty materials (`Sand`, `Water`, `Oil`, `Fire`, `Acid`, `Smoke`, `Gunpowder`, `Stone`, `Wood`, `Lava`, `Steam`) interact with heat conduction, boiling/condensation, density buoyancy, combustion, acid dissolution, multi-substep ballistic debris, draggable anomalies (Tornado, Vortex, Black Hole, Repulsor), and strike tools (Meteors, Lightning, Volcanic Eruption).
- **`@[nogc]` frame loop:** Physics, camera zoom, anomalies, rendering, resize copies, keyboard handling, and the `hlgraphics` HUD run without GC heap allocations after startup.
- **CPU execution:** Physics simulation and ARGB8888 framebuffer writes run on CPU threads; Wayland SHM or X11 handles window presentation.

## Contributing

Contributions, bug fixes, and test reports on different Linux setups and monitors are welcome. Run `make build` and `make test` before opening a pull request, and keep changes scoped without local paths or machine-specific details.

## License

BSD 3-Clause License (`Copyright (c) 2026 buntatoes`). See [LICENSE](LICENSE).
