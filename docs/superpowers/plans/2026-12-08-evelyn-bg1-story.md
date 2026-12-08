# Evelyn v0.3.0 "Tracks the Wrong Way" Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add Evelyn's BG1 personal quest (Joram, Grath, Pell; six steps, three fights) to component 0 of `EM_Evelyn` and release it as v0.3.0.

**Architecture:** Isolde's "The Body Trade" pattern. A new `lib/story.tpa` builds the quest creatures, items and dialogues and puts `bg1/baf/story.baf` on top of Evelyn's override script (`EXTEND_TOP`). Every quest creature is created from that script when the party enters the right area. No vanilla area script is patched. Elara and Isolde get lines through `I_C_T` on Evelyn's own quest states, compiled only when their joined files exist.

**Tech Stack:** WeiDU v251 (`tools/weidu/weidu`), BAF, D, TPA; POSIX shell and Python 3 (`-I`) checks in `tools/tests/`; EET game clones `~/Games/EET/bg2ee-evelyn` and `~/Games/EET/bg2ee-evelyn-bare`.

**Spec:** `docs/superpowers/specs/2026-12-08-evelyn-bg1-story-design.md`. Read it first. Tone: `docs/dialogues.md`. Technical background: `DEVELOPMENT.md`. Pattern to copy: `../Isolde/IS_Isolde/lib/bodytrade.tpa`, `../Isolde/IS_Isolde/bg1/baf/bodytrade.baf`, and its checks in `../Isolde/tools/tests/bg1-checks.sh`.

**Start point:** v0.2.0 merged into `main`. Branch `feat/v0.3` from `main`. Before Task 1, read from v0.2.0 as merged: the last string number in use, and the global and value that mark v0.2.0's "trusted the wrong person" talk as played. Write both into Task 1's notes in `DEVELOPMENT.md`.

## Global Constraints

- Prefix `EM#` on every new resource and global; resource names at most 8 characters.
- All player-visible text in `EM_Evelyn/tra/english/bg1_story.tra`, strings `@2000`-`@2999` (move the range up if v0.2.0 reaches 2000; stay below `@5000`). No text in `.tp2`, `.tpa`, `.d`, `.baf`.
- Every quest script block and every quest dialogue start state carries `GlobalLT("CHAPTER","GLOBAL",8)` and `Global("SOD_fromimport","GLOBAL",0)`.
- The quest starts only with `GlobalGT("CHAPTER","GLOBAL",1)` and `GlobalLT("CHAPTER","GLOBAL",7)`. Later steps need only `CHAPTER` below 8.
- No vanilla area script (`BGxxxx.BCS`) is patched or created. `eet-files.txt` gains no new `patched:` line.
- Never write `ED#` or `IS#` globals. Elara's and Isolde's parts compile only when `ED#ELARJ.DLG` / `IS#ISOLJ.DLG` exist (`ACTION_IF FILE_EXISTS_IN_GAME`), as in `lib/banters.tpa`.
- Non-reply transitions with conditions are mutually exclusive (they are evaluated bottom-up).
- Use `I_C_T2` where a copied transition ends in a hostile action.
- Vanilla animations and item art only. No new area, graphic or sound.
- Areas: Beregost `BG3300`, Coast Way `BG2800`, Larswood `BG2900`, the South Beregost Road cave `BG3802`.
- Jokes stop at the twist and in the after-fight talk (spec, Anti-goals).
- Commits in plain English prose, ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Evelyn dismissed and re-recruited mid-quest:** no quest creature is created twice, and the quest resumes where it stopped. Every creation block has its own latch global set in the same response (pinned in Tasks 3–7).
2. **The party enters a quest area before its step:** nothing spawns early in Coast Way, Larswood or the cave (pinned in Tasks 4–6).
3. **Joram killed before the cave:** the quest still reaches the cave and a close, and the reputation loss of killing an innocent applies (pinned in Task 6).
4. **BG1 ends with the quest open:** no creature is created and no quest talk starts from Chapter 8, and the journal entries are erased (pinned in Task 7).
5. **Component 1 installed:** an 18+ joke or scene never starts while a quest talk is ready (pinned in Task 2).

---

## Names used across tasks

Globals (all `GLOBAL`):

| Global | Values |
|---|---|
| `EM#Q` | 0 not started; 1 Joram met, declined; 2 accepted (go to Coast Way); 3 farm cleared, clues talked (go to Larswood); 4 camp reached (Grath's dialogue); 5 camp fight over (after-fight talk); 6 cave known; 7 cave done; 8 closed |
| `EM#QTalk` | Evelyn's quest talk ready: 0 none; 1 farm clues; 2 after-fight; 3 closing talk. Same start block style as `IS#BTTalk` |
| `EM#QGrath` | 0 not met; 1 talked (spared); 2 attacked or killed |
| `EM#QJoram` | 0 alive; 1 killed in the cave; 2 handed over; 3 killed before the cave |
| `EM#QDecl` | 1 once Evelyn's "hear him out" line has played |
| `EM#QSp1`–`EM#QSp5` | Creation latches: Joram in Beregost, the farm, the camp, the cave, the close in Beregost |
| `EM#QPell` | 1 once Pell's close (nine gold or "told you so") has played |

Resources:

| Resource | What |
|---|---|
| `EM#JORAM.CRE/.DLG/.BCS` | Joram: human fighter, neutral; script leaves Larswood and handles surrender |
| `EM#GRATH.CRE/.DLG` | Grath: half-orc, neutral |
| `EM#GDOG.CRE` | War dog (two created), neutral, allied to Grath when the raiders come |
| `EM#TESSA.CRE/.DLG`, `EM#TESS2.CRE`, `EM#TESS3.CRE` | The Tessans: the farmer (speaks) and his son and daughter |
| `EM#QS1`/`EM#QA1`, `EM#QS2`/`EM#QA2`/`EM#QRLD`, `EM#QS3`/`EM#QA3` (`.CRE`), `EM#QFOE.BCS` | Raider swordsmen and archers of the farm, the camp and the cave, and the camp leader (carries the order). The raiders of one fight share a death variable (script name) `EM#QF1`, `EM#QF2`, `EM#QF3`; "all dead" is `NumDeadGT("EM#QFn",count-1)`, as Elara's `ED#HASKM`. Shared script turns them hostile |
| `EM#QFIST.CRE` | Flaming Fist guard who takes Joram away (Beregost) |
| `EM#BOW2.ITM` | Marlowe's Hunting Bow, Restrung: a copy of `EM#BOW`, enchantment +1, THAC0 +2 and damage +2 in all, opcode 319 for `EM#EVELY` kept |
| `EM#ORDER.ITM` | Joram's order (names the cave) |

Files:

- Create: `EM_Evelyn/lib/story.tpa`, `EM_Evelyn/bg1/baf/story.baf`, `EM_Evelyn/bg1/baf/EM#JORAM.baf`, `EM_Evelyn/bg1/baf/EM#QFOE.baf`, `EM_Evelyn/bg1/dlg/story_joram.d`, `story_grath.d`, `story_evelyn.d`, `story_pell.d`, `story_elara.d`, `story_isolde.d`, `EM_Evelyn/tra/english/bg1_story.tra`, `tools/tests/story_check.py`.
- Modify: `EM_Evelyn/EM_Evelyn.tp2` (tra in `LANGUAGE`, `INCLUDE lib/story.tpa` after `banters.tpa`, version), `EM_Evelyn/lib/config.tpa` (quest points), `EM_Evelyn/lib/mature.tpa` (`em_mat_safe`), `tools/tests/eet-checks.sh`, `tools/tests/eet-files.txt`, `README.md`, `DEVELOPMENT.md`, `ROADMAP.md`, `CROSSMOD.md`.

Test loop for every task (each run takes minutes; run in the background):

```bash
tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh
```

`story_check.py` is called from `eet-checks.sh` on the decompiled `$TMP/out` folder, like `talks_check.py`. Each task adds its assertions to `story_check.py` (as a named function called from `main`) first, sees them fail, then implements.

---

### Task 1: Scaffolding, quest points and creatures

**Files:**
- Create: `EM_Evelyn/lib/story.tpa`, `EM_Evelyn/tra/english/bg1_story.tra`, `EM_Evelyn/bg1/baf/story.baf` (header comment only), `EM_Evelyn/bg1/baf/EM#QFOE.baf`, `tools/tests/story_check.py`
- Modify: `EM_Evelyn/EM_Evelyn.tp2`, `EM_Evelyn/lib/config.tpa`, `tools/tests/eet-checks.sh`, `tools/tests/eet-files.txt`

**Interfaces:**
- Produces: every resource in the table above as a `.CRE`/`.ITM` in override; config variables `em_q_<place>_<who>_x/_y/_face` for `joram` (BG3300), `farm` raiders and Joram's arrival point (BG2800), `camp` Grath, dogs, Tessans, the raiders' entry point and Joram's edge point (BG2900), `cave` raiders and Joram (BG3802), `close` Grath, Tessans and the Fist guard (BG3300). `EM#QFOE.BCS`: when its creature's own `LOCALS` `EM#Hostile` is 1, or it is attacked, `Enemy()`.

- [ ] **Step 1: Write the failing checks.** In `story_check.py`, `check_creatures(ov)`: each CRE in the table exists; `EM#JORAM` `ea=128` `dialog=EM#JORAM` `script_name=EM#JORAM`; `EM#GRATH` `ea=128` `race=` half-orc; every raider CRE has override script `EM#QFOE` and the script name of its fight (`EM#QF1`–`3`); `EM#QRLD` carries `EM#ORDER`; `EM#BOW2.ITM` and `EM#ORDER.ITM` exist with names from `bg1_story.tra`; `EM#BOW2` is a bow with enchantment 1, THAC0 bonus 2, damage bonus 2, and keeps the opcode 319 restriction to `EM#EVELY`. Add the new files to `eet-files.txt`.
- [ ] **Step 2: Run the test loop.** Expected: FAIL, missing files.
- [ ] **Step 3: Implement.** Pick each point by the method in `lib/config.tpa`'s header (search map, actors, doors, entrances, flood fill from an entrance) and record the numbers and distances in a comment, as for Pell. Build creatures with `CREATE CRE` like `IS#BTSEX` in `bodytrade.tpa`: raiders levels 3–6 (farm low, cave high), Joram level 6 fighter, Grath level 5 fighter, dogs from a vanilla war-dog animation, Tessans `INNOCENT`. `EM#BOW2` is `COPY_EXISTING ~EM#BOW.ITM~` with a new name and description from `bg1_story.tra`, the magic flag, enchantment 1 and the extra to-hit and damage on its launcher ability; `EM#ORDER` copies a vanilla note item. Add `bg1_story.tra` to `LANGUAGE` and `INCLUDE ~EM_Evelyn/lib/story.tpa~` after `banters.tpa`.
- [ ] **Step 4: Run the test loop on both game folders.** Expected: PASS on `bg2ee-evelyn` and `bg2ee-evelyn-bare`.
- [ ] **Step 5: Commit** `feat: add quest creatures, items and points for Evelyn's story`.

### Task 2: Quest talk driver and the 18+ guard

**Files:**
- Modify: `EM_Evelyn/bg1/baf/story.baf`, `EM_Evelyn/lib/story.tpa`, `EM_Evelyn/lib/mature.tpa`
- Create: `EM_Evelyn/bg1/dlg/story_evelyn.d` (states for `EM#QTalk` 1–3, placeholders the later tasks fill)

**Interfaces:**
- Consumes: `EM#EVELJ.DLG`, `EM#EVELY.BCS` (v0.1.0/v0.2.0).
- Produces: `story.baf` on top of `EM#EVELY.BCS` with one start block: `GlobalGT("EM#QTalk","GLOBAL",0)`, the safe-to-talk conditions of the ordinary talks, `StartDialogueNoSet(Player1)`. In `EM#EVELJ`, one state per `EM#QTalk` value with a weight that puts it before ordinary talks. `em_mat_safe` gains `Global("EM#QTalk","GLOBAL",0)`.

- [ ] **Step 1: Write the failing checks.** `check_driver(out)`: decompiled `EM#EVELY.BCS` has the `EM#QTalk` start block above the first ordinary-talk block; `EM#EVELJ` has exactly one start state per `EM#QTalk` value 1, 2, 3; with component 1 (`EM_MATURE=1`), every block from `mature.baf` contains `Global("EM#QTalk","GLOBAL",0)` (Review Focus 5).
- [ ] **Step 2: Run the test loop** (also with `EM_MATURE=1`). Expected: FAIL.
- [ ] **Step 3: Implement** `story.baf` and the `EXTEND_TOP` in `story.tpa` (`EVALUATE_BUFFER`), the three states (each opening reply sets `EM#QTalk` 0), and the `em_mat_safe` line.
- [ ] **Step 4: Run the test loop**, with and without `EM_MATURE=1`. Expected: PASS.
- [ ] **Step 5: Commit** `feat: add the quest talk driver to Evelyn's script`.

### Task 3: Step 1, Beregost: Joram, Pell's warning, declining

**Files:**
- Modify: `story.baf`, `story.tpa`, `bg1_story.tra`
- Create: `EM_Evelyn/bg1/dlg/story_joram.d`, `story_pell.d`

**Interfaces:**
- Produces: `EM#Q` 1 (declined) and 2 (accepted); journal entry "Tracks the Wrong Way" opened on acceptance (quest title string plus entry, `ADD_JOURNAL TITLE` as in `bodytrade.tpa`).

- [ ] **Step 1: Write the failing checks.** `check_step1(out)`:
  - `story.baf` has a creation block with `AreaCheck("BG3300")`, `InParty(Myself)`, `GlobalGT("CHAPTER","GLOBAL",1)`, `GlobalLT("CHAPTER","GLOBAL",7)`, `Global("EM#QSp1","GLOBAL",0)`, and its response sets `EM#QSp1` 1 and creates `EM#JORAM`.
  - `dlg_walk.py replies EM#JORAM <EM#Q 0 start> SetGlobal("EM#Q","GLOBAL",2) …`: the accept reply reaches `EM#Q` 2 and `AddJournalEntry`; the decline reply reaches `EM#Q` 1.
  - A start state for `EM#Q` 1 re-offers; the first decline also reaches `SetGlobal("EM#QDecl","GLOBAL",1)` through Evelyn's line.
  - `EM#PELL` has a new start state gated on `EM#Q` 2 and `EM#QSp1` 1 with Pell's warning and Evelyn's "twelve gold for the warning" reply (a `CHAIN` into `EM#EVELJ`).
  - `EM#JORAM.BCS` destroys Joram in Beregost when `GlobalGT("CHAPTER","GLOBAL",6)` and `EM#Q` below 2.
- [ ] **Step 2: Run the test loop.** Expected: FAIL.
- [ ] **Step 3: Implement** the creation block, Joram's step-1 states (praise of Evelyn, teasing reply for the player), Evelyn's lines through `CHAIN`, Pell's warning, and Joram's script. Text from the spec, Step 1.
- [ ] **Step 4: Run the test loop.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: add step 1 of Evelyn's story in Beregost`.

### Task 4: Step 2, Coast Way: the raided farm

**Files:**
- Modify: `story.baf`, `story_joram.d`, `story_evelyn.d`, `bg1_story.tra`, `EM#QFOE.baf`

**Interfaces:**
- Consumes: `EM#Q` 2.
- Produces: `EM#Q` 3, `EM#QTalk` 1 played.

- [ ] **Step 1: Write the failing checks.** `check_step2(out)`:
  - Creation block: `AreaCheck("BG2800")`, `Global("EM#Q","GLOBAL",2)`, `Global("EM#QSp2","GLOBAL",0)`, `InParty(Myself)`; creates the farm raiders (hostile on sight) and sets `EM#QSp2` 1. No block creates anything in `BG2800` while `EM#Q` is below 2 (Review Focus 2).
  - A block raises `EM#QTalk` 1 and creates Joram at the farm when the farm raiders are all dead and `EM#QTalk` is 0 and `EM#Q` is 2.
  - `EM#EVELJ`'s `EM#QTalk` 1 state (the clues, Joram's answers through `CHAIN` with `EM#JORAM`) reaches `SetGlobal("EM#Q","GLOBAL",3)` and a journal entry on every path; one reply lets the player doubt Joram and reaches Evelyn's "Now you sound like Pell" line.
- [ ] **Step 2: Run the test loop.** Expected: FAIL.
- [ ] **Step 3: Implement.** Joram leaves the area after the talk (`EscapeArea()`); `EM#JORAM` gets a dialogue state for `EM#Q` 3 ("meet me at Larswood" is not said: Evelyn tracks Grath alone).
- [ ] **Step 4: Run the test loop.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: add step 2 of Evelyn's story on the Coast Way`.

### Task 5: Step 3, Larswood: Grath, the witnesses, the trap

**Files:**
- Modify: `story.baf`, `story.tpa`, `EM#JORAM.baf`, `EM#QFOE.baf`, `bg1_story.tra`
- Create: `EM_Evelyn/bg1/dlg/story_grath.d`, `story_elara.d`, `story_isolde.d`

**Interfaces:**
- Consumes: `EM#Q` 3.
- Produces: `EM#Q` 5, `EM#QGrath` 1 or 2, `EM#QTalk` 2 ready.

- [ ] **Step 1: Write the failing checks.** `check_step3(out)`:
  - Creation block: `AreaCheck("BG2900")`, `Global("EM#Q","GLOBAL",3)`, `Global("EM#QSp3","GLOBAL",0)`; creates Grath, two dogs and the three Tessans; sets `EM#QSp3` 1 and `EM#Q` 4. Nothing in `BG2900` while `EM#Q` is below 3.
  - `EM#GRATH` start state at `EM#Q` 4 has a talk reply that reaches the Tessan account (`EM#TESSA`), `SetGlobal("EM#QGrath","GLOBAL",1)` and the raiders' arrival action; and a hostile reply that reaches `SetGlobal("EM#QGrath","GLOBAL",2)` and `Enemy()` (via `I_C_T2`-safe structure).
  - The arrival creates the camp raiders (with the leader `EM#QRLD`) hostile, creates Joram at the edge, and moves the Tessans out of the fight (`MoveToPoint` to the hiding point). `EM#JORAM.BCS` makes him `EscapeArea()` in `BG2900` once `EM#Q` is 4 and the raiders exist.
  - When the camp raiders are all dead: `EM#Q` 5 and `EM#QTalk` 2. On the attack branch the same holds once Grath, the dogs and the raiders are dead or gone.
  - `story_elara.d` / `story_isolde.d` add one line each to the reveal state with `InParty`, `IsValidForPartyDialogue`, `!StateCheck(...,STATE_SLEEPING)`; they compile only with their files (bare EET: no `ED#`/`IS#` name in any decompiled file).
- [ ] **Step 2: Run the test loop on both game folders.** Expected: FAIL.
- [ ] **Step 3: Implement.** The Tessans' hiding point is a config point at the back of the camp. Killing a Tessan costs reputation (class `INNOCENT`).
- [ ] **Step 4: Run the test loop on both game folders.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: add step 3 of Evelyn's story in Larswood`.

### Task 6: Steps 4 and 5, the after-fight talk and the cave

**Files:**
- Modify: `story.baf`, `story_evelyn.d`, `story_joram.d`, `EM#JORAM.baf`, `bg1_story.tra`

**Interfaces:**
- Consumes: `EM#Q` 5, `EM#QGrath`.
- Produces: `EM#Q` 6 then 7, `EM#QJoram` 1, 2 or 3.

- [ ] **Step 1: Write the failing checks.** `check_step45(out)`:
  - `EM#QTalk` 2 state: no joke text is required to be checked, but both `EM#QGrath` branches have their own opening state (mutually exclusive on `EM#QGrath`), and every path reaches `SetGlobal("EM#Q","GLOBAL",6)` and a journal entry naming the South Beregost Road cave. The attack-branch state reads the order (`PartyHasItem("EM#ORDER")` or the leader's death).
  - Creation block: `AreaCheck("BG3802")`, `Global("EM#Q","GLOBAL",6)`, `Global("EM#QSp4","GLOBAL",0)`; creates the cave raiders and, if `EM#QJoram` is 0, Joram. Nothing in `BG3802` while `EM#Q` is below 6.
  - `EM#JORAM` cave state (`EM#Q` 6): his last charm, Evelyn's answer, then `Enemy()`. `EM#JORAM.BCS`: below 25% HP he stops fighting and starts a surrender state; its replies reach `EM#QJoram` 1 (kill) or 2 (hand over). His death sets `EM#QJoram` 1 if `EM#Q` is 6, else 3.
  - Fallback (Review Focus 3): with `EM#QJoram` 3 before `EM#Q` 6, a block advances the quest to the cave (`EM#Q` 6, journal via the order) whatever step it was at, once Evelyn is in the party, and the cave is created without Joram.
  - When the cave raiders are dead and `EM#QJoram` is non-zero: `EM#Q` 7.
- [ ] **Step 2: Run the test loop.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the test loop.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: add steps 4 and 5 of Evelyn's story`.

### Task 7: Step 6, the close in Beregost, and the end of BG1

**Files:**
- Modify: `story.baf`, `story_grath.d`, `story_pell.d`, `story_evelyn.d`, `story_elara.d`, `story_isolde.d`, `story.tpa`, `bg1_story.tra`

**Interfaces:**
- Consumes: `EM#Q` 7, `EM#QGrath`, `EM#QJoram`, `EM#Pell`, v0.2.0's "wrong person" talk global.
- Produces: `EM#Q` 8; stable outcome globals `EM#QGrath`, `EM#QJoram` (for `CROSSMOD.md`).

- [ ] **Step 1: Write the failing checks.** `check_close(out)`:
  - Creation block in `BG3300` at `EM#Q` 7, `EM#QSp5` 0: Grath and the living Tessans only if `EM#QGrath` 1; the Fist guard only if `EM#QJoram` 2.
  - `EM#GRATH` close state: one path for `PartyHasItem("EM#BOW")` that reaches `TakePartyItem("EM#BOW")`, `DestroyItem("EM#BOW")` and `GiveItemCreate("EM#BOW2","EM#EVELY",0,0,0)`; one for `!PartyHasItem("EM#BOW")` that reaches the same `GiveItemCreate` with the other line. The two conditions are exclusive.
  - `EM#PELL` close: state for `EM#Pell` 2 reaches `GiveGoldForce(9)`, state for `EM#Pell` 1 has no gold; both set `EM#QPell` 1; both need `EM#Q` 7 or 8.
  - `EM#QTalk` 3 (closing talk): raised once `EM#QPell` is 1, or when the party leaves Beregost at `EM#Q` 7; three opening states, mutually exclusive on `EM#QGrath` and `EM#QJoram`; every path sets `EM#Q` 8 and writes the close entry for its outcome (`EraseJournalEntry` on the open entries, as in Elara's Ravine Road close). One sentence refers back to v0.2.0's talk when its global says it played.
  - End of BG1 (Review Focus 4): a block with `GlobalGT("CHAPTER","GLOBAL",7)` erases every open quest entry once; no creation or `EM#QTalk` block lacks `GlobalLT("CHAPTER","GLOBAL",8)` (extend `chapter-gate.sh` to the new files).
  - Re-recruit (Review Focus 1): every `CreateCreature` in `story.baf` sits in a response that also sets an `EM#QSp*` latch tested 0 in the same block.
- [ ] **Step 2: Run the test loop on both game folders.** Expected: FAIL.
- [ ] **Step 3: Implement.** Elara's and Isolde's close lines go into the closing talk's states.
- [ ] **Step 4: Run the test loop on both folders, and with `EM_MATURE=1`.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: add the close of Evelyn's story`.

### Task 8: Documentation, version and release package

**Files:**
- Modify: `EM_Evelyn/EM_Evelyn.tp2` (`VERSION ~v0.3.0~`), `README.md`, `DEVELOPMENT.md`, `ROADMAP.md`, `CROSSMOD.md`, `tools/package.sh` (version, if hard-coded)

- [ ] **Step 1: Write the docs.** `README.md`: the quest in a player's words, without spoilers past step 2. `DEVELOPMENT.md`: resources, globals, string range, points, the in-game checklist for all three outcomes and the early-kill fallback. `ROADMAP.md`: tick "A personal quest", add v0.3.0. `CROSSMOD.md`: `EM#Q` 8, `EM#QGrath`, `EM#QJoram` as stable.
- [ ] **Step 2: Full test cycle.** Run the test loop on `bg2ee-evelyn`, on `bg2ee-evelyn-bare`, and with `EM_MATURE=1`. Expected: PASS on all three, and patched files restored after uninstall.
- [ ] **Step 3: Commit** `docs: describe Evelyn's story quest for v0.3.0`.
- [ ] **Step 4: Package.** `tools/package.sh`, then `unzip -l dist/EM_Evelyn-v0.3.0.zip`. Expected: `bg1_story.tra` present; no `bg1_mature.tra`, no `dialogues_mature.md`, no `.pages`.
- [ ] **Step 5: Hand over** to the author for the in-game walkthrough (`DEVELOPMENT.md` checklist) before any release. Release notes follow the author's rule: no "not tested" or "testing" section.
