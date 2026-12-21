# Credits

## Dinosaur models (v0.3.0+)

Parasaurolophus, Triceratops and Velociraptor models and animations are from
**Quaternius — "Animated LowPoly Dinosaurs" / Animated Dinosaur Pack**,
released under **CC0 1.0 Universal (public domain)** — free for personal and
commercial use, no attribution required (credited here anyway).

- Pack page (license stated as CC0, linking
  https://creativecommons.org/publicdomain/zero/1.0/):
  https://quaternius.com/packs/animateddinosaurs.html
- GLB files obtained from the Poly Pizza bundle (each model page lists
  Quaternius as author and CC0 as license):
  https://poly.pizza/bundle/Animated-Dinosaur-Bundle-SmoLdBLO2K
  - Parasaurolophus: https://poly.pizza/m/KeeQrrouRK
  - Triceratops: https://poly.pizza/m/IGvrUqGrRM
  - Velociraptor: https://poly.pizza/m/cnlGH2UcDd

Files in `assets/dinos/`: `parasaurolophus.glb`, `triceratops.glb`,
`velociraptor.glb` (unmodified downloads; scaled/tinted at runtime).

## Compsognathus model (v0.5.6)

Compsognathus by Polyfork (https://polyfork.dev/asset/compsognathus-base),
CC BY 4.0 — rigged GLB with Idle/Walk/Run clips, flat-shaded vertex
colours, matching the Quaternius low-poly art family. GitHub was searched
first (repository search: compsognathus / animated dinosaur glb /
quaternius dinosaurs / low poly dinosaur model / coelophysis / microraptor
/ dinosaur glb): no rigged compy/small-theropod with a clear CC0/MIT/CC-BY
license exists there — Quaternius' bundle is the same 6 species, other
hits were unlicensed or unrelated; rigged compy packs elsewhere are paid
(EH98, Bitwise) with no-redistribution terms. Polyfork's mesh licence
(CC BY 4.0 with the credit line above, per
https://polyfork.dev/licensing) was the clean route.
File: `assets/dinos/compsognathus.glb` (unmodified; scaled/tinted at
runtime; attack/screech ride the Run clip + code motion, death settles
to Idle).

## Carnotaurus + Omniraptor (v0.8.0, Cat's uploads)

Models and generator provided by Cat (2026-12-19) from his "Dino
Survival" scaffold: `generate_theropod.py` (Blender bpy procedural
theropod generator, species carnotaurus|omniraptor) and its rigged
GLB exports (25 bones, rigid skinning, Idle clip only, flat
materials, no UVs). No license statement was included in the
uploads; integrated at Cat's direction for his game, provenance
recorded here honestly. Walk/Run/Attack/Death/Jump animation
clips were authored for this project in Blender
(animate_theropods.py); surfacing/faces are the project's own.
Files: `assets/dinos/carnotaurus.glb`, `assets/dinos/omniraptor.glb`.

## Terrain approach (v0.4.0)

No third-party terrain code or assets are shipped. Candidates were
evaluated on GitHub: Terrain3D (TokisanGames, MIT,
https://github.com/TokisanGames/Terrain3D) and TerraBrush (spimort,
MIT, https://github.com/spimort/TerraBrush) are C++ GDExtensions with
experimental web builds; HTerrain (Zylann, MIT,
https://github.com/Zylann/godot_heightmap_plugin) is pure GDScript but
editor/heightmap-centric. The shipped splat-shader design follows the
pure-GDScript approach of godot-mobile-terrain-editor (Stefan Lacio,
MIT, https://github.com/stfnlacio/godot-mobile-terrain-editor); the
shader and height function here are original to this project.

## Combat/animation approach (v0.6.0)

No third-party combat/animation code or assets are shipped. Candidates
were evaluated on GitHub: LimboAI (limbonaut, MIT,
https://github.com/limbonaut/limboai) is a compiled GDExtension —
web-export risk on phone; Beehave (bitbrain, MIT,
https://github.com/bitbrain/beehave) and godot-state-charts (derkork,
MIT, https://github.com/derkork/godot-state-charts) are pure GDScript
but scene-node-centric, a poor fit for data-driven dinos; Phantom
Camera (ramokz, MIT, https://github.com/ramokz/phantom-camera) solves
a camera problem already hand-tuned here. The shipped blend-weight /
hysteresis / hitstop / buffering design follows the standard
BlendSpace + game-feel patterns those projects use; code is original.

## Herd-defence / steering approach (v0.6.1)

No third-party AI code or assets are shipped. Candidates were
evaluated on GitHub (repository search: godot steering behaviors /
godot flocking boids / godot behaviour tree AI / predator prey
simulation godot): steering demos (konbel/steering-behaviors-godot-4,
MIT; ASamBlur/steering-behaviors-demo, MIT) and boids demos
(viniciusgerevini/godot-boids, MIT) are small 2D scene-node demos;
Beehave (bitbrain, MIT, pure GDScript) and godot-behaviour-tree
(andrew-wilkes, MIT) are scene-node behaviour trees that don't fit
data-driven dino dictionaries; LimboAI (limbonaut, MIT) is a
compiled GDExtension — web-export risk on phone. The shipped
defensive-front formation slots, arrive steering, face-threat
turning and leashed advance follow the standard steering-behaviour
patterns those projects use; code is original.

## Grapple/latch approach (v0.6.2)

No third-party grapple code or assets are shipped. Candidates were
evaluated on GitHub (repository search: godot grapple / godot latch /
godot state machine addon / godot attachment bone): grappling-hook
examples (ctwobosius/Grappling-Hook-Example, GPL-3.0;
GarbajYT/godot-basic-grappling-hook, MIT; LuizZak/GodotGrapplingHook,
MIT) are rope-swing demos for a player character, not creature
attachment; state-machine addons (ninstar/Godot-StateMachineNodes,
HotNoggin/Godot-State-Bot MIT, FlowHfsm) are scene-node-centric and
don't fit data-driven dino dictionaries; LimboAI (MIT) remains a
compiled GDExtension — web risk on phone. The shipped flank-latch
(attach state, host-relative offset pinning, stamina-gated duration,
buck/shake detach transitions) follows the standard
state-machine/attachment patterns those projects use; code is
original.

## Optimize/polish approach (v0.7.0)

No third-party optimization code or assets are shipped. Candidates
were evaluated on GitHub (repository search: godot optimization
mobile / godot lod / godot multimesh grass / godot performance web /
godot game feel juice): godot-smart-graphics-settings
(lucasbecker-dev, MIT) is an adaptive-quality settings addon —
scene/settings oriented, heavier than the fixed phone budget here;
godot-lod (godot-extended-libraries, MIT) targets Godot 3.x;
Juicee (Kelpekk, MIT) and saltmire-juice (MIT) are game-feel kits
whose hitstop/shake/flash patterns were already implemented
originally in v0.6.0. The shipped spatial-hash collision, shadow/
MSAA caps, MultiMesh visibility ranges, AI tick staggering and HUD
ghost bars follow standard Godot mobile-optimization practice;
code is original.

## Blood/bleed + rest approach (v0.7.2)

No third-party status-effect or blood code/assets are shipped.
Candidates were evaluated on GitHub (repository search: godot
status effects / godot damage over time / godot blood particles /
godot buff debuff): don-tnowe/godot-wyvernshield (MIT, deprecated
Godot 3 combat framework), JBSnippets/godot4-hitzone-status-effects
(MIT, scene-node hitzone component), ClarkWain/godot-arpg-kit (MIT,
2D ARPG component kit), gamespice-platform/effects (MIT, Godot 4.7+
addon family), profesorshader/shader-blood-spray-particles (MIT,
particle shader), papercavegames/BloodSpatterEffect and
kubsterman/directional-blood-splatter (no license stated). The
scene-node/component addons don't fit the data-driven dino
dictionaries, and gore-realism splatter isn't the game's tone.
The shipped system follows the standard patterns those projects
use — data-driven status table (chance/dps/duration/stacks),
tick-based DoT, pooled stylized particles/trail decals, and a
rest/staunch recovery state — implemented originally.

## Blender-made assets (v0.7.3, full env set v0.7.4)

All tree/rock/fern/bush variants and the rigged test critter in
assets/blender/ are
original work built with Blender 4.5.2 LTS (free/open-source,
blender.org) via Python scripting; no third-party models, textures
or code. Build script: ~/workspace/blender/scripts/build_assets.py.

## Dinosaur surfacing (v0.7.5)

Scale textures (assets/textures/scales_*.png) and the skin shader in
scripts/dino_model.gd are original work: textures generated
procedurally in Blender Python (~/workspace/blender/scripts/
build_scales.py), shader written for this project. GitHub/web
candidates evaluated: mFieldHouses/GodotCompositeMaterial
(procedural material builder, self-described unfinished),
gothicpixie/godot-hex-detiling (MIT; stochastic hex-tiling triplanar
shader but built around a ~85MiB texture atlas — far over phone-web
budget), pixelfx overlapping-reptile-scales GLSL (MIT; shader-only,
no Godot material integration), Poly Haven / ambientCG CC0 photo
textures (license-clean, but photographic detail clashes with the
low-poly art family and the dino GLBs have no UVs to receive them).
Adopted: none. The shipped approach follows the standard triplanar
detail pattern those projects use, in body space, implemented
originally. Quaternius (CC0) and Polyfork (CC BY 4.0) model credits
above unchanged; models unmodified, surfacing applied at runtime.

## Dinosaur hide overhaul (v0.7.7)

Hide textures (assets/textures/hide_*.png, blood_splat.png) are
original work generated procedurally in Blender Python
(~/workspace/blender/scripts/build_hide.py): jittered-Voronoi
pebbly tubercle skin with wrinkle creases and mottling, replacing
the v0.7.5/v0.7.6 shield-plate scales that read as knitwear then
cobblestone on device. GitHub/CC0 candidates re-evaluated:
Poly Haven and ambientCG publish CC0 PBR sets (leather/hide among
them; license-clean), but photographic hide detail clashes with
the low-poly art family, the dino GLBs have no UVs, and triplanar
photo detail at phone scale reads as noise; Godot triplanar/
procedural-material projects (mFieldHouses/GodotCompositeMaterial,
unfinished; hex-detiling, ~85MiB atlas) remain poor fits. Adopted:
none — standard body-space triplanar detail pattern, original
procedural bake. Model credits above unchanged.

## Toon shading + stylized sky (v0.9.0)

No third-party code or assets are shipped; patterns only.
FlexibleToonShaderGD (CaptainProton42, MIT, Copyright (c) 2021
John Wigg, https://github.com/CaptainProton42/FlexibleToonShaderGD)
— its light() banding pattern (cuts/wrap/attenuation/rim/stepped
specular) informed the toon light() merged into the hide and
terrain shaders here; shader code is original. GDQuest
godot-4-stylized-sky (https://github.com/gdquest-demos/godot-4-stylized-sky)
— demo source code MIT (Copyright (c) 2023-present GDQuest), art
assets CC-BY-NC-SA 4.0; the gradient/sun/cloud sky pattern was
followed with a fully procedural original shader (fbm clouds,
hash stars, no textures), so no CC-BY-NC-SA assets ship.
Environment MultiMesh banding uses Godot's built-in DIFFUSE_TOON.

## Everything else

World, terrain, vegetation, code and audio-free systems are original
to this project (the v0.5.4 procedural compy remains in dino_factory.gd
as fallback). Engine: Godot 4.8 (MIT).
