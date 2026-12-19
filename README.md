# HATCHLING — Godot M1 (playable slice)

Sibling Godot port of Cat's HTML Hatchling: Dinosaur Survival. The HTML game
(`~/workspace/Hatchling-GreatRiver.html`) is untouched; this is a fresh
Godot 4.8 project proving the engine pipeline with one playable region.

**Version:** v0.1.0 (shown on title screen and HUD)

## What's in M1

- **World slice** (~6000×6000 units): Grassland with biome tint variation
  (golden dry grass, deeper green near water), the Great Lake shore (sand
  rim, sparkle), and a river flowing from the lake with animated current
  glints. ~320 procedurally placed trees (lobe-cluster canopies on lifted
  trunks, cast shadows), ~240 ferns/bushes (food, regrow after eating),
  ~90 rocks. Y-sorted painter's order, mirroring the HTML 2.5D pass.
  All art is original vector-style polygons drawn in code — no assets.
- **Player:** Parasaurolophus hatchling. Grows Hatchling → Juvenile → Adult
  → Elder by eating ferns. HUD bars: health, hunger, thirst, stamina,
  growth, plus species/stage/day/clock readout and a minimap (lake, herd,
  prey, raptors in red, you in yellow).
- **Survival loop:** eat ferns (hunger + growth), drink at the shoreline,
  sprint on stamina, wading slows you in water, starvation/dehydration
  drains health, fed+watered regenerates. Death respawns a new hatchling
  at half growth.
- **Wild AI (32 dinos, state machines + separation steering):**
  - *Triceratops* ×12 — two grazer herds; wander/graze, flee raptors,
    shy from a big (Adult+) player, rest at night.
  - *Compsognathus* ×15 — small prey; zigzag flee from raptors and player.
  - *Utahraptor* ×5 — predators; stalk then burst-hunt compys and a small
    player, lead their target, bite on contact, give up if outrun
    (~9–14 s), break off if prey reaches deep water. More active/faster
    at dusk and night. Eye-shine at night (amber predator, pale herbivore).
- **Day/night:** 4-minute cycle, CanvasModulate tint keyframes
  (night blue → dawn gold → noon → dusk orange), day counter, clock.
- **Camera:** smooth follow with velocity lookahead, clamped to world.
- **Title screen:** HATCHLING — Godot M1, controls summary, version marker.

## Controls

- **Touch:** floating joystick (left thumb, appears where you touch),
  EAT/DRINK button, SPRINT button (hold). Context prompt shows when a fern
  or shoreline is in reach.
- **Keyboard:** WASD/arrows move, Shift sprint, E or Space eat/drink.
- Portrait 412×915 design viewport, `canvas_items` stretch, GL Compatibility
  renderer (web/Android friendly).

## Architecture

```
hatchling-godot/
  project.godot          412x915 portrait, GL Compatibility
  scenes/main.tscn       Main (Node2D) + Camera2D + CanvasModulate + HUD layer
  scripts/main.gd        world gen, player, AI, day/night, all drawing
  scripts/overlay.gd     HUD: bars, minimap, joystick, prompts (screen space)
  export_presets.cfg     Web preset -> export/web/index.html
  verify_mcp.mjs         MCP verification client (validate/run/eval/stop)
  export/web/            web export output (multi-file; see sizes below)
```

The world is data-driven: trees/ferns/rocks/dinos are dictionaries in arrays,
drawn each frame in `_draw()` culled to the camera view and Y-sorted.
Debug hooks for MCP `game_eval`: `debug_state()`, `debug_force_eat()`,
`start_game()` on the current scene.

## Run / verify / export

```bash
# Headless run (this VM has no display)
~/workspace/godot/godot --headless --path ~/workspace/godot/hatchling-godot

# MCP verification (validate scripts, run, assert live state, stop)
node ~/workspace/godot/hatchling-godot/verify_mcp.mjs

# Web export (needs 4.8 export templates installed)
~/workspace/godot/godot --headless --path ~/workspace/godot/hatchling-godot \
  --export-release "Web" export/web/index.html
```

Web export is multi-file (HTML + JS + WASM + PCK) and much heavier than the
single-file HTML games — see the M1 report for exact sizes. It needs to be
served over HTTP (not file://) and is unproven in Cat's in-app viewer;
test in Chrome on device.

## Deliberately NOT in M1 (M2+ candidates)

Other 4 biomes and the full 27k×18k world; the other 15 species; storm
fronts/flash floods; herd migration; courtship/nesting/lineage/dynasty
save; pack-AI roles; sound; save/continue; multiplayer (Colyseus is the
ranked candidate from the free-connectors list). Archaeopteryx stays out,
per Cat's standing order.
