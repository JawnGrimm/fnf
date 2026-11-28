# GodotGAS Integration

## Boundary

GodotGAS is the effect and ability execution framework. F&F character state and the F&F rules remain authoritative for derived tracks, attribute trauma, conditions, Willpower, and break consequences.

## Current integration

- `FNFAttributeSet` exposes Health, max Health, Resolve, max Resolve, and the four effective attributes to GodotGAS.
- `FNFAbilityBridge` mirrors `FNFCharacterState` into the ASC and translates GAS Health/Resolve changes back into the F&F state resource.
- The settlement prototype now owns a player ASC. The wolf's existing attack applies an instant GAS Health effect; the F&F state receives the resulting Health value and applies its break-at-zero rule.
- The current prototype uses provisional 3/3/3/3 attributes, which derive 4 Health and 4 Resolve. Character creation will replace these temporary values.

## Intentionally not migrated yet

- Weapon attack resolution and target Health are still the existing prototype implementation.
- Armor is still using the prototype's flat reduction. The core rules describe an armor dice roll that reduces physical attack damage, with possible armor degradation.
- Physical conditions from external damage still need a player-facing condition choice. The core rules award one physical condition of the player's choice per point of external damage.
- Pushing, attribute trauma, Willpower, critical injuries, and environmental conditions remain in the F&F rules layer; they are not delegated to generic GAS effects.

## Next integration steps

1. Give combat targets their own ASCs and F&F-backed Health state.
2. Move the melee action into a F&F GameplayAbility and apply a damage GameplayEffect to the target ASC.
3. Add explicit attack/defense resolution, armor dice, condition selection, and critical-injury handling from the rulebook.
4. Add F&F condition tags/effects as a representation layer, while retaining the detailed condition records in `FNFCharacterState`.
