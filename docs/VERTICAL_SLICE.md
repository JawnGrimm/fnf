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
