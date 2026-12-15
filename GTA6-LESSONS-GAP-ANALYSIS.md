# Lusaka 2070 vs GTA VI lessons — gap analysis (15 Dec 2026)

Reviewed: our 10-minute playthrough (installation → character select → menus →
missions) against the GTA VI developer lessons the CEO supplied: connected
systems, relationship/heat gameplay, reactive simulation, vehicle handling by
type/terrain, density over scale, discovery without hand-holding, interior
mapping, pooling/streaming, visual storytelling, believable (not perfect)
physics, polish over feature bloat.

## Gaps seen in the playthrough → fixes shipped in v6
| Gap in video | GTA VI lesson | v6 fix |
|---|---|---|
| Giant bright-blue solar slabs dominating streets | Material definition, polish | Dark translucent glass panels on posts, 30% smaller |
| Empty grass blocks, sparse sidewalks | Density over scale | Crosswalks/stop lines at all 25 intersections, bus stops with signage, bollards, bins, 2nd market row + vendor umbrellas, 46 procedural trees actually spawning (was `range(0)`), rooftop tanks/AC/antennas |
| Relationships were fake numbers derived from reputation | Relationship gameplay, not cutscenes | Real bond state (Naledi/Grace/Mutinta/Mumba): talk +2, EXPOSE +Naledi/+Mumba, hush money −bonds, evidence +Naledi, phone reports bonds, Mumba testifies at bond ≥30, saved/loaded |
| Wanted stars only; no heat profile | Crime/heat depth | Heat 0–100: EXPOSE/crash/drift raise it, community trust cools it, police speed scales with heat + difficulty, HUD + Character page show it |
| Traffic constant speed, no brake lights | Reactive simulation, affordances | Per-vehicle top-speed profiles, soft accel/hard brake weight, brake lights flare when braking, rain slows traffic, crosswalk yield when hero crosses on foot |
| One handling feel | Vehicle handling by terrain/type | Handbrake drift (Shift), steer-load body roll, accel squat/brake dive, suspension bob, existing rain/grass traction kept, speedometer km/h in HUD |
| Weather = particles + grip only | Environmental reactivity | Wet asphalt darkens/shines, neon puddles appear in rain, NPCs hurry in rain, fog/rain density + headlights already wired |
| Flat lit window strips | Interior mapping | 28 fake rooms: lit / dark / curtained / TV-flicker with occupant silhouettes |
| Everything marked, nothing to find | Discovery without hand-holding | 6 unmarked evidence drives hidden by environmental storytelling posters; K350 + bond on find; Map page counts found, never locations |
| No minimap; HUD text wall | Minimal UI, sightlines | Pooled-dot minimap (hero/objective/traffic/police), slimmer HUD, speed only in car |
| Settings sliders cluttered every menu page | Polish over bloat | Sliders render only on SETTINGS page; Map page now draws a real grid (@ you, ★ objective) |
| Posters: 1 | Environment as visual storytelling | 7 story posters (MEDICINE IS NOT FOR SALE, QUEUE KILLED PHIRI, …) + bus-stop signage |

Already present and kept: pooling clutter, proximity traffic respawn,
distance-scaled AI, shadow culling by quality, LOD fade, anti-clip/anti-launch
guards, velocity caps, day/night + headlights/streetlights, EXPOSE vs hush
money, businesses/economy, radio/phone, save/load + settings persistence.

## Honest remaining gaps (not feasible in this pass, no fake claim)
- No strand hair / subsurface scattering / wet-dry material transitions beyond
  wet-asphalt + puddles; characters are MakeHuman low-detail, animation stiff.
- Cars are static CC0 meshes: no wheel rig, suspension travel is faked bob,
  no interiors, damage is health/smoke not deformation.
- One avenue grid district, not a city: no interiors to enter, no wildlife,
  no traffic signals yet, no voiced cutscenes.
- Capture here is software renderer (llvmpipe); Forward+ SDFGI/SSAO/SSR on a
  real GPU will look materially better.
- Content is a 1–2h slice; 72h is a designed roadmap (ROADMAP-72H.md), not built.

Next leaps in order: districts + enterable clinic/market interiors, traffic
signals + minibus routes, wheel rigs, voiced story beats, GPU capture/trailer.
