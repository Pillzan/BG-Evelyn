# Evelyn v0.2.0 (more of her in BG1) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make Evelyn feel more alive in BG1 on EET: world comments, banters with vanilla companions, six more talks and about fifteen more interjections, released as v0.2.0.

**Architecture:** Everything goes into the main component 0 of `EM_Evelyn` (approach A). New files: `bg1/baf/world.baf` (appended to her override script), `bg1/dlg/world.d`, `bg1/dlg/vanilla_banters.d`; `talks.d` and `interjections.d` grow. Text in new `.tra` files.

**Tech Stack:** WeiDU v251, D/BAF/TP2, the existing `tools/tests` harness.

**Spec:** `Evelyn/docs/superpowers/specs/2026-12-08-evelyn-bg1-expansion-design.md` (v0.1.0 spec and plan still bind: `2026-12-08-evelyn-bg1-eet-design.md`, `docs/superpowers/plans/2026-12-08-evelyn-bg1-eet.md` Global Constraints).

## Global Constraints

- All v0.1.0 Global Constraints: prefix `EM#`, resource names ≤ 8 chars, script name `EM#EVELY`, text only in `.tra`, no `*` in tra strings, patch in place, BG1 gates `GlobalLT("CHAPTER","GLOBAL",8)` + `Global("SOD_fromimport","GLOBAL",0)` on every new block/state, EET names via `platform.tpa`, never write `ED#`/`IS#` globals, commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`, never commit `bg1_mature.tra`, `docs/dialogues_mature.md` or `*.pages`.
- Non-reply transitions are evaluated bottom-up: several conditional transitions in one state must be mutually exclusive.
- `I_C_T2` (never plain `I_C_T`) for every new interjection.
- Tone (author): every piece mixes humour, seriousness and flirting where it fits; voice per `docs/dialogues.md`. Vanilla companions sound like themselves.
- **Light testing (author):** per task, compile, run `tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh` once and the same on `~/Games/EET/bg2ee-evelyn-bare`; adjust existing assertions whose counts change. No new Python checkers. No TDD red step required.
- String ranges: keep v0.1.0's; new: `bg1_world.tra` @1200–1499, `bg1_vbanters.tra` @1500–1999, interjections continue in `bg1_interjections.tra` @1013–1199, new talks in `bg1_talks.tra` @480–699.
- Branch `feat/v0.2` in `/Users/oscarternstrom/github/Baldursgate1Mods/Evelyn`.

## Review Focus

1. Two world comments, or a comment and a talk, firing in the same second: at most one line per script pass, and never during combat or while a dialogue is open.
2. A comment area visited before she joined: the comment must still play once on her first visit with the party, not never.
3. A vanilla companion's banter file missing or renamed on EET: no compile error, the pair is just skipped.
4. Renumbered talks: `EM#Talk` steps, chapter gates and the flirt counter stay consistent with talk 9, the 18+ component (`EM#Talk` ≥ 6 for joke 1; it must still mean "after the kiss-joke talk") and the queue logic.
5. An interjection on a state whose transitions carry `Enemy()` or `EscapeArea`: `I_C_T2` keeps them with the original speaker.

---

### Task 1: World comments

**Files:** Create `EM_Evelyn/bg1/baf/world.baf`, `EM_Evelyn/bg1/dlg/world.d`, `EM_Evelyn/tra/english/bg1_world.tra`. Modify `EM_Evelyn/lib/evelyn.tpa` (compile and `EXTEND_BOTTOM` her script, add tra to the tp2 `LANGUAGE` block), `tools/tests/eet-checks.sh` (one check: every world block carries `InParty(Myself)`, `CombatCounter(0)`, the BG1 gates and its own once-global).

**Interfaces:** Produces globals `EM#W<Area>` (0/1) per one-liner and `EM#WD<Name>` (0 ready/1 ready/2 done) per small dialogue; `EM#WTimer` real-time gap.

- [ ] **Step 1:** List the EET codes for each place in the spec's world comment list (read area names from the game, e.g. `BG3300` Beregost, `BG2600` Candlekeep). Drop places that do not exist; record the list in a comment in `world.baf`.
- [ ] **Step 2:** One-liner block per place: `InParty(Myself)`, `AreaCheck("<code>")`, `Global("EM#W<Area>","GLOBAL",0)`, `CombatCounter(0)`, `!See([ENEMY])`, `RealGlobalTimerExpired("EM#WTimer","GLOBAL")`, both BG1 gates → `SetGlobal(...,1)`, `RealSetGlobalTimer("EM#WTimer","GLOBAL",60)`, `DisplayStringHead(Myself,@<n>)`. Event comments (first outdoor rest, first inn rest, low health, Chapter 3/5/6 starts) use the matching trigger instead of `AreaCheck`. About 30 lines of 1–2 sentences.
- [ ] **Step 3:** Small dialogues (Nashkel, Cloakwood, Baldur's Gate, Candlekeep return, Durlag's Tower): a raise block like Step 2 sets `EM#WD<Name>` 1; one start block `StartDialogueNoSet(Player1)` that also needs no other talk ready (`!Global("EM#Talk9","GLOBAL",1)` and `EM#Talk` even); states in `EM#EVELJ` via `world.d`, 2–4 lines, at most one player reply set, ending at `EM#WD<Name>` 2.
- [ ] **Step 4:** Compile, run check-install on both clones. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Evelyn's world comments`.

### Task 2: Six more talks (one counter, renumbered)

**Files:** Modify `EM_Evelyn/bg1/dlg/talks.d`, `EM_Evelyn/bg1/baf/EM#EVELY.baf` (raise blocks), `EM_Evelyn/tra/english/bg1_talks.tra`, `EM_Evelyn/bg1/dlg/talk9.d` and `EM_Evelyn/lib/mature.tpa`/`bg1/baf/mature.baf` only where they read `EM#Talk` values, `tools/tests/talks_check.py` and `eet-checks.sh` counts.

**Interfaces:** `EM#Talk` now runs 1..27 odd = talk n ready, 28 = all done (14 ordinary talks). `EM#Flirt` 0–6.

New talks, inserted in chapter order (any / CHAPTER 3+ / CHAPTER 5+ as noted), F = flirt step (+1 `EM#Flirt`, only while `EM#FlirtEnd` 0, plus a friendship reply that sets `EM#FlirtEnd` 2):

| New talk | Gate | Topic |
|---|---|---|
| A | any | A song by the fire (humour, then something sincere) |
| B | any | Writing a letter home together (humour) |
| C | CHAPTER 3+ | Teaching the protagonist to track (F) |
| D | CHAPTER 3+ | A quarrel after she trusted the wrong person (serious) |
| E | CHAPTER 5+ | Asking the protagonist's dreams |
| F | CHAPTER 5+ | A near miss in combat scares her into honesty (F) |

- [ ] **Step 1:** Insert A and B after old talk 2, C and D after old talk 6, E and F after old talk 8; renumber states and raise blocks so the gates still read in chapter order.
- [ ] **Step 2:** Update every reader of `EM#Talk`: talk 9 timer (`GlobalGT("EM#Talk","GLOBAL",7)` must still mean "old talk 4 done"; it becomes the new number of that talk), the 18+ joke 1 gate (`EM#Talk` ≥ 6 meant "talk 3 done"; keep that meaning), and the comments.
- [ ] **Step 3:** Update `talks_check.py` and `eet-checks.sh` counts (14 talks, 6 flirt talks).
- [ ] **Step 4:** Compile, run check-install on both clones (and once with `EM_MATURE=1`). Expected: PASS.
- [ ] **Step 5:** Commit `feat: add six more talks with the player`.

### Task 3: Banters with vanilla companions

**Files:** Create `EM_Evelyn/bg1/dlg/vanilla_banters.d`, `EM_Evelyn/tra/english/bg1_vbanters.tra`. Modify `EM_Evelyn/lib/platform.tpa` (`$em_dlg` entries for each banter file), `EM_Evelyn/lib/banters.tpa` (compile each pair only if the companion's banter file exists), `eet-files.txt` (`# patched:` lines), `eet-checks.sh` (count of openings).

**Interfaces:** Globals `EM#V<Name>` 0..2 per companion (banters played), shared `EM#BTimer`.

Pairs: two each with Imoen (`IMOEN2`), Jaheira, Khalid, Minsc (and Boo), Kivan, Coran, Viconia, Edwin; one each with Dynaheir, Branwen, Ajantis, Safana, Garrick, Xzar, Montaron, Kagain, Tiax. Banter 2 of a pair needs `CHAPTER` 3+. Alternate openers; the companion's openings are `CHAIN`ed into its BG1 banter file (find the EET name of each: some carry `_`; Imoen's BG1 file on EET is checked first).

- [ ] **Step 1:** Resolve each companion's script name and BG1 banter file on EET; drop any pair whose file is missing and note it.
- [ ] **Step 2:** Write the banters (4–8 lines each) with the triggers of `elara.d` (partner `InParty`, `IsValidForPartyDialogue`, `See`, `RealGlobalTimerExpired("EM#BTimer")`, BG1 gates, counter).
- [ ] **Step 3:** Compile, run check-install on both clones. Expected: PASS and uninstall restores every patched banter file.
- [ ] **Step 4:** Commit `feat: add banters with vanilla BG1 companions`.

### Task 4: More interjections

**Files:** Modify `EM_Evelyn/bg1/dlg/interjections.d`, `EM_Evelyn/tra/english/bg1_interjections.tra`, `EM_Evelyn/lib/platform.tpa`, `eet-files.txt`, `eet-checks.sh` (count, hostile-action check already covers new ones).

- [ ] **Step 1:** For each target in the spec (druids/Faldorn, the Larswood hermit druid, Kagain's caravan, Firebead, Charleston Nib, Mendas/Ice Island, Drienne, Albert and Rufie, Bassilus' victims at the temple, the Gullykin ogre-mage, Rieltar, Ramazith, Brielbara, the Flaming Fist arrest), decompile on `bg2ee-evelyn`, pick the state that carries the moment, and drop or replace targets that do not fit. Aim for 14–16.
- [ ] **Step 2:** Add one `I_C_T2` each with `InParty("EM#EVELY")`, `IsValidForPartyDialogue("EM#EVELY")`, `Global("EM#I<Name>","GLOBAL",0)` and the BG1 gates. 1–3 lines each; serious targets get no jokes.
- [ ] **Step 3:** Compile, run check-install on both clones. Expected: PASS.
- [ ] **Step 4:** Commit `feat: add more BG1 interjections`.

### Task 5: Docs and release v0.2.0

**Files:** Modify `EM_Evelyn/EM_Evelyn.tp2` (`VERSION ~v0.2.0~`), `README.md`, `DEVELOPMENT.md` (new globals, ranges, files), `CROSSMOD.md` (if new stable globals), `ROADMAP.md`.

- [ ] **Step 1:** Update the docs and the version.
- [ ] **Step 2:** Run check-install on both clones and once with `EM_MATURE=1`. Expected: three PASS.
- [ ] **Step 3:** Commit `docs: v0.2.0`. Merge `feat/v0.2` into `main` (fast-forward), push `main` and the branch, run `tools/package.sh`, check `unzip -l` has no mature or `.pages` files, and create GitHub release `v0.2.0` on `Pillzan/BG-Evelyn` with the zip and notes in the style of v0.1.0 (no testing section). The author approved repo, merge and release steps.
- [ ] **Step 4:** Leave `~/Games/EET/bg2ee-evelyn` installed with `EM_MATURE=1`.
