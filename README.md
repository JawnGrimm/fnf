# Faith & Frontier

A dark-fantasy frontier-survival CRPG built with **Godot 4**.

The target is a text-rich, party-based, isometric pixel-art RPG: substantial exploration and dialogue, tactical encounters, consequential survival systems, and a strong sense of place.

## Project principles

1. **The tabletop rules are the authority.** The digital game implements the approved F&F rules; it does not silently redesign them.
2. **Reuse before rebuilding.** Prefer proven Godot addons, asset packs, editor tooling, and reusable systems when their quality, compatibility, and licenses fit.
3. **Rules are separate from presentation.** Simulation code should not depend on scenes, UI nodes, or rendering.
4. **Build playable slices.** Integrate narrative, exploration, party systems, combat, and saving early rather than polishing isolated subsystems.
5. **Make content data-driven.** Characters, items, encounters, locations, and dialogue should be authored as resources or structured data wherever practical.

## Getting started

- Install a current **Godot 4.x Standard** editor (GDScript; no .NET requirement at this stage).
- Import this repository folder in Godot.
- The project now includes an early procedural settlement prototype. It has not yet been launched or validated in the Godot editor.

## Current direction

- Engine policy: Godot 4.x; current development baseline Godot 4.7 / GDScript
- Presentation: pixel-art isometric
- Experience: classic text-heavy party CRPG
- Initial milestone: one small frontier settlement, interactive NPC dialogue, party/character inspection, inventory, a tactical encounter with real-time exploration and turn-based combat, a short wilderness leg, and save/load.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Vertical slice](docs/VERTICAL_SLICE.md)
- [Asset and addon policy](docs/ASSET_POLICY.md)
- [Visual pipeline standard](docs/VISUAL_PIPELINE.md)
- [Addon evaluation register](docs/ADDON_EVALUATION.md)
- [Rulebook implementation map](docs/RULEBOOK_IMPLEMENTATION_MAP.md)
- [Damage, Conditions, and Recovery Ruling](docs/DAMAGE_AND_RECOVERY_RULING.md)
- [Tactical Combat Implementation](docs/COMBAT_IMPLEMENTATION.md)

## Repository status

The repository includes an early procedural settlement prototype, the Mekai Medieval Town Kit Free Sampler (83 of 831 pieces) under assets/MedievalTownKit, and Gridwright's Isometric Fantasy Villagers Free Sample (3 of 18 characters) under assets/Gridwright Isometric Fantasy Villagers - Free Sample. Gridwright attribution is required in the shipped game's credits or store page. The rulebook source is in docs/; see the rulebook implementation map for mechanics and unresolved interactions. The project has not yet been validated in the Godot editor/runtime.

## License

No license has been selected yet. Until one is added, do not assume this repository is licensed for reuse or redistribution.
