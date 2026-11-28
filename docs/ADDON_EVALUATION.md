# Addon and Asset Evaluation Register

**Evaluated:** 27 November 2026
**Engine policy:** Godot 4.x; current development baseline Godot 4.7 (Standard/GDScript, Compatibility renderer).
**Status:** The Mekai art kit, Dialogue Manager v4.2.0, and Oen44 Universal Inventory System are in the repository. Dialogue Manager and the first inventory loop are connected to the settlement prototype.

## Engine policy

Do not pin the project to a single 4.x patch. Develop against Godot 4.7 now; when 4.8 is officially stable, run import, runtime, and regression tests before adopting it. Do not target a 4.8 beta for production. Keep the Standard GDScript build and Compatibility renderer unless a measured requirement changes that decision.

## Already present: Mekai Medieval Town Kit

- Repository path: `assets/MedievalTownKit/`
- Publisher/source: https://mekai-games.itch.io/medieval-town-kit
- Edition: **Free Sampler — 83 of 831 pieces (about 10%)**, not the full kit. Includes the complete 47-tile cobbled-path autotile, six ground tiles, one timber house with mirrored/unlit variants, one goblin hut, street props, chest and barricade states, pickups, Goblin Brawler, the Godot TileSet/Tiled tileset conventions, terrain/custom-data metadata, and helper scripts. It does not include the full kit's 790+ additional pieces, 37 buildings, interiors, castle, market, water, vehicles, traps, 39 effects, demo, or sample maps.
- Logical ground footprint: 96 × 48 px. Godot atlas source regions are 96 × 96 px, with a ground anchor around (48, 72). Do not confuse atlas region size with logical tile footprint.
- Character frames: goblin SpriteFrames use 112 × 88 px regions and eight directions.
- License: included `LICENSE.txt` permits commercial and non-commercial game use without royalties; credit is appreciated but not required. It prohibits reselling/re-uploading/sharing/redistributing the assets as a standalone pack or inside another asset pack/template/source bundle, claiming authorship, NFTs/blockchain use, and ML model training/fine-tuning/evaluation. Retain the license.
- Repository integration issue found: the original TileSet and goblin SpriteFrames referenced paths outside their actual `assets/MedievalTownKit/` location. Those resource paths have been adjusted to the current repo layout. The optional torch-light texture is absent from this repository copy; the helper now checks for it and warns instead of loading a missing path.
- Verdict: **Primary world-art source.** Use what is already present. Validate resource imports and sorting in Godot before expanding the settlement. Do not add another environment pack yet.

## Already present: Gridwright Isometric Fantasy Villagers — Free Sample

- Repository path: `assets/Gridwright Isometric Fantasy Villagers - Free Sample/`
- Publisher/source: https://gridwright.store/library/isometric-fantasy-villagers-pixel-art-npcs-8-directions
- Edition: **Free Sample — 3 of 18 villagers**: Farmer, Town guard, and Innkeeper. Includes eight-direction idle (4 frames), walk (8 frames), and profession animation (6 frames) for each, at 1x/2x/3x, plus sprite sheets, per-character JSON metadata, and shadow art.
- Integration: settlement NPCs use the 1x individual idle PNG frames at 64 × 64 px, eight directions, 6 fps. Metadata foot anchor is (32, 46); the AnimatedSprite2D offset aligns that anchor with the NPC's logical ground position. Mara uses Innkeeper, Old Jory uses Town guard, and Sister Ansel uses Farmer. Residents turn toward the player using the matching directional idle.
- License: commercial and personal use and modification permitted; credit required as **“Art by Gridwright”** with a link to https://gridwrightstudio.itch.io. Do not resell, redistribute, or repackage the assets; no AI training or NFTs. Retain `LICENSE.txt`.
- Attribution must appear in the game's credits or store page before release.
- Verdict: **Approved for settlement NPC prototype.** Verify import, sprite scale, anchor, and facing in Godot before treating the character scale as final.

## Candidate Godot addons

### Dialogue Manager — Nathan Hoad
- Repository path: `addons/dialogue_manager/`; imported release: **v4.2.0**; enabled in `project.godot`.
- Initial integration: three branching NPC conversations in `data/dialogue/`; settlement interaction starts the appropriate resource and pauses player movement while the balloon is active. Runtime/parser validation remains pending in the local Godot editor.
- Source: https://github.com/nathanhoad/godot_dialogue_manager
- Store: https://store.godotengine.org/asset/nathanhoad/dialogue-manager/
- Purpose: branching dialogue authoring/runtime, conditions and mutations, translations, syntax checking, test scene and debugger.
- License: MIT; verify exact release license at import.
- Current v4 line targets Godot 4.6+; store listing reports v4.1.0 and marks it unstable.
- Verdict: **Integrated for the settlement prototype.** Next validate parser/runtime behavior, then add conditions and mutations only through explicit F&F state APIs. F&F remains owner of state and rule checks.

### GodotGAS — YulRun.Dev
- Repository path: `addons/GodotGAS/`; imported release: **v1.1.0**; enabled in `project.godot`.
- Purpose: Unreal-style Gameplay Ability System architecture for attributes, gameplay effects, abilities, tags, and effect lifetimes.
- Integration: the player already owns an `AbilitySystemComponent`; `FNFAbilityBridge` synchronizes Health, Resolve, and effective attributes with authoritative `FNFCharacterState`. The first combat slice keeps initiative and Slow/Fast action budgets in the F&F simulation layer and leaves GAS responsible for future timed effects, cooldowns, and reusable ability execution.
- Verdict: **Keep and use.** Do not move F&F dice, initiative, or action-economy rules into the addon. Verify the exact bundled license and API compatibility during the next runtime validation pass.

### LimboAI — LimboAI contributors
- Repository path: `addons/limboai/`; bundled but **not enabled** in `project.godot`.
- Purpose: behavior trees and hierarchical state machines for modular enemy AI. The bundled README describes the 1.8.x line as supporting Godot 4.6+ (the project baseline is Godot 4.7).
- First combat slice: the wolf currently uses a small deterministic policy (move with Fast Actions; attack with a Slow Action). No behavior tree is needed for one enemy with two tactical choices.
- Verdict: **Defer activation.** Adopt it when enemies need authored tactical states, sensing, squad behavior, or more complex priorities. Keep the combat encounter/action-budget model independent of the AI addon.

### Quest System — Shomy
- Source: https://github.com/ShomyKohai/quest-system
- Store: https://store.godotengine.org/asset/shomy/quest-system/
- Purpose: resource-based quests, objectives, typed API, localization, serialization and tests.
- License: MIT.
- Current v2.x targets Godot 4.4+; listing marks current release unstable.
- Verdict: **Trial after Dialogue Manager.** Verify objectives progress from F&F events and persist using stable IDs, not brittle resource paths.

### Universal Inventory System — Oen44
- Repository: https://github.com/Oen44/Godot-Inventory
- Store: https://store.godotengine.org/asset/includespark/universal-inventory-system/
- Purpose: reusable inventory, equipment, itemization, affixes, tooltips, and vendor trading.
- License: MIT.
- Integration: package scripts/scenes live in the project root; `InventorySystem`, `AffixPool`, and `ItemTooltip` are autoloaded in the documented order. The settlement now uses the framework for a 20-slot player inventory, stack handling, tooltips, quantity splitting, item-use callbacks, and an eight-slot equipment panel. Starter knife, vest, and cap resources exercise equip/unequip and slot swapping. F&F-owned item resources live in `data/items/`.
- Known gaps: equipment effects and rulebook-specific carrying limits are not yet connected to F&F character data; the upstream framework serializes item instances but needs a stable-ID/versioned campaign save adapter before production.
- Verdict: **Integrated for the first playable inventory loop.** Keep the framework as the UI/item container layer; F&F remains authoritative for character stats, equipment effects, encumbrance, and campaign persistence.

### Pandora — bitbrain
- Source: https://github.com/bitbrain/pandora
- Purpose: RPG content authoring for items, inventories, spells, mobs, quests and NPCs.
- License: MIT per Asset Store listing; verify exact repository license and bundled content.
- Current listing reports Godot 4.7 minimum and alpha/unstable status.
- Verdict: **Defer.** Compare its schema with F&F custom Resources; avoid creating competing canonical content databases.

## Integration order

1. Validate the Mekai Free Sampler already in the repo: TileSet resources, atlas references, SpriteFrames, feet anchors, collisions and Y-sort.
2. Validate the imported Dialogue Manager integration in the settlement and expand it through F&F-owned state APIs.
3. Trial Quest System with event-driven objectives and save/load.
4. Validate inventory/equipment UI and combat wear, keeping F&F rules and stable IDs outside the addon.
5. Keep GodotGAS as the effects/abilities layer; trial LimboAI only when enemy behavior warrants it.
6. Revisit Pandora only if our content authoring workflow needs it.

## Import gate

Before adding another addon, pin an exact release/commit, preserve its license and third-party notices, run its demo under the current Godot 4.7 baseline, and write a minimal F&F adapter/test. Do not import multiple overlapping systems at once.
