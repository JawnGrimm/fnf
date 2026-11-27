# Architecture

## North star

**Rulebook is authority → simulation implements rules → presentation communicates outcomes.**

Keep the simulation deterministic where possible and independent of Godot scene nodes. UI and scenes request actions, receive structured results/events, and render those results. They must not contain hidden rule logic.

## Proposed layers

### 1. Simulation core

Plain GDScript classes/resources with minimal engine coupling.

- Dice: dice pools, pushes, banes, Willpower, artifact dice, and Doom Points.
- Character: attributes, skills, derived values, conditions, injuries, origins, and classes.
- Combat: initiative, actions, zones, movement, line of sight, weapons, armor, and cover.
- Magic: disciplines, costs, overcasting, and mishaps.
- Exploration: travel turns, tasks, supplies, weather, rest, and survival.
- Supporting services: event/message definitions, seeded random source, rules configuration, and validation.

Do not implement disputed or unverified tabletop rules as facts. Record questions and resolve them against the current rulebook.

### 2. World and content

Data-driven definitions for locations, NPCs, factions, dialogue, items, equipment, spells, encounters, and events. Prefer custom Resources and editor-friendly authoring. Keep authored content out of hard-coded UI scripts.

### 3. Presentation

Godot scenes and Control nodes for the isometric world, dialogue, party sheets, inventory, journal, tactical combat, maps, and menus. Presentation subscribes to simulation events and submits player intent.

### 4. Persistence

Versioned save data with explicit serialization. Save stable IDs and game state, not live Node references. Include migration strategy before save formats become widespread.

## Proposed folder responsibilities

- `scripts/core/`: shared types, IDs, event contracts, seeded RNG.
- `scripts/simulation/`: rules systems, independent of presentation.
- `scripts/world/`: world state and navigation-facing coordination.
- `scripts/presentation/`: UI and scene controllers.
- `scripts/persistence/`: save/load and migrations.
- `data/`: authored Resource definitions and content.
- `scenes/`: reusable and game-facing scenes.
- `addons/`: third-party addons, kept isolated and documented.
- `assets/`: imported art, audio, fonts, and source/license notes.
- `tests/`: rule and integration tests.

## Engineering rules

- Use typed GDScript and explicit return types for core logic.
- Prefer composition and Resources over deep inheritance.
- Inject a seeded random source into mechanics that roll dice.
- Return structured results; avoid UI-facing strings inside rules code.
- Emit events for state changes; do not make systems reach into unrelated scenes.
- Add unit tests for rules edge cases and integration tests for complete player actions.
- Keep third-party addons behind small adapters where practical, so they can be replaced.
- Avoid premature abstraction: add systems when the vertical slice needs them.

## Initial system sequence

1. Project and asset pipeline.
2. Data model and dice/character foundations.
3. Dialogue + settlement exploration using an existing dialogue addon if it fits.
4. Inventory/party UI using an existing addon or kit if it fits.
5. One encounter using the F&F combat rules.
6. Wilderness travel, supplies, rest, and persistence.
