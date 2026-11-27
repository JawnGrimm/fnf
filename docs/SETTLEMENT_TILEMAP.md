# Settlement TileMap Milestone

The settlement prototype uses the Medieval Town Kit Free Sampler's Godot TileSet for its ground.

## Current implementation

- Scene: `scenes/settlement.tscn`
- TileMapLayers: `Ground` and `Buildings`
- TileSet: `assets/MedievalTownKit/godot/medieval_town_kit/medieval_town_tileset.tres`
- Floor atlas source ID: `0`
- Ground cell size: `96×48` isometric
- Atlas coordinates verified from the sampler resource:
  - Cobble base tile: `(0, 0)`
  - Dirt: `(1, 0)`
  - Grass: `(2, 0)`
- Cobblestone terrain: terrain set `0`, terrain `1`

The prototype fills a 21×21 test area, adds sparse dirt variation, and connects a two-cell-wide cobbled road along one isometric grid axis at rows 13–14. The road is kept clear of the inn footprint. The supplied terrain metadata chooses the cobble edge and corner variants.

The placeholder polygon inn has been replaced with the sampler timber house: buildings atlas source ID `1`, atlas cell `(6, 0)`, custom piece `bld_house2`, footprint metadata `2`. It is placed at logical cell `(7, 6)` on the `Buildings` TileMapLayer. A goblin hut (`bld_goblin_hut2`, source `1`, atlas cell `(0, 0)`) now sits at `(14, 5)` with its own movement-blocking footprint.

A `Props` TileMapLayer now places sampler props from atlas source `3`: barrels, crate, signpost, lamp post, torch post, barricade, well, and pine tree. Actor rendering is still a placeholder pass drawn above the tile layers; full per-actor/prop/building Y-sorting and individual prop collision are follow-up work.

## Coordinate convention

The player/NPC prototype continues to use logical grid coordinates. Their screen-space anchor remains:

```
screen_x = (grid_x - grid_y) * 48
screen_y = (grid_x + grid_y) * 24
```

This is intended to align actor feet with the sampler's 96×48 isometric cells. Confirm the alignment in Godot before adding large buildings or changing actor scale.

## Validation still required

Open the project in Godot 4.7 and run the settlement from the main menu. Check:

1. The ground is predominantly grass, with only sparse dirt patches.
2. The cobbled road is continuous, two cells wide, and no longer crosses the inn.
3. The player and NPC feet align with tile centers.
4. Camera follow and dialogue still work.

This is the first real building-asset integration, not yet a complete collision or building-placement pass. The player and NPCs remain temporary drawn placeholders.


## Character animation integration

The settlement player now uses the sampler's Goblin Brawler classic SpriteFrames resource at `assets/MedievalTownKit/characters/goblin_brawler/godot/goblin_brawler_classic.tres`. The AnimatedSprite2D uses the supplied 112×88 frame art, centered pivot/offset convention (`offset = (0, -28)`), nearest filtering, and the resource's eight compass directions. Movement selects the matching `walk_<direction>` animation; stopping selects `idle_<direction>` while preserving facing. The goblin is a temporary playable art/animation stand-in, not a final protagonist decision. NPCs remain debug placeholders for now; shared actor Y-sorting and their sprite conversion are subsequent work.


## Prop collision

The settlement prototype now checks movement against hand-authored logical-grid footprints for the sampler barrels, crate, signpost, lamp post, torch post, well, pine tree, and barricade. Round props use tuned radial blockers; the barricade uses a rectangular footprint. Building footprints remain unchanged. These are prototype movement blockers rather than physics bodies, keeping the current grid-based movement model simple while allowing collision sizes to be tuned independently of the art.
