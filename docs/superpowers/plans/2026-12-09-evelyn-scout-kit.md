# Evelyn v0.5.0: Scout kit Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Evelyn becomes a level 1 human Thief with a new hidden kit, Scout, that has its own abilities and HLA table and can use only her own two longbows.

**Architecture:** A new `lib/scout.tpa` registers the kit with WeiDU's `ADD_KIT` (no `KITTABLE` entry, so it is hidden at character creation). It adds the Scout's rows and columns to the EE class tables by cloning the plain Thief, and installs the ability spells, the CLAB and the HLA table. `lib/evelyn.tpa` then builds her CRE with the kit id and clears the Thief bit on her bows. Text changes are confined to the `.tra` files and the documents.

**Tech Stack:** WeiDU v251 (`tools/weidu/weidu`), TP2/TPA, 2DA, SPL/ITM/CRE binaries; Python 3 test scripts in `tools/tests/`; EET test clones under `~/Games/EET/`.

**Spec:** `docs/superpowers/specs/2026-12-09-evelyn-scout-kit-design.md` (numbers from `docs/scout-kit-draft.md`).

## Global Constraints

- Every new resource and global uses the prefix `EM#` and fits 8 characters.
- All player-visible text lives in `.tra` files: new text goes in `EM_Evelyn/tra/english/bg1_scout.tra`, which is added to the `LANGUAGE` block of `EM_Evelyn.tp2`.
- Patch vanilla resources in place (`APPEND`, column/row add, `COPY_EXISTING`). Never replace or reorder a vanilla row or column.
- The kit is hidden: the `ADD_KIT` `KITTABLE` argument is `~~`.
- No vanilla item changes. Only `EM#BOW` and `EM#BOW2` lose the Thief usability bit.
- The base for every class table is the plain Thief (`THIEF` row or column).
- Abort rule: if `ADD_KIT` cannot make a kit without `KITTABLE` entries, or leaves a table half-written on EET, stop and report to the author. Do not switch approach.
- No new library is bundled. `~/Games/EET/bg2ee/cdtweaks/lib/fl#add_kit_ee.tpa` may be read as a reference for which EE tables a kit needs, but it is not copied.
- Tests run on the clones `~/Games/EET/bg2ee-evelyn` and `~/Games/EET/bg2ee-evelyn-bare`, never on `~/Games/EET/bg2ee`.
- Commit messages follow the repo's Conventional Commits style and end with the attribution line from the session.

## Facts the tasks rely on (from the installed EET game)

- `ADD_KIT` argument order, as used in `cdtweaks/lib/comp_2140.tpa`: kit name; CLASWEAP line; WEAPPROF line; ABCLASRQ; ABCLSMOD; ABDCDSRQ; ABDCSCRQ; ALIGNMNT line; DUALCLAS line; CLAB path; KITTABLE races (`~~` = none); `~<unusable> <class>~`; HLA abbreviation; 20 starting equipment entries; `SAY` lower, mixed, help. After `ADD_KIT`, WeiDU sets the variable `%EM#SCOUT%` to the kit's `KITLIST.2DA` row number. The kit id is `0x4000` + that number.
- EE tables a thief kit needs beyond `ADD_KIT` (list from `fl#add_kit_ee.tpa`): `BACKSTAB`, `CLSRCREQ`, `CLSWPBON`, `HPCLASS`, `NUMWSLOT`, `THIEFSKL`, `TRAPLIMT`, `CLASCOLR`, `CLASISKL`, `CLASTHAC`, `THIEFSCL`, `SNEAKATT`, `CRIPPSTR`, `BDSTWEAP`. For each one that has a `THIEF` row or column, add one for `EM#SCOUT` copied from `THIEF`, then apply the Scout values below.
- `THIEFSKL.2DA` row `THIEF 40 25`. `THIEFSCL.2DA` is skill rows by class/kit columns; 100 = available.
- `CLABTH01.2DA` grants `GA_SPCL412` (Set Snare) at levels 1, 6, 11 …: the Scout CLAB leaves it out.
- `LUTH0.2DA` (plain Thief HLAs) rows: `GA_SPCL910`–`GA_SPCL919`. The builder identifies which are Use Any Item, Evasion, Greater Evasion, Avoid Death, Alchemy, Scribe Scrolls and which are Assassination and the traps (read each SPL's name strref).
- `PROFS.2DA`: Thief `FIRST_LEVEL 2`. `SAVEROG.2DA` level 1: 13/14/12/16/15 (death, wands, poly, breath, spell). Thief d6.
- `SKILLDEX.2DA` Dexterity 18: Pick Pockets +10, Open Locks +15, Find Traps +5, Move Silently +10, Hide in Shadows +10, Detect Illusion 0, Set Traps +5.

## Review Focus

1. **Uninstall restores every patched table.** A player uninstalling must get `KITLIST`, `WEAPPROF`, `LUABBR` and the EE tables back byte for byte. Pinned by adding every patched table to `tools/tests/eet-files.txt` as `# patched:` (Task 1).
2. **Another kit mod installed first (CDTweaks is in the test game).** The kit id must be read from `%EM#SCOUT%`, never hard-coded, and the CRE must get that id. Pinned by `scout_check.py kit` comparing the CRE kit to the installed `KITLIST.2DA` row (Task 3).
3. **She can actually equip her bows as a Thief.** Pinned by `scout_check.py bows` checking that the Thief bit is clear and opcode 319 is still there, for both `EM#BOW` and `EM#BOW2` (Task 3).
4. **The kit does not leak into character creation.** Pinned by `scout_check.py tables` asserting no `KITTABLE` row names `EM#SCOUT` (Task 1).
5. **Extra daily uses stack instead of replacing.** Pinned by `scout_check.py clab` counting the Quickstep entries at 1, 9, 17, 25, 33 and Precision Strike at 6, 14, 22, 30, 38 (Task 2).

---

### Task 1: Register the hidden Scout kit and its class tables

**Files:**
- Create: `EM_Evelyn/lib/scout.tpa`
- Create: `EM_Evelyn/tra/english/bg1_scout.tra`
- Create: `tools/tests/scout_check.py`
- Modify: `EM_Evelyn/EM_Evelyn.tp2` (add `bg1_scout.tra` to `LANGUAGE`; `INCLUDE ~EM_Evelyn/lib/scout.tpa~` before `lib/evelyn.tpa`)
- Modify: `tools/tests/eet-checks.sh` (call `scout_check.py tables`)
- Modify: `tools/tests/eet-files.txt` (new files and `# patched:` lines)

**Interfaces:**
- Produces: kit name `EM#SCOUT`; WeiDU variable `em_scout_kit` = `0x4000 + %EM#SCOUT%`, set at the end of `scout.tpa` and used by Task 3; HLA abbreviation `EMS` (table `LUEMS.2DA`); CLAB file `EM#SCLAB.2DA`; `scout_check.py SUBCOMMAND GAME_DIR` with subcommands `tables`, `clab`, `spells`, `kit`, `bows` (each prints `check: <reason>` lines and exits 1 on failure).

- [ ] **Step 1: Write `scout_check.py tables`**

It reads `GAME_DIR/override/*.2DA` (`--biff-get` into a temp folder when a table is not in override, as `eet-checks.sh` does) and asserts:
- `KITLIST.2DA` has exactly one row with `ROWNAME` `EM#SCOUT`, `CLASS` 4, `UNUSABLE` `0x00000000`, `ABILITIES` `EM#SCLAB`.
- No row of `KITTABLE.2DA` contains `EM#SCOUT` (as a name or its row number in the kit columns).
- `LUABBR.2DA` row `EM#SCOUT EMS`; `LUEMS.2DA` exists.
- `WEAPPROF.2DA` column `EM#SCOUT`: Long Sword 2, Short Sword 2, Dagger 2, Scimitar 2, Shortbow 2, Longbow 2, Light Crossbow 1, Quarterstaff 1, Club 1, Dart 1, Sling 1, Two-Weapon Style 2, Single-Weapon Style 2, Sword and Shield 1, Two-Handed 1; every other row equals the `THIEF` column.
- `BACKSTAB.2DA` row `EM#SCOUT`: every level value is 2, except level 0's column, which copies `THIEF`.
- `THIEFSKL.2DA` row `EM#SCOUT 40 25`.
- `THIEFSCL.2DA` column `EM#SCOUT`: `PICK_POCKETS` 0, `SET_TRAPS` 0, every other row equals `THIEF`.
- Each other EE table in the Facts list that has a `THIEF` row or column has exactly one `EM#SCOUT` row or column, equal to `THIEF`.

- [ ] **Step 2: Run it against the clone without the change and see it fail**

Run: `tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh`
Expected: FAIL with `check: KITLIST.2DA has no EM#SCOUT row`.

- [ ] **Step 3: Write `bg1_scout.tra`**

Kit lower name "scout", mixed name "Scout", and the help text: heading "WILDERNESS SCOUT", then the draft's class description, the advantages and the disadvantages in the vanilla kit-help layout (look at the Swashbuckler's help strref for the layout). Strings @4000 onwards.

- [ ] **Step 4: Write `scout.tpa`: `ADD_KIT ~EM#SCOUT~`**

`CLASWEAP` and `ALIGNMNT` lines copied from the plain Thief (`ALIGNMNT`: evil columns 0). `WEAPPROF` line built from the `THIEF` column with the Scout caps above. `ABCLASRQ`/`ABCLSMOD`/`ABDCDSRQ`/`ABDCSCRQ`/`DUALCLAS` copied from `THIEF`. CLAB `~EM_Evelyn/scout/EM#SCLAB.2DA~` (an empty 50-level CLAB in this task; Task 2 fills it). KITTABLE `~~`. `~0x00000000 4~`. HLA `~EMS~`. Equipment `~* * … *~` (20). `SAY` @4000 @4001 @4002.

- [ ] **Step 5: Add the EE rows and columns**

`BACKSTAB`, `THIEFSKL`, `THIEFSCL` with the Scout values; every other EE table in the Facts list cloned from `THIEF`. `LUEMS.2DA` as a copy of `LUTH0.2DA` (Task 2 replaces its rows). `LUABBR.2DA` gets `EM#SCOUT EMS` unless already there. Set `OUTER_SET em_scout_kit = 0x4000 + %EM#SCOUT%`.

- [ ] **Step 6: Wire it in**

`EM_Evelyn.tp2`: `bg1_scout.tra` in `LANGUAGE`, `INCLUDE ~EM_Evelyn/lib/scout.tpa~` before `lib/evelyn.tpa`. `eet-files.txt`: `EM#SCLAB.2DA`, `LUEMS.2DA`, and `# patched:` lines for `KITLIST.2DA`, `KITTABLE.2DA`, `WEAPPROF.2DA`, `LUABBR.2DA`, `CLASWEAP.2DA`, `ALIGNMNT.2DA`, `DUALCLAS.2DA`, `ABCLASRQ.2DA`, `ABCLSMOD.2DA`, `ABDCDSRQ.2DA`, `ABDCSCRQ.2DA`, `KIT.IDS` and each EE table from Step 5. `eet-checks.sh`: call `scout_check.py tables "$GAME_DIR"`.

- [ ] **Step 7: Run the install check on both clones**

Run: `tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh` and the same with `~/Games/EET/bg2ee-evelyn-bare`.
Expected: the `tables` checks pass. The CRE checks still expect the Archer, so they still pass too (Task 3 changes them). The run ends with the uninstall restoring every `# patched:` file.

- [ ] **Step 8: Commit**

```bash
git add EM_Evelyn/lib/scout.tpa EM_Evelyn/tra/english/bg1_scout.tra EM_Evelyn/EM_Evelyn.tp2 tools/tests/scout_check.py tools/tests/eet-checks.sh tools/tests/eet-files.txt
git commit -m "feat(scout): register the hidden Scout thief kit"
```

---

### Task 2: Scout abilities, CLAB and HLA table

**Files:**
- Create: `EM_Evelyn/scout/EM#SCLAB.2DA`, `EM_Evelyn/scout/LUEMS.2DA` (or generate both in `scout.tpa`; the builder picks one)
- Modify: `EM_Evelyn/lib/scout.tpa` (create the spells)
- Modify: `EM_Evelyn/tra/english/bg1_scout.tra` (ability names and descriptions, @4010 onwards)
- Modify: `tools/tests/scout_check.py` (`clab`, `spells`), `tools/tests/eet-checks.sh`, `tools/tests/eet-files.txt`

**Interfaces:**
- Consumes: `EM#SCOUT`, `EM#SCLAB.2DA`, `LUEMS.2DA` from Task 1.
- Produces: spells `EM#SC01` Wilderness Training (passive), `EM#SC02` Quickstep, `EM#SC03` Keen Senses (passive), `EM#SC04` Precision Strike, `EM#SC05` Skirmisher (passive), `EM#SC06` Survivor's Instinct, `EM#SC07` Veteran Scout (passive), `EM#SC08` Master Skirmisher (HLA), `EM#SC09` Perfect Awareness (HLA).

Effect values (from the draft; the builder chooses the opcode and confirms it in the IESDP):

| Spell | Kind | Effects |
|---|---|---|
| EM#SC01 | `AP_`, permanent | Find Traps +15, Open Locks +10, Move Silently +10, Hide in Shadows +10 |
| EM#SC02 | `GA_`, innate, self | movement +50%, AC +2, 3 rounds (18 s) |
| EM#SC03 | `AP_`, permanent | Find Traps +10, Detect Illusion +15, save vs. breath +1 |
| EM#SC04 | `GA_`, innate, self | THAC0 +3, damage +2 (all weapons), 3 rounds |
| EM#SC05 | `AP_`, permanent | attacks per round +1/2 (increment, not set), AC +1 |
| EM#SC06 | `GA_`, innate, self | AC +3, all saves +3, resist crushing/slashing/piercing/missile +20%, 5 rounds (30 s) |
| EM#SC07 | `AP_`, permanent | attacks per round +1/2 (increment), THAC0 +1, AC +1 |
| EM#SC08 | `GA_`, HLA, self | THAC0 +2, attacks per round +1 (increment), AC +2, 5 rounds |
| EM#SC09 | `GA_`, HLA, self | immunity to backstab, immunity to blindness, all saves +4, 5 rounds |

Icons: reuse vanilla icons. No new graphics.

- [ ] **Step 1: Write `scout_check.py clab` and `scout_check.py spells`**

`clab` asserts in the installed `EM#SCLAB.2DA`: `AP_EM#SC01` at level 1; `GA_EM#SC02` at 1, 9, 17, 25, 33 (five entries, so the uses stack); `AP_EM#SC03` at 4; `GA_EM#SC04` at 6, 14, 22, 30, 38; `AP_EM#SC05` at 10; `GA_EM#SC06` at 15; `AP_EM#SC07` at 20; no `GA_SPCL412` anywhere. `LUEMS.2DA` holds the six allowed thief HLAs from `LUTH0.2DA` with their `NUM_ALLOWED`, `PREREQUISITE` and `EXCLUDED_BY` unchanged, plus `GA_EM#SC08` and `GA_EM#SC09`. It holds none of Assassination, Spike Trap, Time Trap or Exploding Trap.
`spells` reads each `EM#SC0n.SPL` and asserts the duration in seconds and the presence of one effect per row of the table above, with the listed amount.

- [ ] **Step 2: Run the install check and see it fail**

Expected: FAIL with `check: EM#SCLAB.2DA has no AP_EM#SC01 at level 1`.

- [ ] **Step 3: Create the nine spells in `scout.tpa`, fill `EM#SCLAB.2DA` and `LUEMS.2DA`**

The innate spells are type 4 (innate), level 1, target self, casting speed 0. The `AP_` spells hold permanent effects (timing 9). Names and descriptions come from `bg1_scout.tra`.

- [ ] **Step 4: Run the install check on both clones**

Expected: PASS, uninstall restores every patched file.

- [ ] **Step 5: Commit**

```bash
git commit -am "feat(scout): abilities, CLAB and HLA table"
```

(Add the new files first with `git add`.)

---

### Task 3: Evelyn becomes a Scout, and her bows work for her

**Files:**
- Modify: `EM_Evelyn/lib/evelyn.tpa` (the CRE block and its comment, `EM#BOW`)
- Modify: `EM_Evelyn/lib/story.tpa` (`EM#BOW2`, only if it does not inherit the change from `EM#BOW`)
- Modify: `tools/tests/eet-checks.sh` (the `cre.py` line, the proficiency check, the innate check)
- Modify: `tools/tests/scout_check.py` (`kit`, `bows`), `tools/tests/cre.py` (add the thief-skill keys if needed)

**Interfaces:**
- Consumes: `em_scout_kit` (Task 1), `AP_EM#SC01` and `GA_EM#SC02` at level 1 (Task 2).

- [ ] **Step 1: Update the failing checks**

In `eet-checks.sh`, the `cre.py` call becomes `class=4 hp_max=8 thac0=20 saves=13/14/12/16/15`, with `kit` dropped from that line (the kit is checked by `scout_check.py kit`). The other fields stay. The proficiency check expects `2:104` only (Longbow 2) and compares against the `WEAPPROF.2DA` column `EM#SCOUT`. The innate check expects `GA_EM#SC02`'s spell `EM#SC02` as her only innate at level 1 (unless testing shows the engine grants CLAB level 1 entries on its own; then expect none and note it in `DEVELOPMENT.md`).
`scout_check.py kit` asserts that the CRE's kit at `0x244` (high word first) is `0x4000 + the KITLIST row of EM#SCOUT`.
`scout_check.py bows` asserts for `EM#BOW.ITM` and `EM#BOW2.ITM`: the Thief bit (0x00400000) of the unusable flags at `0x1e` is clear, every other bit equals `BOW03.ITM`'s except the Ranger bit, and opcode 319 (power 1, parameter 2 = 11, resource `EM#EVELY`) is still present.
Thief skills in the CRE: Open Locks 45 (15 Dexterity + 10 kit + 20 points), Find Traps 40 (5 + 15 + 20), Move Silently 20, Hide in Shadows 20, Pick Pockets 0, Detect Illusion 0, Set Traps 0. Before writing these values, compare a vanilla level 1 joinable thief CRE (Imoen's BG1 CRE) to find out whether the engine stores the totals or adds the Dexterity and kit bonuses itself. Store what the engine expects, so that the record screen shows these totals. Record the finding in `DEVELOPMENT.md`.

- [ ] **Step 2: Run the install check and see it fail**

Expected: FAIL with `MISMATCH class: expected 4, got 12`.

- [ ] **Step 3: Change the CRE block in `evelyn.tpa`**

`0x273` 4 (THIEF); `0x244` written from `em_scout_kit` (high word first); HP 8/8; saves 13/14/12/16/15; THAC0 20; thief skills as in Step 1; proficiency Longbow 2 only (opcode 233, id 104); animation `0x6110` unchanged. Rewrite the comment block above `CREATE CRE` (class, kit, THAC0, saves, HP, innates, proficiencies, skills) so it describes the Scout.

- [ ] **Step 4: Clear the Thief bit on `EM#BOW`**

In the `COPY_EXISTING ~BOW03.ITM~ ~override/EM#BOW.ITM~` block, clear bit 0x00400000 of the long at `0x1e`. Check whether `EM#BOW2` is copied after `EM#BOW` is written; if it is, it inherits the change, and `story.tpa` needs no edit.

- [ ] **Step 5: Run the install check on both clones**

Expected: PASS.

- [ ] **Step 6: Commit**

```bash
git commit -am "feat(scout): Evelyn is a level 1 Scout; her bows suit a thief"
```

---

### Task 4: Text and documents

**Files:**
- Modify: `EM_Evelyn/tra/english/bg1_evelyn.tra` (@131, @208, @209; @101, @111 if they name a class)
- Modify: `EM_Evelyn/tra/english/bg1_vbanters.tra` (@1532, @1596, @1615; @1820 only if it names her class)
- Modify: `EM_Evelyn/tra/english/bg1_group.tra` (@3026, @3167, @3400, @3402, @3520)
- Modify: `EM_Evelyn/tra/english/bg1_story.tra` (@2061; the `EM#BOW2` description if it names a class)
- Modify: `EM_Evelyn/tra/english/bg1_talks.tra` (@504)
- Modify: `EM_Evelyn/tra/english/bg1_banters.tra` (@906)
- Modify: `Evelyn-Marlowe-Companion-Design.md`, `README.md`, `DEVELOPMENT.md`, `ROADMAP.md`, `CROSSMOD.md` (if it names her class), `EM_Evelyn/EM_Evelyn.tp2` (header comment, `VERSION ~v0.5.0~`)

- [ ] **Step 1: Write the failing text check**

Add to `eet-checks.sh` (or `scout_check.py text REPO_DIR`): no line in `EM_Evelyn/tra/english/*.tra` except `bg1_mature.tra` matches `\branger\b` in a string spoken to or about Evelyn. The allowed hits are written into the check as an explicit list of string numbers, so each one is a reviewed decision. Strings that stay with "archer": @1679, @1759, @2023, @2037, @2132, @343, @346, @591, @2007.

- [ ] **Step 2: Run it and see it fail**

Expected: FAIL listing @1532, @1596, @1615, @3167, @3400, @3402, @3520, @906.

- [ ] **Step 3: Reword the lines**

Rule: "ranger" about Evelyn goes everywhere. "Archer" stays only where it describes how she shoots or how others see her with a bow. "Scout" is used where a job word is needed. Keep each line's joke and tone (`docs/dialogues.md`). Her introduction @131 becomes "Scout, traveller, …". "Do you need an archer?" (@209) and "want an archer again" (@208) become "a scout". @504 "Hero's Archer" becomes "Hero's Scout". @2061 "Evelyn Marlowe, archer" becomes "scout". Minsc's "little ranger" (@1615) and "Ranger Evelyn" (@1596) become "little scout" and "Scout Evelyn". Kivan's "You, ranger." (@1532) becomes "You, scout." The ranger jokes (@3167, @3400, @3402, @3520) become scout jokes that keep their punchlines.

- [ ] **Step 4: Run the check and see it pass**

- [ ] **Step 5: Update the documents**

- `Evelyn-Marlowe-Companion-Design.md`: class and kit table (Thief, Scout), the opening summary, the combat paragraph (d6, Longbow 2, thief skills, her own bows only), the party role table (Evelyn: Scout; thief skills, longbow, optimism). The Mazzy line stays.
- `README.md`: class and kit summary, the abilities in a short list, and "Start a new game: a game where Evelyn has already appeared keeps her as an Archer."
- `DEVELOPMENT.md`: the new tables and resources (`EM#SCLAB`, `LUEMS`, `EM#SC01`–`EM#SC09`, `bg1_scout.tra`), the kit id rule, the CRE comment, the skill-storage finding from Task 3, and the in-game checklist from Task 5.
- `ROADMAP.md`: v0.5.0 done (Scout kit); Next: Scout dialogue in BG1 (tracks, camps, ambushes, wildlife, hunting talk with Minsc/Jaheira/Kivan, city humour, unease about theft).
- `EM_Evelyn.tp2`: `VERSION ~v0.5.0~` and the header comment (Thief, Scout kit).
- List the two hits in `bg1_mature.tra` for the author in the final report. Do not edit that file.

- [ ] **Step 6: Run the full install check on both clones**

Expected: PASS.

- [ ] **Step 7: Commit**

```bash
git commit -am "docs: Evelyn the Scout (v0.5.0)"
```

---

### Task 5: In-game checklist and APR measurement

**Files:**
- Modify: `DEVELOPMENT.md` (checklist and APR table)

- [ ] **Step 1: Write the in-game checklist into `DEVELOPMENT.md`**

New game on `~/Games/EET/bg2ee-evelyn`. Recruit her in Beregost. Check that the record screen says Scout, HP 8, THAC0 20; that she can equip `EM#BOW` and, after the quest (or `CLUAConsole:CreateItem("EM#BOW2")`), `EM#BOW2`; that Pick Pockets and Set Traps are not shown at level-up; that Quickstep is among her innates. Level her with `CLUAConsole:SetCurrentXP` to 4, 6, 10, 15, 20 and 30, and check each ability and the HLA list at 20+. Backstab with a short sword at level 10 and level 20: the multiplier is x2.

- [ ] **Step 2: Fill the APR table**

The table has rows level 10, 20 and 30 and columns base, Improved Haste, and Master Skirmisher + Improved Haste. The author fills it from the record screen during the in-game test. Leave the cells as blanks to fill in, never as invented numbers.

- [ ] **Step 3: Commit**

```bash
git commit -am "docs: Scout in-game checklist"
```
