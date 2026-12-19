# HATCHLING — Godot 3D

Play: https://ziggy-builds.github.io/hatchling-godot/ (open in Chrome on phone; first load downloads the ~32MB engine, then cached)

A 3D Jurassic-valley rebuild of the Hatchling Godot M1 slice — same scope, third-person.
You are a young Parasaurolophus in a misty valley: eat ferns to grow through 4 stages
(Hatchling → Juvenile → Adult → Elder), drink at the lake shore, and watch the tree line —
Utahraptors hunt at dusk. Triceratops herds graze and flee; Compsognathus zigzag away.
4-minute day/night cycle with dawn gold, dusk orange, and moonlit nights.

Version: v0.3.1

## Changelog
- v0.3.1 (2026-12-19, Cat: "Left and right look camera is inverted"):
  horizontal orbit drag flipped to FPS-style look — drag right turns the
  VIEW right (cam_yaw decreases; the old sign orbited the camera body
  right, turning the view left). Vertical pitch and all movement/
  joystick directions unchanged from v0.2.4. debug_checks orbit
  assertion updated to the new sign (drag-right delta now negative).
- v0.3.0 (2026-12-19, Cat picked from recommendations): Quaternius
  "Animated LowPoly Dinosaurs" (CC0, see CREDITS.md) — Para/Trike/Raptor
  are now rigged GLB models with skeletal idle/walk/run/attack/death clips,
  0.2s crossfades, playback speed scaled to ground speed (no foot-slide),
  per-individual tint variation, far-animation LOD (>120m advances ~8Hz).
  Compy has no pack equivalent: keeps procedural model; dino_factory.gd
  retained as fallback. Jump clip unused. MCP-verified: 18 animated models,
  all 6 clips per species, forced transitions idle/walk/run/attack/death
  read back correct, raptor attack override ok, zero errors.
- v0.2.4 (2026-12-19, Cat: "Optimize movement mechanics"): real velocity
  model — accel/decel curves (hatchling full speed ~0.20s, sprint stop
  ~5.0m), turn-rate caps (6.0 rad/s slow → 2.7 sprint), analog joystick
  (0.14 deadzone, shaped curve: half tilt ≈ 0.33 speed, rim = 1.0),
  diagonal == cardinal, sprint ramp + stamina lockout, slope/wading/deep-
  water drag, smoothed terrain Y. Camera: exp-damped orbit w/ inertia,
  velocity lookahead, sprint FOV kick 62→67, hard floor kept. Collision:
  374 trunk/rock circles, slide push-out for player + wild; soft world
  bounds. Gait phase from distance/stride (no foot-slide), lean into
  turns, pitch into accel, tail sway by speed. Delta capped 50ms; all
  lerps exp-damped (frame-rate independent). MCP-verified incl. simulated
  full-tilt input → 5.26 m/s, release → 0, zero errors.
- v0.2.3 (2026-12-19, Cat screenshot "Ground is gone"): death-frame view could
  put the lerped camera under terrain, so culled terrain backfaces showed sky
  below the horizon. Terrain material now double-sided with an explicit
  whole-valley AABB (can never cull/vanish), camera has a hard floor clamp
  above terrain/water every frame, respawn snaps player+camera, pitch floor
  raised, water more transparent, HP clamped at 0, toast shrink-to-fit with
  backdrop. Verified live via MCP debug_checks (terrain AABB/cull, spawn
  0.84m above water, cam 4.37m above its ground, dead HP clamped 0).
- v0.2.2 (2026-12-19): CACHE-BUSTING deploys — Cat's Chrome served the cached
  v0.2.1-predecessor build ("nothing changed"). Every deploy now exports with
  a versioned base name (hatchling-v022.html/.js/.wasm/.pck) and docs/index.html
  is a tiny loader that fetches docs/version.json with cache:no-store and
  redirects to the current build, so a stale cache can never serve an old game
  again. Use ./deploy_web.sh X.Y.Z for every future deploy. Also: stronger
  colour grade (noon fog 0.0011 → 0.00055, ambient 0.55 → 0.42, deeper
  terrain/canopy/water/sky, saturation 1.32) and an unmissable gold version
  pill on title screen + HUD corner.
- v0.2.1 (2026-12-19, from Cat's device screenshot): fixed inverted movement
  (both joystick axes) and orbit direction; trees/palms grounded (trunk base
  sunk 0.35m, sampled terrain height); fog/exposure rebalanced (noon fog
  0.0034 → 0.0011, mist sheets faint + lake-only, deeper terrain/canopy/water
  colours, blue noon sky); SPRINT/EAT buttons inset with centred labels;
  joystick darkened for bright ground; hatchling larger, camera closer.
- v0.2.0: 3D Jurassic valley rebuild (2D preserved at tag `m1-2d`).

## Controls
- Left thumb: floating joystick (move, camera-relative)
- Right thumb drag: orbit camera
- EAT / DRINK button (context), SPRINT button
- Desktop: WASD/arrows, Shift sprint, E/Space eat-drink, mouse drag orbit

## Architecture
- `scripts/main3d.gd` — world generation (procedural heightmap valley, lake, river,
  instanced jungle), player, wild AI state machines, day/night, camera
- `scripts/dino_model.gd` — Quaternius CC0 rigged models (assets/dinos/*.glb)
  + animation state wiring / speed scaling / far LOD
- `scripts/dino_factory.gd` — original procedural dinosaur models from primitives
  (compy in-game; Para/Trike/Raptor kept as fallback) with code gait animation
- `scripts/overlay3d.gd` — HUD, minimap, touch joystick/buttons, title screen
- `scenes/main.tscn` — minimal root; everything else built in code
- `verify_mcp.mjs` — repeatable MCP verification (validate, run headless, live-state asserts)
- `legacy2d/` — the 2D M1 source, preserved. Also tagged `m1-2d` in git history.

Renderer: GL Compatibility (web-safe), portrait 412×915, MSAA 2x, 0.85 render scale.
Instancing: ~300 trees (+canopy layers), 46 palms, 200 ferns, 1600 grass tufts, 90 rocks
via MultiMesh. Wild dinosaurs: 32 (12 trike / 15 compy / 5 raptor).

## Honest limits
- Stylized-realism, not photoreal: low-poly CC0 dinosaur models (CREDITS.md)
  + procedural world/fog/lighting.
- Built and verified headless (logic + live state via MCP). Visuals, joystick feel,
  raptor fairness, and phone-web performance are unproven until played on device.
- Web export is ~32MB across 9 files (engine wasm dominates), needs HTTP serving.
- No sound, no save, no pause yet. One valley; other Hatchling biomes/species/systems
  (storms, nesting, dynasty) are future passes.

## Run / export
- Run: `godot --path .`
- Web deploy: `./deploy_web.sh X.Y.Z` — versioned export + cache-busting loader
  into `docs/` (thread support off — no COOP/COEP headers needed; Pages serves `docs/`)
