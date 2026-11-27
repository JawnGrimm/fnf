# Addon Evaluation Register

**Evaluated:** 2026-11-27
**Project engine target:** Godot 4.7.2 stable (Standard/GDScript)
**Status:** Research shortlist only. No third-party addon has been imported or runtime-tested in F&F.

## Decision rules

- Prefer MIT or similarly permissive code licenses, but review the exact license file and any bundled third-party assets.
- Pin a release/tag or commit; do not track a moving branch in production.
- Evaluate addons in a disposable project/branch first.
- Keep F&F simulation and stable IDs authoritative. Addons provide editors, UI, or replaceable infrastructure; they must not define F&F rules.
- Do not add two systems that both claim ownership of the same content model without an explicit integration plan.
- Asset Store pages may mark a release unstable. Treat that as a reason for extra testing, not proof that it is unusable.

## Engine baseline

Godot 4.7.2 stable is the current project target. The repository's project feature declaration already targets Godot 4.7. The official archive lists 4.7.2 as stable (released 2026-08-18); 4.8 is still beta as of this evaluation date.

## Candidates

### Dialogue Manager — Nathan Hoad

- Source: https://github.com/nathanhoad/godot_dialogue_manager
- Store: https://store.godotengine.org/asset/nathanhoad/dialogue-manager/
- Purpose: branching dialogue authoring/runtime, conditions and mutations, translations, syntax checking, test scene, dialogue debugger.
- License: MIT (verify the exact downloaded release's LICENSE when importing).
- Compatibility: current v4 line targets Godot 4.6+; older releases are available for 4.4/4.5 and 4.3.
- Current store listing reports v4.1.0, minimum Godot 4.6, and marks the release unstable.
- Verdict: **First dialogue addon to prototype.** Its stateless runtime fits the architecture principle that F&F game state remains authoritative. Test quest flags, NPC dispositions, conditional dialogue, and conversation save/resume behavior.

### Pandora — bitbrain

- Source: https://github.com/bitbrain/pandora
- Store: https://store.godotengine.org/asset/bitbrain/pandora/
- Purpose: RPG data authoring and prototype/instance model for items, inventories, spells, mobs, quests, and NPCs.
- License: MIT per current Asset Store listing; inspect the exact repository LICENSE and bundled content before import.
- Compatibility: current Asset Store release v1.0-alpha10 lists Godot 4.7 minimum and is marked unstable.
- Verdict: **Evaluate cautiously; do not make it the canonical F&F database yet.** Compare its entity/instance model with custom Godot Resources and stable F&F IDs. Potential overlap with Quest System and inventory data needs resolution.

### Godot Inventory System — CodingQuests

- Source: https://github.com/CodingQuests/godot-inventory-system
- Store: https://store.godotengine.org/asset/codingquests/inventory-system/
- Purpose: slot inventory, stacking, drag/drop, tooltips, item use, and save data; model and UI are separated.
- License: MIT for code. Bundled Tiny Dungeon icons are CC0; retain third-party notices/license files if the assets are copied.
- Compatibility: current store listing says Godot 4.7.2 minimum, tested on Godot 4.7.2 Windows, and marks release unstable.
- Known limits: equipment stats are displayed but equipment behavior must be connected by the game; splitting stacks is not built in; saves refer to item Resource paths, so moving/renaming item files breaks saves without migration.
- Verdict: **Prototype for UI only.** F&F equipment, encumbrance, stack rules, and save IDs must live behind F&F-owned interfaces. Do not adopt Resource paths as permanent save identifiers.

### Quest System — Shomy

- Source: https://github.com/ShomyKohai/quest-system
- Store: https://store.godotengine.org/asset/shomy/quest-system/
- Purpose: resource-based quests, modular singleton, typed API, localization, serialization/deserialization, GDUnit4 tests.
- License: MIT.
- Compatibility: v2.0.2 targets Godot 4.4+; v1.7.1 is available for Godot 4.0–4.3. Current store listing marks v2.0.2 unstable.
- Verdict: **Prototype alongside Dialogue Manager.** Verify objective updates from F&F events, persistence, and whether quest state can be serialized using stable IDs independent of Resource paths.

## Candidate asset pack

### Mekai Medieval Town Kit — Mekai Games

- Source: https://mekai-games.itch.io/medieval-town-kit
- Purpose: isometric terrain, buildings, interiors, props, effects, and optional characters.
- Grid: publisher documents 96 × 48, 2:1 isometric, and 32 px per metre.
- Godot support: Godot 4 TileSet, collision polygons, custom data, terrains, animated tiles, and Y-sort origins; publisher reports testing in Godot 4.5.
- License: commercial and non-commercial game use without royalties; no credit required. No resale or redistribution of the pack, and no ML training use. Keep its supplied license with the local asset copy.
- Verdict: **First visual compatibility test.** Start with the free sample. Buy/import the full pack only after the settlement test scene passes in Godot 4.7.2.

## Integration order

1. Confirm the 96 × 48 visual test scene using the Mekai free sample.
2. Prototype Dialogue Manager in isolation.
3. Prototype Quest System with event-driven objectives and save/load.
4. Prototype the inventory UI; write an adapter for F&F-owned item/equipment state.
5. Evaluate Pandora only after comparing it against the content model selected for items, NPCs, spells, and quests.
6. Pin versions/commits, record license files, and only then copy selected addons into addons/.

## Not yet evaluated

- Frodigefrodo Everything Bundle: broad art catalog; projection, scale, license terms, and pack-by-pack compatibility still need verification.
- Kenney Roguelike/RPG Pack: useful CC0 utility art, but its visual style/projection must be tested before mixing with the isometric world.
- Wyvernbox and other inventory frameworks: not needed until the CodingQuests prototype has been evaluated.
