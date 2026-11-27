# Visual Pipeline Lock

**Status:** Production baseline selected; in-engine validation still required.
**Engine policy:** Godot 4.x, with 4.7 as the current development baseline. Re-test on 4.8 when stable.
**Primary art pack:** Mekai Medieval Town Kit — Free Sampler (83 of 831 pieces), stored in `assets/MedievalTownKit/`.

## Grid and texture layout

- Projection: 2:1 isometric diamond.
- Ground footprint: **96 × 48 px** per logical cell.
- Important distinction: the kit's Godot atlas uses **96 × 96 px texture regions**. The ground diamond occupies the lower portion of that source cell, with its ground anchor at approximately (48, 72); the TileSet metadata uses a texture origin offset of (0, 24).
- Do not assume the atlas region dimensions are the same as the logical ground footprint.
- Use TileSet/TileMapLayer coordinates as the authority for placement. Actors and props may extend beyond one cell but must have a documented foot/contact anchor.
- Keep nearest-neighbor filtering and avoid mipmap blur or fractional-pixel shimmer.
- Use the kit's supplied Godot TileSet and character SpriteFrames as the first reference, rather than recreating equivalent atlas metadata by hand.

## Character scale

- Use the included kit character SpriteFrames as the initial scale reference. The goblin frame resources use 112 × 88 frame regions and eight facing directions.
- Do not force the player/NPC art into a generic 48–64 px canvas. The character's actual frame dimensions, visible silhouette, and foot anchor are what matter.
- Verify feet-to-ground alignment in the settlement scene before choosing the final player sprite.
- Keep collision close to the feet/base footprint, not the full transparent frame.

## Sorting and occlusion

Use explicit visual bands:
1. Ground and ground decals.
2. World objects and actors that participate in depth sorting.
3. Foreground/overhang occluders (canopies, roof edges, tree crowns, archways).
4. Non-world effects and UI.

- Sort actors by feet/ground-contact Y, not texture top-left or visual center.
- Use the TileSet's Y-sort origins and Z Index deliberately.
- Sort a multi-cell building from its ground footprint, not its roof peak.
- Split foreground roof/foliage into an occlusion layer when one sprite cannot sort correctly as a single object.
- Never rely on import order or scene-tree order to resolve depth.

## Camera and input

- Orthographic 2D Camera2D; no perspective scaling or rotation in the initial slice.
- Camera follows the player with pixel-aware positioning and restrained smoothing.
- Keep movement/interaction in world or grid coordinates; convert screen-space pointer positions through the camera before selecting tiles/entities.
- Validate camera movement at intended window size and integer zoom levels.

## Art direction

**Frontier dark fantasy:** weathered timber, rough stone, dry earth, smoke-dark interiors, muted cloth, iron, worn leather, and restrained supernatural accents.

- Palette: dusty ochres, umbers, charcoal, cold greys, faded greens, muted reds.
- Reserve saturated colour for gameplay signals, faction identity, danger, and magic.
- Keep silhouettes readable; atmosphere should come from composition, weather, fog, and contrast rather than blur.
- Avoid mixing packs with different projection, pixel density, outline weight, palette, or shadow direction.

## Current asset state

The Free Sampler is committed at `assets/MedievalTownKit/`, including:
- `LICENSE.txt` with commercial/non-commercial game-use permission, no royalties, no credit requirement, and restrictions against standalone redistribution/resale and ML training.
- Godot TileSet resource and floor/building/night-building/prop atlases.
- Terrain/path metadata, including custom walkability tags.
- Goblin character sprite sheets and SpriteFrames for idle, walk, run, jump, attack, hurt, and death.
- Navigation and torch-light helper scripts.

Repository inspection found that the imported Godot resources originally referenced paths such as `res://medieval_town_kit/...` and `res://assets/goblin_brawler/...`, while the files actually live under `res://assets/MedievalTownKit/...`. Those TileSet and SpriteFrames references have been adjusted to the repository layout. The optional torch-light texture is not present in this Free Sampler copy; the helper now warns instead of blindly loading a missing file.

The sampler includes the complete 47-tile cobbled-path autotile, six ground tiles, one timber house (with mirrored and unlit variants), one goblin hut, street props, chest and barricade states, pickups, and the Goblin Brawler character. It does not include the full kit's additional buildings, interiors, castle, market, water, vehicles, traps, 39 effects, playable demo, sample maps, or expanded character roster. The full kit is a possible future purchase, not a current project dependency. The vendor describes the sampler as sharing the full kit's atlas, Godot TileSet, and Tiled tileset conventions.\n\nThese are path repairs, not a claim that the sampler has passed a Godot editor/runtime test. Preserve the vendor license and keep the local path changes documented.

## Acceptance test

Open the project in Godot 4.7 and validate:
1. The TileSet loads all four atlas textures without missing-resource errors.
2. Floor, building, night-building, and prop atlas cells render correctly.
3. The ground diamond aligns on the 96 × 48 logical grid despite 96 × 96 source regions.
4. Goblin SpriteFrames load every referenced sheet and play the expected animations.
5. Actor feet sort correctly behind/in front of tall props and building corners.
6. Roof/tree crowns can occlude actors without hiding interaction anchors.
7. Pixel edges remain crisp while the camera moves.

Do not import more large packs until this acceptance test passes.
