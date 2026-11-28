# Tactical Combat Implementation — First Playable Slice

**Rules authority:** Faith & Frontier Core Rules v0.2  
**Implementation:** `FNFCombatEncounter`, `FNFDicePool`, and the settlement prototype  
**Status:** Implemented on a feature branch; requires Godot 4.7 runtime validation.

## Addon review and responsibilities

- **GodotGAS v1.1.0** is enabled in `project.godot`. The player already has an `AbilitySystemComponent` and `FNFAbilityBridge`; F&F character state remains authoritative for Health, Resolve, and attributes. GAS is a good home for timed effects, tags, cooldowns, and reusable abilities. It does not provide F&F initiative or action-budget rules, so `FNFCombatEncounter` owns those.
- **LimboAI** is bundled in `addons/limboai`, but is not enabled in `project.godot`. It offers behavior trees and hierarchical state machines and targets current Godot 4.x releases. It is a sensible future choice for richer enemy decision-making, but unnecessary for the first wolf's deterministic turn policy.
- **Dialogue Manager** remains responsible for dialogue, not combat state.
- **Universal Inventory System** remains the item/equipment container. F&F's `Item` instances now track current weapon gear bonus and armor rating so combat wear persists with the item. `FNFEquipmentModel` exposes the weapon's gear dice and current armor rating.
- **Quest System** remains event/progression infrastructure; the wolf's defeat still advances the existing quest stage.

## Rules implemented

- Exploration remains real-time. A nearby hostile or an explicit attack on a nearby target starts an encounter.
- Each participant receives a unique initiative value from 1–10. Initiative is drawn once and stays in order for the encounter; the lowest value acts first.
- Combatants receive two actions each round: one Slow plus one Fast, or two Fast. Budgets refresh when the round advances.
- Out-of-turn blocking spends a Fast Action from the defender's current round budget.
- Close-combat attacks use the Melee skill. One or more sixes hit; damage is weapon base damage plus one for each extra success.
- The player may push the just-rolled attack once. The push rerolls all non-1 dice and leaves 1s locked. The player then chooses the matching Condition; the push costs are applied through `FNFDicePool`, including Health/Resolve damage, attribute trauma, WP generation, gear wear, and one Doom Point.
- A player may choose Resilient Mind when their Origin is Colonist.
- Physical attacks roll armor dice equal to current armor rating; each success reduces damage. If damage penetrates, armor-die banes degrade equipped armor. Each penetrating damage point prompts the player to choose a physical Condition.
- Two or more attack successes trigger the critical-injury signal. Health/condition break thresholds are evaluated by `FNFCharacterState`.
- When one side is incapacitated or defeated, the encounter ends and real-time exploration resumes.

## Digital movement adapter

The settlement prototype currently has a continuous isometric logical grid, not authored F&F zone resources. For this first slice, one adjacent logical grid step represents one neighboring combat zone, and Engaged range is approximated as a grid distance of 1.25 or less. Each step costs a Fast Action. This is a presentation adapter for the existing map, not a change to the tabletop zone rules. Replace it with authored zone/border data when the settlement map is converted to explicit F&F zones.

The wolf becomes hostile when the player enters a 4.5-grid-unit aggro radius. That radius is encounter content/AI behavior, not a rulebook range category.

## Current slice limitations

The first playable loop is melee-focused. These rulebook systems remain separate follow-up work rather than being silently approximated:

- Ranged attacks, ammunition, aiming, reloading, thrown weapons, and line of sight
- Retreat checks and un-blockable free attacks on failed retreats
- Cluttered/Cramped zone traits, blocked borders, cover, and combined cover + armor
- Prone, crawling, grappling, diving blows, disarming, tripping, and pushing opponents
- Initiative exchange, surprise selection, Fast Reflexes, and grouped NPC initiatives
- Critical injury table selection and recovery workflow
- NPC armor/weapon durability and gear repair
- Player-facing WP spending before the initial roll (the dice engine already supports it; the current HUD does not expose the selector yet)

The NPC wolf's AI chooses movement/attack actions deterministically. LimboAI should be introduced when enemy behavior needs authored trees or multiple tactical states.

## Local validation

Run these from the repository root in Godot 4.7:

```sh
godot --headless --path . --script res://tests/test_fnf_combat_encounter.gd
godot --headless --path . --script res://tests/test_fnf_dice_pool.gd
godot --headless --path . --script res://tests/test_equipment_durability.gd
```

Then launch the main scene and approach the Frontier Wolf. Verify initiative, turn lock, action expenditure, movement, melee, block, push consequence prompts, armor wear, and return to real-time after the encounter. Runtime validation has not yet been performed in this environment.
