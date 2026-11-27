# Visual Pipeline Lock

**Status:** Proposed production baseline, 27 November 2026  
**Decision:** 96×48 px isometric ground grid, 2:1 diamond projection.

This project is targeting a readable, pixel-art isometric CRPG. The pipeline is deliberately anchored to the Mekai Games Medieval Town Kit because it is a substantial Godot 4 pack authored on a 96×48 grid, with matching character scale, TileSet metadata, collision, terrain, and Y-sort origins. The free sample is sufficient for a technical fit test; do not purchase or import the full pack until the prototype validates the pipeline.

## Grid and pixel scale

- Ground tile: **96×48 source pixels** (2:1 diamond).
- Projection: 2:1 isometric; keep all map authoring on the same diamond grid.
- Texture filtering: nearest-neighbour; no smoothing or mipmaps for pixel art.
- Render scale: integer scaling where practical. Do not resize individual source sprites to make mismatched packs fit.
- TileMap/TileSet coordinates are authoritative for ground placement. Props and actors may extend beyond one tile, but must retain a documented ground anchor.
- Character scale: use the selected environment pack's matching character scale as the reference. Do not independently scale character sprites; verify feet-to-ground alignment in the settlement test scene before locking character sheets.

## Sorting and occlusion

Use a small number of explicit visual bands:

1. Ground and ground decals.
2. World objects and actors that participate in depth sorting.
3. Foreground/overhang occluders (canopies, roof edges, tree crowns, archways).
4. Non-world effects and UI.

For depth-sorted objects:

- Sort by the actor/object **feet or ground-contact point**, not the top-left of the texture or the visual centre.
- Use a dedicated ground-anchor marker/offset on every actor and tall prop.
- A multi-tile building sorts from its footprint anchor; its roof artwork must not move its logical depth.
- Split foreground roof/foliage pieces into an occlusion layer when one sprite cannot sort correctly as a single object.
- Never rely on import order or scene-tree order to resolve depth.

## Camera and input

- Orthographic 2D camera; no perspective scaling.
- Camera follows the player with pixel snapping enabled where supported by the chosen Godot version and rendering path.
- Keep movement and interaction in world/grid coordinates; convert screen-space mouse positions through the camera before selecting tiles or entities.
- Test camera movement at the target window size and integer zoom levels before adding large maps.

## Art direction

**Frontier dark fantasy:** weathered timber, rough stone, dry earth, smoke-dark interiors, muted cloth, iron, worn leather, and restrained supernatural accents. Keep the world legible before making it ornate.

- Palette: dusty ochres, umbers, charcoal, cold greys, faded greens, muted reds; reserve saturated colour for readable gameplay signals and magic.
- Lighting: subdued and directional; atmosphere comes from composition, weather, fog, and contrast rather than blur.
- Characters: readable silhouettes, clear facing, grounded feet, and restrained animation.
- UI: classic CRPG framing, compact typography, strong hierarchy, high-contrast text panels; do not force world-art palettes onto functional UI.
- Avoid mixing packs with different projection, pixel density, outline weight, palette, or shadow direction.

## Acceptance test before bulk import

Create a disposable test map containing a ground diamond, one building, one tree, one tall prop, one player sprite, and one NPC. Confirm:

- All ground edges align on the 96×48 grid.
- Feet/ground anchors sort correctly when actors pass behind and in front of props.
- Building roofs and tree crowns can occlude actors without hiding their interaction anchors.
- No filtering blur or fractional-pixel shimmer occurs during camera movement.
- The same scale remains readable at the intended game window size.

Only after this test passes should we import a large environment or character pack.
