# Changelog

All notable changes to `hlsand` are documented in this file.

## [Unreleased]

### Added
- Added application icon (`assets/hlsand.svg`) and desktop launcher entry (`assets/hlsand.desktop`) for Linux and FreeBSD desktop environments (`Game;Simulation;`, `StartupWMClass=hlsand`).

### Changed
- Updated `hllibs` dependencies (`hlwin`, `hlgraphics`) in `h.toml` and `h.lock` from `v0.3.0` to `v0.4.2`.
- Updated `scripts/install.sh` and `Makefile` (`install:` target) to install `hlsand.desktop` (with `TryExec` and `Exec` pointing to the installed binary path) and `hlsand.svg` into user XDG `applications` and `icons/hicolor/scalable/apps` directories (as well as system `/usr/share` or `/usr/local/share` when `PREFIX` is under `/usr` and writable, or `$(DESTDIR)$(PREFIX)/share` when `DESTDIR` is set), and refresh desktop/icon caches when available.

## [0.1.0] - 2026-12-10

### Added
- Multi-threaded `1920x1080` (2,073,600-cell) cellular falling-sand and thermodynamics engine in `src/hlsand.hln` (`@[nogc]` 4-phase `32x32` checkerboard chunks, active chunk wake halos, persistent worker pool with parallelized anomaly force fields and world-space effect passes, parallel 16px-tiled RGB bloom lightfield with temporal decay, bilinear emissive surface lighting, neighbor-aware material shaders, and fixed-point zoomed ARGB8888 rendering).
- Procedural multi-biome world generation (`generate_world_nogc` via integer smoothstep 1D/2D noise) with stratified rock and volcanic basalt layers, lakes, forested hills with leaf canopies and bark, volcano calderas and magma chambers, underground caverns, oil/acid/gunpowder pockets, floating sky islands, and an integrated citadel with wood/stone trap basins (`--seed`, `--castle`, `R` reset + fresh seed).
- Physics & catastrophes: stochastic fixed-point DDA ballistic stepping with freefall gravity acceleration, hydrodynamic drag, and smooth water wave impacts; directional multi-cell liquid leveling (`try_liquid_spread`), symmetrical upward fluid buoyancy, slow viscous lava creep with water-quench basalt solidification, coastal wet sand absorption/evaporation, and sky steam rain condensation; cursor-centered zoom (`1.0x`–`12.0x`) and pan (`Z`, MMB/`Alt` drag); Black Hole gravitational lensing + tilted accretion disk shader + photon sphere; feathered cylindrical-helix Tornado funnel; spinning Vortex plasma arms; Repulsor barrier pulses; expanding shockwave distortion rings (`ShockRing`); and forked lightning discharge coronas (`BoltArc`).
- 11 active elements (`Sand`, `Water`, `Oil`, `Fire`, `Acid`, `Smoke`, `Gunpowder`, `Stone`, `Wood`, `Lava`, `Steam`) with density buoyancy, heat conduction, boiling/condensation, ignition, acid dissolution, and chain-reaction explosions.
- `hlwin` Wayland (`wl_shm`) + X11/XWayland input handling (default fullscreen launch, sequential `wp_fractional_scale_manager_v1` ID allocation, `F11` / `F` fullscreen toggle, `--windowed` / `--fullscreen` flags), `@[nogc]` `hlgraphics` HUD overlay, CLI flags, headless benchmark runner, unit tests (`tests/hlsand_test.hln`), `Makefile` (`x86-64-v2` default on `x86_64`), `scripts/install.sh`, and `man/man1/hlsand.1`.
