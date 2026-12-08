# Evelyn Marlowe v1 (BG1 on EET) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A joinable Evelyn Marlowe in the BG1 part of EET: recruitment in Beregost, 9 talks with a joking flirt track, banters with Elara and Isolde, BG1 interjections, and an optional local-only component with two 18+ jokes.

**Architecture:** A new WeiDU mod `Evelyn/EM_Evelyn/` modelled on Elara's EET component (`Elara/ED_Elara`, components 0 and 3) but with one main component (`GAME_IS eet`, refused once `EET_end` is installed) and one optional 18+ component. Text lives in `.tra`, dialogue in `.d`, scripts in `.baf`, settings in `lib/config.tpa`. Every task is verified by a shell test harness copied from Roderick and Elara (`tools/tests/check-install.sh` + `eet-checks.sh`) that installs on an APFS clone of the EET game, decompiles, asserts, and uninstalls.

**Tech Stack:** WeiDU v251 (macOS ARM64, `tools/weidu/weidu`), WeiDU D/BAF/TP2, POSIX sh, Python 3 (Pillow for portraits, `-I` for test helpers).

**Spec:** `Evelyn/docs/superpowers/specs/2026-12-08-evelyn-bg1-eet-design.md`. Tone: `Evelyn/docs/dialogues.md` (approved). 18+ draft: `Evelyn/docs/dialogues_mature.md` (local only). Character reference: `Evelyn/Evelyn-Marlowe-Companion-Design.md`. Shared rules: `Baldursgate1Mods/CLAUDE.md`.

## Global Constraints

- Prefix `EM#` on every new resource and global. Resource names are at most 8 characters.
- All player-visible text in `EM_Evelyn/tra/english/*.tra`; never in `.tp2`, `.tpa`, `.d` or `.baf`.
- Patch vanilla and other mods in place only: `APPEND`, `EXTEND_TOP`, `CHAIN`, `I_C_T`. Never overwrite a vanilla file.
- Creatures are made with `CREATE CRE` (Evelyn) or copied from a vanilla commoner and fully reset (Pell), never from another NPC.
- One main component: `REQUIRE_PREDICATE GAME_IS ~eet~` and `REQUIRE_PREDICATE !MOD_IS_INSTALLED ~EET_END/EET_END.TP2~ ~0~`.
- Every BG1 talk raise/start block, every banter opening, every `I_C_T` and the spawn carry `GlobalLT("CHAPTER","GLOBAL",8)`; talk and banter blocks also carry `Global("SOD_fromimport","GLOBAL",0)`.
- EET names: BG1 areas `BGxxxx`; BG1 post/join/dream table `BGDIALOG.2DA`; BG1 banter table `BGBANTER.2DA`; Imoen's BG1 script name `IMOEN2`; BG1 dialogues EET renamed get `_` (resolve each target like Elara's `ed_dlg_<NAME>` in `Elara/ED_Elara/lib/platform.tpa`).
- Crossmod: Elara = script name `ED#ELARA`, banter file `ED#ELARB`; Isolde = `IS#ISOL`, `IS#ISOLB`. Read only `ED#ElaraFlirt`, `ED#ElaraFlirtEnd`, `IS#Flirt`, `IS#FlirtEnd`, `ED#ElaraTalk9`, `IS#Talk9`. Never write their globals.
- Install order on EET: Elara, Isolde, Evelyn, `EET_end`.
- Repo and release zips stay SFW: `tra/english/bg1_mature.tra` and `docs/dialogues_mature.md` are gitignored and never packaged.
- Voice of the text follows `docs/dialogues.md`: warm, cheeky, naive about people, sharp about the wilderness, quiet when something is not funny. English only.
- Commits are local; do not create or push a GitHub repo (ask the author first). End each commit message with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Fixed names

| Name | What |
|---|---|
| `EM#EVELY` | CRE, script name, first-meeting DLG, override BCS |
| `EM#EVELP` / `EM#EVELJ` / `EM#EVELB` / `EM#EVELD` | post, joined, banter DLG; dream BCS (empty) |
| `EM#PELL` | Pell the trader: CRE, DLG |
| `EM#BOW` | Marlowe's Hunting Bow (copy of the BG1 Long Bow, own name/description, opcode 319 power 1 param2 11 resource `EM#EVELY`) |
| `EM#EVELL/M/S.BMP` | portraits 210×330, 169×266, 54×84 |

Globals (all `GLOBAL`): `EM#Spawned` 0/1 · `EM#Met` 0/1 · `EM#Pell` 0 none, 1 player helped, 2 player watched/stayed out · `EM#KickedOut` 0/1 · `EM#Talk` even waiting, odd ready, 16 done · `EM#TalkTimer`, `EM#TalkTimerStarted` · `EM#Flirt` 0–4 · `EM#FlirtEnd` 0 none, 1 confirmed, 2 friendship · `EM#Talk9` 0/1 ready/2 done · `EM#Talk9Timer`, `EM#Talk9TimerStarted` · `EM#BElara` 0–6, `EM#BIsolde` 0–6, `EM#BTrio` 0–2, `EM#BQueueE`, `EM#BQueueI` 0/1, `EM#BTimer` · `EM#I<Name>` per interjection · `EM#Mature` 0–4 (18+ jokes: 1 joke 1 ready, 2 done, 3 joke 2 ready, 4 done) · `EM#Scene1`, `EM#Scene2`, `EM#Scene3` 0 none, 1 ready, 2 played (18+ scenes).

String ranges: `setup.tra` 1–99 · `bg1_evelyn.tra` 100–299 (meeting, Pell, post, item) · `bg1_talks.tra` 300–699 · `bg1_banters.tra` 700–999 (Elara 700–799, Isolde 800–899, trio and queue 900–999) · `bg1_interjections.tra` 1000–1199 · `bg1_mature.tra` 5000–5099.

Config (`lib/config.tpa`): `em_spawn_area` `BG3300`, `em_spawn_x/y/face`, `em_wait_area` `BG3300` + point, `em_voice` (one of `BGFEML1`–`BGFEML6`, not Elara's or Isolde's; comment says the author can change it), `em_talk_delay` 2700, `em_talk9_delay` 600, `em_banter_delay` 1200.

## Review Focus

1. Evelyn recruited while Elara or Isolde is also in the party with their talk 9 ready at the same moment: hers must wait (`ED#ElaraTalk9`/`IS#Talk9` = 1 blocks hers) and never start two dialogues at once.
2. The party reaches the SoD transition with Evelyn in it: she leaves silently and is destroyed; no copy remains in BG1 areas, nothing breaks SoD.
3. Elara or Isolde mods absent (bare EET): the mod installs, no `ED#ELARB`/`IS#ISOLB` reference compiles, no missing-file error.
4. Party full when the player says yes in Beregost: she declines kindly and stays; she can still be recruited later until Chapter 7.
5. Dismissed in Candlekeep or a dungeon: no "wait here" in `BG26xx`; "go back to Beregost" always works.

Each line's test is in the task that owns the code (Tasks 3, 4, 5, 6).

---

### Task 1: Repo, tools and an install that does almost nothing

**Files:**
- Create: `Evelyn/.gitignore`, `Evelyn/EM_Evelyn/EM_Evelyn.tp2`, `Evelyn/EM_Evelyn/lib/config.tpa`, `Evelyn/EM_Evelyn/lib/platform.tpa`, `Evelyn/EM_Evelyn/tra/english/setup.tra`, `Evelyn/EM_Evelyn/portraits/EM#EVELL.bmp` (+M, S)
- Create (copy and adapt from Roderick): `Evelyn/tools/weidu/` (binary + `COPYING`), `Evelyn/tools/dev-install.sh`, `Evelyn/tools/make_portraits.py`, `Evelyn/tools/package.sh`, `Evelyn/tools/tests/check-install.sh`
- Create: `Evelyn/tools/tests/eet-files.txt`, `Evelyn/tools/tests/eet-checks.sh`

**Interfaces:**
- Produces: `tools/dev-install.sh GAME_DIR [install|uninstall|reinstall]` (EET only; refuses BG:EE and BG2:EE; wraps `EET_end` uninstall/reinstall), `tools/tests/check-install.sh GAME_DIR tools/tests/eet-files.txt tools/tests/eet-checks.sh`, `eet-checks.sh` with `fail()` and a decompile folder `$TMP` that later tasks extend. Env `EM_MATURE=1` makes `dev-install.sh` also install component 1.
- Produces: tp2 component 0 label `EM_Evelyn_EET`, component 1 label `EM_Evelyn_Mature` (added in Task 6).

- [ ] **Step 1:** `cd Evelyn && git init`; `.gitignore` = `CLAUDE.md`, `dist/`, `tools/dl/`, `.DS_Store`, `__pycache__/`, `docs/dialogues_mature.md`, `EM_Evelyn/tra/english/bg1_mature.tra`.
- [ ] **Step 2:** Make the test clones (APFS, instant): `cp -c -R ~/Games/EET/bg2ee-roderick ~/Games/EET/bg2ee-evelyn` and `cp -c -R ~/Games/EET/bg2ee-roderick-bare ~/Games/EET/bg2ee-evelyn-bare`. Never install into `~/Games/EET/bg2ee`. Confirm `bg2ee-evelyn/WeiDU.log` lists ED_Elara #3 and IS_Isolde #3 before `EET_END`, and the bare one lists neither.
- [ ] **Step 3:** Copy and adapt the tools (mod name `EM_Evelyn`, prefix `EM#`, single EET component 0; component 1 only with `EM_MATURE=1`). `make_portraits.py` reads `Evelyn/Evelyn.png` and writes the three 24-bit BMPs.
- [ ] **Step 4:** Write the failing check: `eet-files.txt` lists `EM#EVELL.BMP`, `EM#EVELM.BMP`, `EM#EVELS.BMP`; `eet-checks.sh` asserts WeiDU.log has `~EM_EVELYN/EM_EVELYN.TP2~ #0 #0` before `EET_END`.
- [ ] **Step 5:** Run `tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh`. Expected: FAIL (no tp2).
- [ ] **Step 6:** Write `EM_Evelyn.tp2` (header like Roderick's, `VERSION ~v0.1.0~`, `LANGUAGE` loading every `.tra` that exists, component 0 with both `REQUIRE_PREDICATE`s, copies the portraits), `platform.tpa` (EET-only values: `em_ar` `BG`, `em_dlg_<NAME>` resolution, `em_imoen` `IMOEN2`) and `config.tpa` (values from "Fixed names").
- [ ] **Step 7:** Run the check again. Expected: `PASS`, and the folder is left as found (WeiDU.log unchanged, `EET_end` reinstalled).
- [ ] **Step 8:** Commit `chore: scaffold EM_Evelyn with EET install and test harness`.

### Task 2: Evelyn the creature, her bow, and the tables

**Files:**
- Create: `EM_Evelyn/lib/evelyn.tpa`, `EM_Evelyn/bg1/baf/EM#EVELD.baf`, `tools/tests/cre.py` (copy from Roderick)
- Modify: `EM_Evelyn.tp2` (component 0 includes `lib/evelyn.tpa`), `tra/english/bg1_evelyn.tra` (names, biography, bow), `eet-files.txt`, `eet-checks.sh`

**Interfaces:**
- Produces: `EM#EVELY.CRE` (script name `EM#EVELY`, dialogue `EM#EVELY`, override script `EM#EVELY`, default script slot empty), `EM#BOW.ITM`, rows `BGDIALOG.2DA` = `EM#EVELY EM#EVELP EM#EVELJ EM#EVELD`, `BGBANTER.2DA` = `EM#EVELY EM#EVELB`. No rows in `BDDIALOG`, `PDIALOG`, `25DIALOG`, `BDBANTER`, `INTERDIA`, `25BANTER`.

- [ ] **Step 1: Failing checks in `eet-checks.sh`** (via `cre.py`): CRE level 1; class Ranger; kit Archer (value from `KIT.IDS`); alignment Neutral Good; female human; STR 15 DEX 18 CON 16 INT 12 WIS 14 CHA 13; script name `EM#EVELY`; small/large portraits `EM#EVELS`/`EM#EVELL`; soundset strrefs equal the `em_voice` column of `CHARSND.2DA`; `EM#BOW` in a weapon slot and has an opcode 319 effect with resource `EM#EVELY`; the BGDIALOG and BGBANTER rows above exist; no `EM#EVELY` row in the six other tables.
- [ ] **Step 2:** Run check-install. Expected: FAIL on the CRE checks.
- [ ] **Step 3:** Write `lib/evelyn.tpa`: `CREATE CRE` with the values above; proficiencies (opcode 233: longbow ★★, short sword ★), class innates from the Ranger `CLAB*.2DA`, saves from `SAVE*.2DA` (Elara's `lib/bg1.tpa` is the pattern); items `EM#BOW`, BG1 arrows, a short sword, leather armour, 2 healing potions (use EET BG1 item names, checking for `A`/`_` suffixes); `EM#BOW` copied from the BG1 Long Bow with name/description from `bg1_evelyn.tra`; dream script compiled empty; table `APPEND`s with `UNLESS`.
- [ ] **Step 4:** Run check-install. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Evelyn's creature, bow and NPC table rows`.

### Task 3: Meeting in Beregost, Pell, recruitment and dismissal

**Files:**
- Create: `EM_Evelyn/bg1/baf/spawn.baf`, `EM_Evelyn/bg1/baf/EM#EVELY.baf` (first part), `EM_Evelyn/bg1/baf/EM#PELL.baf`, `EM_Evelyn/bg1/dlg/EM#EVELY.d`, `EM_Evelyn/bg1/dlg/EM#EVELP.d`, `EM_Evelyn/bg1/dlg/EM#PELL.d`
- Modify: `lib/evelyn.tpa`, `lib/config.tpa` (spawn and wait points), `tra/english/bg1_evelyn.tra`, `eet-files.txt`, `eet-checks.sh`

**Interfaces:**
- Consumes: `EM#EVELY.CRE`, config `em_spawn_*`, `em_wait_*`.
- Produces: `EM#Spawned`, `EM#Met`, `EM#Pell`, `EM#KickedOut`; `EM#EVELY.BCS` exists (Task 4 adds blocks to the same `.baf`).

- [ ] **Step 1: Pick the spawn point.** Read the script name from the `BG3300.ARE` header. Choose a spot outside an inn in Beregost, near a natural stall position, and check it against `BG3300SR.BMP`, actors, doors and entrances the way `Elara/ED_Elara/lib/config.tpa` documents its point. Pell stands 1–2 tiles beside her. Write the evidence in the config comment.
- [ ] **Step 2: Failing checks:** the BG3300 area script (or the created one) has the spawn block with `Global("EM#Spawned","GLOBAL",0)`, `GlobalLT("CHAPTER","GLOBAL",8)`, `CreateCreature("EM#EVELY",...)` and `CreateCreature("EM#PELL",...)`; decompiled `EM#EVELY.d` has three player replies at the trader moment that set `EM#Pell` 1 or 2; every branch reaches the join offer; the join reply has a party-full branch (`NumInPartyGT(5)` → line, no join); `EM#EVELP.d` offers "wait here" only with `!AreaCheck("BG26xx")`-style triggers for all Candlekeep areas, and always offers "go back to Beregost" and "rejoin"; `EM#PELL.CRE` is NEUTRAL with dialogue `EM#PELL`; `uninstall` restores the area script SHA (`# patched:` line in `eet-files.txt`).
- [ ] **Step 3:** Run check-install. Expected: FAIL.
- [ ] **Step 4:** Implement. Text follows section 1 of `docs/dialogues.md` (Pell lines via `CHAIN` `== EM#PELL`; both trader outcomes; the three answers to "would you happen to be one"; decline keeps her in place). Spawn via `EXTEND_TOP` or create the script if the ARE names a missing one (Elara's `lib/bg1.tpa` lines 160–180). Pell: copy a vanilla BG1 commoner CRE, reset name/script/dialogue/items, NEUTRAL; after the scene one short line. `EM#EVELY.baf` first blocks: never-joined Evelyn and Pell `DestroySelf()` when `GlobalGT("CHAPTER","GLOBAL",7)` (Elara's block with `EM#TalkTimerStarted` 0 as "never joined").
- [ ] **Step 5:** Run check-install. Expected: PASS.
- [ ] **Step 6:** Commit `feat: meet and recruit Evelyn in Beregost`.

### Task 4: Talks 1–8, the flirt counter, and leaving at the end of BG1

**Files:**
- Create: `EM_Evelyn/bg1/dlg/talks.d`, `tools/tests/chapter-gate.sh` (adapted from Elara's)
- Modify: `EM_Evelyn/bg1/baf/EM#EVELY.baf`, `tra/english/bg1_talks.tra`, `eet-checks.sh`

**Interfaces:**
- Consumes: `EM#EVELY.BCS`, config `em_talk_delay`.
- Produces: `EM#Talk`, `EM#TalkTimer(Started)`, `EM#Flirt`, the joined file `EM#EVELJ` (states appended by Tasks 5, 6, 7).

Talk topics (each one `CHAIN`/state block in `talks.d`; F = has flirt replies that add 1 to `EM#Flirt`, plus a "keep it a friendship" reply that sets `EM#FlirtEnd` 2):

| # | Gate | Topic |
|---|---|---|
| 1 | any | Why she left home: "the same sun over the same trees"; she gives the protagonist a nickname |
| 2 | any | Her father's bow; an archery challenge, she wins and gloats (F, light) |
| 3 | any | The campfire kiss joke, as in `dialogues.md` section 2 (F) |
| 4 | CHAPTER 3+ | She was fooled again (the trader, a beggar); trust; she asks about Gorion and stops joking |
| 5 | CHAPTER 3+ | Letters home that exaggerate; she asks about Candlekeep (F) |
| 6 | CHAPTER 3+ | Night watch, stars, Mielikki; she gets flustered when the protagonist is close (F) |
| 7 | CHAPTER 5+ | Baldur's Gate: wonder, then the poor quarter; growing wiser without losing joy |
| 8 | CHAPTER 5+ | After a hard fight she admits her fear: an unfinished life. She does not joke |

Flirt replies are offered only while `EM#FlirtEnd` is 0; open to every protagonist.

- [ ] **Step 1: Failing checks:** for each `EM#Talk` odd value 1,3,…,15 exactly one start state in `EM#EVELJ` with the chapter gate of the table; every raise block in `EM#EVELY.baf` has `RealGlobalTimerExpired("EM#TalkTimer","GLOBAL")`, `InParty(Myself)`, `IsValidForPartyDialogue`, `!StateCheck(Myself,STATE_SLEEPING)`, `CombatCounter(0)`, `!See([ENEMY])` and both BG1 gates (`chapter-gate.sh`); no start block fires while `ED#ElaraTalk9` or `IS#Talk9` is 1 (Review Focus 1); four talks (2, 3, 5, 6) contain `IncrementGlobal("EM#Flirt","GLOBAL",1)`; the SoD-exit block exists (below).
- [ ] **Step 2: Research the SoD transition.** Decompile `BDSODTRN.BCS` and EET's `K#TELBGT.BCS` and confirm what keeps party members across. Then write the failing check for a block in `EM#EVELY.baf`: `InParty(Myself)` and (`Global("SOD_fromimport","GLOBAL",1)` or `GlobalGT("CHAPTER","GLOBAL",7)`) → `LeaveParty()`, `DestroySelf()`, no dialogue (Review Focus 2). Record the finding in `DEVELOPMENT.md` notes (Task 8).
- [ ] **Step 3:** Run check-install. Expected: FAIL.
- [ ] **Step 4:** Implement the talk scheduler (Elara's `bg1/baf/ED#ELARA.baf` pattern), the SoD-exit block, and the eight talks in Evelyn's voice.
- [ ] **Step 5:** Run check-install. Expected: PASS.
- [ ] **Step 6:** Commit `feat: add Evelyn's talks and flirt track`.

### Task 5: Talk 9 in Chapter 7

**Files:**
- Create: `EM_Evelyn/bg1/dlg/talk9.d`
- Modify: `EM_Evelyn/bg1/baf/EM#EVELY.baf`, `tra/english/bg1_talks.tra`, `eet-checks.sh`

**Interfaces:**
- Consumes: `EM#Flirt`, `EM#FlirtEnd`, `ED#ElaraFlirtEnd`, `IS#FlirtEnd`, `ED#ElaraTalk9`, `IS#Talk9`, config `em_talk9_delay`.
- Produces: `EM#Talk9`, final `EM#FlirtEnd` (1 or 2).

Her answer to the Bhaal reveal: she cares about the person, not the blood. Three endings:
- **Kiss** (`EM#Flirt` ≥ 3, `EM#FlirtEnd` 0, neither `ED#ElaraFlirtEnd` nor `IS#FlirtEnd` is 1, player accepts): words and a kiss, nothing more; `EM#FlirtEnd` 1.
- **Queue** (`EM#Flirt` ≥ 1 and `ED#ElaraFlirtEnd` or `IS#FlirtEnd` is 1): she jokes that she lost the race fair and square, stays a friend; `EM#FlirtEnd` 2.
- **Friendship** (all else, or the player declines): `EM#FlirtEnd` 2 if it was 0.

- [ ] **Step 1: Failing checks:** timer starts only in Chapter 7 (`Global("CHAPTER","GLOBAL",7)`) and `EM#Talk` ≥ 8; start block also needs `!Global("ED#ElaraTalk9","GLOBAL",1)` and `!Global("IS#Talk9","GLOBAL",1)` (works when those mods are absent: an unset global is 0); three distinct endings set `EM#FlirtEnd` exactly as above; `EM#Talk9` ends at 2.
- [ ] **Step 2:** Run check-install. Expected: FAIL.
- [ ] **Step 3:** Implement `talk9.d` and its timer blocks.
- [ ] **Step 4:** Run check-install. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Evelyn's Chapter 7 talk`.

### Task 6: Banters with Elara and Isolde, and the 18+ component

**Files:**
- Create: `EM_Evelyn/bg1/dlg/EM#EVELB.d` (empty banter file), `bg1/dlg/elara.d`, `bg1/dlg/isolde.d`, `bg1/dlg/trio.d`, `bg1/dlg/mature.d`, `bg1/baf/mature.baf`, `lib/banters.tpa`, `lib/mature.tpa`, `tools/tests/banter_states.py` (adapt Roderick's)
- Modify: `EM_Evelyn.tp2` (component 1), `tra/english/bg1_banters.tra`, `tra/english/bg1_mature.tra` (gitignored), `eet-files.txt`, `eet-checks.sh`

**Interfaces:**
- Consumes: `ED#ELARB`, `IS#ISOLB`, `ED#ElaraFlirt`, `IS#Flirt`, `EM#Flirt`, `EM#FlirtEnd`, config `em_banter_delay`.
- Produces: `EM#BElara`, `EM#BIsolde`, `EM#BTrio`, `EM#BQueueE`, `EM#BQueueI`, `EM#BTimer`, `EM#Mature`.

Banters (E = Evelyn opens in `EM#EVELB`; El/Is = opens in `ED#ELARB`/`IS#ISOLB` via `CHAIN`). 1–2 any time, 3–4 CHAPTER 3+, 5–6 CHAPTER 5+:

| # | Elara | Isolde |
|---|---|---|
| 1 | E: do paladins have fun (`dialogues.md` §3) | E: beautiful morning, the optimist bet (§4) |
| 2 | El: Elara scolds her for shooting past a friend's shoulder; Evelyn pushes back on "too young" | Is: Isolde asks about her family; "who would bury you?" Evelyn answers sweetly |
| 3 | E: she nicknames Elara "Shiny" and won't stop | E: a harmless prank on Isolde; Isolde's revenge is deadpan |
| 4 | El: Torm and Mielikki, duty and the forest | Is: hunting and the dead; a clean kill, Jergal's respect |
| 5 | E: Elara's scar; Evelyn starts a joke and stops herself | E: is Isolde afraid of dying? |
| 6 | El: Elara admits she envies Evelyn's lightness | Is: Isolde admits Evelyn's smiles are in her ledger |

Trio (Evelyn, Elara, Isolde all in party; needs both mods): 1 a bet on who can make Elara laugh; 2 around the fire, what each would do after the adventure. Queue banters: `EM#BQueueE` when `ED#ElaraFlirt` ≥ 2 and `EM#Flirt` ≥ 1, `EM#BQueueI` likewise with `IS#Flirt`: Evelyn to that woman, "I'll take a number and wait in line", no jealousy.

18+ scenes (same component; author's text, local only, in the "Scenes" section of `docs/dialogues_mature.md`, copied verbatim into `bg1_mature.tra`). A BG1 romance counts as active when `EM#Flirt` ≥ 3 and `EM#FlirtEnd` ≠ 2 (author's decision). Both scenes need a male protagonist (`Gender(Player1,MALE)`; the text is written for one), Evelyn and the protagonist valid for dialogue, no combat, the BG1 gates, and each scene's in-text choice: "Continue" plays it, the other reply ends it kindly and still marks it played.
- **Scene 1 "Shoot Away from the Stairs"**: CHAPTER 4–7, `EM#Mature` 4 (after the river joke), romance active, party inside a BG1 inn floor where rooms are sold (list the EET `BGxxxx` areas in `lib/mature.tpa` like Elara's `ed_mature_inn`), on a fresh `EM#TalkTimer` expiry with no other talk ready. `EM#Scene1` 1 → 2.
- **Scene 2 "When We Get There"**: no chapter of its own (author: romance active and talk 9 done is enough; the BG1 gate CHAPTER < 8 still applies), `EM#Talk9` 2 and `EM#FlirtEnd` 1 (the kiss), outdoors (`AreaType(OUTDOOR)`), on a fresh timer expiry after talk 9. `EM#Scene2` 1 → 2.
- **Scene 3 "A Fair Price"**: no chapter of its own (same rule), `EM#Scene2` 2, `EM#FlirtEnd` 1, party inside a BG1 inn floor (same list as scene 1), on a fresh timer expiry after scene 2. `EM#Scene3` 1 → 2.

18+ component (`EM_Evelyn_Mature`, needs component 0, `REQUIRE_PREDICATE FILE_EXISTS ~EM_Evelyn/tra/english/bg1_mature.tra~`): `mature.baf` `EXTEND_BOTTOM` on `EM#EVELY.BCS` makes `EM#Mature` 1 when `EM#Flirt` ≥ 2, `EM#FlirtEnd` ≠ 2, `EM#Talk` ≥ 6, no other talk ready, timer expired, usual party/combat triggers and BG1 gates; `mature.d` appends joke 1 from `docs/dialogues_mature.md` to `EM#EVELJ`, ends at `EM#Mature` 2. A second block raises `EM#Mature` to 3 in `CHAPTER` 4+ after joke 1, on a fresh `EM#TalkTimer` expiry with the same conditions; joke 2 ("the river") ends at 4.

- [ ] **Step 1: Failing checks:** `banter_states.py` finds exactly one opening for each `EM#BElara` 0–5 and `EM#BIsolde` 0–5 with the partner's script name in `IsValidForPartyDialogue`/`See`, the timer and both BG1 gates, openers split as in the table; trio and queue openings exist with their triggers; on `~/Games/EET/bg2ee-evelyn-bare` the install passes and no `EM#` state exists in any `ED#`/`IS#` file and `EM#EVELB` has no reference to `ED#ELARB`/`IS#ISOLB` (Review Focus 3); with `EM_MATURE=1` both jokes' start states exist (`EM#Mature` 1 and 3) and joke 2 needs `CHAPTER` 4+; scene 1's start block has `Gender(Player1,MALE)`, `GlobalGT("EM#Flirt","GLOBAL",2)`, `!Global("EM#FlirtEnd","GLOBAL",2)`, `Global("EM#Mature","GLOBAL",4)` and the inn `OR`; scene 2's has `Gender(Player1,MALE)`, `Global("EM#FlirtEnd","GLOBAL",1)`, `Global("EM#Talk9","GLOBAL",2)`, `AreaType(OUTDOOR)`; scene 3's has `Gender(Player1,MALE)`, `Global("EM#Scene2","GLOBAL",2)`, `Global("EM#FlirtEnd","GLOBAL",1)` and the inn `OR`; each scene has a Continue and an End reply and both set the scene global to 2; a `git grep` for words from the scene text in tracked files finds nothing; without the tra file component 1 refuses (WeiDU log shows the `@` refusal); `package.sh` output lists no `bg1_mature.tra`.
- [ ] **Step 2:** Run check-install on both clones (and once with `EM_MATURE=1`). Expected: FAIL.
- [ ] **Step 3:** Implement. `lib/banters.tpa` compiles `elara.d` only `ACTION_IF FILE_EXISTS_IN_GAME ~ED#ELARB.DLG~`, `isolde.d` only with `IS#ISOLB.DLG`, `trio.d` only with both. Copy the 18+ text from `docs/dialogues_mature.md` into `bg1_mature.tra` (never commit it).
- [ ] **Step 4:** Run the three checks. Expected: PASS.
- [ ] **Step 5:** `git status` shows neither mature file; commit `feat: add banters with Elara and Isolde and the optional 18+ joke`.

### Task 7: Interjections

**Files:**
- Create: `EM_Evelyn/bg1/dlg/interjections.d`
- Modify: `lib/evelyn.tpa` (compile with `EVALUATE_BUFFER`), `tra/english/bg1_interjections.tra`, `eet-files.txt` (`# patched:` lines), `eet-checks.sh`

**Interfaces:**
- Consumes: `em_dlg_<NAME>` from `platform.tpa`.
- Produces: `EM#I<Name>` globals.

Targets (state numbers are the ones Elara or Isolde already use; decompile each on EET to confirm the state still carries the moment, and pick another state if not):

| Target | State | Moment | Her tone |
|---|---|---|---|
| `TARNES` | 0 | Tarnesh attacks near the Friendly Arm | startled bravado |
| `BRAGE` | 2 | Brage learns what he did | quiet, protective (§6) |
| `BASSIL` | 2 | Bassilus and his undead | disgust, then a nervous joke |
| `NEB` | 2 | Neb the child-killer | no joke; cold |
| `PRISM` | 0 | Prism's statue | delighted, then sad |
| `MULAHE` | 3 | Mulahey's confession | §5, no joke |
| `TRANZI` | 7 | Tranzig talks | cheeky threat |
| `TAZOK` | 5 | Tazok | sizes him up as prey |
| `DAVAEO` | 0 | Davaeorn | the mines' slaves come first |
| `KOVERA` | 3 | Koveras/Sarevok in Candlekeep | trusting, then betrayed |
| `BELT` | 11 | Duke Belt at the palace | awed by the city's power |
| `SAREVO` | 7 | Sarevok | the protagonist is not their blood |

- [ ] **Step 1: Failing checks:** each target has exactly one `EM#EVELJ` interjection with `InParty("EM#EVELY")`, `IsValidForPartyDialogue("EM#EVELY")`, `Global("EM#I<Name>","GLOBAL",0)` and `GlobalLT("CHAPTER","GLOBAL",8)` (`chapter-gate.sh`); every patched dialogue's SHA is restored by uninstall; when Elara's or Isolde's interjection is on the same state, all lines remain reachable (decompile shows both `I_C_T` chains).
- [ ] **Step 2:** Run check-install. Expected: FAIL.
- [ ] **Step 3:** Implement the twelve interjections in her voice.
- [ ] **Step 4:** Run check-install on both clones. Expected: PASS.
- [ ] **Step 5:** Commit `feat: add Evelyn's BG1 interjections`.

### Task 8: Docs, packaging and the in-game test

**Files:**
- Create: `Evelyn/README.md`, `Evelyn/DEVELOPMENT.md`, `Evelyn/CROSSMOD.md`, `Evelyn/ROADMAP.md`
- Modify: `tools/package.sh`

- [ ] **Step 1:** Write `README.md` (what she is, EET only, install order Elara → Isolde → Evelyn → `EET_end`, the optional 18+ component needs a local file), `DEVELOPMENT.md` (resources, globals, string ranges, the SoD finding from Task 4, the test commands), `CROSSMOD.md` (script name `EM#EVELY`, files, the globals in "Fixed names" as stable for a later BG2 part), `ROADMAP.md` (done v0.1.0; later: BG2, vanilla banters, personal quest).
- [ ] **Step 2:** Run `tools/package.sh`; expected: one zip in `dist/` with `setup-EM_Evelyn.exe` and the macOS launcher, no `bg1_mature.tra`, no `dialogues_mature.md` (`unzip -l` proves it).
- [ ] **Step 3:** Full run: check-install on `bg2ee-evelyn`, `bg2ee-evelyn-bare`, and with `EM_MATURE=1`. Expected: three PASS.
- [ ] **Step 4:** Install on `~/Games/EET/bg2ee-evelyn` with `EM_MATURE=1` and leave it installed for the author's in-game test. Write the checklist in `DEVELOPMENT.md`: new game, Beregost meeting (both trader branches, full party), recruit, dismiss in Candlekeep, talks via `CLUAConsole:SetGlobal`, banters with Elara and Isolde, two interjections, talk 9 three endings, SoD transition.
- [ ] **Step 5:** Commit `docs: add README, DEVELOPMENT, CROSSMOD and roadmap`.
