# HATCHLING — Godot 3D

Play: https://ziggy-builds.github.io/hatchling-godot/ (open in Chrome on phone; first load downloads the ~32MB engine, then cached)

A 3D Jurassic-valley rebuild of the Hatchling Godot M1 slice — same scope, third-person.
Pick your dinosaur on the selection screen — Parasaurolophus, Triceratops,
Compsognathus, Utahraptor, Carnotaurus or Omniraptor, all playable — then hatch in a misty valley and grow
through 4 stages (Hatchling → Juvenile → Adult → Elder). Herbivores eat ferns;
the raptor hunts prey and eats meat from carcasses. Drink at the lake shore and
watch the tree line — wild raptors hunt at dusk, trike herds defend their own,
compys zigzag away, and your own kind (herd/flock/pack) stays close.
4-minute day/night cycle with dawn gold, dusk orange, and moonlit nights.

Version: v0.9.0

## Changelog
- v0.9.0 (2026-12-21, Cat pick "Build direction A" from GitHub
  research): 2.5D vivid-clean pass. Toon banding merged into the
  dino hide shader (3 cuts, wrap, shadow attenuation, stepped
  specular, sky rim — FlexibleToonShaderGD light() pattern, MIT,
  CREDITS.md) and terrain shader (4 cuts, gentler); built-in
  DIFFUSE_TOON on Blender MultiMesh env / tufts / mountains / face
  matte. Vivid grade: saturation 1.16->1.22, contrast 1.05->1.08,
  brightness 1.02, ambient 0.62->0.60, sun key 1.15->1.25, richer
  grass/sky/mountain palette, fog_sky_affect 0.12 so fog stops
  flattening the sky. Stylized sky shader replaces
  ProceduralSkyMaterial: vivid gradient, sun disc+glow from
  LIGHT0, procedural fbm clouds with sun-side shading, night
  stars (GDQuest stylized-sky pattern, MIT code; no CC-BY-NC-SA
  assets), driven by day/night keyframes. Render-iterated at
  915x412 under Xvfb (devtests/shots/hatch90-{noon,dino-close,
  dusk,night,sky}.png): shader-compile ATTENUATION fix, neon
  grass and fog-washed sky caught and fixed. Phone verdict Cat's.
- v0.8.0 (2026-12-19, Cat uploads: "Use these files to enhance the
  game"): Carnotaurus + Omniraptor integrated from Cat's Dino
  Survival scaffold (README + generate_theropod.py bpy generator +
  rigged GLBs with Idle only; zip duplicated the same files plus a
  preview PNG). Walk/Run/Attack/Death/Jump clips authored in
  Blender (~/workspace/blender/scripts/animate_theropods.py).
  Both playable + wild (34 total, selection screen now 6 cards):
  Carno horned sprint predator (170 HP, bite/headbutt dash/tail
  sweep, hunts compy/omni/vulnerable players; trike herd defence
  treats it as a predator), Omniraptor omnivore (60 HP, eats ferns
  AND meat, sickle-slash bleed, dash leap; raptors hunt it).
  Hide shader + faces applied like the other species.
- v0.7.8 (2026-12-19, Cat screenshot: "You can't see any facial
  details" — blank Triceratops face, flat pale horns, crackle
  frill): faces for all four species. The GLBs ship no eyes,
  nostrils or mouth, so each species gets socket + brow ridge,
  glossy iris/pupil/highlight eyes (Trike small deep-set, Raptor
  amber slit pupil, Para side prey eyes, Compy large), nostrils,
  mouth line, beak (Para/Trike) and teeth hints (Raptor/Compy) as
  one combined vertex-coloured mesh per finish (glossy/matte)
  attached to the Head bone — 2 draw calls per dino, tracks head
  animation and growth, rigs/clips untouched. Shader: horn/crest
  dark-base-to-pale-tip gradient, frill hide-detail reduction (no
  crackle), jaw shading. Head close-ups front+side rendered and
  iterated at 915x412 (devtests/shots/hatch78-*.png).
- v0.7.7 (2026-12-19, Cat v0.7.6 screenshots: "Still looks weird.
  Use blender and Github to fix with realistic appearance and
  textures"): realistic hide overhaul. Shield-plate scales read as
  cobblestone/turtle shell, so the scale language changed entirely:
  Blender-baked fine pebbly tubercle skin (build_hide.py, jittered
  Voronoi cells + shallow grooves + wrinkle creases + mottling,
  512px; hide_coarse 34 cells/tile Para/Trike ~3cm tubercles,
  hide_fine 46/tile Raptor/Compy ~1.5-2cm), very low contrast,
  bump 0.022-0.028, detail fades by 26m. Species palettes
  desaturated to realistic tones (Trike grey-brown/olive, ivory-grey
  horns; Raptor grey-brown, darker back, pale belly, dorsal stripe
  narrowed to a true stripe; Para olive-grey; Compy sandy olive,
  vertex colours desaturated). Patterns are pigment only, softened.
  Blood trail drops are now 0.14-0.20m deep-red irregular alpha
  splats (Blender-baked splat texture, no disc/stepping-stone
  silhouette). GitHub/CC0 candidates re-evaluated (CREDITS.md):
  photo hide textures clash with low-poly family + no UVs;
  procedural bake adopted. Renders: devtests/shots/hatch77-*.png.
- v0.7.6 (2026-12-19, Cat phone screenshots + "Fix the skins"):
  v0.7.5 scales read as knitted/brick courses on device. Re-baked
  in Blender: larger irregular shield scales (large 4x4, small 7x7
  per tile; body scale ~24cm Para/Trike, ~11cm Raptor), per-cell
  size/centre jitter + tileable domain warp, low albedo contrast,
  weak groove shadow, compressed height. Shader: region density
  (finer legs/head, larger flanks), two-octave macro mottling,
  distance detail fade, bump 0.05-0.08 (was 0.14-0.20). Patterns
  toned: Trike frill rings/blotches subtle, no zebra banding;
  Raptor rust flank muted/narrow, dorsal stripe stronger; Para
  stripes/crest desaturated. Also from the screenshots: blood
  trail drops shrunk from up to 1.45m bright plates to <=0.34m
  dark irregular splats; rock slab rebuilt from displaced blobs
  (was a plain grey box). Render lineup + close-up verified at
  915x412 (devtests/shots/hatch76-*.png).
- v0.7.5 (2026-12-19, Cat as lead surfacing artist: Blender + GitHub
  skin/texture/colour upgrade): dinosaur surfacing pass. Scale
  textures generated procedurally in Blender Python
  (~/workspace/blender/scripts/build_scales.py): overlapping shield
  scales, large variant (6x6/tile) Para/Trike + small (12x12)
  Raptor/Compy, 256px albedo-detail/height + roughness, mipmapped
  (normal maps also generated, kept with Blender assets). Dino GLBs
  have no UVs, so a custom spatial shader (scripts/dino_model.gd)
  applies detail triplanar in body space from post-skinning VERTEX —
  rigs/clips untouched, pattern sticks to the animal at any growth
  stage. Species palettes/patterns: Para olive countershading +
  flank stripes + burnt-orange crest; Trike stone-brown + frill
  rings/rust blotches + ivory horns; Raptor warm brown + dark dorsal
  stripe + tail banding + flank line; Compy vertex colours + dappled
  spots. Macro mottling, derivative bump relief, roughness variation,
  metallic sheen removed (pack materials were metallic 0.4),
  per-individual tint variation and hit-flash preserved.
  debug_surfacing_checks. Before/after lineup renders verified under
  Xvfb/llvmpipe (devtests/shots/hatch75-surfacing-*.png).
- v0.7.4 (2026-12-19, Cat picked "Blender trees/rocks full set"):
  ALL 300 valley trees are Blender GLB variants (7: broadleaf 88,
  emergent 59, buttress 35, conifer 53, palm 34, dead snag 13,
  sapling 18; 92-276 tris each), habitat-distributed — palms near
  lake/river (avg 17.8m to water), conifers toward foothills
  (avg radius 186m vs jungle 133m), snags sparse. 90 rocks in
  5 variants (boulder/cluster/slab/spire/mossy, 20-60 tris).
  200 edible ferns in 2 bright yellow-green variants (readable as
  food) + 110 dark-teal wild ferns and 65 bushes as decor.
  Grass tufts stay procedural (cheapest cover). Colliders,
  grounding and visibility culling preserved; sapling/slab/mossy
  shadow-casting off for perf. Env ~155.5k tris / 17 MultiMesh
  nodes (was ~140k / 11, but instances 3,702 -> 3,365 and the
  extra decor is included). debug_blender_checks asserts counts,
  habitat averages, grounding, tri budget, critter clips.
- v0.7.3 (2026-12-19, Cat: "Install Blender + test pipeline"):
  Blender 4.5.2 LTS installed headless at ~/workspace/blender/
  (official mirror tarball; blender.org host 403s from this VM).
  Original low-poly assets built in Blender Python
  (~/workspace/blender/scripts/build_assets.py), exported GLB:
  3 jungle tree variants (broadleaf/emergent/buttress, vertex
  colours, 144-224 tris) instanced as 90 of 300 valley trees via
  MultiMesh, mixed with procedural trees; rigged test critter
  (armature + Idle/Walk clips) proving the rigging/animation
  path into Godot. Toolchain doc: ~/workspace/blender/README-SETUP.md.
  debug_blender_checks.
- v0.7.2 (2026-12-19, Cat: "Use Github to add a blood system
  allowing raptors to bleed out prey, having attacks having the
  chance to make the opponent bleed, give raptors a bonus on their
  attacks cause bleeding. Add a rest system to stop bleeding and
  heal"): per-attack bleed chance/dps/duration in species.gd BLEED
  (raptor bonus +0.15 chance, 1.35x dps on every attack — bite
  60% / pounce 75% / slash 97% before armour; armour cuts chance).
  Wounds stack to severity x3 (dps + limp slow grow), stylized
  blood puffs + trail drops (minimap dots), raptors scent-track
  bleeding prey from further (blood scent warning for raptor
  player). REST button / T: lie down — bleed staunches stack by
  stack, HP heals 2.2% max/s, stamina refills 3x; cover/herd
  nearby 1.5x faster. Vulnerable: no attacks, 0.7s slow rise,
  damage interrupts, predator-close warning. Wild wounded dinos
  rest to staunch/heal too. GitHub status-effect/blood addons
  evaluated (CREDITS.md); patterns implemented originally.
  debug_bleed_checks.
- v0.7.1 (2026-12-19, Cat: "The left side with joystick wants to
  work the camera sometimes instead of just the right side"):
  decisive touch zones. Root cause: joystick only claimed touches
  with x<48% AND y>35%, so a left thumb landing high — or a second
  left finger while the joystick was taken — fell through to camera
  orbit. Now left 45% is joystick-only full height (second left
  finger ignored, never orbit), right 55% is orbit-only (never
  joystick), buttons/HUD hit-tested first (bars/minimap/LOOK pill/
  version pill eat touches), role locked per finger across the
  boundary, stale touch-index re-press replaces its old role,
  canceled touches release. Desktop mouse keeps legacy zones.
  debug_touch_zone_checks + layout zone assertions.
- v0.7.0 (2026-12-19, Cat: "Use Github to optimize and polish
  everything we have so far"): no new features. Performance:
  collider spatial hash (3x3-cell lookup replaces scanning all
  ~391 trunk/rock colliders per dino per frame; equivalence to
  brute force asserted), shadow camera 260m -> 150m with 2 splits
  + capped atlases (2048/1024), MSAA 4x -> 2x, MultiMesh
  visibility ranges with fade (grass tufts 95m, ferns 135m, rocks
  240m), crown/palm-top shadow casting off (lower canopy carries
  it), far-AI tick staggering (dinos >110m think at ~15Hz with
  accumulated delta), fern regrowth staggered to 4Hz. Polish:
  HUD bars ease with pale ghost trails on loss, low-HP pulse,
  stuck-dino recovery (sidestep + retarget when wedged >1.2s).
  GitHub perf/polish tools evaluated (see CREDITS.md); patterns
  implemented originally. debug_perf_checks asserts budgets.
- v0.6.2 (2026-12-19, Cat: "Have the raptors pounce attack attach
  to the sides of larger dinosaur until either you jump off, they
  buck you off, or your stam rans out, latching onto a dinosaur
  drains stam" + "Use github"): raptor POUNCE landing on a larger
  dino (Para/Trike) now LATCHES to its flank — position locked to
  the side, facing into the body, bite DoT ticks (5.5 dps raw,
  armour applies), stamina drains 11/s (+7 per host buck attempt).
  Ends three ways: JUMP OFF (POUNCE button relabels; any attack
  button releases), host bucks you off (attempt every 1.5s, chance
  18% + 7%/s latched + trike bonus, throw + stun + small damage),
  or stamina empties (fall off exhausted, 1s stun, sprint lockout).
  Max latch ~5.8s from full stamina after the pounce cost; one
  latch totals ~22.5 dmg on a trike (260 HP — cannot solo it) but
  ~47.5 on a hatchling Para (70 HP — real danger). Compy prey is
  pinned as before. Wild raptors latch too: onto a Para/Trike
  player (shake off by mashing SPRINT/attacks — SPRINT relabels
  SHAKE!, auto-buck progress if passive, 18s latch cooldown after)
  and starving raptors onto wild trikes. Host is dragged to
  ~0.72-0.78x speed. GitHub grapple/state-machine tools evaluated
  (see CREDITS.md); attachment state machine implemented
  originally. debug_latch_checks asserts attach/offset/drain/DoT/
  jump/buck/exhausted/shake-off + balance totals.
- v0.6.1 (2026-12-19, Cat: "Increase raptors speed a Triceratops
  shouldn't be able to out ran them. Have the Triceratops go into
  defense or hostile mode when predators are close not run away" +
  "Use github for tools"): raptor cruise 7.0 -> 7.8 m/s (beats a
  trike's 7.3 sprint without sprinting), sprint 10.5 -> 12.1
  (fastest in the valley), accel 18 -> 19, stamina drain 17 -> 23
  so the burst is ~3.9s — faster but finite; adult para (11.8
  sprint, deep stamina) still escapes on endurance. Trike herd
  defence: predator within 30m (wild raptor or raptor player) ->
  herd stands, faces it, head lowered, pawing, defensive front
  (adults outer, young sheltered); adults advance inside 16m,
  gore/stomp in range, chase on a 24m leash then return; flee
  ONLY if HP < 25% or overwhelmed (>=4 predators within 35m and
  outnumbered). Herd mates join a trike player's defence; toast
  "The herd turns to face the raptors!". GitHub steering/boids/
  behaviour-tree tools evaluated (see CREDITS.md); patterns
  implemented originally. debug_defence_checks asserts speeds,
  chase sims, mode thresholds and live AI scenarios.
- v0.6.0 (2026-12-19, Cat: "Use github to optimize combat and
  animations"): GitHub candidates evaluated — LimboAI (MIT but compiled
  GDExtension, web risk), Beehave (MIT GDScript behaviour trees, heavier
  than needed), Phantom Camera (MIT, camera already hand-tuned),
  godot-state-charts (MIT, scene-node model doesn't fit data-driven
  dinos). No third-party code ships; patterns implemented originally:
  BlendSpace-style idle/walk/run blend weights with hysteresis +
  0.28s crossfades (no clip popping), attack clip rate synced to the
  strike window, hitstop micro-freeze on heavy hits, hit flash,
  pooled impact puffs, scaled camera shake, damage-direction arc,
  soft facing assist, input buffering, sprint cancel window, raptor
  spacing/circling while bite cools down. debug_combat_checks asserts
  blend weights + feel hooks; full MCP suite green.
- v0.5.6 (2026-12-19, Cat: "Use github to fix the compy model to fit the
  other 3"): GitHub searched thoroughly — no rigged compy/small-theropod
  with clear CC0/MIT/CC-BY licence exists there. Adopted Polyfork
  Compsognathus (CC BY 4.0, rigged GLB, Idle/Walk/Run, flat-shaded vertex
  colours) so all four species share one art family; procedural compy
  kept as fallback. See CREDITS.md.
- v0.5.5 (2026-12-19, Cat: "Fix the camera closer to the dinosaur
  position it at the tip of the tail a little over head height"):
  camera anchor derived from per-species body metrics in species.gd
  (body_length/head_height/tail_frac, scaled by player_scale so
  growth transitions smoothly). Distance = tail-tip offset + small
  margin (adult Para ~3.4m, Trike ~3.3m, Raptor ~2.6m, Compy ~1.2m;
  was ~9-12m), focus at 0.85x head height ahead of the dino with a
  slight shoulder offset, default pitch 0.42 -> 0.30 so the camera
  sits ~1.2-1.3x head height. Tree/rock pull-in on the
  focus->camera segment, near plane 0.05, hard floor scaled to body
  size (compy/hatchling cameras live under the old flat 1.6m floor
  but never under terrain). Orbit drag sign/sensitivity, pitch
  limits, FOV bases and sprint kick unchanged; title camera
  unchanged. debug_camera_checks asserts dist/height per
  species x stage.
- v0.5.4 (2026-12-19, Cat: "Give the compy the same build upgrade
  treatment as the other 3 species"): no verifiable CC0 rigged
  compy exists (Quaternius pack has none; alternatives paid or
  unclear-license), so the compy got a high-standard articulated
  procedural rebuild: jointed hips/knees/ankles with clawed toes,
  arms with claw hands, S-neck, snapping jaw, 5-segment striped
  tail, belly/dorsal-stripe/flank-spot patterning, eyes with
  highlights. Gait: knee-bend swing, counter-swing arms, tail
  counter-sway, head bob, breathing idle, alert head scanning,
  graze nibbling; poses for nip/pounce/screech. 63 parts; detail
  parts LOD-hidden beyond 55m for the wild flock.
- v0.5.3 (2026-12-19, Cat: "Slow the hunger and thirst drain"):
  all hunger/thirst drains scaled ~0.55x in species.gd, species
  ratios preserved. Para 0.55/0.80 -> 0.30/0.44 (full-to-empty
  ~5.6/~3.8 min), Trike 1.15/0.85 -> 0.63/0.47 (~4.8/~5.3 min),
  Compy 0.38/0.30 -> 0.21/0.17 (~3.2/~3.4 min), Raptor
  0.95/0.60 -> 0.52/0.33 (~2.9/~3.5 min). Wild dinos read the same
  table, so graze/drink/hunt cadence scales coherently; growth
  still requires eating, starvation timelines roughly double.
- v0.5.2 (2026-12-19, Cat, second ask: "Increase the button sizes"):
  decisively bigger touch cluster — BITE ~100px -> ~124px diameter,
  unique attacks ~76px -> ~96px, SPRINT/EAT ~72px -> ~88px, joystick
  base ~140px -> ~160px (knob/travel scaled too) on Cat's phone
  (915x412 landscape; portrait same physical sizes, other sizes scale
  by short edge). Cluster geometry reworked: landscape spreads
  further left/up, portrait stacks attacks up the right edge with
  SPRINT/EAT in a left column; >=12px edge gaps, no overlap/clipping/
  HUD collisions at 915x412 / 844x390 / 915x360 (browser chrome,
  slimmer stat bars there) / 412x915 / 1280x720, asserted in
  debug_layout_checks with raised minimum-size thresholds. Labels
  scaled up with the buttons, semi-transparency kept, hit circles =
  visual radius + flat 10px. Multi-touch sim + full MCP suite pass.
- v0.5.1 (2026-12-19, Cat: "Each dinosaur needs the default bite and
  then 2 attacks unique to their species with dedicated buttons"):
  3-attack kits data-driven in species.gd ("attacks" per row):
  Para BITE/KICK (any-direction rear-leg space-maker + slow)/CHARGE
  (dash headbutt, knockdown, breaks a pin); Trike BITE/GORE (horn
  thrust, bleed+limp)/STOMP (AoE shockwave, knockback + stun small
  dinos); Compy BITE/POUNCE (leap-latch, DoT while riding the
  target)/SCREECH (startles raptors into hesitating/fleeing, flock
  scatters); Raptor BITE/POUNCE (leap pin, knockdown)/SLASH
  (sickle-claw arc, bleed). Every attack: damage/range/arc/cooldown/
  stamina/knockback/effect/dash/clip/sound-hook from the table;
  global 0.5s attack lockout + stamina costs stop burst rotations.
  5-button right-thumb cluster: BITE biggest in the corner, unique
  attacks arced above/left with per-species icon+label, SPRINT+EAT
  clear with >=16px edge gaps (landscape spread, portrait two-column
  stack); per-attack cooldown pie sweeps, stamina-grey state.
  Keyboard Space/F/1 bite, Q/2 unique1, R/3 unique2. Wild AI uses
  its kit fairness-capped (unique cooldowns 1.8x, stamina spent):
  raptor pounces from mid-range (telegraphed) and slashes up close,
  trike stomps/gores in herd defence, compy screeches/leaps away.
  Effects tick on player+wild (bleed/latch DoT, stun, slow, startle).
  Verified via debug_attack_checks: every species x 3 attacks fired
  through try_attack vs a placed target (cooldown/stamina/damage/
  effect/motion/sound-hook asserted), spam+lockout+stamina gates
  refused, balance sims (adult raptor rotation kills compy ~1.15s
  if everything lands point-blank, costing 48/90 stamina; trike kit
  vs raptor 54.8 total; compy screech+pounce escape gap ~22.9m;
  para kick knockback capped 16 m/s) + layout geometry both
  orientations + multi-touch sim with unique buttons concurrent,
  full MCP suite 28/28 zero errors/warnings.
- v0.5.0 (2026-12-19, Cat: "Add a dinosaur selection screen making
  all 4 species playable"): title species cards are now the picker —
  tap a card (landscape 4-across, portrait stacked big rows), selected
  card gold-highlighted with diet/difficulty/attack from species.gd,
  preview model idles in the valley behind the cards, PLAY AS <name>
  starts, last pick persisted in settings. Player is fully
  data-driven from the species table: stats, model (Quaternius
  Para/Trike/Raptor, procedural Compy), growth-stage scale (compy
  stays tiny), HUD trait line, attack button = Kick/Gore/Nip/Bite
  with species damage (stage-scaled)/knockback/cooldown. Diet:
  herbivores eat ferns (compy small stomach, frequent); raptor cannot
  eat ferns — kills leave meat carcasses (compy 38 / trike 115 /
  raptor 55 nutrition, decay 150s, minimap dots), EAT becomes
  MEAT/HUNT, prompt + sense warning switch to prey scent. Ecosystem
  relations follow player species: wild raptors hunt para/compy
  players, avoid trike players unless starving vs a young trike,
  never hunt a raptor player (pack mates lope after you); prey flees
  a raptor player; wild trikes gore a raptor player in horn range;
  trike herd / compy flock drift after same-species players. Wild
  composition rebalances per pick, total always 32 (Para 12/15/5,
  Trike 10/15/7, Compy 12/13/7, Raptor 12/16/4 trike/compy/raptor).
  Player/wild/meat models are pooled (visibility toggles, no runtime
  GLB frees). Verified via debug_playable_checks: start as each
  species through the real path — stats/model/diet/difficulty,
  diet eat path (raptor refuses ferns, eats meat), attack cooldown
  from table, wild total 32 with per-pick counts, AI relation flags,
  balance sims (raptor player catches compy from 14m in ~10.1s;
  compy player escapes from 30m zigzagging; trike hatchling takes
  37 raptor bites to kill, 5 gores kill a raptor; para unchanged) —
  plus full MCP suite, layout geometry both orientations, zero
  errors. Headless asserts numbers, not pixels — Cat's phone verdict
  on picker feel and per-species balance.
- v0.4.2 (2026-12-19, Cat v0.4.1 dusk screenshot 18:24, raptor biting
  player by the river): river read as a wide pink/tan dirt road with
  stripe ripples, raptor solid saturated red, grass tufts neon
  triangles, dusk grade orange-brown murk. Fixes: dusk warm lerps
  gentler (sun 0.75->0.45 toward a less red target, horizon
  0.8->0.55), fog pulled cooler at dusk, cool ambient fill (sky
  contribution 1.0->0.62 at peak dusk) so greens/blues separate at
  golden hour; water keeps blue-green identity at dusk (shallow
  lerp target was pink-tan 0.35/0.30/0.28, now 0.09/0.29/0.34;
  sky-reflection tint cooled), depth gradient steepened so the
  river centre reaches deep colour, ripple normals halved and
  de-regularised (cross terms + stronger noise warp, no stripe
  bands), foam/specular softened; wet/mud band narrowed
  (height band 0.62->0.38m, river shore splat 16/8m -> 12/6.5m),
  sand colours less pink; raptor base tint desaturated/darkened
  (0.82/0.70/0.60 -> 0.60/0.57/0.52 grey-brown), trike stone
  desaturated, per-individual warm variation halved; grass tufts
  deeper/desaturated (green max 0.54 -> 0.32), non-uniform scale,
  kept off the worn path and river banks. debug_grade_checks now
  asserts dusk horizon blue retained + fog/water blue-green.
- v0.4.1 (2026-12-19, Cat screenshots: "the water needs its shores
  fixed for a smooth transition between land and water"): lake read as
  a flat pale-blue disc with a hard edge. Root cause: uniform-alpha
  cylinder radius 58m whose rim sat inside the real ~63m waterline.
  Replaced with custom polar-grid lake (96 segs, rings dense across
  the beach shelf, extending to 86m) + river ribbon following the
  analytic channel, per-vertex baked depth (water_y - height_at) in
  vertex colour driving a depth-fade shader: transparent over wet
  sand, pale turquoise shallows with sandy lakebed showing through,
  deep blue-green centre (alpha 0.93), animated noise-lace foam in
  the 0-0.30m depth band, scrolling ripple normals, capped fresnel
  sky reflection, gentle swell away from shore. No depth texture —
  GL Compatibility/web safe, and baked depth cannot drift from
  gameplay wade/drink depths. Terrain splat: sand now dominant shore
  layer (was a tint over grass), grading grass -> dry sand -> dark
  wet band (height-driven in shader, slight sheen) -> olive lakebed;
  river banks same treatment. Old static foam ring removed (shader
  foam replaces it). Perf: lake 3,072 tris + river ~864 tris, 2 draw
  calls. Verified via debug_shore_checks: baked depth max err
  0.018m (8-bit colour quantisation), modelled alpha 0.84 at 45m
  radius / 0.31 at 60m / 0 at waterline, sand 0.98 at waterline
  yielding to grass 0.73 by 95m, river bank sand 0.93, terrain
  checks + full MCP suite zero errors. Headless asserts numbers, not
  pixels — Cat's screenshot is the verdict.
- v0.4.0 (2026-12-19, Cat: "Work on the terrain using github for
  useful tools"): GitHub terrain candidates evaluated against the
  Godot 4.8 + web export + GL Compatibility gate. Terrain3D v1.1.0
  (TokisanGames, MIT) and TerraBrush (spimort, MIT) are C++
  GDExtensions whose web builds are explicitly experimental and need
  thread/template matching — rejected for the phone Pages build.
  HTerrain (Zylann, MIT) is pure GDScript and web-safe in principle,
  but editor/heightmap-data-centric; adopting it would replace the
  analytic height_at() that placement/camera/AI sample. Adopted
  instead: the pure-GDScript splat-shader approach (cf. MIT
  godot-mobile-terrain-editor), shader written for this project.
  Terrain: deterministic value-noise fbm valley floor, ridged-noise
  foothills with terracing toward the rim, profiled lake basin with
  beach shelf crossing the waterline at ~63m, leveed river channel,
  flattened spawn clearing; height_at() remains single source of
  truth. Surface: 4-layer splat (grass/dirt-path/rock/sand) in vertex
  colours by height+slope+path distance, shader blends procedural
  layer colours (patch/fine noise, rock strata) with triplanar
  detail grain so cliffs don't stretch; worn dirt path spawn->shore.
  Mesh 240x240 grid = 115,200 tris, 1 draw call (was 192 / 73,728).
  Verified via debug_terrain_checks: mesh vs height_at max err
  ~7e-6 m, splat weights sum to 1 (8-bit colour quantisation),
  shore crossing 63m, spawn h 1.35, max playable gradient 0.70,
  0% steep samples, trees 0 floating, full MCP suite zero errors.
- v0.3.7 (2026-12-19, Cat: "Fix issues found" — sky/grade pass from his
  09:53 landscape screenshot): dark teal sky + pale blob + flat dark
  ground + cyan lake + pale player + lollipop trees. Root causes were
  values, not phases (noon grade was already active at 09:53): sky top
  (0.07,0.27,0.66) -> (0.16,0.42,0.78), horizon (0.28,0.53,0.74) ->
  (0.55,0.72,0.86), sun disc tightened (sun_angle_max 24 -> 9, curve
  0.06), fog harmonised with horizon instead of lerped toward teal,
  ambient day 0.42 -> 0.62 (night 0.26 -> 0.30), sun 1.04 -> 1.15,
  grade brightness 0.94 -> 1.0 / contrast 1.12 -> 1.05 / saturation
  1.32 -> 1.16. Ground: lifted warmer palette, multi-frequency patch
  variation (lush pockets, sun-worn clearings), procedural tileable
  256px noise detail texture generated in code multiplied over vertex
  colours, grass tufts 1600 -> 2600 with per-instance colour variation.
  Water: deeper blue-green (0.015,0.20,0.32) at alpha 0.86, roughness
  0.10, shore foam ring fading into the sand. Trees: wider per-tree
  variation, shadowed lower canopy vs sunlit yellow-green crown, darker
  trunks. Dinosaurs: species base tints (Para olive-green kills the
  pale blue-grey; Trike warm stone; Raptor warm brown), pale markings
  protected from muddying. Verified via debug_grade_checks (dawn/
  morning/noon/dusk/night sky/fog/ambient/water values sane) + full
  MCP suite zero errors. Headless asserts values, not pixels — Cat's
  screenshot is the verdict.
- v0.3.6 (2026-12-19, Cat landscape screenshot: "The buttons are really
  small and hard to hit the one needed rework control scheme"): action
  cluster rework — stacked rectangles replaced by big round semi-
  transparent thumb buttons: BITE ~104px diameter in the bottom-right
  corner, SPRINT/EAT ~84px arced above-left/left with >=14px clear gaps
  between circle edges; circular hit tests (hit circle = visual +10px,
  nearest centre wins) so mis-taps can't fire a neighbour. Joystick base
  ~140px with 68px knob. HUD scaled up in landscape: stat bars 329x24
  (was 270x18) with 16px labels, minimap r58 (was ~43), clock 19px,
  trait 15px, LOOK pill 204x42 with 52px tap ends; toast moved top-centre
  between bars and minimap, clear of the cluster. Portrait gets the same
  cluster + bigger bars/minimap. Multi-touch roles, BITE cooldown pie
  sweep, pressed states, LOOK pill all kept. Layout assertions extended
  (cluster gap, minimum thumb sizes, toast clearance) at 915x412 /
  844x390 / 412x915 / 1280x720; multi-touch sim + controls/orbit/
  movement checks re-verified zero errors.
- v0.3.5 (2026-12-19, Cat: look camera "super sensitive" while walking):
  orbit sensitivity roughly halved — horizontal 0.0052 -> 0.0025 rad/px,
  vertical 0.004 -> 0.0019 rad/px (vertical slightly calmer than
  horizontal); FPS-style direction kept (drag right = look right, yaw
  delta negative: 40px drag now -0.100 rad, was -0.208). Sensitivity
  normalised by viewport short edge (412px reference, clamped) so the
  same physical thumb travel turns the same angle on any screen;
  per-event drag delta capped at 60px so touch spikes can't whip the
  camera; orbit chase damp 22 -> 16 (exp damping cannot overshoot).
  New LOOK -/+ pill (title top-right, HUD bottom-centre): Cat-tunable
  0.4x-2.0x in 0.1 steps, persisted in user://settings.cfg.
- v0.3.4 (2026-12-19, Cat: "Optimize for landscape mode"): responsive
  layout system — all HUD geometry from overlay3d.compute_layout(vp), a
  pure function of viewport size; UI scale follows the short edge so
  buttons are the same physical size in both orientations. Landscape
  first-class: compact stat bars (270x18) top-left, smaller minimap
  (r~41-46) top-right, BITE/SPRINT/EAT column flush bottom-right in
  thumb reach, joystick hint bottom-left, version pill bottom-centre,
  species cards 4-across with wrapped traits on the title screen.
  Portrait keeps the v0.3.3 arrangement (stacked cards, taller bars)
  plus a dismissible "rotate for wider view" hint (tap to dismiss,
  never shown in landscape). Camera: landscape FOV 68 (vs 62 portrait)
  + 10% further, title orbit wider/lower; portrait framing unchanged.
  Project: stretch DISABLED (viewport = real window/canvas pixels in
  both orientations; canvas_items+expand from either base would shrink
  the HUD in the other orientation), web canvas_resize_policy=2
  (Adaptive, fills browser), orientation sensor. Web cannot force
  rotation — layout adapts. Verified headless via debug_layout_checks:
  geometry asserted at 915x412 / 844x390 / 412x915 / 1280x720 (buttons
  on-screen and clear of minimap/bars/version/joystick, cards clear of
  PLAY, rotate hint portrait-only); multi-touch sim now runs at
  915x412; live landscape camera FOV 68 / dist 10.175 read back.
  Headless asserts geometry, not pixels — look/feel is Cat's verdict.
- v0.3.3 (2026-12-19, Cat: "Enhance controls responsiveness and allowing
  multiple button pressing" + "Add bite button"): TRUE MULTI-TOUCH.
  Root bug: project had emulate_mouse_from_touch AND
  emulate_touch_from_mouse on, so every finger double-fired through the
  mouse handler, whose release cleared joystick/orbit/sprint for ALL
  fingers; also any touch release set sprint_held=false. Now: emulation
  off, per-pointer role table in overlay3d.gd (joy/orbit/sprint/eat/
  bite/play/ignored, fixed at press, release removes only that finger) —
  steer + orbit + SPRINT + EAT + BITE all at once. Buttons fire on
  touch-down with instant pressed visuals, hit areas larger than visuals,
  EAT hold-to-repeat (0.45s then 0.35s), SPRINT hold with clear active
  state, button fingers sliding off keep their role. Responsiveness:
  input applied in _input same frame (sim: velocity + sprint response
  after exactly 1 frame), joystick deadzone 0.14 -> 0.08 with quicker
  low end + rolling origin at full tilt, sprint attack ramp damp
  3.2 -> 9.0 (~63% in 0.11s), camera orbit chase 14 -> 22. New BITE
  button (largest, top of right column, cooldown sweep): Para species
  damage + mass knockback (capped), attack clip, 0.65s cooldown,
  works while moving/orbiting/sprinting; EAT is eating only (kick
  overload removed). Keyboard: WASD + Shift + E eat + Space/F bite,
  mouse orbit, all simultaneous. MCP-verified via synthetic multi-touch
  injected through the real _input handlers (debug_multitouch_checks):
  concurrency, release independence, bite spam refused, orbit delta
  -0.208 while steering+sprinting, zero errors.
- v0.3.2 (2026-12-19, Cat: "Give each species unique stats making them
  completely different, strengths, weaknesses, speed, hunger and thirst
  drain"): data-driven species table (scripts/species.gd, single source
  of truth) wired through ALL movement/AI/combat/metabolism — no leftover
  per-species magic numbers. Para: balanced runner, keen senses (hearing
  warning HUD), deep stamina, strong swimmer, weak kick (EAT button kicks
  a close raptor), thirsts fast. Trike: 260 HP, 55% armour, 22-dmg horn
  gore — herd defence actually gores raptors in range; slow, huge
  appetite. Compy: fastest accel/turn, fragile, tiny stomach, alert at
  night. Raptor: 10.5 m/s burst, 11-dmg bite, smell tracking, night
  boldness, but ~5s endurance and always hungry. Wild dinos carry
  hunger/thirst/stamina: herbivores graze to refill, seek the shore when
  thirsty; hungry raptors range further and hunt longer, fed ones stop.
  Title screen shows species cards (+/− traits); HUD trait line + sense
  warning. Balance sims (debug_species_checks, real table numbers):
  raptor catches a straight-running hatchling from 18m in ~11.9s but not
  from 30m; adult para always escapes; compy caught 3/15 trials; trike
  gore 19.8/hit drives a raptor off in 4. MCP-verified zero errors.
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

## Species stats (v0.3.2, scripts/species.gd)
| Stat | Parasaurolophus (you) | Triceratops | Compsognathus | Utahraptor |
|---|---|---|---|---|
| Role | Balanced runner | Armoured herd tank | Tiny zigzag snack | Burst night hunter |
| Top speed / sprint | 7.6 / ×1.55 (11.8) | 5.4 / ×1.35 (7.3) | 6.2 / ×1.45 (9.0) | 7.8 / ×1.55 (12.1) |
| Accel / turn (low→high) | 15 / 6.0→2.7 | 8 / 2.6→1.4 | 22 / 9.0→5.0 | 19 / 7.0→3.2 |
| Stamina pool / drain | 120 / 14 | 160 / 20 | 70 / 10 | 90 / 23 (~3.9s burst) |
| Wade / swim | 0.85 / 0.55 | 0.65 / 0.30 | 0.75 / 0.40 | 0.70 / 0.35 |
| HP / damage / armour | 100 / 6 kick / 5% | 260 / 22 gore / 55% | 35 / 1 / 0% | 90 / 11 bite / 10% |
| Mass | 2500 kg | 6000 kg | 3 kg | 70 kg |
| Hunger cap / drain | 100 / 0.55 | 180 / 1.15 | 40 / 0.38 | 90 / 0.95 |
| Thirst cap / drain | 100 / 0.80 | 150 / 0.85 | 35 / 0.30 | 70 / 0.60 |
| Sight / smell / hearing | 70 / 40 / 55 | 45 / 25 / 35 | 40 / 30 / 60 | 48 / 85 / 50 |
| Aggression / boldness / night | 0.10 / 0.40 / 0.70 | 0.35 / 0.80 / 0.35 | 0.05 / 0.15 / 1.15 | 0.90 / 0.85 / 1.35 |

Player speed/HP scale by growth stage (speed ×0.68/0.84/1.0/1.12,
HP ×0.70/0.85/1.0/1.15): a hatchling sprints 8.0 m/s, an adult 11.8 —
growth + endurance is how you outlast a raptor's 12.1 m/s burst.
Triceratops never outrun raptors (7.3 sprint vs 7.8 cruise): the
herd stands and fights instead (defence/hostile mode, v0.6.1).

## Attack kits (v0.5.1, species.gd "attacks")
| Species | BITE (default) | Unique 1 | Unique 2 |
|---|---|---|---|
| Parasaurolophus | 6 dmg, 0.65s cd, 5 stam | KICK 9 dmg any-direction, 11 m/s knockback + slow, 2.4s/14 | CHARGE dash 12 dmg, knockdown, 5s/24 |
| Triceratops | 14 dmg, 1.1s cd, 8 stam | GORE 26 dmg + bleed/limp, 3.2s/22 | STOMP AoE 12 dmg, knockback + stun small, 6s/30 |
| Compsognathus | 1 dmg, 0.45s cd, 3 stam | POUNCE leap-latch 4 + 1.4/s DoT, 4s/16 | SCREECH startle predators 1.8s, 9s/20 |
| Utahraptor | 11 dmg, 0.9s cd, 7 stam | POUNCE leap pin 18 dmg, knockdown, 6s/26 | SLASH 8 dmg + 2.5/s bleed, 3s/15 |

Damage is adult base (player stage-scaled 0.75-1.15x, armour applies).
Global 0.5s lockout between any two attacks; uniques are situational
(space / AoE / escape / DoT), not a strictly-better rotation. Wild
dinos use their kits with 1.8x unique cooldowns.

## Controls (multi-touch: everything at once)
- Left thumb: floating joystick (move, camera-relative)
- Right thumb drag: orbit camera (drag right = look right); LOOK -/+
  pill (title + HUD) tunes sensitivity 0.4x-2.0x, saved between sessions
- Big round 5-button cluster under the right thumb: BITE (biggest,
  corner), the two species-unique attacks arced above/left (icon +
  label, cooldown sweep, grey when stamina is short), SPRINT (hold),
  EAT / DRINK / MEAT (tap or hold to repeat) — all usable while
  steering and orbiting; releasing one finger never cancels others
- Desktop: WASD/arrows + Shift sprint + E eat/drink + Space/F/1 bite +
  Q/2 unique1 + R/3 unique2 + mouse drag orbit, simultaneously
- Landscape recommended (wider view, thumb-reach action cluster);
  portrait fully supported with a dismissible rotate hint

## Architecture
- `scripts/species.gd` — species stat table (single source of truth)
- `scripts/main3d.gd` — world generation (procedural heightmap valley, lake, river,
  instanced jungle), player, wild AI state machines, day/night, camera
- `scripts/dino_model.gd` — rigged GLB models (Quaternius CC0 Para/Trike/
  Raptor + Polyfork CC BY Compy, assets/dinos/*.glb) + animation wiring
- `scripts/dino_factory.gd` — original procedural dinosaur models from primitives
  (fallback for all species) with code gait animation
- `scripts/overlay3d.gd` — HUD, minimap, touch joystick/buttons, title screen
- `scenes/main.tscn` — minimal root; everything else built in code
- `verify_mcp.mjs` — repeatable MCP verification (validate, run headless, live-state asserts)
- `legacy2d/` — the 2D M1 source, preserved. Also tagged `m1-2d` in git history.

Renderer: GL Compatibility (web-safe), responsive landscape/portrait (stretch disabled,
viewport = device pixels; layout by aspect), MSAA 2x, 0.85 render scale.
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
