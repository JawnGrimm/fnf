# Asset and addon policy

## Default stance: buy/build less

Faith & Frontier should aggressively reuse high-quality premade assets and mature Godot addons. Custom work should focus on F&F-specific rules, narrative, world content, and the glue needed to make selected tools work together.

Before implementing a common feature from scratch, search the Godot Asset Library, trusted GitHub projects, and reputable asset stores.

## Evaluation checklist

For every asset pack or addon, record:

- Name, publisher/maintainer, source URL, version, and date evaluated.
- Godot version tested and any dependencies.
- License and exact permissions: commercial use, modification, attribution, redistribution, and source-file restrictions.
- Pixel dimensions, tile dimensions, isometric projection, sorting/origin conventions, palette, and animation style (for art).
- Maintenance activity, issue history, documentation, and integration cost (for addons).
- What it replaces, what must be adapted, and whether it can be removed without rewriting game logic.

Do not import assets with unclear licensing into the production project. Do not redistribute raw asset packs in this repository unless their license explicitly permits it.

## Art direction constraints

- Pixel-art isometric environment and character presentation.
- Establish one world tile/grid convention and consistent sprite scale before building maps.
- Check projection and tile ratios carefully; assets that look individually attractive can still be incompatible.
- Prefer coherent packs for terrain, buildings, interiors, props, characters, portraits, and effects.
- Keep source assets and license files when permitted; otherwise document the original source and import only what the license allows.

## Addon strategy

Evaluate existing solutions before custom-building:

- Dialogue and branching narrative.
- Inventory/equipment UI and item data.
- Quest/journal tracking.
- Save/load helpers and editor tooling.
- Isometric navigation, tile workflows, and animation helpers.

An addon is a candidate, not an automatic dependency. Test it in a disposable branch/project first. Wrap it behind F&F interfaces when practical, pin the chosen version/commit, document setup, and avoid modifying vendor code unless necessary.

## Asset catalog

Maintain a project asset register (to be added as assets are selected) with one entry per pack/addon and links to license evidence. Keep third-party material grouped by source and avoid mixing vendor files with original F&F content.
