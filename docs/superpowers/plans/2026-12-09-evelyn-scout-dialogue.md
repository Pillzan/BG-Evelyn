# Evelyn v0.6.0 Scout Dialogue Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Evelyn's BG1 dialogue shows she is a Scout: place lines, creature warnings, camp remarks, four small dialogues, thirteen new banters, an Imoen rewrite and two interjections. Talk only.

**Architecture:** A new script section `bg1/baf/scout.baf` goes to the bottom of `EM#EVELY.BCS` after `world.baf`. A new `bg1/dlg/scout_world.d` appends the four small dialogues to `EM#EVELJ`, and a new `bg1/dlg/scout_banters.d` CHAINs banters into the companions' BG1 banter files. The text goes in a new `tra/english/bg1_scout_talk.tra` (`@6000-@6999`). The existing test scripts are extended, not replaced.

**Tech Stack:** WeiDU v251 (`tools/weidu/weidu`), BAF, D, TRA; sh/awk and Python 3 test helpers in `tools/tests/`.

**Spec:** `docs/superpowers/specs/2026-12-09-evelyn-scout-dialogue-design.md`

## Global Constraints

- EET only; BG1 areas as `%em_ar%<nnnn>`; every new block and opening state carries `GlobalLT("CHAPTER","GLOBAL",8)` and `Global("SOD_fromimport","GLOBAL",0)`.
- All player-visible text in `.tra`; no `SAY ~` or `REPLY ~` in any `.d`; no text in `.baf`/`.tpa`.
- Talk only: no action other than `DisplayStringHead`, global/timer writes, `StartDialogueNoSet(Player1)` and dialogue flow. Never write `EM#Talk`, `EM#Flirt`, `EM#FlirtEnd`, or any `ED#`/`IS#` global.
- Vanilla resources patched in place (`I_C_T2`, `CHAIN`, `EXTEND_BOTTOM`); uninstall restores them (`# patched:` lines in `tools/tests/eet-files.txt`).
- Voice: warm, cheeky, a light flirt, sharp about the wilds, naive about people, no joke where it hurts. She is never proud of stealing and never kills for pay. No line repeats an existing one (check `bg1_world.tra`, `bg1_vbanters.tra`, `bg1_interjections.tra`).
- Test only on `~/Games/EET/bg2ee-evelyn` and `~/Games/EET/bg2ee-evelyn-bare` with `tools/tests/check-install.sh`. Never `dev-install.sh reinstall` on `~/Games/EET/bg2ee`.
- Work on branch `feat/scout-dialogue` in a git worktree (`../Evelyn-scout-dialogue`); the shared checkout stays on `main` and is never switched.

## Review Focus

1. **A creature warning while a fight has already started.** Expect no line once `CombatCounter` is above 0. Task 2's check asserts `CombatCounter(0)` on every `EM#WZ` block.
2. **An upgraded save where `EM#WTimerStarted` is already 1.** The new timers must still start. Task 2 uses its own latch, `EM#WTimerStarted2`, and the check asserts that the start block exists.
3. **A companion's banter file missing** (a mod removed Alora, say). The install must not fail. Task 4 wraps every companion in `%em_vb_o_<FILE>%` guards, and the check runs on the bare game.
4. **A third banter played before the second.** Expect it to wait. Task 4's `banter_states.py` asserts the counter value 2 and `GlobalGT("CHAPTER","GLOBAL",3)` on every third opening.
5. **The Alatos interjection when the player is hostile** (state 1's "fat musings" reply leads to a fight). Expect her line to play and the original replies to stay unchanged. Task 5's `interjections_check.py` asserts that the transitions are kept.

---

### Task 0: Worktree and design doc

- [ ] **Step 1:** `git -C /Users/oscarternstrom/github/Baldursgate1Mods/Evelyn worktree add ../Evelyn-scout-dialogue -b feat/scout-dialogue`. All later paths are relative to that worktree. `bg1_mature.tra` is not tracked, so component 1 is not tested there. That is fine: this release does not touch it.
- [ ] **Step 2:** Copy the spec and this plan into the worktree (both are untracked on main), then commit: `git add docs/superpowers && git commit -m "docs: Scout dialogue design and plan"`.

### Task 1: Text file and place one-liners

**Files:**
- Create: `EM_Evelyn/tra/english/bg1_scout_talk.tra`
- Create: `EM_Evelyn/bg1/baf/scout.baf`
- Modify: `EM_Evelyn/EM_Evelyn.tp2` (LANGUAGE block: add `~EM_Evelyn/tra/english/bg1_scout_talk.tra~` after `bg1_world.tra`, with the comment `// Scout dialogue (v0.6.0)`)
- Modify: `EM_Evelyn/lib/evelyn.tpa` (after the `EXTEND_BOTTOM ... world.baf` line: `EXTEND_BOTTOM ~EM#EVELY.BCS~ ~EM_Evelyn/bg1/baf/scout.baf~ EVALUATE_BUFFER`)
- Test: `tools/tests/eet-checks.sh` (new section "Scout dialogue (v0.6.0)")

**Interfaces:**
- Produces: tra ranges `@6000-@6049` places, `@6050-@6099` warnings, `@6100-@6149` camp, `@6150-@6249` small dialogues, `@6250-@6999` banters (16 per banter); `scout.baf` as the place for Task 2's and Task 3's blocks.

- [ ] **Step 1: Write the failing check.** In `eet-checks.sh`, after the world comments section, add an awk count over `$T3/EM#EVELY.baf`. Count blocks with `DisplayStringHead` whose once-global matches `EM#WX[A-Za-z]+`, expect `-ge 14`. Assert `grep -q 'bg1_scout_talk.tra' EM_Evelyn.tp2`. Assert no `SAY ~`/`REPLY ~` in `scout_world.d` or `scout_banters.d` once they exist (`[ -f ] &&`).
- [ ] **Step 2:** Run `tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn-bare tools/tests/eet-files.txt tools/tests/eet-checks.sh`. Expected: FAIL "only 0 Scout place lines".
- [ ] **Step 3: Write the 14 one-liners** `@6000-@6013` and their blocks in `scout.baf`. Use the same shape as a `world.baf` one-liner: `%em_w_safe%`, `RealGlobalTimerExpired("EM#WTimer","GLOBAL")`, `AreaCheck("%em_ar%<nnnn>")`, `Global("EM#WX<Name>","GLOBAL",0)`, then `SetGlobal(...,1)`, `RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap%)`, `DisplayStringHead(Myself,@60nn)`. Areas and globals: `BG0400 EM#WXFarms`, `BG0900 EM#WXWyrm`, `BG3400 EM#WXTemple`, `BG3500 EM#WXBasilisk`, `BG3600 EM#WXLight`, `BG3700 EM#WXCanyon`, `BG3900 EM#WXUlcaster`, `BG4000 EM#WXGully`, `BG4100 EM#WXRuins`, `BG4600 EM#WXBear`, `BG4700 EM#WXXvart`, `BG5000 EM#WXTombs`, `BG5300 EM#WXFireLeaf`, `BG5500 EM#WXGibber`. Angles are in the spec table. Put a header comment in `scout.baf` like `world.baf`'s.
- [ ] **Step 4:** Run the check again. Expected: PASS, and the existing world checks still pass.
- [ ] **Step 5: Commit** `feat(scout-talk): fourteen place lines`.

### Task 2: Creature warnings and camp remarks

**Files:**
- Modify: `EM_Evelyn/bg1/baf/scout.baf`, `EM_Evelyn/lib/evelyn.tpa`, `EM_Evelyn/lib/config.tpa`, `bg1_scout_talk.tra`
- Test: `tools/tests/eet-checks.sh`

**Interfaces:**
- Consumes: `em_w_safe`, `EM#WTimer`, `em_w_gap` (Task 1 / v0.2.0), `EM#WRestOut`.
- Produces: `em_ws_safe` (evelyn.tpa), settings `em_ws_gap = 60` and `em_wc_gap = 7200` (config.tpa, with a comment each), globals `EM#WZ<Type>`, `EM#WCamp` (0-8), timers `EM#WZTimer`, `EM#WCampTimer`, latch `EM#WTimerStarted2`.

- [ ] **Step 1: Write the failing check.** Count `DisplayStringHead` blocks naming `EM#WZ[A-Z]`; expect 12. Each must contain `See([ENEMY.0.`, `CombatCounter(0)`, `InParty(Myself)` and both BG1 gates. Count blocks naming `Global("EM#WCamp","GLOBAL",k)` for k 0 to 7; expect 8. Each must contain `PartyRested()`, `AreaType(OUTDOOR)`, `Global("EM#WRestOut","GLOBAL",1)` and `RealGlobalTimerExpired("EM#WCampTimer"`. One block must set `EM#WTimerStarted2` to 1 and start both new timers.
- [ ] **Step 2:** Run the check; it fails.
- [ ] **Step 3: Add `em_ws_safe`** in `evelyn.tpa`, next to `em_w_safe`: `InParty(Myself)`, both BG1 gates, `IsValidForPartyDialogue(Myself)`, `!StateCheck(Myself,STATE_SLEEPING)`, `CombatCounter(0)`. No talk gates, because no window opens.
- [ ] **Step 4: Add the timer start block** at the top of `scout.baf`: `InParty(Myself)`, both gates, `Global("EM#WTimerStarted2","GLOBAL",0)`. It sets the latch to 1 and runs `RealSetGlobalTimer` for `EM#WZTimer` (`%em_ws_gap%`) and `EM#WCampTimer` (`%em_wc_gap%`). The world-block awk in `eet-checks.sh` skips blocks containing `EM#WTimerStarted`, which also matches `EM#WTimerStarted2`.
- [ ] **Step 5: Add 12 warning blocks**, `@6050-@6061`, each: `%em_ws_safe%`, `RealGlobalTimerExpired("EM#WZTimer","GLOBAL")`, `See([ENEMY.0.<RACE>])`, `Global("EM#WZ<Type>","GLOBAL",0)`, then set the global to 1, restart `EM#WZTimer`, and `DisplayStringHead(Myself,@60nn)`. Types: WOLF Wolf, ANKHEG Ankheg, BASILISK Basilisk, GIBBERLING Gibber, SPIDER Spider, ETTERCAP Ettercap, OGRE Ogre, BEAR Bear, WYVERN Wyvern, HOBGOBLIN Hobgob, CARRIONCRAWLER Crawler, DOPPLEGANGER Doppel. Each line is one practical tip in her voice. Put the warnings after the place lines, so a place line plays when no enemy is in sight.
- [ ] **Step 6: Add 8 camp blocks**, `@6100-@6107`, k from 0 to 7: `%em_w_safe%`, `RealGlobalTimerExpired("EM#WTimer","GLOBAL")`, `RealGlobalTimerExpired("EM#WCampTimer","GLOBAL")`, `PartyRested()`, `AreaType(OUTDOOR)`, `Global("EM#WRestOut","GLOBAL",1)`, `Global("EM#WCamp","GLOBAL",k)`. Each sets `EM#WCamp` to k+1, restarts both timers and plays `DisplayStringHead`. Topics in order: the site, wind and water, the watch order, morning tracks around the camp, weather tomorrow, a fox at the edge of the firelight, her father's camp rule, a quiet line about sleeping near friends.
- [ ] **Step 7:** Run the check; it passes.
- [ ] **Step 8: Commit** `feat(scout-talk): creature warnings and camp remarks`.

### Task 3: Four small dialogues

**Files:**
- Create: `EM_Evelyn/bg1/dlg/scout_world.d` (`APPEND ~EM#EVELJ~`, the same shape as `world.d`)
- Modify: `EM_Evelyn/lib/evelyn.tpa` (add `~EM_Evelyn/bg1/dlg/scout_world.d~` to the `COMPILE EVALUATE_BUFFER` list after `world.d`), `scout.baf`, `bg1_scout_talk.tra`
- Test: `tools/tests/eet-checks.sh`

**Interfaces:**
- Produces: globals `EM#WDCamp`, `EM#WDRoute`, `EM#WDCarnival`, `EM#WDAmbush` (0 not yet, 1 ready, 2 done); states `wd_camp`, `wd_route`, `wd_carnival`, `wd_ambush` (plus their reply states) in `EM#EVELJ`.

- [ ] **Step 1: Write the failing check.** For each of the four, assert that `$T3/EM#EVELJ.d` contains `SetGlobal("EM#<g>","GLOBAL",2)`. Assert one `StartDialog` block in `EM#EVELY.baf` that has all four `Global(...,1)` and `IsValidForPartyDialogue(Player1)`.
- [ ] **Step 2:** Run the check; it fails.
- [ ] **Step 3: Raise blocks** in `scout.baf`, before the warnings: `%em_w_safe%`, `RealGlobalTimerExpired("EM#WTimer","GLOBAL")`, the trigger, and `Global(g,0)`. Each sets `g` to 1 and `RealSetGlobalTimer("EM#WTimer","GLOBAL",3)`, as `world.baf` does. Triggers:
  - Camp: `GlobalGT("CHAPTER","GLOBAL",1)`, `TimeOfDay(NIGHT)`, `AreaType(OUTDOOR)`, `!AreaType(CITY)`, `!AreaCheck("%em_ar%2600")`, `!AreaCheck("%em_ar%2626")`, `!AreaCheck("%em_ar%1000")`.
  - Route: `AreaCheck("%em_ar%4300")`.
  - Carnival: `AreaCheck("%em_ar%4900")`.
  - Ambush: `AreaCheck("%em_ar%3800")`.
- [ ] **Step 4: Start block**, the same shape as `world.baf`'s: `OR(4)` over the four `Global(...,1)`, then `StartDialogueNoSet(Player1)` and a restart of `EM#WTimer` with `%em_w_gap2%`.
- [ ] **Step 5: Dialogue states.** Each start state carries `Global(g,1)` and the BG1 gates. `SAY @a = @b`. It has two replies, and each reply's action sets `g` to 2 and runs `RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)`. Each reply leads to one answer state that exits. The flirt reply (Camp and Route) carries `!Global("EM#FlirtEnd","GLOBAL",2)`. Text `@6150-@6189`, ten numbers per dialogue. Content as in the spec table, including the Carnival snare line.
- [ ] **Step 6:** Run the check; it passes, on bare EET as well.
- [ ] **Step 7: Commit** `feat(scout-talk): four small scout dialogues`.

### Task 4: Banters (13 new, Imoen rewrite)

**Files:**
- Create: `EM_Evelyn/bg1/dlg/scout_banters.d`
- Modify: `EM_Evelyn/lib/platform.tpa` (add `BFALDO BSHART BALORA BELDOT` to the banter `ACTION_FOR_EACH`), `EM_Evelyn/lib/banters.tpa` (`COMPILE EVALUATE_BUFFER ~EM_Evelyn/bg1/dlg/scout_banters.d~` after `vanilla_banters.d`, and the header comment), `EM_Evelyn/bg1/dlg/vanilla_banters.d` (Imoen 1), `EM_Evelyn/tra/english/bg1_vbanters.tra` (`@1500-@1515`), `bg1_scout_talk.tra`
- Test: `tools/tests/banter_states.py`, `tools/tests/eet-checks.sh` (copy list), `tools/tests/eet-files.txt`

**Interfaces:**
- Consumes: `%em_vb_o_X%`/`%em_vb_c_X%`, `%em_dlg_X%`, `EM#BTimer`, `%em_banter_delay%`.
- Produces: counters `EM#VFaldorn`, `EM#VSharteel` (0-2), `EM#VAlora`, `EM#VEldoth` (0-1); the existing counters for Minsc, Jaheira, Kivan, Coran and Edwin go to 3, Safana and Montaron to 2.

- [ ] **Step 1: Write the failing test.** In `banter_states.py`, set the `VANILLA` order strings and gates. Imoen `"CC"`, Jaheira `"CEC"`, Minsc `"CEC"`, Kivan `"CEE"`, Coran `"CEC"`, Edwin `"CEC"`, Safana `"EC"`, Montaron `"EC"`. New: Faldorn `("BFALDO","FALDORN","CE")`, Sharteel `("BSHART","SHARTEEL","CE")`, Alora `("BALORA","ALORA","C")`, Eldoth `("BELDOT","ELDOTH","E")`. The gate by index: n 1 wants `GlobalGT("CHAPTER","GLOBAL",2)`, n 2 wants `GlobalGT("CHAPTER","GLOBAL",3)`. Add `BFALDO BSHART BALORA BELDOT` to the copy loop in `eet-checks.sh`, and add `# patched: BFALDO.DLG`, `BSHART.DLG`, `BALORA.DLG` and `BELDOT.DLG` to `eet-files.txt`.
- [ ] **Step 2:** Run check-install on bare; it fails on Imoen 1, the missing third banters and the new companions.
- [ ] **Step 3: Rewrite Imoen 1** in `vanilla_banters.d`: Imoen opens (`~%em_dlg_BIMOEN%~`, the trigger tests `"EM#EVELY"`), and the text is `@1500-@1515`. Imoen asks Evelyn to open the DO NOT OPEN chest, and the joke turns: Evelyn is the lockpick now and Imoen the cheering section. Update the order comment in the header.
- [ ] **Step 4: Write `scout_banters.d`.** One `%em_vb_o_X%`/`%em_vb_c_X%` block per companion, CHAINs in the style of `vanilla_banters.d`. The opening `DO` increments the counter and sets `EM#BTimer`. Each banter is 6 to 9 lines, with the topics from the spec table and 16 numbers each from `@6250`: Minsc3 6250, Jaheira3 6266, Kivan3 6282, Faldorn1 6298, Faldorn2 6314, Sharteel1 6330, Sharteel2 6346, Safana2 6362, Coran3 6378, Montaron2 6394, Edwin3 6410, Alora1 6426, Eldoth1 6442.
- [ ] **Step 5:** Run check-install on bare and on `bg2ee-evelyn`; it passes. Then decompile `BFALDO` and read the chain to check the order of the speakers.
- [ ] **Step 6: Commit** `feat(scout-talk): thirteen banters and Imoen's lockpick rewrite`.

### Task 5: Interjections with Alatos

The spec named Black Lily (`BLACKL`). In BG1 she is only the guild fence, a store with no job, so both interjections go to Alatos (builder's call, see the decompile of `ALATOS.DLG`).

**Files:**
- Modify: `EM_Evelyn/bg1/dlg/interjections.d`, `EM_Evelyn/tra/english/bg1_interjections.tra` (`@1028`, `@1029`), `EM_Evelyn/lib/platform.tpa` (`ALATOS` in the `em_dlg_` list)
- Test: `tools/tests/interjections_check.py` (`TARGETS`), `tools/tests/eet-files.txt` (`# patched: ALATOS.DLG`), the copy list in `eet-checks.sh` for interjection targets

- [ ] **Step 1: Write the failing test.** Add `("ALATOS", "1", "Alatos")` and `("ALATOS", "10", "Alatos2")` to `TARGETS`, plus the patched line and the copy entry.
- [ ] **Step 2:** Run it; it fails.
- [ ] **Step 3:** Add `I_C_T2 ~%em_dlg_ALATOS%~ 1 EM#IAlatos` (`@1028`: she is a scout, not a guild thief, with a joke; the lockpicks are for doors that won't listen) and `I_C_T2 ~%em_dlg_ALATOS%~ 10 EM#IAlatos2` (`@1029`: unease about the burglary she just agreed to, no joke). Use the same guard as the other interjections. State 1's replies carry no actions. State 10 has one action transition: `I_C_T2` keeps it with Alatos.
- [ ] **Step 4:** Run the check; it passes.
- [ ] **Step 5: Commit** `feat(scout-talk): Evelyn and Alatos`.

### Task 6: Documents, version, merge, draft release

**Files:** `EM_Evelyn/EM_Evelyn.tp2` (`VERSION ~v0.6.0~`), `README.md`, `DEVELOPMENT.md`, `ROADMAP.md`, `docs/superpowers/specs/...` (status: approved)

- [ ] **Step 1: DEVELOPMENT.md.** Update the text ranges row (`bg1_scout_talk.tra @6000-@6999`; interjections in use to 1029; vbanters 1500-1515 Imoen), the globals table (`EM#WX*`, `EM#WZ*`, `EM#WCamp`, `EM#WZTimer`, `EM#WCampTimer`, `EM#WTimerStarted2`, the four `EM#WD*`, the new `EM#V*`, `EM#IAlatos*`), add a "Scout dialogue (v0.6.0)" section with the warning and camp rules, and add an in-game checklist (console shortcuts for each piece) to the in-game checklist.
- [ ] **Step 2: ROADMAP.md** gets a v0.6.0 section under Done, and the Next item is ticked. **README.md** gets the latest-release line (v0.6.0 first) and the zip name. The README must not say anything about testing.
- [ ] **Step 3:** Run the full check on both games:
  `tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh`
  `tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn-bare tools/tests/eet-files.txt tools/tests/eet-checks.sh`
  Expected: both exit 0.
- [ ] **Step 4: Commit** `docs: Scout dialogue (v0.6.0)`. Then, in the main checkout (already on `main`, no switch), run `git merge --no-ff feat/scout-dialogue -m "Merge feat/scout-dialogue: Scout dialogue (v0.6.0)"` and push `main`.
- [ ] **Step 5:** `tools/package.sh` creates `dist/EM_Evelyn-v0.6.0.zip`. Then run `gh release create v0.6.0 dist/EM_Evelyn-v0.6.0.zip --draft --title "Evelyn Marlowe v0.6.0: <title>" --notes-file <notes>`. The notes say what's new and how to install, in the style of v0.5.0's notes, with no testing section.
