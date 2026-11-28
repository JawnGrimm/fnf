# F&F Damage, Conditions, and Recovery Ruling

**Status:** Approved project ruling for the digital implementation  
**Applies to:** Core character damage, pushed skill rolls, Conditions, and ordinary recovery  
**Source authority:** `Core-Rules.txt` (F&F core rules)

This document resolves the interaction between Health/Resolve, attribute damage, and Conditions. The implementation intentionally uses a **hybrid model**: all three tracks operate together rather than treating them as mutually exclusive alternatives.

## 1. Pushed-roll costs

A character may push an eligible active skill roll once. Resolve the action first, then apply the costs.

For each 1 (bane) on an **Attribute/Base Die** in the final pushed pool:

- A Strength or Agility roll causes 1 Health damage.
- A Wits or Empathy roll causes 1 Resolve damage.
- The attribute used for the roll suffers 1 attribute trauma.
- Each point of attribute trauma actually suffered generates 1 Willpower Point, subject to the character's current Wits maximum.

The Health/Resolve loss and attribute trauma are separate costs. They both apply for the same Attribute Die bane. Attribute trauma reduces the effective rating of that attribute. Attribute ratings and Health/Resolve cannot fall below zero.

For each 1 on a **Gear Die**, reduce the bonus of that specific item by 1. At zero bonus, the item is broken. Gear wear must be applied to the item used for the roll; the dice service reports the amount and does not guess which inventory item was rolled.

A 1 on a **Skill Die** has no push cost.

Every push generates 1 Doom Point for the GM.

## 2. Conditions from pushing

Every push also gives the character **one Condition of their choice**:

- Strength or Agility roll: choose Exhausted, Battered, or Wounded.
- Wits or Empathy roll: choose Angry, Scared, or Disheartened.

This is one Condition per push, not one per bane. The player chooses the Condition; the rules service must never choose one silently.

External physical damage continues to inflict one chosen physical Condition per point of damage. Stressful situations inflict mental Conditions equal to potential stress, reduced by successes on the Insight resistance roll.

Each physical Condition gives –1 to Strength and Agility skill rolls; each mental Condition gives –1 to Wits and Empathy skill rolls. A fourth Condition of the same type breaks the character and calls for the relevant critical injury.

## 3. Breaking and critical injuries

A character is Broken when any of the following reaches its threshold:

- Health reaches 0.
- Resolve reaches 0.
- Any attribute reaches 0.
- The character acquires a fourth physical Condition or a fourth mental Condition.

A Broken character cannot take actions or make skill rolls until recovered.

Critical injury triggers are:

- Health reaches 0: physical critical injury.
- Resolve reaches 0: mental critical injury.
- Strength reaches 0: physical critical injury.
- Wits reaches 0: mental critical injury.
- A fourth physical Condition: physical critical injury.
- A fourth mental Condition: mental critical injury.
- Weapon critical thresholds and the two-success attack trigger are handled by combat resolution.

Agility or Empathy reaching 0 still breaks the character, but the core rules do not specify a corresponding critical injury trigger for either attribute. Do not invent one.

**Pushing exception:** If a character breaks themselves through the costs of their own push, they do not suffer a critical injury from that push. Apply all push costs after the action resolves, but suppress critical-injury triggers caused by those costs.

## 4. Colonist — Resilient Mind

When a Colonist suffers attribute trauma from a push, they may choose to record that trauma as Resolve stress instead of attribute damage, regardless of which attribute was rolled.

For each point converted:

- Do not reduce the rolled attribute.
- Inflict 1 additional Resolve damage instead.
- Do not generate the Willpower Point that would have come from that attribute point, because no attribute damage was suffered.

The ordinary Health/Resolve push cost for the rolled attribute still applies. The player chooses whether to use Resilient Mind for that push.

## 5. Recovery

### Ordinary rest

For each safe rest Shift while not Broken:

- Recover 1 Health and 1 Resolve. Both recover during the same Shift.
- Clear one Condition of the player's choice.
- Natural recovery is unavailable while Starving, Dehydrated, or Hypothermic.

A Colonist spending a rest Shift in a secured Colonial Inn or Haven clears two Conditions instead of one.

### Recovering while Broken

- Another character may use a successful Healing roll. The Broken character immediately recovers damage or stress equal to the number of successes.
- If no one can help, the Broken character automatically recovers 1 point of damage or stress after one Shift.
- A Broken character cannot act or roll skills until recovered.

### Attribute trauma

Once a Broken character is back on their feet, one Quarter Day of proper rest restores all lost attribute points (clears all attribute trauma). This is an adopted F&F recovery ruling inspired by the recovery procedure in other Year Zero games; it is not stated in the supplied Core Rules text. It does not remove critical injuries.

The On Your Feet specialty remains a separate exception: its successful, unpushable Stamina roll can restore Health, Resolve, or an attribute point as specified by the specialty.

## 6. Implementation boundaries

- The dice service returns gear-bonus loss and Doom Points; inventory and the GM's Doom pool own those resources.
- The caller must ask the player to choose the push Condition and, for a Colonist, whether to use Resilient Mind.
- Critical injuries from combat attacks, external hazards, and spell-specific mishaps remain separate resolution paths.
- Spellcasting's special pushed-mishap rules must be resolved separately; this ruling covers ordinary skill pushes.
