# Rulebook Implementation Map — v0.2

**Authority:** `docs/Faith and Frontier_The Mythic Americas Rulebook v 0_2.txt`
**Rulebook version:** v0.2 (repository copy)
**Status:** Living implementation map. This is a transcription/organization aid, not a replacement for the rulebook. Resolved project decisions are recorded below and in their linked ruling documents.

## Core resolution

### Skill checks

- The four attributes are Strength, Agility, Wits, and Empathy (ratings 1–5).
- The twelve skills are Force, Melee, Stamina, Marksmanship, Mobility, Stealth, Crafting, Observation, Survival, Healing, Insight, and Persuasion (ratings 0–5).
- A skill roll's pool is its linked attribute rating + skill rating.
- Dice should retain their source category: attribute/base dice, skill dice, and gear dice. The rulebook says different colors are useful because pushing consequences distinguish them.
- A six is a success. One success achieves the goal; extra successes can produce additional effects, and each extra success increases combat damage by one.
- Modifiers add or remove dice from the pool. Advantage/disadvantage cancel one-for-one where both apply.
- A character may spend up to 3 WP before a standard roll, gaining +1 base die per WP.
- A skill roll may be pushed once. Reroll any dice not showing 1; a base-die 1 is a bane and cannot be rerolled. The pushed result replaces the original result.
- Passive/unaware rolls cannot be pushed. A non-combat action generally gets one attempt; after failure/push, circumstances must change or another approach/person must be used.

### Push consequences and resources

The rulebook's push section specifies:
- Each push gives the GM one Doom Point.
- For each bane on attribute/base dice, the character suffers damage (Strength/Agility roll) or stress (Wits/Empathy roll).
- It separately describes direct damage to the rolled attribute for each bane on attribute dice only.
- A bane on a gear die reduces that gear's bonus by one step.
- Each point of attribute damage from pushing generates one WP.
- Maximum stored WP equals current Wits.

**Conditions are an additional push cost:** every push grants one player-chosen physical or mental Condition according to the rolled attribute. This is independent of bane count; see the Resolved rules decisions below.

### Gear and artifact dice

- Carry limit: twice Strength in regular-item units. Heavy items count as multiple units; light items as fractions.
- A backpack adds another carry-limit's worth of capacity but applies –2 to Mobility rolls.
- Consumables may be tracked by Supply ratings. A supply roll rolls D6 equal to the current rating (maximum six dice); each 1 reduces the rating by one; zero means depleted. The interval is consumable-specific.
- Artifact dice: D8 Mighty, D10 Epic, D12 Legendary. Results of 6+ are successes; 10+ count as two successes. Artifact dice are not lost through wear, but the item is unusable if its gear bonus reaches zero.

### Character state

- Four attributes: Strength, Agility, Wits, Empathy.
- Starting Health = ceil((Strength + Agility) / 2) + 1.
- Starting Resolve = ceil((Wits + Empathy) / 2) + 1.
- Origins: Colonist, Native, Maroon. Classes: Soldier, Spy, Leader, Healer, Scout.
- The rulebook also defines six conditions: physical (Exhausted, Battered, Wounded) and mental (Angry, Scared, Disheartened).
- Each physical condition imposes –1 on Strength/Agility skill rolls; each mental condition imposes –1 on Wits/Empathy skill rolls.
- The approved digital model combines the break tracks: Health 0, Resolve 0, any attribute 0, or a fourth Condition of one type breaks the character.
- Critical injuries are separate physical and mental tables; some have time limits, lethal effects, and healing times.

### Combat

- Combat is zone-based. A zone may be a room, corridor, or outdoor area; typical upper scale is about 25 m.
- Zone features include Cluttered, Dimly Lit, and Cramped. Borders can be open or blocked; blocked borders generally block line of sight.
- Range bands: Engaged, Short, Medium, Long, Extreme.
- Combat rounds are approximately 5–10 seconds.
- Initiative is drawn once at combat start from cards 1–10; low number acts first. A d10 roll is an explicit online substitute. Fully surprising attackers may choose any initiative.
- On a turn: one slow + one fast action, or two fast actions. Free actions do not consume these actions and are limited to the character's turn. Helping costs an action of the same speed and can happen out of turn.
- Moving one adjacent zone, or between Short and Engaged range in the same zone, costs a fast action. Cluttered-zone entry requires Mobility. Crawling is slow; in Cramped zones crawling is the only movement.
- Leaving Engaged range from an active enemy without a barrier requires a Mobility retreat roll. Failure still moves the character but grants the enemy an immediate free close-combat attack that cannot be blocked.
- Close attacks use Melee at Engaged range. A success deals weapon base damage; each extra success adds one damage.
- Ranged attacks use Marksmanship (thrown weapons use Mobility); drawing is fast and firing is slow. Range and target conditions modify the pool. Aimed fire costs a fast action and gives +2.
- Armor, cover, critical injuries, and other hazards have dedicated rulebook procedures and must be implemented as separate, testable mechanics.

**Digital implementation status (first playable slice):** The settlement now has a turn-based encounter state machine with one-time 1–10 initiative, round refresh, Slow/Fast action budgets, Fast Action movement, Melee dice-pool attacks, push consequences, out-of-turn blocking, armor dice/wear, and return to real-time when one side is incapacitated. The current isometric grid is temporarily mapped to neighboring zone steps; see [Tactical Combat Implementation](COMBAT_IMPLEMENTATION.md). Ranged combat, retreat, cover, tactical zone traits, critical-injury selection, and other listed combat procedures remain unimplemented.

### Magic

- The seven disciplines in the rulebook are Awareness, Healing, Shapeshifting, Blood Magic, Death Magic, Elementalism, and Symbolism. General Spells are available across disciplines.
- Spell ranks are 1–3. A caster may cast at or below their discipline rank; casting one rank above is chance casting and automatically causes a random mishap; two or more ranks above is not allowed.
- Most spells are slow actions in combat; power words are fast; rituals take longer.
- Spellcasting pool: Wits + rank in the relevant magic discipline.
- The spellcasting section specifies flat base WP costs of 1/2/3 for ranks 1/2/3. A six succeeds; each extra success beyond the first raises Power Level by one.
- Additional WP can be spent for +1 die each. Pushing a spell can trigger a D12 magic mishap for each bane on base dice, with a described option to vent mishaps into the GM's tension pool.
- Chance casting and pushed spell mishaps must remain distinct rules paths.

### Travel and survival

- Travel maps use 10 km hexes.
- A day typically has four shifts (morning, day, evening, night); a shift is 5–10 hours in the core rules, not a fixed six hours.
- Each traveler chooses one task per shift. Marching can be combined with one character keeping watch. Tasks include driving, gathering, keeping watch, hunting, fishing, making camp, cooking, resting, and sleeping.
- Marching: normally two hexes per shift on roads/open terrain; one hex off-road in other terrain. Heavy weather can require Stamina checks; night off-road travel requires Survival; off-road navigation into a new hex requires a Survival roll.
- Forced marching can use a third shift with Stamina checks; a fourth shift adds a –2 modifier.
- Foraging and hunting consume a shift and use Survival with terrain modifiers; repeated attempts in the same hex impose cumulative penalties as specified in the rulebook.
- Weather changes by shift using D6; heavy rain/snow affects visibility, ranged attacks, marching, and driving.
- Supply ratings represent consumables without unit-by-unit tracking. Depletion occurs on supply-roll banes (1s).
- Rest, sleep, disease, cold, hypothermia, and camp security have additional procedures; implement only the slice-required subset first.

## Resolved rules decisions

The Health/Resolve, attribute-trauma, and Conditions interaction is now locked as the hybrid model documented in [Damage, Conditions, and Recovery Ruling](DAMAGE_AND_RECOVERY_RULING.md).

- Attribute/Base Die banes on a pushed Strength/Agility roll cause both Health damage and Strength/Agility trauma; on a Wits/Empathy roll they cause both Resolve damage and Wits/Empathy trauma.
- Each point of actual attribute trauma generates 1 WP, capped at current Wits.
- Every push also grants one player-chosen Condition of the matching physical/mental type, independent of bane count.
- Gear Die banes degrade the specific gear item's bonus; Skill Die banes have no push cost.
- A push grants the GM one Doom Point.
- Broken thresholds include Health 0, Resolve 0, any attribute 0, or a fourth Condition of one type. A self-break caused by pushing does not cause a critical injury.
- Colonists may use Resilient Mind to convert push attribute trauma into Resolve stress; converted points do not generate WP.
- Ordinary safe rest restores 1 Health and 1 Resolve and clears one chosen Condition per Shift; secured Colonial Inn/Haven rest clears two Conditions for Colonists.
- After a Broken character is back on their feet, one Quarter Day of proper rest clears all attribute trauma. This is an explicit project ruling inspired by other Year Zero games, not a rule stated in the supplied Core Rules text.

## Remaining rules questions

1. **Spell mishap rules:** The spellcasting addendum says pushed spell base-die banes cause D12 mishaps instead of standard attribute damage, and mentions venting to a GM tension pool. Confirm how this interacts with the general Doom Point pool and the Conditions rules.
2. **Terminology:** The rulebook uses both Doom Points and a “DM's Tension Pool” in the magic mishap text. Confirm whether these are separate resources.
3. **Travel clock:** Implement shift as a configurable campaign-time unit within the stated 5–10 hour range; do not hardcode six hours without a design decision.

## Digital implementation order

1. Build a dice result model that preserves die categories and individual face values.
2. Add attribute/skill/gear pools, modifiers, advantage cancellation, and deterministic seeded rolls.
3. Implement push as a distinct second roll with bane restrictions and the approved structured consequence result; prompt for the player's Condition choice and any Origin feature choice.
4. Implement character state and derivations with separate value objects for Health, Resolve, attributes, conditions, and injuries.
5. Implement combat as a zone/action/initiative state machine. **First melee-focused settlement slice is in place; see the combat implementation note for current limits.**
6. Implement spellcasting after the push/mishap interaction is resolved.
7. Implement travel shifts, tasks, weather, supply rolls, and recovery as deterministic simulation systems.
8. Add rulebook-page/source references and tests for each implemented rule.
