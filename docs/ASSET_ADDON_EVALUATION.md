# Asset and Addon Evaluation

**Evaluated:** 27 November 2026  
**Project baseline recommendation:** Godot 4.7.2 stable, standard GDScript build, Compatibility renderer. Godot 4.8 is still beta at this evaluation date; do not build production dependencies against it.

This is a shortlist, not an approval to vendor everything. Addons should be tested in an isolated project/branch and wrapped behind F&F interfaces. Keep vendor code and third-party licenses intact.

## Visual assets

| Candidate | Fit | License / compatibility evidence | Decision |
|---|---|---|---|
| [Mekai Games Medieval Town Kit](https://mekai-games.itch.io/medieval-town-kit) | 2:1 isometric, 96×48 grid, Godot 4 TileSet, terrain/buildings/interiors/props, collision/custom data/Y-sort origins, matching-scale characters in the larger edition. Tested by publisher in Godot 4.5. | Commercial and non-commercial game use permitted, no royalties; no raw-pack resale/redistribution. Attribution appreciated, not required. Read the included LICENSE.txt for exact terms. | **Primary art-pipeline candidate.** Start with the free sample and validate grid/sorting. Consider full kit only after the test map passes. |
| [Kenney Roguelike/RPG Pack](https://kenney.nl/assets/roguelike-rpg-pack) | 16×16 tiles, 3/4 view, broad terrain/town/interior/furniture/UI coverage. Not the same 96×48 2:1 grid or density as the selected primary pipeline. | CC0 according to the pack's published license. | **Do not mix into the isometric world.** Useful only for prototyping UI/icons or as a separate visual direction, subject to review of the exact source files. |

## Godot addons

| Addon | Current compatibility and license evidence | F&F value / gaps | Decision |
|---|---|---|---|
| [Dialogue Manager](https://store.godotengine.org/asset/nathanhoad/dialogue-manager/) | v4.1.0; Godot 4.6+; MIT; stateless branching dialogue, editor, translation, syntax checking, test scene and debugger. | Strong fit for authored NPC dialogue. Stateless design keeps F&F world state and rule checks authoritative. Integrate via an adapter that exposes F&F facts/commands rather than letting dialogue own game state. | **First addon to trial** in settlement prototype. |
| [Pandora](https://github.com/bitbrain/pandora) | Asset Store listing says Godot 4.7 minimum, MIT, alpha/unstable; data editor for items, spells, abilities, characters, monsters and loot. | Potentially useful content database, but overlaps with F&F's own typed Resources and may impose a schema we later regret. Alpha status raises risk. | **Defer.** Prototype its data model separately; do not make it a runtime dependency yet. |
| [Godot Inventory System](https://github.com/CodingQuests/godot-inventory-system) | v1.0.0; Godot 4.7.2 tested; MIT code. Demo item icons are Kenney Tiny Dungeon CC0. Asset Store listing marks it unstable. | Useful slot/stack/drag/drop UI and dictionary save data. Equipment stats are display-only (no equip logic); no stack splitting; saves refer to item Resource paths, so moving/renaming files breaks saves. | **Trial after dialogue.** Keep F&F item/equipment rules outside the addon and add stable-ID serialization before production use. |
| [Quest System](https://store.godotengine.org/asset/shomy/quest-system/) | v2.0.2; Godot 4.4+; MIT; listing marks it unstable. v1.x branch is for Godot 4.0–4.3. Resource-based quests, typed API, localization, serialization, unit tests, designed to work with dialogue addons. | Likely useful for objective/journal tracking. Need to verify objective conditions, event hooks, persistence and whether quest state can be driven by F&F world events. | **Trial after dialogue.** Do not duplicate F&F campaign logic inside quest resources. |

## Version decision

The initial scaffold advertised Godot 4.3. That is now too old for the current Dialogue Manager release, and 4.3 is end-of-life. Godot 4.7.2 is the current stable release found in the official archive; it is the common practical baseline for the inventory candidate and Pandora listing. Keep the standard GDScript build and Compatibility renderer.

Do not upgrade to Godot 4.8 beta for this project yet.

## Integration order

1. Dialogue Manager: test authoring, branching, variables/conditions, localization, and state ownership in a tiny settlement conversation.
2. Inventory System: test item stacking, drag/drop, save/restore, and replacement of resource-path persistence with stable F&F IDs.
3. Quest System: test objective progress from F&F events and save/load round-trip.
4. Pandora: evaluate only if custom Resources become painful; compare its schema against the F&F content model first.

## Import gate

Before any addon is copied into `addons/`, record the exact release/commit, preserve its license, run its demo under Godot 4.7.2, and add a minimal integration test. Do not import all four at once. No third-party addon or art pack has been imported by this evaluation.
