# Wilderness Scout – Custom Thief Kit

The author's draft, 2026-12-09. The design for v0.5.0 (`docs/superpowers/specs/2026-12-09-evelyn-scout-kit-design.md`) builds on it and records where it differs: the kit is Evelyn's only and hidden at character creation, and only her own two longbows become usable.

## Class Description

Unlike the common thief, the Wilderness Scout has honed their skills far from crowded cities and shadowy alleyways. Raised among hunters, travelers, and explorers, these resourceful adventurers rely on sharp senses, agility, and practical knowledge to survive the dangers of the untamed world.

Though capable of moving unseen, discovering hidden dangers, and opening locked passages, the Scout has little interest in theft or assassination. In combat, they favor precision, adaptability, and awareness over brute strength, combining their knowledge of ranged weapons with effective close-quarters combat.

## Base Class Properties

- **Base class:** Thief
- **Hit Dice:** d6
- **Alignment:** Any non-evil
- **Primary attributes:** Dexterity and Constitution
- **Experience progression:** Thief
- **THAC0 progression:** Thief
- **Saving throw progression:** Thief
- **Thieving skill points:** 25 per level
- **Armor restrictions:** Same as a standard Thief

## Advantages

- +15 bonus to Find Traps at level 1.
- +10 bonus to Open Locks at level 1.
- +10 bonus to Move Silently at level 1.
- +10 bonus to Hide in Shadows at level 1.
- May use longbows.
- May specialize in selected weapons and fighting styles.
- Gains unique combat and survival abilities at higher levels.

## Disadvantages

- Backstab multiplier is permanently limited to x2.
- Cannot use Pick Pockets.
- Cannot use Set Traps.
- Cannot specialize in heavy weapons.
- Cannot wear heavier armor than a standard Thief.
- Cannot be of evil alignment.

## Weapon Proficiencies

| Weapon | Maximum proficiency |
|---|---:|
| Long Sword | 2 |
| Short Sword | 2 |
| Dagger | 2 |
| Scimitar | 2 |
| Shortbow | 2 |
| Longbow | 2 |
| Light Crossbow | 1 |
| Quarterstaff | 1 |
| Club | 1 |
| Dart | 1 |
| Sling | 1 |
| Two-Weapon Style | 2 |
| Single-Weapon Style | 2 |
| Sword and Shield Style | 1 |
| Two-Handed Weapon Style | 1 |

All other weapon restrictions follow those of the standard Thief.

## Class Abilities

### Level 1 – Quickstep

The Scout uses agile footwork and heightened awareness to escape dangerous situations or reposition during combat.

- +50% movement speed.
- +2 bonus to Armor Class.
- Duration: 3 rounds.
- One use per day.
- Gains an additional daily use every 8 levels.

### Level 4 – Keen Senses

Years of hunting and observing the wilderness have sharpened the Scout's ability to detect hidden dangers.

Permanent bonuses:

- +10 Find Traps.
- +15 Detect Illusion.
- +1 bonus to Saving Throws vs. Breath.

### Level 6 – Precision Strike

The Scout focuses on an opponent's weaknesses, delivering carefully aimed attacks rather than relying on brute force.

- +3 bonus to THAC0.
- +2 bonus to weapon damage.
- Applies to both melee and ranged weapons.
- Duration: 3 rounds.
- One use per day.
- Gains an additional daily use every 8 levels after level 6.

### Level 10 – Skirmisher

The Scout has developed the ability to combine quick attacks with effective defensive footwork.

Permanent bonuses:

- +0.5 Attacks per Round.
- +1 bonus to Armor Class.

### Level 15 – Survivor's Instinct

When confronted with overwhelming danger, the Scout relies on deeply ingrained survival instincts to withstand incoming attacks.

- +3 bonus to Armor Class.
- +3 bonus to all Saving Throws.
- 20% resistance to physical damage.
- Duration: 5 rounds.
- One use per day.

### Level 20 – Veteran Scout

The Scout has become an experienced adventurer, capable of maintaining exceptional awareness and precision even under extreme pressure.

Permanent bonuses:

- Additional +0.5 Attacks per Round.
- +1 bonus to THAC0.
- Additional +1 bonus to Armor Class.

## Level Progression

| Level | Ability |
|---:|---|
| 1 | Wilderness Training and Quickstep |
| 4 | Keen Senses |
| 6 | Precision Strike |
| 9 | Additional Quickstep use |
| 10 | Skirmisher |
| 14 | Additional Precision Strike use |
| 15 | Survivor's Instinct |
| 17 | Additional Quickstep use |
| 20 | Veteran Scout |
| 22 | Additional Precision Strike use |
| 25 | Additional Quickstep use |
| 30 | Additional Precision Strike use |
| 33 | Additional Quickstep use |
| 38 | Additional Precision Strike use |

## High-Level Abilities

The Wilderness Scout uses a modified Thief High-Level Ability table.

### Available standard abilities

- Use Any Item
- Evasion
- Greater Evasion
- Avoid Death
- Alchemy
- Scribe Scrolls

### Restricted abilities

- Assassination
- Spike Trap
- Time Trap
- Exploding Trap

### Unique HLA – Master Skirmisher

The Scout enters a state of exceptional combat focus, combining rapid attacks with precise movements.

- +2 bonus to THAC0.
- +1 Attack per Round.
- +2 bonus to Armor Class.
- Duration: 5 rounds.

### Unique HLA – Perfect Awareness

The Scout becomes exceptionally aware of their surroundings, anticipating attacks and reacting instinctively to danger.

- Immunity to Backstab.
- Immunity to Blindness.
- +4 bonus to all Saving Throws.
- Duration: 5 rounds.

## Design Philosophy

The Wilderness Scout is intended to provide a versatile alternative to the traditional Thief, combining essential utility skills with respectable combat capabilities.

The kit should excel at exploration, detecting traps, opening locks, scouting ahead, and adapting to changing combat situations.

The Scout should never outperform:

- An Archer in dedicated ranged combat.
- A Fighter in sustained melee combat.
- An Assassin in Backstab damage.
- A dedicated trap specialist in battlefield preparation.

Its strength lies in versatility rather than specialization.

## Evelyn Marlowe Integration

The Wilderness Scout kit reflects Evelyn's upbringing as a hunter's daughter and her familiarity with the wilderness.

Her existing knowledge of bows, hunting, tracking, and outdoor survival naturally translates into the Scout's abilities without requiring significant changes to her established background or personality.

Her class should also be reflected in dialogue and interactions throughout the entire EET campaign, including:

- Identifying footprints and animal tracks.
- Recognizing signs of nearby enemies.
- Commenting on suitable camping locations.
- Discovering potential ambushes.
- Identifying wildlife and dangerous creatures.
- Suggesting alternative routes through wilderness areas.
- Discussing hunting techniques with Rangers and Druids.
- Sharing humorous observations about urban life.
- Expressing discomfort with theft and assassination.

Evelyn should feel like a wilderness adventurer who happens to possess thieving skills, rather than a traditional thief.

## Technical Requirements

The kit should be implemented using WeiDU and support the entire Enhanced Edition Trilogy:

- Baldur's Gate: Enhanced Edition
- Siege of Dragonspear
- Shadows of Amn
- Throne of Bhaal

All passive bonuses, innate abilities, weapon restrictions, proficiency limits, thieving skill restrictions, and High-Level Abilities should be implemented as part of the custom kit.

Particular attention should be given to longbow usability, attack-per-round stacking, Improved Haste interactions, and compatibility with other kit and item modifications.

The kit should be balanced across the entire campaign, remaining useful from level 1 through level 40 without becoming excessively powerful.
