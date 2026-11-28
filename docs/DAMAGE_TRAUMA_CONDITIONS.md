# F&F Damage, Trauma, and Conditions — Working Model

**Status:** Current digital rules model; disputed interpretations remain configurable.
**Authority:** Faith & Frontier v0.2 plus explicit design decisions.

## Separate character-state layers

1. Health is reduced by physical attacks and environmental physical harm. Zero breaks the character.
2. Resolve is reduced by fear, horror, and psychological stress. Zero breaks the character.
3. Attribute trauma reduces the effective rating used in dice pools. Zero effective rating in any attribute breaks the character.
4. Core conditions are independent flags. Each physical condition applies –1 to Strength- and Agility-linked skill rolls; each mental condition applies –1 to Wits- and Empathy-linked skill rolls. A fourth condition in either category breaks the character and emits a request for the appropriate critical-injury result.
5. Environmental conditions are independent flags and do not count toward either core-condition limit. Their specific penalties and recovery procedures must come from the survival chapters.
6. Critical injuries are separate records. The model emits a critical-injury event when a condition limit is crossed; the critical-injury table and treatment rules supply the actual injury.

## Derived tracks

At character initialization, Health maximum = ceil((Strength + Agility) / 2) + 1 and Resolve maximum = ceil((Wits + Empathy) / 2) + 1. These maxima are initialized from creation attributes and do not silently recalculate when trauma is suffered.

## Push consequences

Attribute-die banes on a physical skill push damage Health; attribute-die banes on a mental skill push damage Resolve. Those same banes inflict trauma on the attribute used for the roll. Each point of attribute trauma from pushing generates one Willpower, subject to the current Willpower maximum of effective Wits. Skill-die and gear-die push consequences remain owned by the dice/gear systems.

A skill pool is effective attribute + skill + gear bonus + situational modifier + the appropriate condition penalty. Effective attribute is attribute rating minus trauma, floored at zero.

## External damage and conditions

External physical damage causing a physical condition is enabled by default to match the current rulebook interpretation, but is not hard-coded into generic Health damage. Callers must explicitly supply the selected condition. This makes the playtest switch reversible and prevents the model from inventing which condition a hit causes.

Environmental conditions never count toward the three physical or three mental condition tracks.

## Deliberately not guessed

- Which particular condition a damage event inflicts.
- Which critical injury is selected, its severity, treatment, or recovery time.
- Specific penalties/recovery thresholds for Starving, Dehydrated, Sleepless, and Hypothermic.
- How an injury heals attribute trauma unless the rulebook procedure is confirmed.
- Whether a campaign-specific exception changes a break result.

