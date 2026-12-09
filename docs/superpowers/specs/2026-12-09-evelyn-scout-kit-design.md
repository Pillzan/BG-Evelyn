# Evelyn v0.5.0: the Scout kit – design

Date: 2026-12-09. Status: draft, waiting for the author's approval. Builds on v0.4.0 (`2026-12-08-evelyn-bg1-eet-design.md` and later specs).

## Intent

Evelyn stops being a Ranger with the Archer kit and becomes a **Thief with a new kit, the Scout**. The author finds archers dull. The author also wants to leave Imoen out of the party and still have a thief. Evelyn should stay the hunter's daughter from the woods: an adventurer who happens to have thieving skills, uneasy about theft and murder. She is not a city thief.

The author's full kit draft is saved as `docs/scout-kit-draft.md` and is the source for every number below. Where this document repeats a number, the draft wins if the two disagree, except for the decisions marked here.

## Decisions taken with the author

1. **Name:** the kit is called **Scout**. The kit description opens with the heading "Wilderness Scout".
2. **Evelyn only:** the kit is added to the game but is **not selectable at character creation**. No other creature has it.
3. **Longbows:** only **her own two bows** become usable by her: `EM#BOW` (Marlowe's Hunting Bow) and `EM#BOW2` (Restrung, the quest reward). No other item in the game changes.
4. **Build method:** a real kit with WeiDU's own `ADD_KIT` (approach A below). No new library is bundled.
5. **Split:** this release (v0.5.0) is the kit and the class change only. New Scout dialogue (tracks, camps, ambushes, wildlife, hunting talk with Minsc/Jaheira/Kivan, city humour, unease about theft) is the next BG1 release. Scout dialogue in SoA/ToB comes with the SoA/ToB part.

## Goals

1. A new thief kit **Scout** in `KITLIST.2DA`, with:
   - its own ability table (`CLAB`) for Quickstep, Keen Senses, Precision Strike, Skirmisher, Survivor's Instinct and Veteran Scout, and the extra daily uses at the levels in the draft's progression table;
   - its own HLA table with the draft's allowed abilities plus Master Skirmisher and Perfect Awareness, and without Assassination, Spike Trap, Time Trap and Exploding Trap;
   - the draft's weapon proficiency caps (`WEAPPROF.2DA` column);
   - backstab multiplier capped at x2 at every level (`BACKSTAB.2DA` row);
   - no Pick Pockets and no Set Traps (`THIEFSCL.2DA` column set to 0 for those two skills);
   - the draft's skill bonuses: Find Traps +15, Open Locks +10, Move Silently +10, Hide in Shadows +10 at level 1; Find Traps +10 and Detect Illusion +15 at level 4;
   - thief skill points 40 at start and 25 per level (`THIEFSKL.2DA`; the same as the plain Thief).
2. **Her creature** (`EM#EVELY.CRE`) becomes a level 1 human Thief with the Scout kit. She keeps her stats, alignment, look, voice, portraits and script names.
3. **Her bows** become usable by a Thief. Each bow stays restricted to her by the existing opcode 319.
4. **Text**: every line that names her class as ranger or archer is reworded (see "Text changes"). The design and user documents follow.
5. Release as **v0.5.0**.

## Non-goals

- New Scout dialogue (next release).
- Any SoA/ToB content. The HLAs and the levels above about 10 are built and tested with the console, but she cannot reach them in a normal game yet.
- Making any other longbow usable by a thief.
- A player-selectable kit, its kit-usability bit, or race and alignment tables for character creation.
- Converting an existing save. Her CRE is read when she spawns, so a game where she has already appeared keeps her as an Archer. The README tells players to start a new game.

## Anti-goals

- The Scout must never outperform an Archer at range, a Fighter in sustained melee, an Assassin at backstab, or a Bounty Hunter at traps (the draft's design philosophy).
- No change to vanilla items, vanilla NPCs or Imoen.
- No change to other mods' kits. The new rows and columns are appended. No vanilla row is replaced.

## Approaches

| | Approach | Trade-off | Chosen |
|---|---|---|---|
| A | Real kit with WeiDU's built-in `ADD_KIT` and our own CLAB and HLA tables | The class line says "Scout". The engine grants abilities by level. Our HLA list works. Some EE tables need manual rows. No new dependency. | **Yes** |
| B | Real kit with Argent77's `ADD_KIT_EX` library | Same result. The library handles EE/EET tables. It adds a bundled library. Its support for a hidden kit is unchecked. Its strength is player kits, which we do not need. | No |
| C | Plain Thief plus scripts that apply the abilities by level | Fewest table changes. The class line reads "Thief". The vanilla thief HLA list (traps, Assassination) cannot be replaced. Level-based scripts are fragile. | No |

## Facts from the installed game (EET, `~/Games/EET/bg2ee`)

- `KITLIST.2DA` thief kits: Assassin (row 10, `CLABTH02`), Bounty Hunter (11, `CLABTH03`), Swashbuckler (12, `CLABTH04`), Shadowdancer (33, `CLABTH05`). The `CLASS` column is 4 for Thief.
- `THIEFSKL.2DA`: `THIEF 40 25`, `SWASHBUCKLER 40 25`, `ASSASIN 40 15`. One row per kit.
- `THIEFSCL.2DA`: rows are skills (`PICK_POCKETS`, `OPEN_LOCKS`, `FIND_TRAPS`, `MOVE_SILENTLY`, `HIDE_IN_SHADOWS`, `DETECT_ILLUSION`, `SET_TRAPS`, `STEALTH`). There is one column per class or kit. A value of 100 means the skill is available.
- `BACKSTAB.2DA`: rows `THIEF`, `SHADOWDANCER`, `ASSASIN`, `BOUNTY_HUNTER`, `STALKER`, with one column per level.
- `LUABBR.2DA` maps a kit to its HLA table `LU<abbr>.2DA`. The Thief uses `Th0` (`LUTH0.2DA`, 10 rows: GA_SPCL910 to GA_SPCL919).
- `CLABTH01.2DA` (the plain Thief) grants `GA_SPCL412` at levels 1, 6, 11 and so on. The builder must identify it. If it is Set Traps, the Scout's CLAB leaves it out.
- `EM#BOW` is a copy of `BOW03` (plain Longbow). `EM#BOW2` is a copy of `EM#BOW` (`lib/story.tpa`).

## The how (decided)

### Kit registration (`lib/scout.tpa`, new, included from component 0 before `lib/evelyn.tpa`)

- `ADD_KIT ~EM#SCOUT~` with class Thief (4), `UNUSABLE` 0 (no extra item restriction), and no `KITTABLE` entries, so the kit is absent at character creation.
- Strings (lower, mixed, help) live in `tra/english/bg1_scout.tra` (new, added to the `LANGUAGE` block). The mixed name is "Scout". The help text is the draft's class description, advantages and disadvantages, shortened to fit the help screen.
- The kit id that WeiDU assigns is stored in a variable (for example `em_scout_kit`) and written to her CRE at `0x244`, high word first, like the current Archer id.
- **Base for every table is the plain Thief** (THAC0, saves, HP die, XP, skill tables). The Swashbuckler serves only as a model of which EE tables a thief kit needs a row in.
- The weapon proficiency column follows the draft's table (Longbow cap 2). Weapons the draft does not list stay at the plain Thief's value.
- **Abort rule (my call):** if `ADD_KIT` cannot make a kit without `KITTABLE` entries, or leaves a table half-written on EET, stop and report to the author. Do not switch to approach B or C on your own.
- The `BACKSTAB.2DA` row is 2 at level 1 and above, never more. The `THIEFSKL.2DA` row is `40 25`. The `THIEFSCL.2DA` column is 100 for every skill except `PICK_POCKETS` and `SET_TRAPS`, which are 0. Add rows to any further EE table `ADD_KIT` does not cover, so the kit reads like the Swashbuckler. The builder lists the tables in `DEVELOPMENT.md`.
- `LUABBR.2DA` row with a new three-letter abbreviation (for example `EMS`, table `LUEMS.2DA`).

### Abilities (`EM#SC*.SPL` and the CLAB `EM#CLAB.2DA`, or a name that fits the 8-character limit)

| Level | Ability | Kind | Draft effect |
|---|---|---|---|
| 1 | Wilderness Training | passive (`AP_`) | the four level 1 skill bonuses |
| 1, 9, 17, 25, 33 | Quickstep | innate (`GA_`), one use per grant | +50% movement, +2 AC, 3 rounds |
| 4 | Keen Senses | passive | Find Traps +10, Detect Illusion +15, save vs. breath +1 |
| 6, 14, 22, 30, 38 | Precision Strike | innate, one use per grant | +3 THAC0, +2 damage (melee and ranged), 3 rounds |
| 10 | Skirmisher | passive | +1/2 attack per round, +1 AC |
| 15 | Survivor's Instinct | innate, once per day | +3 AC, +3 all saves, 20% physical damage resistance (crushing, slashing, piercing, missile), 5 rounds |
| 20 | Veteran Scout | passive | +1/2 attack per round, +1 THAC0, +1 AC |

HLAs (`LUEMS.2DA`): Use Any Item, Evasion, Greater Evasion, Avoid Death, Alchemy, Scribe Scrolls (the vanilla thief spells, with the same `NUM_ALLOWED`, `PREREQUISITE` and `EXCLUDED_BY` values as `LUTH0.2DA`), plus:

- **Master Skirmisher**: +2 THAC0, +1 attack per round, +2 AC, 5 rounds.
- **Perfect Awareness**: immunity to backstab, immunity to blindness, +4 all saves, 5 rounds.

Every ability name and description is in `bg1_scout.tra`.

Extra uses **accumulate** (the draft: "an additional daily use"): the CLAB repeats the same `GA_` spell at each grant level, so she has 1, 2, 3 … daily uses. One `.SPL` per ability.

### Attack stacking (the draft asks for care here)

- Skirmisher and Veteran Scout raise her base attacks per round as a permanent increment. They add to haste. They must not set a fixed number, so Haste, Improved Haste and weapon bonuses still work on top.
- Master Skirmisher is a timed increment of +1. Combined with Improved Haste it is expected to stay below a ToB Fighter's peak. The builder records the measured APR at level 20 and 30 with and without Improved Haste in `DEVELOPMENT.md`.
- The engine caps APR at 5 regardless.

### Her creature (`lib/evelyn.tpa`)

- Class 4 (THIEF). Kit is the Scout id. Animation: keep `0x6110` (my call: it draws her bow well, and her look does not change).
- HP: d6, maximum at level 1: 6 + 2 (Constitution 16) = 8.
- THAC0 20. Saves from the rogue table at level 1 (the builder reads `SAVEROG.2DA`; the Archer comment block is rewritten).
- Thief skills at level 1: 40 start points plus the Dexterity 18 bonus (`SKILLDEX.2DA`) plus the kit's level 1 bonuses. **Builder's call:** the 40 points go into Open Locks and Find Traps, so she can stand in for Imoen from the first dungeon. The skills are written to the CRE fields at `0x64`–`0x6a` and match what the level-up screen would give.
- Proficiencies (my call): a level 1 Thief has 2 slots (the builder checks `PROFS.2DA`). Both go to **Longbow 2**, because the bow is who she is. She can still swing the short sword without proficiency. If the table gives 3 slots, Short Sword 1 is added.
- Starting gear: unchanged (bow, 40 arrows, short sword, leather armour, 2 Potions of Healing).
- Her innate Quickstep comes from the CLAB at level 1. Nothing is added to the CRE by hand unless testing shows that a level 1 creature built with `CREATE CRE` does not get its level 1 CLAB entries. In that case, add them as the engine would.

### Her bows (`lib/evelyn.tpa`, `lib/story.tpa`)

- Clear the Thief bit in the item's class usability flags on `EM#BOW` and `EM#BOW2`. Keep every other flag and keep opcode 319. The Ranger bit may stay cleared too: only she can use the bows anyway.
- The description text gets no new usability line. It still names her as the owner.

### Text changes

Rule (**builder's call**, the author reviews): "ranger" about Evelyn goes everywhere. "Archer" stays only where it describes how she shoots or how others see her with a bow. It is reworded where it names her class or job. "Scout" is used where a job word is needed.

Lines found today (the line numbers are in the file at the time of writing):

| File | Strings | Note |
|---|---|---|
| `bg1_evelyn.tra` | @131, @208, @209 | Her introduction and the rejoin lines: "Archer, traveller" becomes "Scout, traveller". "Do you need an archer?" becomes "a scout" or "someone to go first". |
| `bg1_vbanters.tra` | @1532, @1596, @1615 | Kivan and Minsc call her "ranger". Rework them so Kivan asks who taught her and Minsc calls her "little scout". |
| `bg1_vbanters.tra` | @1679, @1759, @1820 | "Archers" as people who shoot: these may stay. Garrick's "Evelyn the Archer" ballad title becomes "Evelyn the Scout" or stays as a bard's flattery (author's choice). |
| `bg1_group.tra` | @3026, @3167, @3400, @3402, @3520 | "an archer" in the party list becomes "a scout". The ranger jokes become scout jokes or stay as jokes about rangers in general, if no line implies she is one. |
| `bg1_story.tra` | @2023, @2037, @2061, @2132 | @2061 is her own "Evelyn Marlowe, archer" and becomes "scout". The others are how strangers see her with a bow and may stay. `@2007` "Raider Archer" is a raider and is untouched. |
| `bg1_talks.tra` | @343, @346, @504, @591 | The "beautiful archer" ballad joke may stay. "Hero's Archer" becomes "Hero's Scout". |
| `bg1_banters.tra` | @906 | "a ranger" in the paladin/priestess joke becomes "a scout". |
| `bg1_mature.tra` | 2 hits | Local only. The builder lists them for the author, who edits that file. |

Also update:

- `bg1_evelyn.tra` `@101` (her biography) and the item descriptions `@111` and `EM#BOW2`'s description, if they call her a ranger.
- `Evelyn-Marlowe-Companion-Design.md`: the class table (Ranger/Archer becomes Thief/Scout), the summary sentence, the combat role paragraph, the party role table, and the d6 note. The Mazzy line stays (archery respect is still true).
- `README.md` (class, kit summary, save note), `DEVELOPMENT.md` (new tables, kit id, the CRE comment block), `ROADMAP.md` (v0.5.0 done, Scout dialogue next), `CROSSMOD.md` if it names her class.

## Testing

1. Compile every tp2, `.d` and `.baf`.
2. Install on an APFS clone of `bg2ee` (not `bg2ee` itself): uninstall `EET_end`, install Evelyn 0, reinstall `EET_end`. Then uninstall and reinstall, and check that `KITLIST`, `WEAPPROF`, `BACKSTAB`, `THIEFSKL`, `THIEFSCL` and `LUABBR` come back as they were.
3. Check with WeiDU or a script:
   - the kit row and id;
   - that the kit is in no `KITTABLE` row;
   - the CRE class, kit, HP, saves and skills;
   - the bows' usability flags;
   - `PICK_POCKETS` and `SET_TRAPS` at 0 in the kit's column.
4. In a new game: recruit her in Beregost. Check that the record screen says Scout, that she can equip both bows, that Pick Pockets and Set Traps are not shown, and that Quickstep is in her innates. Level her with the console to 4, 6, 10, 15, 20 and 30 and check each ability, the backstab multiplier and the HLA list.
5. Measure APR at level 20 and 30, with and without Improved Haste, and write the numbers into `DEVELOPMENT.md`.

## Left to the builder

- Exact `ADD_KIT` argument order and which EE tables it does not fill (check the WeiDU docs in Context7 or the WeiDU readme first).
- Exact opcodes and parameters for each ability (movement rate, APR increment, damage resistance, backstab immunity, blindness immunity), and the icons (reuse vanilla icons; no new graphics).
- Resource names within the `EM#` prefix and the 8-character limit.
- The thief animation choice.
