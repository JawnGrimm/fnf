# First playable vertical slice

## Goal

Prove the complete F&F experience in a small, polished, replayable slice before expanding the world or implementing every rule subsystem.

## Player-facing scope

1. **Frontier settlement:** one compact isometric location with a few enterable/interactable spaces.
2. **NPC interaction:** several named NPCs, branching dialogue, and at least one consequential choice.
3. **Party:** inspect the player character and a small party; show attributes, skills, conditions, and equipment.
4. **Inventory:** acquire, inspect, equip, and use a small set of representative items.
5. **Tactical encounter:** one complete encounter that exercises initiative, zones, movement, attacks, defense, damage, and aftermath.
6. **Wilderness leg:** a short journey with at least one travel task and a meaningful supply/rest decision.
7. **Persistence:** save, quit/reload, and verify the world and party state are restored.

## Current progress (2026-11-27)

- **Visual standard documented:** 96 × 48 px, 2:1 isometric source grid; foot-origin sorting; nearest-neighbor; muted frontier dark-fantasy direction. See VISUAL_PIPELINE.md.
- **Engine policy:** Godot 4.x, with Godot 4.7 as the current development baseline (Standard/GDScript). Re-test before adopting Godot 4.8 stable.
- **Settlement visual prototype integrated:** the scene uses the Mekai Free Sampler TileSet for grass, dirt, cobbled road, two buildings, and street props. The Goblin Brawler SpriteFrames drive the player character's eight-direction idle/walk animations.
- **Settlement interaction prototype:** WASD/arrow movement, a follow camera, three named residents with Gridwright 64 × 64 pixel-art sprites, eight-direction idle/walk animations, proximity interaction, branching Dialogue Manager conversations authored in `data/dialogue/`, and hand-authored collision footprints for buildings, props, and residents. Villagers now follow a repeating four-phase daily schedule (morning/day/evening/night), walk between routine locations, avoid the player and other residents, and turn toward the player nearby. A lightweight trust score is tracked for Mara, Jory, and Ansel; dialogue choices can raise it, and Mara reveals a personal fear once trust is high enough. Dialogue pauses player movement and resident schedules while a conversation is active.
- **Investigation/horror prototype:** while *The Tracks Beyond the Palisade* is active, the player can examine the cold well, the silent pine, and the abandoned cart. Clues are recorded in the journal; the cart investigation exposes the Frontier Wolf encounter. Finding all three clues changes the cart reveal to frame the threat as something unnatural. The encounter uses the existing F&F initiative/action/attack/push/armor pipeline rather than a separate horror-combat ruleset.
- **Inventory first pass integrated:** the selected Oen44 Universal Inventory System is registered through its existing autoloads and now powers a 20-slot persistent player pack, cursor-held items, stack splitting, hover tooltips, a starter coin stack, and usable healing draughts. Press **I** to open/close the pack; right-click a usable item. The settlement prototype has a temporary 6/10 health value so the healing interaction is observable. This is an integration milestone, not final character/rulebook inventory logic; The Oen44 equipment panel now exposes head, chest, legs, feet, weapon, shield, neck, and ring slots. Starter test gear can be moved from the pack into matching slots and right-clicked back out. Equipment bonuses, encumbrance, loot sources, and campaign-wide persistence are still pending.
- **Known presentation gaps:** NPCs currently use idle animations only; their walk/work animations are not yet connected to autonomous behavior. Actors are not yet consistently depth-sorted with individual props/buildings; collision footprints are still hand-authored in the prototype script. These are acceptable prototype limitations, not final architecture.
- **Not yet verified in Godot:** the new inventory scene and item-use path have not yet been run in the local editor. The local developer should verify the I toggle, slot interactions, quantity split, tooltip, right-click healing, and save/reload before expanding the system.
- **Asset/addon review documented:** see ADDON_EVALUATION.md. The Mekai Free Sampler is vendored under assets/MedievalTownKit; the Gridwright Villagers Free Sample is under assets/Gridwright Isometric Fantasy Villagers - Free Sample; Dialogue Manager and the Oen44 inventory framework are integrated; Quest System remains a candidate and Pandora is deferred.
- **Rules source located:** the v0.2 rulebook is in docs/Faith and Frontier_The Mythic Americas Rulebook v 0_2.txt. See RULEBOOK_IMPLEMENTATION_MAP.md for an initial mechanics extraction and unresolved interactions. Do not code the conflicting damage/push models until those are clarified.

## Definition of done

- A new player can start, understand the immediate objective, complete the slice, and reach a clear outcome.
- Dialogue, inventory, combat, and exploration all operate on the same underlying character/world state.
- The same seeded test scenario produces reproducible simulation results.
- Rules outcomes are presented clearly in the UI and are traceable to simulation results.
- Save/load survives a restart and rejects or migrates unsupported save versions safely.
- All third-party assets and addons used in the slice have recorded license and attribution details.

## Non-goals for the first slice

- A huge open world, procedural campaign, multiplayer, voice acting, full crafting economy, or complete bestiary.
- Implementing every spell, class, origin, item, or encounter.
- Building custom dialogue, inventory, quest, or editor frameworks before evaluating existing Godot solutions.

## Suggested milestone order

- M0: Godot project opens cleanly; art scale, isometric projection, input, and asset import conventions are proven.
- M1: settlement scene, camera, navigation, interactables, and dialogue.
- M2: party data, character sheet, inventory, and equipment.
- M3: dice/character rules integrated with one tactical encounter.
- M4: wilderness travel and survival choices.
- M5: save/load, test pass, and slice polish.

## Immediate next actions

1. Open the project in Godot 4.7 and resolve any parse/import/runtime errors, starting with the repaired Mekai resource paths. Specifically verify NPC walk-frame imports, schedule transitions, obstacle avoidance, clue interaction, and Dialogue Manager condition/function parsing.
2. Run the visual acceptance test using the Mekai Free Sampler already in assets/MedievalTownKit.
3. Verify the Oen44 inventory and equipment loop in Godot: I toggle, move starter gear into matching slots, swap/unequip, stack splitting, tooltips, right-click healing, and save/reload.
4. Resolve the open rules questions in RULEBOOK_IMPLEMENTATION_MAP.md, then implement and test the dice/character core from the v0.2 source.
