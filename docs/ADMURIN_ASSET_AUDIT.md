# Admurin Freebies Asset Audit

**Repository inventory:** 21 ZIP archives are present under `Admurin's Freebies/`. The following packs have also been extracted into source folders: Bosses—Badger, Enemy Galore I, Enemy Single Winter Canines, Icons, Monster Packs 21, 40, 82, 83, Free, and Free Character. The other listed archives remain ZIPs at the time of this audit.
**Inspection basis:** repository tree, extracted file names, character-pack ReadMe, and direct visual inspection of representative GIFs/PNG sheets. This is an asset compatibility review, not a Godot import/runtime test.

## Best candidates for F&F's current isometric frontier

| Pack | What is actually present / observed | Fit | Recommendation |
|---|---|---|---|
| `Monster_Pack_Free/` | Rabbit and horned rabbit previews show four cardinal views (front, back, left, right). Updated sheets are present for idle/move, plus horned-rabbit attack. | Strong | Best first enemy integration test. Four directions are not eight; map the cardinal directions and mirror left/right only if the artwork and facing equipment remain correct. |
| `Monster_Pack_21/` | Piggy, pig, and boar previews show four cardinal views. Updated sheets include idle/move for all three and a boar attack sheet. Old-version sheets are also included. | Strong | Good frontier wildlife. Use the Updated folders, not Old Versions. |
| `Monster_Pack_40/` | Skeleton and witch-doctor previews show four cardinal views. Idle/move sheets for both; witch doctor also has a skill sheet. | Strong | Good undead/human-hostile candidates. Confirm attack timing and frame layout from sheets before authoring SpriteFrames. |
| `Monster_Pack_Free_Character/` | Extracted layered character sheets for idle, move, attack, and death, with separate equipment layers (beard, boots, chestplate, gloves, hair, hat, leggings, swords). Preview shows four cardinal views. ReadMe points to a future character creator, not a bundled creator tool. | Strong candidate | Could support a player/NPC customization prototype, but it's not a drop-in replacement for our current eight-direction goblin. We must assemble and animate layers deliberately. |
| `Monster_Pack_82/` | Extracted snowman pack, including preview and sprite assets. | Conditional | Save for winter region/supernatural encounter. |
| `Monster_Pack_83/` | Extracted reindeer/character pack, including previews and sprite assets. | Conditional | Reindeer could suit a northern biome; inspect exact sheets before use. |
| `Icons/` | Extracted 32x32 icon atlas and category sheets: armory, botany, emoticons, fishing, general, Halloween, insects, miscellaneous, potions, skills, steampunk. | Very strong for UI | Excellent candidate for inventory item icons, skill icons, and status symbols. Need slice atlas regions into individual resources and check visual consistency. |

## Useful, but not direct drop-ins

| Pack | What is present / observed | Caveat |
|---|---|---|
| `Enemy_Galore_I/` | Extracted Bat, Canines, Crab, Golem, Pebble, Rat, Skull, and Slime folders with many animation sheets and effects. The canine full-sheet preview is side-on. | Platformer/sidescroller art, not isometric top-down. Keep for a separate side-view presentation or future conversion, not the settlement's current actor pipeline. |
| `Enemy_Single_Winter_Canines/` | Extracted canine spritesheets for four variants. | Side-view/sidescroller presentation; not a direct replacement for the current isometric wolf. |
| `Bosses_Badger/` | Extracted badger idle, move, attacks, hurt, and ability sheets. | Side-view boss presentation; don't place in the isometric settlement as-is. |
| `Bosses_Dino_Rex.zip`, `Bosses_Dino_Tri.zip`, `Bosses_Frogger.zip`, `Bosses_Gollux.zip`, `Bosses_Pengu.zip` | Still archived. | Inspect after extraction; do not assume projection compatibility from pack names. |
| `Animated Chests.zip` | Still archived. | Inspect perspective and frame layout before use as isometric loot containers. |
| `PixelHorse_V1.0.zip` | Still archived. | Verify projection/directions before considering a mount. |
| `Parallax_Backgrounds.zip` | Still archived. | Likely best considered for illustrated scenes or a separate presentation layer, not the isometric tilemap. |
| `Tileset Scroller - Summer.zip` | Still archived. | Do not treat as a replacement for the current isometric tileset without inspecting projection. |
| `BlockyLife.zip` | Still archived. | Potentially valuable because it is advertised as an isometric block set. Inspect early for environment props/architecture. |
| `UI Packs.zip` | Still archived. | Inspect fonts, panels, and icon sheets before adopting. |

## Visual findings that affect implementation

- The rabbit, boar, skeleton, and free-character previews show **four cardinal directions**, not three. The current F&F actor pipeline uses eight-direction animations, so these assets need a deliberate four-direction mapping/mirroring strategy or a four-direction actor presentation.
- The free-character pack is layered art, not a turnkey character creator. It includes separate equipment layers for idle/move/attack and base sheets for death. The included ReadMe describes a future creator project; it does not provide a creator application.
- The Icons folder contains actual category atlases and a 32x32 Aseprite source. This is a practical near-term win for the inventory/character UI.
- Enemy Galore's canine sheet depicts a side-on quadruped. It should not be confused with a top-down/isometric canine simply because the project is an RPG.

## Integration order

1. Build an isolated Godot test scene from `Monster_Pack_Free` or `Monster_Pack_21`: import settings, animation frame slicing, cardinal direction selection, foot anchor, collision footprint, and Y-sorting.
2. If the four-direction test looks acceptable beside our existing goblin and villagers, make a reusable four-direction enemy scene. Do not fake diagonal art by rotating sprites.
3. Prototype the layered free character separately. Verify layer alignment across idle/move/attack and expose only equipment combinations the available art supports.
4. Slice the Icons atlas into item/skill/status resources and preview them in the existing inventory UI before replacing any current icons.
5. Keep side-scroller assets separate unless we intentionally create a distinct side-view presentation for a boss, dream, memory, or illustrated sequence.

## License and provenance

The repository includes Admurin's `License.txt`. It permits use in personal and commercial game projects and modification, while prohibiting standalone asset redistribution and use of the assets to train AI. Credit is appreciated but not required under the included terms. Keep the license alongside the archived source packs and preserve provenance when extracting assets.

## Source references

- [Admurin Mega Freebies](https://admurin.itch.io/mega-admurins-freebies) — pack list and overall categories.
- [FREE Monster Pack](https://admurin.itch.io/monster-pack) — rabbit and horned-rabbit sprites.
- [Monster Pack 21](https://admurin.itch.io/monster-pack-21) — pig/piggy/boar sprites.
- [Monster Pack 40](https://admurin.itch.io/monster-pack-40) — skeleton and witch-doctor sprites.
- [Monster Pack 82](https://admurin.itch.io/monster-pack-82) — snowman enemies.
- [Monster Pack 83](https://admurin.itch.io/monster-pack-83) — reindeer and characters.
- [Enemy Galore I](https://admurin.itch.io/enemy-galore-1) — sidescroller enemy animations.
- [Winter Canines](https://admurin.itch.io/enemy-winter-canines) — sidescroller canine animations.
- [Bosses - Badger](https://admurin.itch.io/bosses-badger) — badger boss animations.
