# Admurin Freebies Asset Audit

**Repository inventory:** `Admurin's Freebies/` contains 21 ZIP archives plus the included `License.txt`.
**Audit basis:** archive filenames in the repository and the creator's published pack descriptions. The ZIPs have not yet been extracted or visually inspected, so exact sheet layouts, frame ordering, import settings, and individual sprite dimensions should be verified before production use.

## Best candidates for F&F's current isometric frontier

| Pack | Published contents | Fit | Recommendation |
|---|---|---|---|
| `Monster_Pack_Free.zip` | Rabbit and horned rabbit; idle/run, with horned-rabbit attack; three-direction top-down animations | Strong | First enemy-animation test. Three directions will need mapping/mirroring for our eight-direction actors. |
| `Monster_Pack_21.zip` | Piggy, pig, boar; three-direction top-down; boar has two attacks | Strong | Good frontier wildlife/hostile boar candidate. |
| `Monster_Pack_40.zip` | Skeleton and witch doctor; three-direction top-down; witch doctor attack | Strong | Strong undead/human-hostile candidates. |
| `Monster_Pack_82.zip` | Seven snowman enemies; three-direction top-down | Conditional | Keep for a winter region or supernatural encounter, not the temperate starter settlement. |
| `Monster_Pack_83.zip` | Three reindeer variants plus Nasta and Kid; three-direction top-down | Conditional | Reindeer could fit a northern biome; the other characters need a lore/visual-fit review. |
| `Monster_Pack_Free_Character.zip` | The mega-pack listing describes two top-down player characters | Strong candidate | Inspect next for playable/NPC character options and animation compatibility. |
| `BlockyLife.zip` | The mega-pack listing describes 1,150+ isometric blocks | Very strong candidate | Inspect early for environment props/architecture that might complement the existing town kit. |

## Useful, but not direct drop-ins

| Pack | Published contents | Caveat |
|---|---|---|
| `Enemy_Galore_I.zip` | 12 enemies, including rat, bat, spiked slime, crab, golems, skull and four canines; extensive animation sets | Published as platformer/sidescroller animations. Do not drop into the isometric settlement without a deliberate conversion or separate combat presentation. |
| `Enemy_Single_Winter_Canines.zip` | Four canine enemies with idle, run, attack, hit and death animations | Platformer/sidescroller directions; useful as a source/reference, not a direct replacement for the current isometric wolf. |
| `Bosses_*.zip` | Badger, dinosaur, frog, Gollux and penguin boss packs | Boss Badger is explicitly sidescroller. Check each pack individually; do not assume all bosses share the same projection or animation layout. |
| `Animated Chests.zip` | Eight normal/snowy chests with open/close animations | Creator describes it as best suited to platformer/sidescroller projects. Check perspective before use in the isometric world. |
| `PixelHorse_V1.0.zip` | Horse/rider animations and separate rider, horse and leash layers | Side-view/two-direction animation; not a drop-in isometric mount. |
| `Parallax_Backgrounds.zip` | Cave, dead forest, dock, plains and snowy mountain backgrounds | Side-scroller backgrounds; potentially useful for menus, illustrated scenes, or a separate presentation layer. |
| `Tileset Scroller - Summer.zip` | 450+ summer side-scroller tiles (per the mega-pack listing) | Not a replacement for the current isometric tileset. |
| `Icons.zip`, `UI Packs.zip` | Multiple 32x32 icon families and fonts; UI pack listing says fonts and icons | Potentially useful for inventory, skills, items and HUD, but visually review against F&F's existing pixel-art style before adopting. |

## Integration order

1. Extract and visually inspect `BlockyLife.zip`, `Monster_Pack_Free.zip`, `Monster_Pack_21.zip`, and `Monster_Pack_40.zip`.
2. Inspect `Monster_Pack_Free_Character.zip` for top-down character options.
3. Build one isolated Godot test scene for a three-direction monster: idle, movement, attack (where supplied), collision footprint, foot anchor, and depth sorting.
4. Only after the test works, convert the chosen sprite sheets to reusable `SpriteFrames` resources and add enemies to the settlement/bestiary.
5. Keep side-scroller assets separate unless we intentionally create a distinct side-view presentation for a boss, dream, memory, or illustrated sequence.

## License and provenance

The repository includes Admurin's `License.txt`. It permits use in personal and commercial game projects and modification, while prohibiting standalone asset redistribution, NFT use, and use of the assets to train AI. Credit is appreciated but not required under the included terms. Keep the license alongside the archived source packs and preserve provenance when extracting assets.

## Source references

- [Admurin Mega Freebies](https://admurin.itch.io/mega-admurins-freebies) — pack list, overall categories, and license.
- [FREE Monster Pack](https://admurin.itch.io/monster-pack) — rabbit and horned-rabbit three-direction animations.
- [Monster Pack 21](https://admurin.itch.io/monster-pack-21) — pig/piggy/boar top-down animations.
- [Monster Pack 40](https://admurin.itch.io/monster-pack-40) — skeleton and witch doctor top-down animations.
- [Monster Pack 82](https://admurin.itch.io/monster-pack-82) — snowman enemies.
- [Monster Pack 83](https://admurin.itch.io/monster-pack-83) — reindeer and characters.
- [Enemy Galore I](https://admurin.itch.io/enemy-galore-1) — sidescroller enemy animations.
- [Winter Canines](https://admurin.itch.io/enemy-winter-canines) — sidescroller canine animations.
- [Bosses - Badger](https://admurin.itch.io/bosses-badger) — sidescroller boss.
- [Animated Chests](https://getassetpack.com/asset/free-chest-animations) — chest animations and projection caveat.
