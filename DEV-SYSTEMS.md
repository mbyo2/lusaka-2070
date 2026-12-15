# Menu/settings + GTA6-lesson systems + physics/dev breakdowns
Menu (Esc/M, pause): Main, Story, Map, Missions, Character, Inventory, Businesses,
Settings (graphics/audio/controls/accessibility/gameplay sliders, persisted),
Save/Load, Credits. GTA6-lesson systems: relationships (Naledi/Grace/Mutinta/Mumba),
heat/wanted+police, reactive traffic braking/ped flee/routines, weather grip,
vehicle terrain traction (road vs grass, rain), discovery (neon districts, posters),
density over scale (proximity traffic respawn, pooled clutter).
Physics: AABB-grounded tyres, velocity caps, collision layers/masks, safe margins,
floor snap, body roll, surface traction, distance-scaled AI (far NPCs update 1/3),
anti-fallthrough respawn guards, stress test stacked crates + 24m/s car.
Dev: object pooling clutter, dynamic spawn proximity, shadow culling by quality,
interior-mapping fake lit rooms w/ silhouettes, contact blob shadows, connected
systems (weather→grip/audio, wanted→siren/police, rep→relationships), sightline
posters/neon affordances, minimal UI toggle (H).
