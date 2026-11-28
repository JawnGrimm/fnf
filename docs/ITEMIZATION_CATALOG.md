# F&F Equipment & Itemization Pass

This catalogue is based on the project's `Core-Rules.txt` weapon, armor, shield, gear, and encumbrance sections. The existing `docs/REFERENCE TEXTS` notes are useful implementation references, but unresolved or additional effects are called out below rather than silently treated as finished rules.

## Weapon catalogue

The following entries use the Master Weapons Table values for grip, gear bonus, base damage, maximum range, and weight:

| Weapon | Grip | Gear bonus | Damage | Range | Weight |
|---|---:|---:|---:|---|---:|
| Knife / Dagger | 1H | +1 | 2 | Engaged | 1/4 |
| Club / Cudgel | 1H | +2 | 1 | Engaged | 1 |
| Tomahawk | 1H | +2 | 2 | Engaged | 1/2 |
| Saber / Hanger | 1H | +2 | 2 | Engaged | 1 |
| Broadsword | 1H | +2 | 2 | Engaged | 1 |
| Battleaxe | 2H | +2 | 3 | Engaged | 2 |
| Spear | 1H | +1 | 2 | Short | 1 |
| Sling | 1H | +1 | 1 | Medium | 1/2 |
| Self Bow | 2H | +1 | 1 | Long | 1 |
| Flintlock Pistol | 1H | +2 | 2 | Medium | 1/2 |
| Pennsylvania Rifle | 2H | +2 | 2 | Long | 1 |

Unarmed remains the default weaponless attack (damage 1, Engaged range) and is not an inventory item.

## Armor catalogue

| Armor | Rating | Weight | Barter Shares | Traits |
|---|---:|---:|---:|---|
| Layered Furs / Hide Coat | 1 | 1/2 | 1 | Warm |
| Quilted Canvas Jerkin | 1 | 1/2 | 1 | Silent, Buoyant |
| Buff Leather Coat | 1 | 1 | 1 | Standard |
| Woven Slat Cuirass | 2 | 1 | 2 | Arrow-Resistant, Flammable |
| Gator-Hide Jerkin | 2 | 1 | 2 | Buoyant, Tough |
| Steel Breastplate | 3 | 2 | 4 | Metal, Noisy |

The Iron Pot Helmet (+1 Armor Rating, weight 1/2, cost 1) is included from the project's Armor & Protection reference. Its critical-injury sacrifice rule is not yet connected to the critical-injury UI.

## Shields

| Shield | Block bonus | Weight | Barter Shares |
|---|---:|---:|---:|
| Native Rawhide Shield | +1 | 1/2 | 1 |
| Wooden Round Shield | +1 | 1 | 1 |
| Iron-Bound Shield | +2 | 2 | 3 |

The Iron-Bound Shield requires Strength 3+. A two-handed weapon cannot be equipped with a shield. Shield bonus is added to the player's active block roll; it is not passive armor.

## Survival and utility gear

- Medicine Bundle (weight 0): +1 modifier to Insight rolls to resist supernatural stress, fear, or demonic possession.
- Tinderbox (weight 1/4): prevents the -2 Survival penalty when Making Camp or Cooking in wet/heavy rain.
- Snowshoes (weight 1/2): required to negate deep-snow travel speed penalties.
- Powder Horn & Shot Pouch (weight 1/2): required to fire and reload flintlock firearms.
- Pemmican Ration (weight 1/4 each): one ration satisfies the daily food requirement.
- Fishing Gear: required for fishing; weight was not specified in the source, so the current 1-item weight is a provisional implementation value.
- Backpack (weight 0): doubles the displayed carrying limit; the -2 Mobility penalty is documented on the item but is not yet wired into all Mobility rolls.

## Starter loadout and settlement stock

The prototype starter kit now removes the old test Rusty Knife, Padded Vest, and Wool Cap from saved player inventory/equipment. It supplies and auto-equips a Knife / Dagger, Layered Furs / Hide Coat, and Native Rawhide Shield. The pack also receives a Tinderbox, Medicine Bundle, and two Pemmican Rations. New empty packs retain the prototype 12 Gold and two Healing Draughts.

Mara currently stocks Healing Draughts, the Knife / Dagger, Club / Cudgel, Tomahawk, Spear, Layered Furs, Native Rawhide Shield, Medicine Bundle, Tinderbox, Pemmican, and Powder Horn & Shot Pouch. Advanced weapons and armor remain catalogue/loot/crafting candidates rather than being sold at the inn.

## Current implementation status

Implemented:
- Weapon gear bonus and base damage are displayed and the equipped weapon bonus feeds close-combat attack rolls.
- Weapon grip and range are displayed. Two-handed weapons cannot be combined with a shield.
- Armor ratings contribute to the armor dice pool and armor degradation is supported.
- Shield block bonus contributes to an active block roll.
- Iron-Bound Shield Strength requirement is checked when equipping.
- Item weights are shown in tooltips and the inventory displays carried weight against the Strength-based carry limit, including equipped items. The backpack doubles the displayed limit.
- Starter equipment is migrated away from the old test knife, vest, and cap to a knife, furs, rawhide shield, and survival supplies.

Still needs implementation:
- Ranged combat, weapon range enforcement, ammunition use, bow readying, firearm reload actions, and tomahawk throwing.
- Armor traits other than the existing Tough animal-damage degradation exception (Warm, Silent, Buoyant, Arrow-Resistant, Flammable, Metal, Noisy).
- Helmet sacrifice during critical injuries.
- Backpack Mobility penalty and actual over-encumbrance consequences.
- Medicine Bundle, Tinderbox, Snowshoes, Powder Horn, food, and fishing effects in the travel/survival loop.
- Crafting-based repair actions for damaged gear.

Run the catalogue regression checks with `godot --headless --path . --script res://tests/test_item_catalog.gd`.

## Economy note

The rules list armor and shield costs in Barter Shares. The current prototype economy uses Gold Coins. Mara's gold prices are provisional gameplay tuning values, not a claimed one-to-one conversion from Barter Shares.
