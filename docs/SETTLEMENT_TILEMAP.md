# Settlement TileMap Milestone

The settlement prototype now uses the Medieval Town Kit Free Sampler's Godot TileSet for its ground instead of drawing placeholder diamonds in GDScript.

## Current implementation

- Scene: `scenes/settlement.tscn`
- TileMapLayer: `Ground`
- TileSet: `assets/MedievalTownKit/godot/medieval_town_kit/medieval_town_tileset.tres`
- Floor atlas source ID: `0`
- Ground cell size: `96×48` isometric
- Grass tile atlas coordinate: `(1, 0)`
- Dirt tile atlas coordinate: `(0, 0)`
- Cobblestone terrain: terrain set `0`, terrain `1`

The prototype fills a 21×21 test area, adds deterministic dirt variation, and connects a three-cell-wide cobbled road along the settlement's central isometric axis. The terrain metadata in the supplied TileSet chooses the cobble edge and corner variants.

## Coordinate convention

The player/NPC prototype continues to use logical grid coordinates. Their screen-space anchor remains:

```
screen_x = (grid_x - grid_y) * 48
screen_y = (grid_x + grid_y) * 24
```

This is intended to align actor feet with the sampler's 96×48 isometric cells. Confirm the alignment in Godot before adding large buildings or changing actor scale.

## Validation still required

Open the project in Godot 4.7 and run the settlement from the main menu. Check:

1. Grass and cobblestone render at the same logical scale.
2. The road autotiles without gaps or incorrect edge pieces.
3. The player and NPC feet align with tile centers.
4. Camera follow and dialogue still work.

This is a first TileMap integration checkpoint, not yet a complete collision or building-placement pass. The existing placeholder building and actors remain temporary.
