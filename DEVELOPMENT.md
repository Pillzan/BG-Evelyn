# Evelyn Marlowe: development notes

Technical notes for working on the mod. For players, see `README.md`; for other mods, `CROSSMOD.md`; for what is planned, `ROADMAP.md`. The story is in `Evelyn-Marlowe-Companion-Design.md`, the approved tone in `docs/dialogues.md`, the design of version 1 in `docs/superpowers/specs/`. The layout follows Elara's and Roderick's notes.

The mod (`EM_Evelyn/EM_Evelyn.tp2`, version v0.2.0) has two components in one installer:

- Component 0, `EM_Evelyn_EET` (`GAME_IS eet`, refused once `EET_end` is installed): everything below, except the 18+ part.
- Component 1, `EM_Evelyn_Mature` (optional, needs component 0): two jokes and four scenes. Its text, `EM_Evelyn/tra/english/bg1_mature.tra`, and its source document, `docs/dialogues_mature.md`, are local only: both are in `.gitignore` and are never committed or packaged. The component refuses to install when the tra file is missing (the file test comes first, so the refusal shows whether or not component 0 is installed). The repository and the zips stay SFW: no committed file names explicit words. `tools/tests/mature_leak.py` enforces it.

Every new resource and global uses the prefix `EM#`. The script name, the CRE, the dialogue and the override script are `EM#EVELY`: the plan's `EM#EVELYN` is superseded, because resource names are at most eight characters.

## Layout

```
EM_Evelyn/
  EM_Evelyn.tp2          components 0 and 1
  lib/
    config.tpa           settings: spawn and wait points (with their checks), voice, timers
    platform.tpa         EET variables (BG1 areas, dialogue names, tables, partners' script names); includes config.tpa
    evelyn.tpa           creature, bow, Pell, NPC rows, scripts and dialogues, the spawn block, the world comments (em_w_* settings)
    banters.tpa          EM#EVELB, the banters with Elara and Isolde (guarded by their files) and with the vanilla companions
    mature.tpa           component 1: the inn list, em_mat_safe, mature.d, mature.baf
  bg1/dlg/               EM#EVELY.d (meeting, recruitment, EM#EVELJ), EM#EVELP.d, EM#EVELB.d, EM#PELL.d,
                         talks.d, talk9.d, world.d, elara.d, isolde.d, trio.d, vanilla_banters.d,
                         interjections.d, mature.d
  bg1/baf/               EM#EVELY.baf, EM#EVELD.baf, EM#PELL.baf, spawn.baf, world.baf, mature.baf
  tra/english/           setup, bg1_evelyn, bg1_talks, bg1_banters, bg1_vbanters, bg1_interjections,
                         bg1_world (+ local bg1_mature)
  portraits/             EM#EVELL/M/S.bmp
tools/
  weidu/                 WeiDU v251 for macOS (arm64) and Windows, with COPYING
  dev-install.sh         copy the mod into an EET folder and (re)install it, EET_end wrapped around it
  package.sh             build dist/EM_Evelyn-VERSION.zip
  make_portraits.py      make the three portraits from Evelyn.png (Pillow)
  tests/                 check scripts (see Testing)
```

## Resources

| Resource | What | Made by |
|---|---|---|
| `EM#EVELY.CRE` | Human female Ranger (Archer kit `FERALAN`, 0x4007) 1, NG, 12 HP, STR 15 INT 12 WIS 14 DEX 18 CON 16 CHA 13, voice `BGFEML3`. `CREATE CRE`, nothing inherited | `lib/evelyn.tpa` |
| `EM#EVELY.DLG` | The meeting, recruitment and the "back again" offer | `bg1/dlg/EM#EVELY.d` |
| `EM#EVELP.DLG` | Post dialogue (dismissed): stay, wait here, go back to Beregost; rejoin | `bg1/dlg/EM#EVELP.d` |
| `EM#EVELJ.DLG` | Joined dialogue: talks 1 to 14, talk 9 (Chapter 7), the five world dialogues, the interjection helper states, and with component 1 the jokes and scenes | `EM#EVELY.d` creates it; `talks.d`, `talk9.d`, `world.d`, `interjections.d`, `mature.d` append |
| `EM#EVELB.DLG` | Her banter file, empty; `elara.d`, `isolde.d`, `trio.d`, `vanilla_banters.d` append their openings | `EM#EVELB.d`, `lib/banters.tpa` |
| `EM#EVELY.BCS` | Override script: SoD exit and clean-up, talk scheduler, and at the bottom (`EXTEND_BOTTOM`) the world comments. Component 1 puts its blocks on top (`EXTEND_TOP`) | `bg1/baf/EM#EVELY.baf`, `world.baf`, `mature.baf` |
| `EM#EVELD.BCS` | Dream script, empty (`BGDIALOG.2DA` column) | `EM#EVELD.baf` |
| `EM#BOW.ITM` | Marlowe's Hunting Bow: a copy of `BOW03` (Long Bow), own name and description; opcode 319, power 1, parameter 2 = 11, resource `EM#EVELY` | `lib/evelyn.tpa` |
| `EM#PELL.CRE/.DLG/.BCS` | Pell the trader: `MTOWBE` (a Beregost commoner) with name, script, dialogue reset; the script destroys him from Chapter 8 | `lib/evelyn.tpa`, `EM#PELL.d`, `EM#PELL.baf` |
| `EM#EVELL/M/S.BMP` | Portraits 210x330, 169x266, 54x84, 24-bit | `lib/evelyn.tpa` (copy) |

Patched in place, restored on uninstall:

- `BGDIALOG.2DA` and `BGBANTER.2DA`: one row each, key `EM#EVELY`. (EET's BG1 tables; no SoD, SoA or ToB rows.)
- `BG3300.BCS` (Beregost): the spawn block from `spawn.baf`. The script name is read from the ARE header; `EXTEND_TOP`, or created if the area has none. Guard: `EM#Spawned`, plus `CHAPTER` below 8.
- `ED#ELARB.DLG`, `IS#ISOLB.DLG`: banter states appended with `CHAIN`, only if those files exist at install time.
- Twenty-nine `I_C_T2` hooks on twenty-seven BG1 dialogues (the table lists the twelve of v0.1.0 first, then the fifteen of v0.2.0), each resolved to its EET name (`NEB_`, `TAZOK_`):

  | Dialogue | States | Global |
  |---|---|---|
  | `TARNES` | 0 | `EM#ITarnesh` |
  | `BRAGE` | 2 | `EM#IBrage` |
  | `BASSIL` | 2 | `EM#IBassilus` |
  | `NEB_` | 2 | `EM#INeb` |
  | `PRISM` | 0 | `EM#IPrism` |
  | `MULAHE` | 7 and 5 | `EM#IMulahey` (one global; the second hook is Mulahey's confession) |
  | `TRANZI` | 7 | `EM#ITranzig` |
  | `TAZOK_` | 5 | `EM#ITazok` |
  | `DAVAEO` | 0 | `EM#IDavaeorn` |
  | `KOVERA` | 3 and 9 | `EM#IKoveras` (one global) |
  | `BELT` | 11 | `EM#IBelt` |
  | `SAREVO` | 7 | `EM#ISarevok` |
  | `FALDOR` | 0 | `EM#IFaldorn` |
  | `DRUIDC` | 1 | `EM#IDruidGrove` |
  | `FIREBE` | 3 | `EM#IFirebead` |
  | `CHARLE` | 8 | `EM#INib` |
  | `MENDA1` | 5 | `EM#IMendas` |
  | `DRIENN` | 1 | `EM#IDrienne` |
  | `ALBERT` | 1 | `EM#IAlbert` |
  | `OGRMA3` | 0 | `EM#IOgreMage` |
  | `RIELTA` | 1 | `EM#IRieltar` |
  | `RAMAZI` | 15 | `EM#IRamazith` |
  | `BRIELB` | 5 | `EM#IBrielbara` |
  | `FLAM5` | 2 | `EM#IArrest` |
  | `SHOAL` | 0 | `EM#IShoal` |
  | `ELMINS` | 0 | `EM#IElminster` |
  | `KARLAT` | 0 | `EM#IKarlat` |

  They use `I_C_T2` (`INTERJECT_COPY_TRANS2`), not `I_C_T`: the original transitions of the state are copied so none is lost. Each carries `InParty`, `IsValidForPartyDialogue`, its global 0, `CHAPTER` below 8 and `SOD_fromimport` 0.

## Globals

All `GLOBAL`.

| Global | Meaning |
|---|---|
| `EM#Spawned` | 1 once she and Pell have been created |
| `EM#Met` | 1 after the meeting |
| `EM#Pell` | 0 none, 1 the player helped, 2 watched or stayed out |
| `EM#KickedOut` | 0 in the party (or never joined), 1 dismissed and waiting |
| `EM#Talk` | Talk counter: even = waiting, odd = talk ready (talk n is 2n-1), 28 = all 14 done |
| `EM#TalkTimer`, `EM#TalkTimerStarted` | Real-time delay between talks (`em_talk_delay`, 2700 s); `EM#TalkTimerStarted` 1 also marks that she has been in the party (the never-joined clean-up reads it) |
| `EM#Flirt` | Flirt replies in talks 2, 5, 7, 8, 9, 14: 0 to 6 (the kiss in talk 9 still needs 3 or more) |
| `EM#FlirtEnd` | 0 not reached, 1 confirmed (kiss), 2 friendship (also the queue ending) |
| `EM#Talk9` | 0 not ready, 1 ready, 2 done |
| `EM#Talk9Timer`, `EM#Talk9TimerStarted` | Talk 9's own delay (`em_talk9_delay`, 600 s), started in Chapter 7 once talk 6 is done (`EM#Talk` 12 or more) |
| `EM#BElara`, `EM#BIsolde` | Banters played with each: 0 to 6 |
| `EM#BTrio` | Trio banters played: 0 to 2 |
| `EM#BQueueE`, `EM#BQueueI` | 0/1, the queue banter with Elara or Isolde has played |
| `EM#VImoen`, `EM#VJaheira`, ... | Banters played with each vanilla BG1 companion: 0 to 2 (0 to 1 for the nine with one banter) |
| `EM#BTimer` | Real-time delay between banters (`em_banter_delay`, 1200 s), shared by all |
| `EM#I<Name>` | Interjection played (table above) |
| `EM#W<Name>` | World one-liner played, 0/1 each (30, one per place or event, set only when the line plays) |
| `EM#WD<Name>` | World dialogue (`Nashkel`, `Cloakwood`, `Baldur`, `Candle`, `Durlag`): 0 not yet, 1 ready, 2 done |
| `EM#WTimer`, `EM#WTimerStarted` | Real-time gap between world comments (`em_w_gap`, 60 s; `em_w_gap2`, 120 s after a dialogue); `EM#WTimerStarted` 1 once the gap has been started on her first pass in the party |
| `EM#Mature` | Component 1: 1 joke 1 ready, 2 done, 3 joke 2 ready, 4 done |
| `EM#Scene1` to `EM#Scene4` | Component 1: 0 none, 1 ready, 2 played |

Read only, never written: `ED#ElaraFlirt`, `ED#ElaraFlirtEnd`, `ED#ElaraTalk9`, `IS#Flirt`, `IS#FlirtEnd`, `IS#Talk9`. An unset global of an absent mod reads 0 and blocks nothing.

## Text ranges

All player-visible text is in `tra/english/*.tra`; none in `.tp2`, `.tpa`, `.d` or `.baf`. Every tra is in the tp2 `LANGUAGE` block except `bg1_mature.tra`, which component 1 loads itself (`LOAD_TRA`).

| Range | File | Used for |
|---|---|---|
| `@1-@99` | `setup.tra` | installer strings (in use: 1 to 6) |
| `@100-@299` | `bg1_evelyn.tra` | creature name and bio, the bow, the meeting and Pell, the post dialogue (in use: 100 to 214) |
| `@300-@699` | `bg1_talks.tra` | talks 1 to 14 and the Chapter 7 talk (in use: 300 to 589; the Chapter 7 talk from 450) |
| `@700-@999` | `bg1_banters.tra` | Elara 700 to 799, Isolde 800 to 899, trio and queue 900 to 999 (in use: 700 to 955) |
| `@1000-@1199` | `bg1_interjections.tra` | the interjections (in use: 1000 to 1027) |
| `@1200-@1499` | `bg1_world.tra` | world one-liners and the five world dialogues (in use: 1200 to 1345; dialogues from 1300) |
| `@1500-@1999` | `bg1_vbanters.tra` | Banters with vanilla BG1 companions, 16 numbers each (in use: 1500 to 1889) |
| `@5000-@5299` | `bg1_mature.tra` | component 1, local only (in use: 5000 to 5279) |

## Talks and the flirt track

`EM#Talk` is odd when talk n is ready (2n-1). The override script raises it when `EM#TalkTimer` has expired and it is safe to talk (valid for dialogue, awake, no combat, no enemy in sight), and starts the dialogue. Every opening reply of a talk makes the counter even again and restarts the timer. The chapter gates: talks 1 to 5 any time, 6 to 10 `CHAPTER` above 2, 11 to 14 above 4. Talks 2, 5, 7, 8, 9 and 14 offer a flirt reply (adds 1 to `EM#Flirt`) and a friendship reply (`EM#FlirtEnd` 2), only while `EM#FlirtEnd` is 0.

Talk 9 (`talk9.d`): Chapter 7, its own timer. Its start block waits while Elara's or Isolde's talk 9 is ready, and its dialogue state carries a weight that puts it before a pending ordinary talk. Endings, in this order: kiss (`EM#Flirt` 3 or more, `EM#FlirtEnd` 0, neither `ED#ElaraFlirtEnd` nor `IS#FlirtEnd` is 1, and the player accepts), queue (`EM#Flirt` 1 or more, `EM#FlirtEnd` 0, one of the two is 1: she names Elara, or else Isolde), friendship (everything else, or the player declines). Rulings:

- Talk 9 restarts `EM#TalkTimer`, so the ordinary talks and the optional scene 2 wait one `em_talk9_delay` after it.
- Talk 9 can play before talks 7 to 14 if Chapter 7 comes early: its timer starts once talk 6 is done (`EM#Talk` 12 or more), by design, because Chapter 7 is short. The skipped talks then wait for the next timer and stop at the end of Chapter 7.
- Every talk start state carries the script's gates (`CHAPTER` below 8, `SOD_fromimport` 0): a player who clicks her uses the dialogue directly, and a talk left ready at the end of BG1 would otherwise play in SoD.

## Banters

Six with each partner, alternating who opens (Evelyn 1, 3, 5; the partner 2, 4, 6), keyed on `EM#BElara` / `EM#BIsolde` 0 to 5. Banters 3 and 4 need `CHAPTER` above 2, banters 5 and 6 above 4. The two trio banters (`EM#BTrio` 0 and 1) need Chapter 3+ with the first two of each partner, and Chapter 5+ with the first four of each. The queue banters (`EM#BQueueE`, `EM#BQueueI`) need the partner's flirt started (`ED#ElaraFlirt` above 1, or the Isolde equivalent), `EM#Flirt` above 0 and `EM#FlirtEnd` 0 (a ruling: once her own story is decided, the joke is gone); they come first in the file, so they win over a numbered banter that is also ready.

Every opening needs `CHAPTER` below 8, `SOD_fromimport` 0, the partner in the party, valid and in sight, and a fresh `EM#BTimer` expiry. Her openings are appended to `EM#EVELB`, the partner's to `ED#ELARB` / `IS#ISOLB`. If a partner's file is not in the game when Evelyn is installed, that part is not compiled and no reference to the missing file exists on bare EET (`lib/banters.tpa`).

## Siege of Dragonspear (Task 4 finding)

BG1 ends when Sarevok dies: `BG0125` starts the cutscene `BDSODTRN`, which sets `EndOfBG1` 1 and `SOD_fromimport` 1, resurrects and rejuvenates `Player2` to `Player6`, then runs `MoveToCampaign("SoD")`. Decompiled from a game folder with EET and these mods:

- `BDSODTRN` names no companion. A mod NPC in the party travels with the party to `BD0120` (Korlasz's tomb) and SoD's Chapter 7. Only vanilla BG1 NPCs are removed (`BD0103` and `BD0120` destroy a fixed list). So nothing in vanilla or EET removes her.
- Her override script runs again in `BD0120` with `SOD_fromimport` 1. Its first joined block makes her `LeaveParty()` and `DestroySelf()`, with no dialogue and no text. She is never in an SoD area for more than a moment, and no copy remains in a BG1 area (she was in the party).
- An Evelyn dismissed earlier, left waiting in a BG1 area, is untouched by `BDSODTRN`. From `CHAPTER` 8 on her script destroys her whenever her area is loaded (SoA and ToB can reach BG1 areas on EET). A never-joined Evelyn (`EM#TalkTimerStarted` 0) is destroyed the same way. `BeenInParty` cannot test this: it takes a script name, not an object.
- EET's `K#TELBGT` (end of SoD) runs `LeaveParty()` and `DestroySelf()` on every `Player2` to `Player6` anyway; she never gets that far. Her items leave with her; the backpack move at `BD0103` is not reached.

## Component 1 (18+)

Its structure is public; its text is not. `mature.baf` goes on top of `EM#EVELY.BCS` with `EXTEND_TOP` (a ruling): her ordinary talks raise on every timer expiry and sit above anything added at the bottom, so jokes and scenes appended there would only get a turn after all fourteen talks. On top, a ready joke or scene goes first, and the talks continue one timer later. Uninstalling restores the file exactly. `mature.d` is appended to `EM#EVELJ`.

- Two jokes (`EM#Mature` 1 to 4), raised after talk 5 (the kiss joke; `EM#Talk` 10 or more) with `EM#Flirt` 2 or more and no friendship decided; the second from Chapter 4.
- Four scenes (`EM#Scene1` to `EM#Scene4`), for a male protagonist (`Gender(Player1,MALE)`): the first at an inn from Chapter 4 on, after the second joke and with `EM#Flirt` 3 or more; the second outdoors after talk 9, after the kiss ending; the third at an inn after the second; the fourth in any BG1 chapter after the first joke, with `EM#Flirt` 3 or more and no friendship decided, on a wilderness map (`AreaType(OUTDOOR)`, not `CITY`) and not by day. It is written for a woodland camp, but only Cloakwood and a few other maps carry the `FOREST` area flag, so the gate is any wilderness map. Inns are an area list in `lib/mature.tpa` (how it was made is in its comment), checked against the game at install time. Only one joke or scene is ready at a time: the joke raises refuse while a scene is ready, the scene raises while a joke or another scene is. Each scene has two replies; both mark it played and restart `EM#TalkTimer`.
- Every raise and start block carries `em_mat_safe`: the shared safety conditions, `CHAPTER` below 8, `SOD_fromimport` 0, no talk 9 ready (hers, Elara's or Isolde's), and `EM#Talk` even.

## EET notes

- BG1 areas are `BGxxxx` (Beregost `BG3300`, Candlekeep `BG26xx`). Imoen's BG1 script name is `IMOEN2`. The BG1 table names are `BGDIALOG` and `BGBANTER`.
- `lib/platform.tpa` resolves each patched BG1 dialogue to `NAME_` if EET renamed it, else `NAME`.
- Candlekeep (`BG26xx`) closes behind the party: the post dialogue never offers "wait here" there (`em_candlekeep_check`, built from every `BG26xx` area of the game). "Go back to Beregost" is always offered.
- The spawn point and Pell's were checked against the area's search map, actors, doors and entrances; the numbers are in `lib/config.tpa`.
- Never give her `DPLAYER2` as a default script: its first block starts the leave-party dialogue on any creature out of the party. The default script is empty; the engine sets it when she joins.
- Install order: EET, Elara, Isolde, Evelyn, `EET_end`. `dev-install.sh` takes `EET_end` off before touching the mod and puts it back afterwards.

## Testing

All scripts are POSIX shell or Python 3 (run with `-I`), in `tools/tests/`. Game folders are `~/Games/EET/bg2ee-evelyn` (EET, Elara, Isolde, `EET_end`) and `~/Games/EET/bg2ee-evelyn-bare` (EET and `EET_end` only). Never install into the other `bg2ee-*` folders.

```bash
# Main run: installs, checks, uninstalls, reinstalls, checks that patched files are restored
tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh
# Bare EET: no ED#ELARB or IS#ISOLB reference may compile
tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn-bare tools/tests/eet-files.txt tools/tests/eet-checks.sh
# With component 1 (needs the local bg1_mature.tra)
EM_MATURE=1 tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh
```

Each takes minutes. `check-install.sh` leaves the folder as it found it. `eet-checks.sh` calls the Python checkers (`cre.py`, `cre_fx.py`, `talks_check.py`, `banter_states.py`, `interjections_check.py`, `mature_check.py`, `dlg_walk.py`, `mature_leak.py`) on dialogue and scripts decompiled from the installed game, and `chapter-gate.sh` for the chapter gates. Test hooks of `dev-install.sh`: `EM_MATURE=1` installs component 1, `EM_TEST_BAD_COMPONENT=N` checks failure reporting, `EM_TEST_SKIP_EET_END=1` leaves `EET_end` off (to read the state before it).

Packaging: commit, then `tools/package.sh`. It builds `dist/EM_Evelyn-v0.2.0.zip` from `HEAD` only, so nothing untracked ships. `unzip -l` must show no `bg1_mature.tra`, no `dialogues_mature.md` and no `.pages` file.

## In-game checklist

Install with `EM_MATURE=1 tools/dev-install.sh ~/Games/EET/bg2ee-evelyn`, so that `WeiDU.log` lists `EM_Evelyn #0`, `#1`, then `EET_END`. Start a new EET game. Console commands: `CLUAConsole:SetGlobal("NAME","GLOBAL",N)`. A talk or scene starts without a timer once its global says "ready" and it is safe to talk.

1. **Meeting.** Walk to Beregost (`BG3300`), outside Feldepost's Inn. Evelyn and Pell stand at [1608.2670] and [1656.2670], facing each other. Play it four times from a save: (a) help her haggle, (b) stay out of it, (c) the other reply that stays out of it, (d) "not looking for anyone", then speak to her again and recruit her. Both trader branches must lead to the join offer, and Pell must answer on the helped branch.
2. **Full party.** With six in the party, say yes: she declines kindly and stays. Remove one, speak to her again: she joins.
3. **Recruit and dismiss.** Dismiss her in a town (stay, wait here, go back to Beregost all work, and she can be recruited again). Dismiss her in Candlekeep (`BG26xx`): only "stay with us" and "go back to Beregost" are offered.
4. **Talks.** `CLUAConsole:SetGlobal("EM#Talk","GLOBAL",1)` starts talk 1; 3, 5, ... 27 start talks 2 to 14 (6 to 10 need Chapter 3+, 11 to 14 Chapter 5+: set `CHAPTER`). Labels `talk_track*` are talk 9 (the tracking lesson); `talk9*` are the Chapter 7 talk. After the opening reply the counter is the next even value.
5. **Banters with Elara and Isolde.** Party with Evelyn and Elara (then Evelyn and Isolde, then all three). Set `EM#BElara` / `EM#BIsolde` to a value 0 to 5 and wait for `EM#BTimer` (20 minutes of real time) in sight of each other. Check that they alternate who opens. Trio: `EM#BElara` and `EM#BIsolde` 2 or more, then Chapter 3+. Queue: `ED#ElaraFlirt` 2 or more (or the Isolde equivalent), `EM#Flirt` 1, `EM#FlirtEnd` 0.
6. **Two interjections.** One early (Tarnesh, state 0) and one late (Sarevok, state 7), with Evelyn in the party. Each plays once.
7. **Talk 9, all three endings** (Chapter 7, `EM#Talk` 12 or more, then `EM#Talk9` 1): kiss (`EM#Flirt` 3, `EM#FlirtEnd` 0, no confirmed romance of Elara or Isolde, accept); queue (`EM#Flirt` 1, `ED#ElaraFlirtEnd` 1); friendship (`EM#Flirt` 0). Also: decline the kiss; and talk 9 with Elara's or Isolde's talk 9 ready: hers must wait.
8. **SoD transition.** Reach `BG0125` with Evelyn in the party and kill Sarevok. In `BD0120` she must leave without a dialogue and be gone. Load a save with her dismissed in a BG1 area, then enter SoD: no copy may stand in any BG1 area after Chapter 8.
9. **Component 1.** The two jokes, then the four scenes with a male protagonist (set `EM#Mature`, `EM#Scene1` to `EM#Scene4` as needed; scene 4 needs a wilderness map at night); nothing plays with a female protagonist.
10. **Uninstall.** Uninstall `EET_end`, then Evelyn, then reinstall `EET_end`; `BGDIALOG.2DA`, `BGBANTER.2DA`, `BG3300.BCS` and the patched dialogues must be as before.

## World comments

`bg1/baf/world.baf` is added to the bottom of `EM#EVELY.BCS` (`EXTEND_BOTTOM`, compiled with `EVALUATE_BUFFER` by `lib/evelyn.tpa`), so the SoD exit, the talk blocks and component 1's blocks keep their places and run first. 30 one-liners (`DisplayStringHead`, no dialogue window, tied to a BG1 area, an event or resting) and 5 small dialogues (`world.d`, appended to `EM#EVELJ`: Nashkel, the Cloakwood, Baldur's Gate, Candlekeep in Chapter 6, Durlag's Tower; a raise block on the first visit, a start block once it is safe). Every block needs `EM#WTimer` expired (a line restarts it), `em_w_safe` (in party, no combat, no enemy in sight, valid for dialogue, no talk or talk 9 ready, `CHAPTER` below 8, `SOD_fromimport` 0) and its own once-global, set only when the line plays. The areas used are listed in the header of `world.baf`. The world dialogues never touch `EM#Talk`, `EM#Flirt` or `EM#FlirtEnd`.

## Banters with vanilla BG1 companions

`bg1/dlg/vanilla_banters.d`: 25 banters (two each with Imoen, Jaheira, Khalid, Minsc, Kivan, Coran, Viconia, Edwin; one each with Dynaheir, Branwen, Ajantis, Safana, Garrick, Xzar, Montaron, Kagain, Tiax). Evelyn's openings are appended to `EM#EVELB`, the companion's to its own BG1 banter file (BGBANTER.2DA; `BMINSC_` and `BEDWIN_` on EET). Counter `EM#V<Name>`; banter 2 needs `CHAPTER` above 2. `lib/platform.tpa` sets `em_vb_o_<FILE>` / `em_vb_c_<FILE>` to nothing when the file exists and to `/*` `*/` when not, so the companion's part is commented out of the .d and the pair is skipped without an error.
