# Lusaka 2070 (pa Lusaka) — revenge open-street game

Original Godot 4.8 (latest stable, 10 Dec 2026) open-street prototype inspired by Lusaka (Cairo Road avenue, market stalls, warm palette). **Not GTA, no GTA/Rockstar assets, name, map or characters.** GTA-scale realism (hundreds of artists, photogrammetry city, mocap, licensed cars/music) is impossible solo with free assets; this slice proves the playable core to build toward it.

## Play
- Open `project/project.godot` in Godot 4.8 (latest stable, 10 Dec 2026)+, Run.
- WASD move/drive, Shift run/drift, E enter/exit car, Space jump/brake, F repair car, G paint, mouse-drag camera.
- 8 revenge missions + endless AI jobs, day/night, weather, traffic, pedestrians, market, police/heat, businesses, save/load.

## Proof
- `proof/screenshot-03.png`, `proof/demo.mp4` (scripted walk→drive capture on software renderer).

## Roadmap to "real"
1. Replace procedural buildings with CC0 modular kit (Quaternius/Kenney/Poly Haven) + facade textures, LOD/streaming chunks.
2. Rigged character (Mixamo animations, licence-checked) + vehicle models (CC0), traffic AI lanes, police/wanted-lite (non-violent courier reputation instead — advertiser-safe).
3. Missions/story Lusaka districts, minibus/taxi jobs, day/night, weather, minimap, save, touch controls.
4. Multiplayer only after retention proof.

## Photoreal + AI upgrade (15 Dec 2026)
- Poly Haven CC0 models/HDRI/PBR (see ASSET-LICENCES.md), HDRI sky/reflections, clearcoat car paint, brick facades, denser props.
- AI NPCs (T to talk), endless AI/procedural missions, traffic/pedestrian behaviour, backend proxy design + offline fallback: see AI-DESIGN.md. No key in client.
- Proof: proof/screenshot-photoreal-v2.png, proof/demo-v2.mp4, proof/compare-before-after.png

## Photoreal v3 (15 Dec 2026)
- Rigged MakeHuman/Ara characters (hero + 4 NPC cast, Walk/Run/Idle/Wave), Mint CC0 realistic vehicles (player sedan + 8 traffic: hatchback/SUV/pickup/minivan/taxi/van) and 12 Mint buildings lining hero avenue, 2K PBR + AO, SDFGI + SSAO + SSIL + SSR + ACES, visibility-range LOD fading (characters 70–80m, cars 130m, buildings 160m), ETC2/ASTC VRAM compression on import.
- Proof: proof/screenshot-photoreal-v3.png, proof/demo-v3.mp4, proof/compare-v2-v3.png
- Monetization/distribution: MONETIZATION-DISTRIBUTION-PLAN.md
- Honest gap: Mint cars/buildings are AI-generated generic CC0 (static, no interiors/wheel rig), characters ~40–76k tris at low detail, one avenue grid, software-renderer capture (real GPU Forward+ will look better: SDFGI/SSR full). Not GTA-scale.

## Lusaka 2070 v6 — GTA VI lessons pass (15 Dec 2026)
Gap analysis vs GTA VI developer lessons + fixes shipped: GTA6-LESSONS-GAP-ANALYSIS.md
- Density: crosswalks, bus stops, bollards, market umbrellas, rooftop life; solar canopies fixed (dark glass, not blue slabs).
- Systems talk: real relationships (Naledi/Grace/Mutinta/Mumba bonds), heat 0–100 feeding police, EXPOSE vs hush-money consequences.
- Reactive world: brake lights + crosswalk yield + per-vehicle speed profiles, wet asphalt/puddles/NPC hurry in rain, interior-mapping rooms with TV flicker, 6 unmarked evidence drives to discover.
- Driving: handbrake drift (Shift in car), body roll/squat, speedometer; minimap; settings sliders only on Settings page; Map grid.
- Story: Chileshe of Matero avenges Mr Phiri — every corrupt name pays (court/assets/elections). 8 missions, 10 chapters/72h designed (ROADMAP-72H.md), current slice 1–2h honest.
Play: Godot 4.8, open project/project.godot, F5. See PLAY-INSTRUCTIONS.md. Licences: ASSET-LICENCES.md (CC0/original only, no GTA assets).

## Lusaka 2070 v7 — audit bug-fix pass (15 Dec 2026)
- Suspension: bob now oscillates around the grounded base (was `+=` every physics frame — unbounded model drift); traffic cars bob too.
- Jump: real gravity arc with coyote time + input buffering (was a 1-frame hop, velocity reset every frame). Scripted test jump peaks at 1.43m and lands on the road.
- Car/player Y: ground plane top aligned to road surface (y=0.05); capsule/collision bottoms at origin; car vertical velocity separated from speed (was `-2 × speed` slam). Resting car/player y=0.050/0.051.
- Collisions: 277 static colliders — Mint buildings grounded (centred origins were half-buried) + AABB colliders, covered cars, barriers, benches, planters, crates, barrels, lamps, trees, bollards, bins, solar posts, EV chargers, maglev pillars, facades. Traffic/police on layer 8 so the player car actually hits them; crash damage only on horizontal impacts with cooldown (floor contact is not a crash).
- Rooftops: tanks/AC/antennas at each procedural building's real roof height (was fixed y — floating/buried). Windows on all four faces, lit/curtained/dark mix, below roofline; interior-mapping rooms now sit on the real Mint facades (were floating in mid-air).
- Paint (G, K300) visibly tints the car through 8 named colours; Repair (F) actually repairs, priced by Repair stat, half price with your own workshop.
- Character stats applied: Driving → accel/top speed, Charisma → mission rep/followers + talk bond, Repair → repair discount.
- Save completeness: character/stats, paint, weather, radio, choice/bust state, player/car position+heading, camera, and exactly which evidence drives were taken (no refarming on load).
- Settings sync: sliders reflect persisted values; every setting applied on load (was quality+volume only), HUD visibility restored.
- Rename: project/export presets/docs now Lusaka 2070 (Web itch.io, Linux, Windows Desktop presets; export templates + store accounts still CEO-only).
- Proof: `PHYSICS_TEST PASS … car_y=0.050 player_y=0.051 jump_max_y=1.430 susp_drift=0.0000 colliders=277 mint_faces=12`, `STRESS_TEST PASS`, proof/screenshot-v7-day.png.
