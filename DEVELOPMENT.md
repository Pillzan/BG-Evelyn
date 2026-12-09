# Evelyn Marlowe: development notes

Technical notes for working on the mod. For players, see `README.md`; for other mods, `CROSSMOD.md`; for what is planned, `ROADMAP.md`. The story is in `Evelyn-Marlowe-Companion-Design.md`, the approved tone in `docs/dialogues.md`, the design of version 1 in `docs/superpowers/specs/`. The layout follows Elara's and Roderick's notes.

The mod (`EM_Evelyn/EM_Evelyn.tp2`, version v0.6.0) has two components in one installer:

- Component 0, `EM_Evelyn_EET` (`GAME_IS eet`, refused once `EET_end` is installed): everything below, except the 18+ part.
- Component 1, `EM_Evelyn_Mature` (optional, needs component 0): two jokes, four scenes, four teasing banters and one frank trio banter. Its text, `EM_Evelyn/tra/english/bg1_mature.tra`, and its source document, `docs/dialogues_mature.md`, are local only: both are in `.gitignore` and are never committed or packaged. The component refuses to install when the tra file is missing (the file test comes first, so the refusal shows whether or not component 0 is installed). The repository and the zips stay SFW: no committed file names explicit words. `tools/tests/mature_leak.py` enforces it.

Every new resource and global uses the prefix `EM#`. The script name, the CRE, the dialogue and the override script are `EM#EVELY`: the plan's `EM#EVELYN` is superseded, because resource names are at most eight characters.

## Layout

```
EM_Evelyn/
  EM_Evelyn.tp2          components 0 and 1
  lib/
    config.tpa           settings: spawn and wait points (with their checks), voice, timers
    platform.tpa         EET variables (BG1 areas, dialogue names, tables, partners' script names); includes config.tpa
    scout.tpa            the hidden Scout thief kit EM#SCOUT (v0.5.0): game-neutral, included before evelyn.tpa
    evelyn.tpa           creature, bow, Pell, NPC rows, scripts and dialogues, the spawn block, the world comments (em_w_* settings)
    story.tpa            the story quest (v0.3.0): creatures, items, scripts, dialogues, portraits, journal
    banters.tpa          EM#EVELB, the banters with Elara and Isolde (guarded by their files) and with the vanilla companions
    mature.tpa           component 1: the inn list, em_mat_safe, mature.d, mature.baf
  bg1/dlg/               EM#EVELY.d (meeting, recruitment, EM#EVELJ), EM#EVELP.d, EM#EVELB.d, EM#PELL.d,
                         talks.d, talks_group.d, talks_c.d, talk9.d, world.d, scout_world.d, scout_banters.d, elara.d, isolde.d, trio.d, vanilla_banters.d,
                         interjections.d, mature.d, and the quest: story_evelyn.d, story_joram.d,
                         story_grath.d, story_pell.d, story_elara.d, story_isolde.d
  bg1/baf/               EM#EVELY.baf, EM#EVELD.baf, EM#PELL.baf, spawn.baf, world.baf, scout.baf, mature.baf, and the
                         quest: story.baf, story_pell.baf, EM#JORAM.baf, EM#GFOE.baf, EM#QFOE.baf,
                         EM#TESSA.baf, EM#QFIST.baf
  scout/                 EM#SCLAB.2DA (the kit's CLAB, 40 levels), LUEMS.2DA (its HLA table)
  tra/english/           setup, bg1_evelyn, bg1_scout, bg1_talks, bg1_talks_c, bg1_banters, bg1_vbanters, bg1_interjections,
                         bg1_world, bg1_scout_talk, bg1_story (+ local bg1_mature)
  portraits/             EM#EVELL/M/S.bmp, and the quest's EM#JORAL/M/S, EM#GRATL/M/S, EM#ALDOL/M/S, EM#PELLL/M/S
portraits/               the four source PNGs of the quest NPCs (Joram, Grath, Aldo, Pell); not packaged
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
| `EM#EVELY.CRE` | Human female Thief (hidden kit `EM#SCOUT`, id from `em_scout_kit`) 1, NG, 8 HP, saves 13/14/12/16/15, THAC0 20, Longbow 2 only, Open Locks 20 and Find Traps 20 stored as points, level 1 CLAB baked in (see the Scout section), STR 15 INT 12 WIS 14 DEX 18 CON 16 CHA 13, voice `BGFEML3`. `CREATE CRE`, nothing inherited | `lib/evelyn.tpa` |
| `EM#EVELY.DLG` | The meeting, recruitment and the "back again" offer | `bg1/dlg/EM#EVELY.d` |
| `EM#EVELP.DLG` | Post dialogue (dismissed): stay, wait here, go back to Beregost; rejoin | `bg1/dlg/EM#EVELP.d` |
| `EM#EVELJ.DLG` | Joined dialogue: talks 1 to 14, talk 9 (Chapter 7), the five world dialogues, the interjection helper states, and with component 1 the jokes and scenes | `EM#EVELY.d` creates it; `talks.d`, `talk9.d`, `world.d`, `interjections.d`, `mature.d` append |
| `EM#EVELB.DLG` | Her banter file, empty; `elara.d`, `isolde.d`, `trio.d`, `trio_c.d`, `vanilla_banters.d` append their openings | `EM#EVELB.d`, `lib/banters.tpa` |
| `EM#EVELY.BCS` | Override script: SoD exit and clean-up, talk scheduler, and at the bottom (`EXTEND_BOTTOM`) the world comments. Component 1 puts its blocks on top (`EXTEND_TOP`) | `bg1/baf/EM#EVELY.baf`, `world.baf`, `mature.baf` |
| `EM#EVELD.BCS` | Dream script, empty (`BGDIALOG.2DA` column) | `EM#EVELD.baf` |
| `EM#BOW.ITM` | Marlowe's Hunting Bow: a copy of `BOW03` (Long Bow), own name and description, Thief usability bit cleared (`EM#BOW2` copies it and inherits that); opcode 319, power 1, parameter 2 = 11, resource `EM#EVELY` | `lib/evelyn.tpa` |
| `EM#PELL.CRE/.DLG/.BCS` | Pell the trader: `MTOWBE` (a Beregost commoner) with name, script, dialogue reset; the script destroys him from Chapter 8 | `lib/evelyn.tpa`, `EM#PELL.d`, `EM#PELL.baf` |
| `EM#SCOUT` kit, `EM#SCLAB.2DA`, `LUEMS.2DA`, `EM#SC01.SPL` to `EM#SC09.SPL` | The hidden Scout kit, its ability table, its high-level ability table and its nine abilities (see the Scout section) | `lib/scout.tpa`, `scout/` |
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
  | `MELICA` | 10, 23 | `EM#IMelicamp`, `EM#IMelicamp2` (his explanation as a chicken; Thalantyr's cure) |
  | `LANDRI` | 0, 1, 2 | `EM#ILandrin` (the three versions of her spider request; one global) |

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
| `EM#TalkC` | Talks C (nine more talks, `talks_c.d`): even = waiting, odd = talk ready (talk n is 2n-1), 18 = all nine done. Restarts and shares `EM#TalkTimer` |
| `EM#Talk9Timer`, `EM#Talk9TimerStarted` | Talk 9's own delay (`em_talk9_delay`, 600 s), started in Chapter 7 once talk 6 is done (`EM#Talk` 12 or more) |
| `EM#BElara`, `EM#BIsolde` | Banters played with each: 0 to 6 |
| `EM#BTrio` | Trio banters played: 0 to 2 |
| `EM#BElara2`, `EM#BIsolde2` | The five extra banters with each, after the six: 0 to 5 |
| `EM#BTrio2` | The eight extra trio banters: 0 to 8 |
| `EM#BTrio3` | The three trio banters C, opened by Elara, Isolde and Evelyn (`trio_c.d`): 0 to 3 |
| `EM#Story1`-`EM#Story8` | The eight story scenes with the party: 0 not yet, 1 ready, 2 played, 3 dropped (`party_story.baf`, `party_story.d`) |
| `EM#BQueueE`, `EM#BQueueI` | 0/1, the queue banter with Elara or Isolde has played |
| `EM#VImoen`, `EM#VJaheira`, ... | Banters played with each vanilla BG1 companion: 0 to 3 for Minsc, Jaheira, Kivan, Coran and Edwin; 0 to 2 for Imoen, Khalid, Viconia, Safana, Montaron, Faldorn (`EM#VFaldorn`) and Shar-Teel (`EM#VSharteel`); 0 to 1 for the rest, Alora (`EM#VAlora`) and Eldoth (`EM#VEldoth`) included |
| `EM#BTimer` | Real-time delay between banters (`em_banter_delay`, 1200 s), shared by all |
| `EM#I<Name>` | Interjection played (table above) |
| `EM#W<Name>` | World one-liner played, 0/1 each (30, one per place or event, set only when the line plays) |
| `EM#WD<Name>` | World dialogue (`Nashkel`, `Cloakwood`, `Baldur`, `Candle`, `Durlag`, and the late places `Catacomb` BG2619, `Maze` BG0123, `Ulgoth` BG1000, `Isle` BG2000): 0 not yet, 1 ready, 2 done |
| `EM#WTimer`, `EM#WTimerStarted` | Real-time gap between world comments (`em_w_gap`, 60 s; `em_w_gap2`, 120 s after a dialogue); `EM#WTimerStarted` 1 once the gap has been started on her first pass in the party |
| `EM#WX<Name>` | Scout place line played, 0/1 each (14; v0.6.0) |
| `EM#WZ<Type>` | Scout creature warning played, 0/1 each (12 types; v0.6.0) |
| `EM#WCamp` | Scout camp remarks played, 0 to 8 (v0.6.0) |
| `EM#WDCamp`, `EM#WDRoute`, `EM#WDCarnival`, `EM#WDAmbush` | Scout small dialogues: 0 not yet, 1 ready, 2 done (v0.6.0) |
| `EM#WZTimer`, `EM#WCampTimer`, `EM#WTimerStarted2` | Real-time gaps between creature warnings (`em_ws_gap`, 60 s) and camp remarks (`em_wc_gap`, 7200 s); `EM#WTimerStarted2` 1 once both have been started |
| `EM#SoDMoved` | SoD (`sod_move.baf`, `sod.d`): 0 not placed, 1 Ducal Palace `BD0101` (or in the party when SoD reached it), 2-4 the camp of `bd_npc_camp_chapter` 2-4 |
| `EM#SoDMet` | SoD: 1 after the reunion greeting, or if she was in the party when SoD reached `BD0101` |
| `EM#SoDFlirt`, `EM#SoDFlirtTimer`, `EM#SoDFlirtSet` | SoD romance follow-up: 0 not yet, 1 march talk ready, 2 seen (march talk or reunion line); the march talk's delay and its started flag |
| `EM#SoDB<Name>` | SoD banters played, 0/1 each: `Jaheira`, `Jaheira2`, `Minsc`, `Minsc2`, `Corwin`, `Glint`, `Voghiln`, `MKhiin`, `Dorn`, `Neera` |
| `EM#SoDI1`-`EM#SoDI12` | SoD interjections played |
| `EM#SoDTalk`, `EM#SoDTalkTimer`, `EM#SoDTalkSet` | SoD talks: even waiting, odd ready, 12 done; the delay and its started flag |
| `EM#BElaraSoD`, `EM#BIsoldeSoD` | SoD banters with Elara and Isolde: 0 to 6 |
| `EM#BTrioSoD`, `EM#BTrioSoDJ` | SoD trio banters: 0 to 2; the jealousy banter 0/1 |
| `EM#SoDScene` | Component 1 in SoD: even waiting, odd ready, 6 all three scenes played |
| `EM#SoDX<Place>`, `EM#SoDZ<Type>`, `EM#SoDCamp` | SoD scout senses: place line 0/1 (11), creature warning 0/1 (8), camp remarks 0 to 6; timers `EM#SoDXTimer`, `EM#SoDZTimer`, `EM#SoDCampTimer` (`em_wcs_gap`, 3600 s) |
| `EM#EETParting` | 1 parted after BG1, 2 left behind in SoD, 3 with the party at the arrest (`eet_arrest.baf`, `eet_parting.baf`) |
| `EM#Mature` | Component 1: 1 joke 1 ready, 2 done, 3 joke 2 ready, 4 done |
| `EM#Scene1` to `EM#Scene4` | Component 1: 0 none, 1 ready, 2 played |
| `EM#STease1` to `EM#STease4` | Component 1: the teasing banter after scene n has played, 0/1 |

Read only, never written: `ED#ElaraFlirt`, `ED#ElaraFlirtEnd`, `ED#ElaraTalk9`, `IS#Flirt`, `IS#FlirtEnd`, `IS#Talk9`. An unset global of an absent mod reads 0 and blocks nothing.

## Text ranges

All player-visible text is in `tra/english/*.tra`; none in `.tp2`, `.tpa`, `.d` or `.baf`. Every tra is in the tp2 `LANGUAGE` block except `bg1_mature.tra`, which component 1 loads itself (`LOAD_TRA`).

| Range | File | Used for |
|---|---|---|
| `@1-@99` | `setup.tra` | installer strings (in use: 1 to 6) |
| `@100-@299` | `bg1_evelyn.tra` | creature name and bio, the bow, the meeting and Pell, the post dialogue (in use: 100 to 214) |
| `@4000-@4027` | `bg1_scout.tra` | the Scout kit: lower and mixed name, kit help text (4000 to 4002), then ability names and descriptions, name at 4010 + 2n, description at 4011 + 2n (in use: 4000 to 4027) |
| `@300-@699` | `bg1_talks.tra` | talks 1 to 14 and the Chapter 7 talk (in use: 300 to 589; the Chapter 7 talk from 450) |
| `@700-@999` | `bg1_banters.tra` | Elara 700 to 799, Isolde 800 to 899, trio and queue 900 to 999 (in use: 700 to 955) |
| `@1000-@1199` | `bg1_interjections.tra` | the interjections (in use: 1000 to 1032) |
| `@1200-@1499` | `bg1_world.tra` | world one-liners and the five world dialogues (in use: 1200 to 1387; dialogues from 1300, the four late-place dialogues at 1350, 1360, 1370, 1380) |
| `@1500-@1999` | `bg1_vbanters.tra` | Banters with vanilla BG1 companions, 16 numbers each (in use: 1500 to 1889; Imoen 1 is 1500 to 1508 since v0.6.0) |
| `@7000-@7179` | `bg1_talks_c.tra` | talks C, nine talks, 20 numbers each, talk n at 7000 + 20 * (n - 1): +0 opening, +1 to +3 the replies, +4 to +6 the answers, +7 a closing line, +8 and +9 two replies inside one answer, +10 and +11 what she says to them (in use: 7000 to 7011 of each block) |
| `@6000-@6999` | `bg1_scout_talk.tra` | Scout dialogue (v0.6.0): place lines 6000 to 6013, creature warnings 6050 to 6061, camp remarks 6100 to 6107, small dialogues 6150 to 6185 (ten numbers each), banters 6250 to 6449 (16 numbers each) |
| `@2000-@2999` | `bg1_story.tra` | the story quest (in use: 2000 to 2161; free from 2162) |
| `@3000-@3099` | `bg1_group.tra` | the three talks about the group (in use: 3000 to 3026). The group plan named 2000-2099, which the story quest already holds. |
| `@3100-@3499` | `bg1_group.tra` | pair banters (Elara 3100-3179, Isolde 3200-3279) and trio banters (3300-3419), 16 numbers each; trio banters C 3428-3475 (C1 3428, C2 3444, C3 3460) |
| `@8000-@8999` | `sod.tra` | Siege of Dragonspear (v0.8.0): reunion, dismissal and the arrest 8000 to 8099 (in use 8000 to 8020); romance follow-up 8100 to 8199 (8100 to 8124); interjections 8200 to 8299 (8200 to 8211); banters with the SoD companions 8300 to 8499, 16 numbers each (8300 to 8449); talks 8500 to 8619, 20 each; Elara banters 8700 to 8795 and Isolde banters 8800 to 8895, 16 each; trio 8900 to 8959, 20 each; partner answers in interjections 8960 to 8967; scout senses 8620 to 8665 (places 8620-8630, warnings 8640-8647, camp 8660-8665) |
| `@5000-@5299` | `bg1_mature.tra` | component 1, local only (in use: 5000 to 5279) |
| `5300-5499` (numbers without `@`, see below) | `bg1_mature.tra` | component 1 teasing, local only (in use: 5300 to 5339; trio banter 5500 to 5512, same file, same rule, only `mature_trio.d` names them). Public files name these strings only in `mature_tease.d`, so this row and the doc leave out the `@`; `mature_leak.py` enforces it |

## Talks and the flirt track

`EM#Talk` is odd when talk n is ready (2n-1). The override script raises it when `EM#TalkTimer` has expired and it is safe to talk (valid for dialogue, awake, no combat, no enemy in sight), and starts the dialogue. Every opening reply of a talk makes the counter even again and restarts the timer. The chapter gates: talks 1 to 5 any time, 6 to 10 `CHAPTER` above 2, 11 to 14 above 4. Talks 2, 5, 7, 8, 9 and 14 offer a flirt reply (adds 1 to `EM#Flirt`) and a friendship reply (`EM#FlirtEnd` 2), only while `EM#FlirtEnd` is 0.

Talk 9 (`talk9.d`): Chapter 7, its own timer. Its start block waits while Elara's or Isolde's talk 9 is ready, and its dialogue state carries a weight that puts it before a pending ordinary talk. Endings, in this order: kiss (`EM#Flirt` 3 or more, `EM#FlirtEnd` 0, neither `ED#ElaraFlirtEnd` nor `IS#FlirtEnd` is 1, and the player accepts), queue (`EM#Flirt` 1 or more, `EM#FlirtEnd` 0, one of the two is 1: she names Elara, or else Isolde), friendship (everything else, or the player declines). Rulings:

- Talk 9 restarts `EM#TalkTimer`, so the ordinary talks and the optional scene 2 wait one `em_talk9_delay` after it.
- Talk 9 can play before talks 7 to 14 if Chapter 7 comes early: its timer starts once talk 6 is done (`EM#Talk` 12 or more), by design, because Chapter 7 is short. The skipped talks then wait for the next timer and stop at the end of Chapter 7.
- Every talk start state carries the script's gates (`CHAPTER` below 8, `SOD_fromimport` 0): a player who clicks her uses the dialogue directly, and a talk left ready at the end of BG1 would otherwise play in SoD.

### Talks about the group (BG1 group dialogue)

Three more talks, `bg1/dlg/talks_group.d`, each with its own once-global: `EM#TalkE` (about Elara), `EM#TalkI` (Isolde), `EM#TalkG` (the group, Chapter 5+, both in the party). 0 not ready, 1 ready, 2 done. A talk needs its subject in the party (`ED#ELARA`, `IS#ISOL`) and `EM#BElara` / `EM#BIsolde` above 1, in both the script blocks and the dialogue state. Only script names and globals appear, so bare EET compiles. The raise blocks are at the bottom of `EM#EVELY.baf` and fire only with `EM#Talk` even and at the cap of the ordinary talks (10 below Chapter 3, 20 below Chapter 5, or 28), once `EM#TalkTimer` expired and no other group talk ready. The opening reply sets the once-global to 2 and restarts `EM#TalkTimer`. None writes `EM#Talk`, `EM#Flirt` or `EM#FlirtEnd`. A ready talk whose subject left stays 1 until she is back. The start waits while any talk 9 is ready. Check: `tools/tests/group_check.py` (from `eet-checks.sh`).

**Pacing against the other companions (final review).** A partner's talk 9 stays 1 when the partner leaves the party with it ready, so every new gate on `ED#ElaraTalk9` / `IS#Talk9` is `OR(2) !Global(<talk 9>,1) !InParty(<partner>)` (`em_st_safe`, the eight scenes' triggers; the three group-talk start blocks use `!IsValidForPartyDialogue`, which is false for an absent partner). The group-talk start blocks also wait for every ready story scene (`IS#Story1-8`, `EM#Story1-8`). `EM#TalkTimerStarted` is a stable name in `CROSSMOD.md` (1 = has joined, never reset). Checked by `story_talk9` and `story_once` in `party_story_check.py`, and `group_check.py`.

### Talks C (nine more talks)

`bg1/dlg/talks_c.d`, appended to `EM#EVELJ`, text `bg1_talks_c.tra` @7000-@7179 (talk n at 7000 + 20 * (n - 1)). Counter `EM#TalkC`: even = waiting, odd = talk ready (talk n is 2n-1), 18 = all nine done. Every opening reply adds 1 (making it even) and restarts `EM#TalkTimer`. Three replies per opening, each leading to 1 to 3 follow-up states, then EXIT. No flirt reply; the talks never touch `EM#Talk`, `EM#Flirt`, `EM#FlirtEnd`, `EM#TalkE/I/G` or `EM#Mature`. Every start state carries `CHAPTER` below 8 and `SOD_fromimport` 0, and the chapter gate of its talk.

| Talk | `EM#TalkC` | Gate | Topic |
|---|---|---|---|
| C1 | 1 | any | rabbit stew: she cooks the one dish she can, you skin (humour) |
| C2 | 3 | any | the harvest-fair archery contest she lost at home, to Maud the basket weaver |
| C3 | 5 | `CHAPTER` 3+ | lost in a town and lost in the woods |
| C4 | 7 | `CHAPTER` 3+ | what she would buy with one purse of her own |
| C5 | 9 | `CHAPTER` 5+ | the Cloakwood and the Iron Throne's logging |
| C6 | 11 | `CHAPTER` 5+ | her brothers: what she wants to show them |
| C7 | 13 | `CHAPTER` 6+ | a scout's map of the road so far (Nashkel, the bandit camp, the Cloakwood, the Iron Throne, Candlekeep); one more line only when her quest is closed (`EM#Q` 8, text @7132) |
| C8 | 15 | `CHAPTER` 6+ | who she has become since she left home: what she gained and lost |
| C9 | 17 | `CHAPTER` 7, `EM#Talk9` 2 | the Bhaal blood lived with: Sarevok next to her own brothers, Mielikki, what she has seen you choose. No flirt, reads the same on every flirt track |

The raise and start blocks are at the bottom of `EM#EVELY.baf`, below the group talks. A raise needs the timer expired and the safety lines, `EM#Talk` even and at the cap of the ordinary talks (10 below Chapter 3, 20 below Chapter 5, or 28), so C fills the gaps once the ordinary talks of the chapter have played; the talk to raise is the next one whose chapter gate holds (`EM#TalkC` 0 and 2 at any cap, 4 and 6 from the 20 cap, 8 and 10 only at 28, and 12 and 14 at 28 from `CHAPTER` 6; 16 at 28 only in `CHAPTER` 7 once `EM#Talk9` is 2: two more raise blocks). It also needs no `EM#TalkE/I/G` ready, no talk 9, no story scene (`em_story_wait`), and nothing in `em_talkc_wait` (`lib/evelyn.tpa`): no quest talk, no small world dialogue ready (component 1's jokes and scenes are not named, since component 0 must not mention them: they share `EM#TalkTimer` and restart it when raised, which keeps C out for one delay). The raise restarts `EM#TalkTimer`, so no other raise takes the slot before the start. The start block (`EM#TalkC` odd, the same wait for talk 9 and story scenes as the group talks) uses `StartDialogueNoSet(Player1)`. Not guarded the other way: the group raise blocks, the jokes and `em_w_safe` do not read `EM#TalkC`, so one of them can in rare cases become ready beside a ready C talk; the dialogue then plays them one after the other. Check: `talks_check.py` (`talks_c`, `talks_c_script`, from `eet-checks.sh`) walks the nine dialogue paths and simulates the five raise blocks over every chapter, `EM#Talk`, `EM#TalkC`, `EM#Talk9` and group-talk value.

### Story scenes with the party (BG1 group dialogue)

Eight scenes, `bg1/dlg/party_story.d` (CHAINs into `EM#EVELJ`, text `bg1_group.tra` @3600-@3999 reserved (scenes use @3600-@3919), scene n at 3600 + 40 * (n - 1)) and `bg1/baf/party_story.baf` (30 blocks, `EXTEND_TOP` onto `EM#EVELY.BCS`). They play when she is in the party with Elara, Isolde or both; Isolde's own build (`IS#Story1-8`, Elara and Isolde without Evelyn) covers the pair without her, and each scene plays once: raise and start need `!Global("IS#Story<n>","GLOBAL",2)`, and a ready scene drops 1 to 3 when the other build played it. Triggers: 1 Chapter 3, 2 Chapter 4, 3 Chapter 5, 4 Chapter 5 in a city area (`!EM#WDBaldur` 1), 5 Chapter 6 with `Teth` above 0 (`TalkedToTethtoril` 2 is set in the prologue; `!EM#WDCandle` 1), 6 Chapter 7 after every companion in the party has had her talk 9 (or `SarevokBehavior` above 0, a second raise block), 7 `SarevokBehavior` above 0 after scene 6, 8 `EnteredElderCity` 1 after scenes 6 and 7. Scenes 1-5 drop when the chapter moves past; 6-8 never. A scene is raised only while no earlier one is ready. It starts (`StartDialogueNoSet(Player1)`) only when every partner in the party is valid for dialogue, no combat, no enemy, no talk 9 and no quest talk ready; the first transition sets `EM#Story<n>` 2.

Her blocks sit below component 1's and the quest talk's and above the ordinary talks (`lib/party_story.tpa` is included before `lib/story.tpa`). Elara's lines are `== ED#ELARJ IF ~InParty("ED#ELARA")~`, Isolde's `== IS#ISOLJ IF ~InParty("IS#ISOL")~`, wrapped in `em_st_eo`/`em_st_ec` and `em_st_io`/`em_st_ic` (a comment when that join file is not in the game); with neither file nothing is compiled. No line of one partner names the other, and Evelyn's names neither, so every scene reads whole as a pair or a trio. Scene 6 (Bhaal) is the high point: Elara answers from Torm's teaching, Isolde from Jergal and the graves she has tended. Checked by `party_story_check.py` (`story_raise`, `story_once`, `story_drop`, `story_ch7_order`, `story_top`, `story_lines`, `no_partner_bare`) from `eet-checks.sh`.

## Banters

Six with each partner, alternating who opens (Evelyn 1, 3, 5; the partner 2, 4, 6), keyed on `EM#BElara` / `EM#BIsolde` 0 to 5. Banters 3 and 4 need `CHAPTER` above 2, banters 5 and 6 above 4. The two trio banters (`EM#BTrio` 0 and 1) need Chapter 3+ with the first two of each partner, and Chapter 5+ with the first four of each. The queue banters (`EM#BQueueE`, `EM#BQueueI`) need the partner's flirt started (`ED#ElaraFlirt` above 1, or the Isolde equivalent), `EM#Flirt` above 0 and `EM#FlirtEnd` 0 (a ruling: once her own story is decided, the joke is gone); they come first in the file, so they win over a numbered banter that is also ready.

Every opening needs `CHAPTER` below 8, `SOD_fromimport` 0, the partner in the party, valid and in sight, and a fresh `EM#BTimer` expiry. Her openings are appended to `EM#EVELB`, the partner's to `ED#ELARB` / `IS#ISOLB`. If a partner's file is not in the game when Evelyn is installed, that part is not compiled and no reference to the missing file exists on bare EET (`lib/banters.tpa`).

Extra banters (`elara_group.d`, `isolde_group.d`, `trio_group.d`): five with each partner, needing the old counter at 6 and `EM#BElara2` / `EM#BIsolde2` at n-1 (1-2 `CHAPTER` above 2, 3-5 above 4; Evelyn opens 1, 3, 5). Eight trio banters on `EM#BTrio2`: 1-2 any chapter (stiff, polite), 3-4 `CHAPTER` above 2 with `EM#BTrio` above 0, 5-8 above 4 with `EM#BTrio` 2. They mention no quest. Checked by `banter_states.py` (`pair2`, `trio2`, `trio_both`).

Trio banters C (`trio_c.d`, text `bg1_group.tra` @3428-@3475), counter `EM#BTrio3` 0-3 (only this file writes it). Unlike the other trios each is opened by a different one of the three, in that girl's own banter file (`CHAIN ... THEN ~ED#ELARB~`, `~IS#ISOLB~`, `~EM#EVELB~`; `tease_trio.d` already opens in `IS#ISOLB` the same way), so the trigger runs there and checks the other two (`InParty`, `IsValidForPartyDialogue`, `See`; Evelyn as `EM#EVELY`). 1 Elara opens, any chapter, `EM#BTrio2` above 1: hair (Isolde trims the dead, Evelyn braids Elara). 2 Isolde opens, `CHAPTER` above 2, `EM#BTrio2` above 3: three habits of the protagonist, named with `<CHARNAME>` only, no pronouns, no flirt. 3 Evelyn opens, `CHAPTER` above 4, `EM#BTrio2` above 7: what to wear to a ball at the ducal palace. Each needs the previous (`EM#BTrio3` 0, 1, 2), the BG1 gates and `EM#BTimer`; the gates on `EM#BTrio2` are "at least" (`GlobalGT`), so one can become eligible beside the old trio banter with the same `EM#BTrio2`, and the two simply both play, each once. Compiled by `lib/banters.tpa` only when both `ED#ELARB.DLG` and `IS#ISOLB.DLG` exist. Checked by `banter_states.py` (`trio3_order`).

Flirt teasing (`tease_elara.d`, `tease_isolde.d`, `tease_trio.d`, text `bg1_group.tra` @3500-@3547): three banters on the once-globals `EM#Tease1` (Evelyn teases Elara, opens in `EM#EVELB`, only with `ED#ELARB.DLG`), `EM#Tease2` (Evelyn teases Isolde, only with `IS#ISOLB.DLG`) and `EM#Tease3` (Isolde and Elara tease Evelyn, opens in `IS#ISOLB`, only with both). 0 not played, 1 played. All need `CHAPTER` above 2, the usual BG1 gates, the shared `EM#BTimer` (the opening restarts it), and earlier familiarity: `EM#BElara` above 1 (1), `EM#BIsolde` above 1 (2), `EM#BTrio` above 0 (3). Flirt gates, read only: the teased one's flirt above 0 and an `OR(2)` of the other two (`ED#ElaraFlirt`, `IS#Flirt`, `EM#Flirt`), and the teased one's flirt end not 2. No jealousy, nobody is asked to choose. Checked by `group_check.py --tease` (`tease_gates`, from `eet-checks.sh`).

## Siege of Dragonspear (v0.8.0)

Plan: `docs/superpowers/plans/2026-12-09-evelyn-sod.md`. Wave 1 keeps her in the party into SoD; wave 2 adds the romance follow-up, twelve interjections and ten banters with the SoD companions; wave 3 adds six talks with the player, six banters each with Elara and Isolde, three trio banters and four answers from them in her interjections; wave 4 adds scout senses in SoD. Code: `lib/sod.tpa`, `bg1/baf/sod_move.baf`, `bg1/baf/sod.baf`, `bg1/dlg/sod.d`, `bg1/dlg/sod_flirt.d`, `bg1/dlg/sod_banters.d`, `bg1/dlg/sod_interjections.d`, `bg1/dlg/sod_talks.d`, `bg1/dlg/sod_elara.d`, `bg1/dlg/sod_isolde.d`, `bg1/dlg/sod_trio.d`, `bg1/baf/sod_scout.baf`, `bg1/baf/eet_arrest.baf`, `bg1/baf/eet_parting.baf`; text `tra/english/sod.tra` (@8000-@8999).

- **The SoD exit is gone.** Her script keeps only the never-joined cleanup (`EM#TalkTimerStarted` 0, `CHAPTER` above 7). All BG1 content stays gated to `CHAPTER` below 8 and `SOD_fromimport` 0; every BG1 `CHAIN` opening in `bg1/dlg/` already carries the chapter gate (checked 2026-12-09).
- **Tables.** `BDDIALOG.2DA`: `EM#EVELY EM#EVELP EM#EVELJ EM#EVELD`. `BDBANTER.2DA`: `EM#EVELY EM#EVELB`. EET ships both.
- **Join file: `EM#EVELJ`, not a new file** (the plan suggested `EM#EV2J`). EET_end (`EET_end.tp2`, "Analyzing ... campaign") takes the first table's join file of a row key as the main file and appends every later, different join file to it, remapping EXTERNs. Evelyn has no `PDIALOG` row, so `BGDIALOG` gives `EM#EVELJ`; `BDDIALOG` names the same file, so nothing is appended or remapped, and no PID triggers are added (its array holds only the BG1 key). A later SoA component must keep `EM#EVELJ` as her join file in `PDIALOG`, or check EET_end again.
- **Rejoin** (`sod_move.baf` in `BD0101`, `BD7100`, `BD3000`, as Elara's and Isolde's): in the party, `EM#SoDMoved` 1 and `EM#SoDMet` 1; out of it (`BeenInParty`, alive, `CHAPTER` below 13), `MoveGlobal` to her point and `EM#KickedOut` 1, once per stage (`EM#SoDMoved` 0 / < 3 / < 4).
- **Points** (`lib/config.tpa`, `em_sod_*`), found and checked with `tools/sod_points.py` on `~/Games/EET/bg2ee-evelyn` (ARE from `override/`, search maps with `--biff-get`): `BD0101` [656.912], `BD1000` [896.3280], `BD7100` [592.3328], `BD3000` [1104.1552]. The tool reproduces Elara's measured distances (93 px actor and 166 px entrance at her `BD0101` point). `BD0101`'s free floor north of the Flaming Fist block is taken by Elara, Isolde and the vanilla companions; hers is 83 px north of that block, which marches out at once.
- **Dismissal** (`sod.d`, WEIGHTs -12 to -5 before the BG1 states): after the arrest she cannot follow (`em_sod_closed`); chapter 12 in `BD4100`, `BD4300`, `BD4400`-`BD4700` she refuses and rejoins; chapters 8-12 stay, wait here, or go to the current camp; SoD's chapter 7 stay, wait at the palace, or go to it. Every state that leaves her out sets `bd_joined` (LOCALS) 0. The reunion checks the party size (`em_sod_reunion_full`, the text of the BG1 `rejoin_full`).
- **Romance follow-up (wave 2).** Three tones from talk 9: kiss (`EM#FlirtEnd` 1), queue (`EM#FlirtEnd` 2, `EM#Flirt` above 0, and `ED#ElaraFlirtEnd` or `IS#FlirtEnd` 1), friendship (everything else, also talk 9 never played). A dismissed Evelyn's reunion opens with one more line for the kiss (WEIGHT -11) or the queue (-10) and sets `EM#SoDFlirt` 2; the friendship tone is the plain reunion. An Evelyn in the party gets a march talk in `EM#EVELJ` (`sod_flirt.d`): `bg1/baf/sod.baf` starts `EM#SoDFlirtTimer` (`em_sod_flirt_delay`, 900 s) on her first pass in chapters 8-12, raises `EM#SoDFlirt` 1 when it has run out and it is safe to talk, and starts the talk; the talk sets 2. Five start states, which exclude each other: kiss, queue, and three for friendship (a trigger cannot negate an OR). The queue test reads the partners' globals in SoD, so a partner romance confirmed after talk 9 also counts as the queue.
- **Banters with the SoD companions (wave 2).** Ten, all opened by Evelyn in `EM#EVELB` (`sod_banters.d`): Jaheira 2, Minsc 2, Corwin, Glint, Voghiln, M'Khiin, Dorn, Neera. Rasaad and Baeloth are left out (open decision in the plan). The companions speak from their SoD join files, which `lib/sod.tpa` reads from `BDDIALOG.2DA` (`em_sod_j_<NAME>`; the install fails if one is missing). Each plays once (`EM#SoDB<Name>`), chapters 8-12, both speakers valid and in sight; the second with Jaheira and Minsc waits for the first and chapter 10.
- **Interjections (wave 2).** Twelve in `EM#EVELJ` (`sod_interjections.d`, `EM#SoDI1`-`EM#SoDI12`): six in the scenes Elara and Isolde use, six in scenes for a scout (listed in the file, with how each state was checked): the Flaming Fist scout at Coast Way Crossing (`BDFSCOUT` 2), Dugraf at Boareskyr Bridge (`BDDUGRAF` 2), De Lancie on the tunnels under Dragonspear (`BDDELANC` 11), Brother Deepvein in Dead Man's Pass (`BDDEEP` 13), Nederlok at the siege (`BDNEDERL` 56) and Darnas in Avernus (`BDDARNAS` 5). Found by decompiling every `BD*.DLG` of the EET clone and reading each candidate's transitions; rejected were random barks (`BDBFORT9`, `BDREFG`), states with `Enemy()` (`BDBRIELL` 1) or item gifts (`BDCOLDH`, `BDDELANC` 20-29, `BDMURS` 42).
- **Talks with the player (wave 3).** Six in `EM#EVELJ` (`sod_talks.d`), scheduled by `bg1/baf/sod.baf`: `EM#SoDTalk` even waiting, odd ready, 12 done; `EM#SoDTalkTimer` (`em_sod_talk_delay`, 1800 s) starts on her first pass in the party in SoD and after each talk. Gates, all with `SOD_fromimport` 1 and `CHAPTER` below 13: 1 any time (SoD's chapter 7 on), 2 chapter 8+, 3 chapter 9+, 4 chapter 10+ and `bd_plot` > 299, 5 chapter 11+, 6 chapter 12 and `bd_plot` > 585. Nothing is raised or started while the march talk is ready (`EM#SoDFlirt` 1). These blocks are left out of the BG1 talk-block checks (`EM#EVELY.core.baf`) and checked in the SoD section.
- **Banters with Elara and Isolde (wave 3).** Six each, own counters `EM#BElaraSoD` and `EM#BIsoldeSoD` (0 to 6), the BG1 timer `EM#BTimer` tested as `!RealGlobalTimerNotExpired` (true for a timer never set). They alternate openers (Evelyn opens Elara 1, 3, 5 and Isolde 2, 4, 6) and follow the campaign by `CHAPTER` and `bd_plot` (174, 279, 300, 405, 500, 585), lower bounds only. Trio: `EM#BTrioSoD` 0 to 2 (the camp wager, who carries whom) and `EM#BTrioSoDJ` (jealousy, only with `EM#FlirtEnd` 1 and `ED#ElaraFlirtEnd` or `IS#FlirtEnd` 1; words only). Each part compiles only with the partner's banter file, as in BG1.
- **Answers in her interjections (wave 3).** Isolde answers in 3 (the camp attack) and 10 (Dead Man's Pass), Elara in 6 (the arrest) and 8 (Boareskyr Bridge), each followed by Evelyn's reply. `lib/sod.tpa` reads the partners' SoD join files from `BDDIALOG.2DA` (`ED#E2J`, `IS#I2J` on EET) and builds the lines in a macro (`EM_SOD_BRANCH`; a function would keep the result local).
- **Scout senses (wave 4).** `bg1/baf/sod_scout.baf`, at the bottom of her script, talk only (`DisplayStringHead`). Eleven place lines, areas and names read from EET's `worldmap.wmp` (`BD1000` Coast Way Crossing, `BD7000` Coast Way Forest, `BD7100` Troll Claw Woods, `BD7200` Forest of Wyrms, `BD7300` Dead Man's Pass, `BD7400` Bloodbark Grove, `BD2000` Boareskyr Bridge, `BD3000` the coalition camp, `BD4000` Dragonspear Castle, `BD5000` the Underground River, `BD4400` Avernus). Eight creature warnings on RACE.IDS types that BG1's warnings do not use (TROLL, GOBLIN, GHOUL, SKELETON, ZOMBIE, SPECTRE, DEMONIC, IMP). Six camp remarks after outdoor rests. Guards `em_w_sod_safe` and `em_ws_sod_safe` (`lib/sod.tpa`): chapters 8-12, and for the place lines and camp remarks no enemy in sight and no SoD talk or march talk ready. Globals are `EM#SoDX`/`EM#SoDZ`/`EM#SoDCamp`, not `EM#W...`, so the BG1 world-block checks leave them alone.
- **Component 1 in SoD (18+).** Three of the author's scenes (5-7) in `bg1/dlg/sod_mature.d`, raised and started by `bg1/baf/sod_mature.baf` on top of her script; text in the local `bg1_mature.tra` @5600-@5657. `EM#SoDScene` even waiting, odd ready, 6 done; they share `EM#SoDTalkTimer` with the SoD talks. Male protagonist and `EM#FlirtEnd` 1. Scenes 5 and 7 play at night in the camps where Thaird rents rooms (`BD1000`, `BD3000`, `BD7100`; he is SoD's only innkeeper, `BDTHAIRD.STO`), scene 6 outdoors by day from chapter 9.
- **The end of SoD.** `BDCUT61` (the arrest) records `EM#EETParting` 3 while she is in the party. `K#TELBGT` (EET's move to SoA) makes her leave the party before its destroy blocks and records 1 or 2 if nothing was set; she stays alive and global, so a later SoA component can move her with her items and experience.

### SoD in-game checklist (wave 1, not played yet)

- [ ] With her in the party when Sarevok falls: she is still in the party in Korlasz's tomb (`BD0120`) and in the palace; no greeting plays.
- [ ] Dismissed in Beregost before Sarevok: she stands at [656.912] in `BD0101` and greets the party; "Come with us" brings her back.
- [ ] The same with a full party: she says the party is full and waits; talking to her later offers the rejoin.
- [ ] Dismissed in SoD's chapter 7 in the palace, and outside it: she waits in the palace.
- [ ] Dismissed at Coast Way Crossing, Troll Claw Woods and the coalition camp: "go back to the camp" moves her there; "wait here" is collected by the next camp.
- [ ] Dismissed in Avernus or in Dragonspear's keep after Avernus: she refuses and stays in the party.
- [ ] After the arrest, talking to her gives the goodbye line and no rejoin.
- [ ] The move to SoA finishes normally with her out of the party.
- [ ] Wave 2: after the kiss, dismissed in Beregost: the reunion opens with the kiss line; no march talk later.
- [ ] Wave 2: after the kiss, in the party: about 15 minutes into the march (chapter 8) the march talk plays, once.
- [ ] Wave 2: friendship and the lost race each give their own march talk.
- [ ] Wave 2: the banters with Jaheira and Minsc (two each, the second from chapter 10), and the others with the companions you take.
- [ ] Wave 2: the twelve interjections play once each, and every scene goes on as before after her line.
- [ ] Wave 3: the six talks come about half an hour apart, talk 4 only after reaching the coalition camp, talk 6 only after Avernus.
- [ ] Wave 3: with Elara and Isolde in the party, the pair banters follow the campaign and alternate who opens; the two trio banters play; the jealousy banter only with two romances confirmed.
- [ ] Wave 3: Elara answers at the bridge and the arrest, Isolde at the camp attack and in Dead Man's Pass.
- [ ] Wave 4: place lines on first entering the eleven areas, a warning on first seeing trolls, goblins, undead and devils, and camp remarks after outdoor rests on the march.

Research kept from v0.1.0 (Task 4): BG1 ends when Sarevok dies: `BG0125` starts the cutscene `BDSODTRN`, which sets `EndOfBG1` 1 and `SOD_fromimport` 1, resurrects and rejuvenates `Player2` to `Player6`, then runs `MoveToCampaign("SoD")`. Decompiled from a game folder with EET and these mods:

- `BDSODTRN` names no companion. A mod NPC in the party travels with the party to `BD0120` (Korlasz's tomb) and SoD's Chapter 7. Only vanilla BG1 NPCs are removed (`BD0103` and `BD0120` destroy a fixed list). So nothing in vanilla or EET removes her.
- An Evelyn dismissed earlier, left waiting in a BG1 area, is untouched by `BDSODTRN`; SoD's `BD0101` moves her (v0.8.0). A never-joined Evelyn (`EM#TalkTimerStarted` 0) is destroyed whenever her area is loaded from `CHAPTER` 8 on. `BeenInParty(Myself)` cannot test this: it takes a script name, not an object.
- `BD0103` moves every `Player1`-`Player6` backpack (not equipped items) into the container `PlayerChest00` while `BD_PLOT` is below 51 (Elara's DEVELOPMENT.md), hers included.
- EET's `K#TELBGT` (end of SoD) runs `LeaveParty()` and `DestroySelf()` on every `Player2` to `Player6`; `eet_parting.baf` makes her leave first.

## Component 1 (18+)

Its structure is public; its text is not. `mature.baf` goes on top of `EM#EVELY.BCS` with `EXTEND_TOP` (a ruling): her ordinary talks raise on every timer expiry and sit above anything added at the bottom, so jokes and scenes appended there would only get a turn after all fourteen talks. On top, a ready joke or scene goes first, and the talks continue one timer later. Uninstalling restores the file exactly. `mature.d` is appended to `EM#EVELJ`.

- Two jokes (`EM#Mature` 1 to 4), raised after talk 5 (the kiss joke; `EM#Talk` 10 or more) with `EM#Flirt` 2 or more and no friendship decided; the second from Chapter 4.
- Four scenes (`EM#Scene1` to `EM#Scene4`), for a male protagonist (`Gender(Player1,MALE)`): the first at an inn from Chapter 4 on, after the second joke and with `EM#Flirt` 3 or more; the second outdoors after talk 9, after the kiss ending; the third at an inn after the second; the fourth in any BG1 chapter after the first joke, with `EM#Flirt` 3 or more and no friendship decided, on a wilderness map (`AreaType(OUTDOOR)`, not `CITY`) and not by day. It is written for a woodland camp, but only Cloakwood and a few other maps carry the `FOREST` area flag, so the gate is any wilderness map. Inns are an area list in `lib/mature.tpa` (how it was made is in its comment), checked against the game at install time. Only one joke or scene is ready at a time: the joke raises refuse while a scene is ready, the scene raises while a joke or another scene is. Each scene has two replies; both mark it played and restart `EM#TalkTimer`.
- Teasing (`bg1/dlg/mature_tease.d`, `EM#STease1` to `EM#STease4`): four banters CHAINed from `EM#EVELB` after her scenes. Tease n opens on `EM#Scene<n>` 2, a male protagonist, her in the party, at least one installed partner (`ED#ELARA`, `IS#ISOL`) in the party, valid and in sight, the BG1 gates, no combat and `EM#BTimer` expired; the opening restarts `EM#BTimer`. The "at least one partner" part is built in `lib/mature.tpa` (`em_ts_open`, a product of `OR(2)` groups, since a trigger list cannot nest an AND in an OR) for the partners whose banter file is in the game; each partner's lines sit behind `InParty`, `IsValidForPartyDialogue` and `See` of her (a partner who is not valid or not in sight is skipped silently) and in a comment guard (`em_ts_eo`/`em_ts_ec`, `em_ts_io`/`em_ts_ic`), so with neither banter file nothing is compiled and with one only hers. Evelyn's lines are unconditional, name no partner and react to the situation, not to a quote of one partner (`stease_envy` flags shared words with the partner lines just before), so each banter reads whole with Elara, with Isolde or with both. The last line of each partner is a little envy, behind her own flirt counter (`ED#ElaraFlirt` or `IS#Flirt` above 0, flirt not ended as friendship); without it she only teases. Scene 4 plays on being overheard. Checked by `mature_check.py` (`stease_gate` on the decompiled `EM#EVELB`, `stease_envy` on the source) and `mature_leak.py` (`stease_leak`).
- Trio banter (`bg1/dlg/mature_trio.d`, `EM#MTrio` 0/1, text `bg1_mature.tra` @5500-@5512): Isolde opens in `IS#ISOLB`; the three talk frankly about finding the protagonist attractive (crude, no act described, no romance claimed; `<CHARNAME>` and gender tokens only, so any protagonist and flirt state). `CHAPTER` above 4, `EM#BTrio3` above 1 (read only; component 0 writes it), BG1 gates, `EM#BTimer`. Compiled from `lib/mature.tpa` only with both `ED#ELARB.DLG` and `IS#ISOLB.DLG`. `mature_check.py` (`mtrio`) checks that component 0 sources and a component-0-only install have no trace of it and that the opening and chain are right with component 1; `mature_leak.py` (`mtrio_leak`) keeps the numbers out of every other public file.
- Every raise and start block carries `em_mat_safe`: the shared safety conditions, `CHAPTER` below 8, `SOD_fromimport` 0, no talk 9 ready (hers, Elara's or Isolde's), and `EM#Talk` even.

## EET notes

- BG1 areas are `BGxxxx` (Beregost `BG3300`, Candlekeep `BG26xx`). Imoen's BG1 script name is `IMOEN2`. The BG1 table names are `BGDIALOG` and `BGBANTER`.
- `lib/platform.tpa` resolves each patched BG1 dialogue to `NAME_` if EET renamed it, else `NAME`.
- Candlekeep (`BG26xx`) closes behind the party: the post dialogue never offers "wait here" there (`em_candlekeep_check`, built from every `BG26xx` area of the game). "Go back to Beregost" is always offered.
- The spawn point and Pell's were checked against the area's search map, actors, doors and entrances; the numbers are in `lib/config.tpa`.
- Never give her `DPLAYER2` as a default script: its first block starts the leave-party dialogue on any creature out of the party. The default script is empty; the engine sets it when she joins.
- Install order: EET, Elara, Isolde, Evelyn, `EET_end`. `dev-install.sh` takes `EET_end` off before touching the mod and puts it back afterwards.

## Scout kit (v0.5.0)

Evelyn is a Thief with a hidden kit, `EM#SCOUT`. The author's draft is `docs/scout-kit-draft.md`; the design is `docs/superpowers/specs/2026-12-09-evelyn-scout-kit-design.md`. The kit is hers alone: `ADD_KIT` gets no `KITTABLE` entries (`~~`), so it is not offered at character creation, and no other creature has it.

### How it is built

`lib/scout.tpa` is game-neutral and idempotent: no BG1 variable, area or resource, nothing EET-only, and safe to include twice (a kit already in `KITLIST.2DA` is not added again, and no table gets a second `EM#SCOUT` row or column). A future BG2:EE, SoA or ToB component can include it as it is. The author wants the kit to work through SoD, SoA and ToB. On EET it does, because one set of tables serves the whole trilogy: the same `KITLIST`, `CLAB`, `THIEFSKL`, `BACKSTAB` and the rest apply in every part, and the Scout's rows go to level 40.

- **Tables cloned from the Thief at install:** `BACKSTAB` (x2 from level 1; level 0 as the Thief), `THIEFSKL` (40 points at start, 25 per level), `THIEFSCL` (Pick Pockets and Set Traps 0), `WEAPPROF` (the draft's caps by weapon id), `ALIGNMNT` (the three evil columns 0), and the EE tables that carry a kit row or column. `ADD_KIT` appends the kit to `KIT.IDS`, and `scout.tpa` fills the `KITIDS` column of `KITLIST.2DA` itself. `CLASTEXT`, `BGCLATXT` and `SODCLTXT` (the ones the game has) get an `EM#SCOUT` row modelled on the Swashbuckler's, with the kit's own strings (`@4000` to `@4002`) and the `KITLIST` row number as `KITID`.
- **Kit id:** never hard-coded. `em_scout_kit = 0x4000 + the row of EM#SCOUT in KITLIST.2DA`. The CRE writes it as `em_scout_kit << 16` at 0x244 (class 4 at 0x273).
- **Static files:** `scout/EM#SCLAB.2DA` (40 levels: `AP_EM#SC01` at 1, `GA_EM#SC02` at 1, 9, 17, 25 and 33, `AP_EM#SC03` at 4, `GA_EM#SC04` at 6, 14, 22, 30 and 38, `AP_EM#SC05` at 10, `GA_EM#SC06` at 15, `AP_EM#SC07` at 20) and `scout/LUEMS.2DA` (the HLA table, LUABBR abbreviation `EMS`). Both are copied; `LUEMS.2DA` keeps the Thief's Evasion, Greater Evasion, Use Any Item, Avoid Death, Alchemy and Scribe Scrolls and drops Set Spike Trap, Set Exploding Trap, Set Time Trap and Assassination, plus `GA_EM#SC08` (Master Skirmisher) and `GA_EM#SC09` (Perfect Awareness).
- **Spells:** `EM#SC01` Wilderness Training, `SC02` Quickstep, `SC03` Keen Senses, `SC04` Precision Strike, `SC05` Skirmisher, `SC06` Survivor's Instinct, `SC07` Veteran Scout, `SC08` Master Skirmisher, `SC09` Perfect Awareness. Each is copied from the vanilla `SPCL913` and rewritten by `em_sc_spl_base`; the effects are added by `em_sc_fx` and `em_sc_saves`. Strings are in `bg1_scout.tra` (`@4000` to `@4027`, see Text ranges); icons are vanilla spell BAMs.
- **Opcodes:** Find Traps 91, Open Locks 90, Move Silently 59, Hide in Shadows 275, Detect Illusions 276 (all timing 9, added to the skill; scaled by the kit's `THIEFSCL` column); saves 33 to 37 (positive is a bonus); movement 126 (150, type 5); AC 0 (parameter 1 = +N is the bonus, parameter 2 = 0, as on the vanilla `RING06.ITM` and `CLCK01.ITM`); Pick Pockets 92 and Set Traps 277 set to 0 (parameter 2 = 1, flat value, timing 9, in `EM#SC01` and baked into the CRE); portrait icon 142 for the timed spells (parameter 2 = `STATES.BAM` / `STATDESC.2DA` number: 38 Haste for Quickstep, 82 Called Shot for Precision Strike, 62 Iron Skins for Survivor's Instinct, 84 Offensive Spin for Master Skirmisher, 57 Perception for Perfect Awareness); THAC0 54; damage 73; attacks per round 1 (cumulative, type 0: key 6 is half an attack, key 1 is one, and they stack with Haste and Improved Haste; never type 1 or 3); damage resistance 86 to 89; backstab immunity 292 (p2 = 1); blindness immunity 101 (p2 = 74). The `GA_` spells run 18 s (Quickstep, Precision Strike) or 30 s (Survivor's Instinct, Master Skirmisher, Perfect Awareness).
- **Bows:** `EM#BOW` has the Thief usability bit (0x00400000) cleared, and `EM#BOW2`, a copy of `EM#BOW` made in `story.tpa` after `evelyn.tpa`, inherits it. The opcode 319 restriction to `EM#EVELY` stays, and no other item changes, so no other longbow is open to a thief.

### Her creature

`EM#EVELY.CRE`: class 4 (Thief), kit from `em_scout_kit`, HP 8, saves 13/14/12/16/15 (`SAVEROG` at level 1), THAC0 20, Longbow 2 only (opcode 233, one entry). Level 1 `CLAB` is baked in, as it is for Elara and Roderick.

- **Thief skills are stored as points.** The CRE holds points only: vanilla Imoen (`IMOEN.CRE`, script name `IMOEN2`, human Thief 1, Dex 18) has Move Silently 15 and Find Traps 25 (the 40 points of `THIEFSKL` at start), everything else 0, lore 3 (+3 per level: `IMOEN4` has 12). The engine adds race (`SKILLRAC.2DA`) and Dexterity (`SKILLDEX.2DA`) on top, and the kit bonus comes from effects (opcodes 90, 91, 59, 275). So Evelyn stores Open Locks 20 and Find Traps 20, the rest 0, lore 3: the 40 points, no kit bonus and no Dexterity, nothing counted twice. The record screen therefore shows more than the stored points: for a human with Dex 18 it adds the race bonus (Pick Pockets 15, Open Locks 10, Find Traps 5, Move Silently 10, Hide in Shadows 5) and the Dexterity bonus. The kit's `THIEFSCL` column only zeroes the scaling of the effect bonuses, so Pick Pockets and Set Traps are set to 0 by two permanent effects (opcodes 92 and 277, flat value) in `EM#SC01` and in the CRE. Offsets: 0x64 detect illusion, 0x65 set traps, 0x66 lore, 0x67 open locks, 0x68 move silently, 0x69 find traps, 0x6a pick pockets, and hide in shadows at 0x45.
- **Level 1 CLAB on a `CREATE CRE`: the engine does not apply it.** Vanilla evidence: Kivan (ranger 2) and Imoen (thief 1, 4 and 6) carry no `CLAB` innates, although `CLABRN01` and `CLABTH01` have level 1 entries; Elara and Roderick bake theirs in (`ADD_MEMORIZED_SPELL`, timing 9 effects). So Quickstep (`EM#SC02`, known and memorized once) and Wilderness Training (`EM#SC01` as permanent effects 91:15, 90:10, 59:10, 275:10, plus 92 and 277 set to 0) are written into the CRE. The in-game check is item 2 of the Scout in-game checklist below: if an effect shows twice, remove the baked ones.

### Existing saves

Her CRE is read when she spawns, so a game where she has already appeared keeps her as an Archer. The README says to start a new game.

### Scout in-game checklist

Run this on a new EET game (`~/Games/EET/bg2ee-evelyn`) after installing as in the in-game checklist above. Recruit her in Beregost (`BG3300`).

1. **Record screen at level 1.** The class line says Scout, HP 8, THAC0 20. Write down the Thief skill totals the screen shows. The stored points are Open Locks 20 and Find Traps 20; the engine adds the human race bonus (`SKILLRAC.2DA`), the Dexterity 18 bonus (`SKILLDEX.2DA`) and the kit effects (Find Traps +15, Open Locks +10, Move Silently +10, Hide in Shadows +10). Record what the screen shows, not an expected total.
2. **Level 1 kit entries.** The mod writes the Wilderness Training effects and the Quickstep innate into her CRE. At level 1 she has exactly one Quickstep use. Find Traps shows the +15 kit bonus once, not twice, which confirms the engine did not also apply the level 1 CLAB on join.
3. **Bows.** She can equip `EM#BOW` from the start. After the quest, or with `CLUAConsole:CreateItem("EM#BOW2")`, she can equip `EM#BOW2`.
4. **Level-up choices.** Pick Pockets and Set Traps are not offered at level-up. Pick Pockets and Set Traps show 0 on the record screen (the race and Dexterity bonuses must not show through).
   - AC improves by 2 while Quickstep runs (record screen), and each timed ability shows a portrait icon while it runs.
5. **Abilities by level.** Set the level with `CLUAConsole:SetCurrentXP` to 4, 6, 10, 15, 20 and 30, and check each one:
   - Level 4: Keen Senses.
   - Level 6: Precision Strike, with extra uses at 14, 22, 30 and 38.
   - Quickstep extra uses at 9, 17, 25 and 33.
   - Level 10: Skirmisher.
   - Level 15: Survivor's Instinct.
   - Level 20: Veteran Scout.
   - Level 20 and up: the HLA list has Master Skirmisher and Perfect Awareness, plus Use Any Item, Evasion, Greater Evasion, Avoid Death, Alchemy and Scribe Scrolls. It has no Assassination and no traps.
6. **Attacks per round at level 20.** With Skirmisher (+1/2) and Veteran Scout (+1/2), and no specialization or haste, the record screen shows 2 attacks per round. If it shows anything else, Veteran Scout's increment must change.
7. **Backstab.** Backstab with a short sword at level 10 and again at level 20. The multiplier is x2 both times.
8. **Other parts.** The kit is meant to work in SoD, SoA and ToB too, because one set of tables serves EET. She cannot be carried into those parts yet, so the SoD-to-SoA transfer check belongs to the port, not to this test.

### Scout APR table

Attacks per round, read from the record screen during the in-game test. The cells stay blank until the author measures them.

| Level | Base | Improved Haste | Master Skirmisher + Improved Haste |
|-------|------|----------------|------------------------------------|
| 10    |      |                |                                    |
| 20    |      |                |                                    |
| 30    |      |                |                                    |

## Testing

All scripts are POSIX shell or Python 3 (run with `-I`), in `tools/tests/`. Game folders are `~/Games/EET/bg2ee-evelyn` (EET, Elara, Isolde, `EET_end`) and `~/Games/EET/bg2ee-evelyn-bare` (EET and `EET_end` only); the story quest was built and tested on clones of them, `bg2ee-evelyn-story` and `bg2ee-evelyn-story-bare`. Never install into the other `bg2ee-*` folders.

```bash
# Main run: installs, checks, uninstalls, reinstalls, checks that patched files are restored
tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh
# Bare EET: no ED#ELARB or IS#ISOLB reference may compile
tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn-bare tools/tests/eet-files.txt tools/tests/eet-checks.sh
# With component 1 (needs the local bg1_mature.tra)
EM_MATURE=1 tools/tests/check-install.sh ~/Games/EET/bg2ee-evelyn tools/tests/eet-files.txt tools/tests/eet-checks.sh
```

Each takes minutes. `check-install.sh` leaves the folder as it found it. `eet-checks.sh` calls the Python checkers (`cre.py`, `cre_fx.py`, `talks_check.py`, `banter_states.py`, `interjections_check.py`, `mature_check.py`, `dlg_walk.py`, `mature_leak.py`, `scout_check.py`) on dialogue and scripts decompiled from the installed game, and `chapter-gate.sh` for the chapter gates. `scout_check.py` has six subcommands: `tables`, `clab`, `spells`, `kit` and `bows` read the installed game; `text REPO_DIR` reads the tra files and fails on any string that says "ranger" unless its number is in `RANGER_ALLOWED` (empty today; each entry is a reviewed decision). `bg1_mature.tra` is not checked. "Archer" stays where it describes her shooting (for example `@1679`, `@2023`, `@2037`, `@343`, `@346`, `@591`) and in Garrick's ballad `@1820`. Test hooks of `dev-install.sh`: `EM_MATURE=1` installs component 1, `EM_TEST_BAD_COMPONENT=N` checks failure reporting, `EM_TEST_SKIP_EET_END=1` leaves `EET_end` off (to read the state before it).

Packaging: commit, then `tools/package.sh`. It builds `dist/EM_Evelyn-v0.6.0.zip` from `HEAD` only, so nothing untracked ships. `unzip -l` must show `bg1_story.tra` and the twelve quest portrait BMPs (`EM#JORAL/M/S`, `EM#GRATL/M/S`, `EM#ALDOL/M/S`, `EM#PELLL/M/S`), and no top-level `portraits/*.png` sources, no `bg1_mature.tra`, no `dialogues_mature.md` and no `.pages` file.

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
10. **Group talks.** Party with Evelyn and Elara (then Isolde, then both) and `EM#BElara` / `EM#BIsolde` 2 or more. `EM#TalkE`, `EM#TalkI`, `EM#TalkG` (G needs Chapter 5+ and both partners) set to 1 each start a talk once safe; the opening reply sets 2. With a partner out of the party the talk stays 1 and does not start. The real raise path needs the subject in the party with its bond above 1 (`EM#BElara` / `EM#BIsolde`; G both), `EM#Talk` at the cap of the ordinary talks (10, 20 or 28), and for G Chapter 5+ with `EM#Talk` 24 or more (after ordinary talk 12); setting `EM#TalkG` to 1 by hand skips that raise path.
11. **Extra banters.** `EM#BElara` and `EM#BIsolde` at 6, `EM#BElara2` / `EM#BIsolde2` 0 to 4 (Chapter 3+, banters 3-5 Chapter 5+), then `EM#BTrio2` 0 to 7 (Chapter 3+ with `EM#BTrio` above 0, Chapter 5+ with `EM#BTrio` 2). Each plays in order, once, and Evelyn opens 1, 3, 5.
12. **Teases.** All need Chapter 3+, the once-global 0 and the partner(s) in the party, valid and in sight. Tease 1 (Evelyn teases Elara): `EM#BElara` above 1, `ED#ElaraFlirt` above 0, one of `IS#Flirt` / `EM#Flirt` above 0, `ED#ElaraFlirtEnd` not 2. Tease 2 (Evelyn teases Isolde): `EM#BIsolde` above 1, `IS#Flirt` above 0, one of `ED#ElaraFlirt` / `EM#Flirt` above 0, `IS#FlirtEnd` not 2. Tease 3 (Isolde and Elara tease Evelyn, both in the party): `EM#BTrio` above 0, `EM#Flirt` above 0, one of `ED#ElaraFlirt` / `IS#Flirt` above 0, `EM#FlirtEnd` not 2. Each plays once and nobody quarrels. With only one partner installed, only her tease plays.
13. **Story scenes.** `EM#Story1` to `EM#Story8` set to 1 one at a time (with the matching chapter and area; scene 4 in a city, scene 5 in Candlekeep, 6 to 8 need Chapter 7). Play them with Evelyn and Elara, Evelyn and Isolde, and all three: each present partner speaks, each reply is answered, and the scene ends on Evelyn. Set `IS#Story<n>` to 2 first: the scene must drop to 3 instead.
14. **Teasing, component 1.** `EM#Scene<n>` 2, `EM#STease<n>` 0, male protagonist, a partner in the party and in sight: tease n plays once, with a touch of envy only when that partner's flirt counter is above 0 and not ended.
15. **Scout dialogue (v0.6.0).** See "Scout dialogue in-game checklist" below.
16. **Uninstall.** Uninstall `EET_end`, then Evelyn, then reinstall `EET_end`; `BGDIALOG.2DA`, `BGBANTER.2DA`, `BG3300.BCS` and the patched dialogues must be as before.

## World comments

`bg1/baf/world.baf` is added to the bottom of `EM#EVELY.BCS` (`EXTEND_BOTTOM`, compiled with `EVALUATE_BUFFER` by `lib/evelyn.tpa`), so the SoD exit, the talk blocks and component 1's blocks keep their places and run first. 30 one-liners (`DisplayStringHead`, no dialogue window, tied to a BG1 area, an event or resting) and 9 small dialogues (`world.d`, appended to `EM#EVELJ`: Nashkel, the Cloakwood, Baldur's Gate, Candlekeep in Chapter 6, Durlag's Tower; a raise block on the first visit, a start block once it is safe. Late places, each with its own raise and start block that both name the area, and the dialogue state names it too: the Candlekeep catacombs `BG2619` (Chapter 6+; the cell `BG2613` where the party is jailed and the tunnel `BG2615` are not used), the maze under the Guild `BG0123` (Chapter 7; it leads to the Undercity `BG0125`, where Sarevok is created), Ulgoth's Beard `BG1000`, Balduran's Isle `BG2000`). Every block needs `EM#WTimer` expired (a line restarts it), `em_w_safe` (in party, no combat, no enemy in sight, valid for dialogue, no talk or talk 9 ready, `CHAPTER` below 8, `SOD_fromimport` 0) and its own once-global, set only when the line plays. The areas used are listed in the header of `world.baf`. The world dialogues never touch `EM#Talk`, `EM#Flirt` or `EM#FlirtEnd`.

## Banters with vanilla BG1 companions

`bg1/dlg/vanilla_banters.d`: 25 banters (Imoen opens both of hers since v0.6.0; two each with Imoen, Jaheira, Khalid, Minsc, Kivan, Coran, Viconia, Edwin; one each with Dynaheir, Branwen, Ajantis, Safana, Garrick, Xzar, Montaron, Kagain, Tiax). Evelyn's openings are appended to `EM#EVELB`, the companion's to its own BG1 banter file (BGBANTER.2DA; `BMINSC_` and `BEDWIN_` on EET). Counter `EM#V<Name>`; banter 2 needs `CHAPTER` above 2. `lib/platform.tpa` sets `em_vb_o_<FILE>` / `em_vb_c_<FILE>` to nothing when the file exists and to `/*` `*/` when not, so the companion's part is commented out of the .d and the pair is skipped without an error.

## Scout dialogue (v0.6.0)

Talk only: nothing here changes the game. The design is `docs/superpowers/specs/2026-12-09-evelyn-scout-dialogue-design.md`.

- `bg1/baf/scout.baf` is added to the bottom of `EM#EVELY.BCS` after `world.baf` (`EXTEND_BOTTOM` in `lib/evelyn.tpa`). In order: the start of its two timers (`EM#WTimerStarted2`), 14 place lines (`EM#WX<Name>`, the areas in the file), the raise and start blocks of the four small dialogues, 12 creature warnings, 8 camp remarks. Place lines, dialogues and camp remarks follow the world comment rules (`em_w_safe`, `EM#WTimer`).
- **Creature warnings** use `em_ws_safe` (in the party, BG1 gates, she is valid and awake, `CombatCounter(0)`) and `See([ENEMY.0.<RACE>])`, with their own timer `EM#WZTimer`. The player need not be free: no window opens. They come below every world block, which waits while an enemy is in sight. Types: wolf, ankheg, basilisk, gibberling, spider, ettercap, ogre, bear, wyvern, hobgoblin, carrion crawler, doppelganger.
- **Camp remarks** need the first outdoor rest line (`EM#WRestOut` 1), `PartyRested()` outdoors and `EM#WCampTimer`, and play in order (`EM#WCamp` 0 to 8). `PartyRested()` is true for one pass, so a rest that falls in another line's gap plays nothing.
- **Small dialogues** (`bg1/dlg/scout_world.d`, appended to `EM#EVELJ`): a camp (first night in an outdoor area that is not a town, Candlekeep or Ulgoth's Beard, Chapter 2+), a deer trail in Peldvale `BG2400`, pickpockets at the Nashkel Carnival `BG4900`, an ambush site on Trade Way North `BG3800` (the South Beregost Road; it waits while her quest is at the raiders' cave, `EM#Q` 6 and 7). Each has a raise, a reset (back to 0 when the party leaves the place before it played, so it comes back on the next visit) and its own start block; the start block and the dialogue state both repeat the place (night outdoors for the camp), so a dialogue never opens anywhere else.
- **Banters** (`bg1/dlg/scout_banters.d`, compiled after `vanilla_banters.d`, the same guards): third banters with Minsc, Jaheira, Kivan, Coran and Edwin (counter 2, Chapter 4+), second with Safana and Montaron (Chapter 3+), two with Faldorn and two with Shar-Teel (`BFALDO`, `BSHART`), one with Alora and one with Eldoth (`BALORA`, `BELDOT`). Imoen's banter 1 is rewritten in `vanilla_banters.d`: Imoen opens, and Evelyn picks the lock.
- **Interjections**: Alatos Thuibuld (`ALATOS`), state 0 (his greeting, `EM#IAlatos`; state 1 has replies gated on his reaction, so it is left alone) and state 10 (the burglary accepted, `EM#IAlatos2`). Black Lily, named in the design, is only the guild's fence and has no job to react to.

### Scout dialogue in-game checklist

Evelyn in the party, a BG1 save, console `CLUAConsole:SetGlobal("NAME","GLOBAL",N)`.

1. **Place lines.** Walk into each of the 14 areas in `scout.baf` (for example Bear River `BG4600`, Gullykin `BG4000`): one line over her head, once.
2. **Warnings.** Meet wolves on any road, or an ankheg in the farms: one line before the fight, never during it, once per type, never two within a minute.
3. **Camp.** Rest outdoors twice: the first rest plays the old line, the second the first camp remark if two hours of real time have passed since she joined (or set `EM#WCamp` and wait for the timer).
4. **Small dialogues.** Night in the wilds (Chapter 2+), Peldvale, the Carnival, Trade Way North: each opens once and every reply ends it. Enter Peldvale at night in Chapter 2: the camp plays first and the deer trail only while you are still in Peldvale; leave first, and it comes back on your next visit; the flirt replies are hidden with `EM#FlirtEnd` 2.
5. **Banters.** Set `EM#V<Name>` to the banter's number (for example `EM#VMinsc` 2 with Chapter 4) and wait for `EM#BTimer` with both in sight. Faldorn, Shar-Teel, Alora and Eldoth from 0.
6. **Alatos.** Visit the Thieves' Guild: her line after his greeting, and after accepting his job. His replies, including the hostile ones gated on his reaction, are unchanged; try once with low reputation.

## Story quest (v0.3.0): "Tracks the Wrong Way"

Evelyn's own quest in BG1, in six steps on four vanilla areas. The design is in `docs/superpowers/specs/2026-12-08-evelyn-bg1-story-design.md`, the plan in `docs/superpowers/plans/`. Everything is built by `lib/story.tpa`, which `EM_Evelyn.tp2` includes after `banters.tpa` (its `bg1_story.tra` and the include are in their own commented blocks). No vanilla area script is patched or created, so `eet-files.txt` has no new `patched:` line.

The steps, with the area, the value of `EM#Q` that marks it and the journal entry:

| Step | Area | Happens | `EM#Q` after |
|---|---|---|---|
| 1 Joram | Beregost `BG3300` | Joram offers the job (Chapters 2 to 6, Evelyn in the party). Pell warns once when the party passes his stall at `EM#Q` 2 | 2 accepted (1 if declined) |
| 2 The farm | Coast Way `BG2800` | Four raiders, then Joram, then the clue talk (`EM#QTalk` 1) | 3 |
| 3 The camp | Larswood `BG2900` | Grath, two dogs and three Tessans; Grath's dialogue; raiders arrive; fight | 4, 5 when the fight is over |
| 4 After the fight | any | Evelyn's talk (`EM#QTalk` 2); she names the cave | 6 |
| 5 The cave | South Beregost Road cave `BG3802` | Six raiders, Joram last; he talks, fights or surrenders | 7 when the raiders are dead |
| 6 The close | Beregost `BG3300` | Grath, the Tessans, a Flaming Fist guard, Pell; Evelyn's closing talk (`EM#QTalk` 3) | 8 |

### Resources

| Resource | What | Made by |
|---|---|---|
| `EM#JORAM.CRE/.DLG/.BCS` | Joram: human fighter level 6, neutral. His script walks him to the party, opens his talks, leaves areas (`EscapeAreaDestroy`), handles surrender (25% HP) | `lib/story.tpa`, `story_joram.d`, `EM#JORAM.baf` |
| `EM#GRATH.CRE/.DLG` | Grath: half-orc fighter level 5, neutral. Script `EM#GFOE.BCS`, shared with the dogs | `story.tpa`, `story_grath.d`, `EM#GFOE.baf` |
| `EM#GDOG.CRE` | War dog (two are created), a copy of vanilla `DOGWA` with a new name and script name | `story.tpa` |
| `EM#TESSA.CRE/.DLG/.BCS`, `EM#TESS2.CRE`, `EM#TESS3.CRE` | The Tessans: Aldo (the farmer, speaks) and his son and daughter, class INNOCENT, neutral good | `story.tpa`, `story_grath.d`, `EM#TESSA.baf` |
| `EM#QS1/QA1`, `EM#QS2/QA2/QRLD`, `EM#QS3/QA3` (`.CRE`) | Raider swordsmen (S), archers (A) of the farm, camp and cave, and the camp captain (RLD) who carries the order. Script names `EM#QF1`, `EM#QF2`, `EM#QF3` (a fight shares one) | `story.tpa` |
| `EM#QFOE.BCS` | Raiders' script: neutral until they see the party or are attacked, then hostile (LOCALS `EM#Hostile`) | `EM#QFOE.baf` |
| `EM#QFIST.CRE/.DLG/.BCS` | The Flaming Fist guard who takes Joram away | `story.tpa`, `story_grath.d`, `EM#QFIST.baf` |
| `EM#BOW2.ITM` | Marlowe's Hunting Bow, Restrung: a copy of `EM#BOW`, +1, +2 THAC0 and +2 damage in all, opcode 319 for `EM#EVELY` kept | `story.tpa` |
| `EM#ORDER.ITM` | Joram's order (a copy of `SCRL2L`), names the cave; on the captain and on Joram | `story.tpa` |
| `EM#JORAL/M/S`, `EM#GRATL/M/S`, `EM#ALDOL/M/S`, `EM#PELLL/M/S` (BMP) | Portraits of Joram, Grath, Aldo Tessan and Pell (210x330, 169x266 and 54x84, 24-bit; the medium is what EEUI shows in dialogue), from `portraits/*.png` with `tools/make_portraits.py`. `EM#PELL.CRE` is patched to use Pell's | `story.tpa` (end block "Portraits (v0.3.0)") |

Patched or extended in place, restored on uninstall: `EM#EVELY.BCS` (`EXTEND_TOP` with `story.baf`: the quest blocks and the talk driver), `EM#EVELJ.DLG` (quest states appended), `EM#PELL.BCS` (`story_pell.baf`) and `EM#PELL.DLG`. With Elara or Isolde installed, `I_C_T` hooks on their EM#EVELJ-lines (below). Journal: `ADD_JOURNAL` with 15 entries in `story.tpa`.

Light skin: Evelyn's CRE byte 0x2f (skin colour) is now 12, as Jaheira's and Safana's, instead of 1, to match her portrait (`lib/evelyn.tpa`). New games only; an existing save keeps the CRE it has.

### Globals

All `GLOBAL` unless noted. Only the quest's own scripts and dialogues write them. The quest never writes an `ED#` or `IS#` global.

| Global | Meaning |
|---|---|
| `EM#Q` | 0 not started; 1 Joram met, declined; 2 accepted (go to the Coast Way); 3 farm cleared, clues talked (go to Larswood); 4 camp reached; 5 camp fight over; 6 cave known; 7 cave done; 8 closed |
| `EM#QTalk` | Quest talk ready: 0 none, 1 farm clues, 2 after the fight, 3 closing talk |
| `EM#QGrath` | 0 not met; 1 talked (spared); 2 attacked or killed by the party; 3 spared but fell in the fight with Joram's men |
| `EM#QJoram` | 0 alive; 1 killed in the cave; 2 handed over to the Fist; 3 killed before the cave |
| `EM#QDecl` | 1 once Evelyn's "hear him out" line has played |
| `EM#QSp1` to `EM#QSp5` | Creation latches: Joram in Beregost, the farm raiders, the camp (Grath, dogs, Tessans), the cave, Grath at the close |
| `EM#QSp2J` | Joram arrives at the farm |
| `EM#QSp3R` | The camp raiders (and Joram) have arrived |
| `EM#QSp3F` | The Tessans have fled (the attack way) |
| `EM#QSp5T`, `EM#QSp5S`, `EM#QSp5D`, `EM#QSp5F` | Close latches: the farmer, his son, his daughter, the Fist guard |
| `EM#QSp6` | The closing talk has been raised |
| `EM#QArr` | The party arrived in Beregost for the close (leaving it later raises the closing talk) |
| `EM#QGClose`, `EM#QFClose` | Grath's part and the Fist guard's part of the close are done (or skipped) |
| `EM#QPellW` | Pell's warning: 0 not started, 1 started by Pell's script, 2 played |
| `EM#QPellC`, `EM#QPell` | Pell's close started (script latch), and played (nine gold or "told you so") |
| `EM#QRep` | The reputation loss (-2) for killing Grath has been applied |
| `EM#QElara`, `EM#QIsolde`, `EM#QElara2`, `EM#QIsolde2` | Elara's and Isolde's lines at the twist and at the close have played |
| `EM#QEnd` | The end-of-BG1 clean-up of the journal has run |

`LOCALS` (on a creature): `EM#Opened` (Joram, Grath, the dogs: has opened his talk), `EM#COpened` (Grath and the farmer: opened the close talk), `EM#Raised` (Joram at the farm: raised `EM#QTalk` 1), `EM#Surr` (Joram: surrendered), `EM#Hostile` (raiders). Do not read these from other mods.

### Points

All in `lib/config.tpa` as `em_q_<place>_<who>_x/_y/_face` and `em_q_<place>_area` (the first place, Joram in Beregost, is `em_q_joram_x/_y/_face`). Each was checked against the area's search map, actors, doors, entrances and regions, with the method and numbers in the config comments.

| Area | Points |
|---|---|
| Beregost `BG3300` | Joram [2392.2394]; the close: Grath [3560.2460], Tessans [3512.2420] [3512.2500] [3464.2460], the Fist guard [3640.2500] |
| Coast Way `BG2800` | Raiders [1008.2394] [1056.2442] [1104.2394] [1056.2346]; Joram arrives on the road at [816.3100] |
| Larswood `BG2900` | Grath [1752.1404], dogs [1800.1356] [1800.1452], Tessans [1656.1380] [1656.1428] [1608.1404], hiding point [1640.1560]; six raiders on the north-west track [1368.1200] to [1320.1224]; Joram at the edge [1992.1236] |
| Cave `BG3802` | Six raiders [360.198] to [408.216]; Joram at the west end [216.222] |

### Talk driver and the 18+ guard

Quest talks work like the ordinary talks. A quest block in `EM#EVELY.BCS` (or Joram's script at the farm) raises `EM#QTalk`. One start block, on top of the script, starts the dialogue (`StartDialogueNoSet(Player1)`) when `EM#QTalk` is above 0, Evelyn and the player are valid for dialogue, she is awake, no combat, no enemy in sight, and neither Elara's nor Isolde's talk 9 is ready. It is above every block that raises or starts an ordinary talk (`story_check.py` finds those by pattern, not by `EM#Talk` number). Its dialogue states in `EM#EVELJ` are start states with `WEIGHT #-5`, below talk 9's weight so they win, and every one carries `GlobalLT("CHAPTER","GLOBAL",8)` and `Global("SOD_fromimport","GLOBAL",0)`. Every path that ends a quest talk sets `EM#QTalk` 0.

Component 1: `em_mat_safe` (in `lib/mature.tpa`) has `Global("EM#QTalk","GLOBAL",0)`, so no joke or scene starts while a quest talk is ready. `story_check.py` asserts it on every block that mentions `EM#Mature` or `EM#Scene` when component 1 is installed.

### Elara and Isolde lines

Elara and Isolde comment once each at the twist in Larswood and once each at the close (`story_elara.d`, `story_isolde.d`), only if `ED#ELARJ.DLG` / `IS#ISOLJ.DLG` exist when Evelyn is installed (`ACTION_IF FILE_EXISTS_IN_GAME`). They are `I_C_T`, not `I_C_T2`: neither hooked state has an action-bearing transition. WeiDU forgets symbolic state labels after the first `I_C_T` of a `COMPILE`, so `story.tpa` looks up the four states by number at install time: it reads the state table of `EM#EVELJ.DLG` and finds the states whose text is the twist (`@2072`), the line after it (`@2076`) and the two shared closing states (`@2155`, `@2156`). Each must match exactly once, or the install fails (`PATCH_FAIL`). The numbers are passed to the `.d` files as variables. Two `I_C_T` on one state add two transitions and only one is taken, so Elara and Isolde hook two different states each time. On EET their lines decompile in `ED#E2J` / `IS#I2J`, not in the BG1 stubs. Each line is gated on the woman being in the party, valid for dialogue and awake, with its own latch (`EM#QElara`, `EM#QIsolde`, and the `2` ones at the close), and writes no `ED#` or `IS#` global.

### Talk 10 back-reference

The closing talk has one sentence that refers to v0.2.0's quarrel about the man she trusted too far (talk 10). The condition is `GlobalGT("EM#Talk","GLOBAL",19)`: the counter is 19 while talk 10 is ready and 20 or more once it has played. Every branch of the closing talk shares the one sentence (`@2144`). Never test other `EM#Talk` values from quest code.

### Rulings and known limits

- A mid-quest dismissal and re-recruit creates nothing twice: every creation block has its own latch, set in the same response as the `CreateCreature`. The quest resumes where it stopped.
- Nothing spawns early: the farm needs `EM#Q` 2, the camp 3, the cave 6, the close 7.
- Joram killed before the cave (`EM#QJoram` 3): fallback in Evelyn's script. If it happens while `EM#Q` is 2 or 3, `EM#Q` goes to 6, `EM#QTalk` is reset to 0, the party loses 2 reputation on top of the engine's own, and the journal says so (`@2112`). In Larswood only `EM#QJoram` is set and the quest goes on, the cave without him.
- Killing Grath (`EM#QGrath` 2) costs 2 reputation once (`EM#QRep`).
- Joram killed before the offer is accepted (`EM#Q` 0 or 1): the quest never starts; only the 2 reputation applies (latch `EM#QRepJ`). The fallback needs `EM#Q` 2 or 3.
- The after-fight talk (`EM#Q` 4 to 5) does not need the camp: it plays wherever Evelyn rejoins.
- The farmer's thanks in the close (`@2118`, `@2126`) are the full version only when all three Tessans are alive; with a child dead he says a short one (`@2162`, `@2163`) that does not mention the children; with the farmer dead there are none.
- `EM#QGrath` 3 stays on the good branch, but with no bow restrung by Grath for the dead man; the close for 3 is the farmer alone.
- Evelyn's closing talk has a variant for each outcome, and one for "Grath never met" (Joram killed early).
- The end-of-BG1 clean-up (`EM#QEnd`, on `CHAPTER` above 7) erases the open journal entries (12 of them, `%em_q_erase%` in `story.tpa`). It runs in Evelyn's script, so it only runs if her script runs: she must be in the party or in a loaded area. It does not need her in the party. No creature is created and no quest talk starts from Chapter 8.
- The closing talk is raised when the parts of the close are done in Beregost, or when the party leaves Beregost after arriving (`!AreaCheck` plus `AreaType(OUTDOOR)`). A second outdoor area named Beregost would count as leaving.
- The close in Beregost needs the party to enter `BG3300` with the quest at 7. Camp copies of Grath, the dogs and the Tessans destroy themselves in Larswood once `EM#Q` is above 6.
- Pell's close needs his warning to have played (`EM#QPellW` 2). If it has not, his close is skipped. `EM#Pell` 2 (watched) gives the nine gold, `EM#Pell` 1 (helped) "told you so".
- Rewards: the closing talk's four answers (`EM#Q` 8) give `AddexperienceParty(2500)`; the good ends (Grath spared, alive or fallen: answers a and b) also `ReputationInc(1)`, the dark end (Grath killed) XP only. Pell's nine gold and Grath's bow come on top.
- Elara and Isolde have no line on the attack way (ruling): their twist lines are on the talking way only.
- The bow swap (`TakePartyItem("EM#BOW")` and `GiveItemCreate("EM#BOW2")`) does not equip `EM#BOW2`. Check in game whether `TakePartyItem` takes an equipped bow and leaves her unarmed.
- Driver order: the blocks that only record state (Grath's fall, the reputation, Joram's death, the early kill, the arrival and skips of the close) sit at the top of `story.baf`, above the `EM#QTalk` driver. The driver for talk 1 only runs on the farm area and with Joram alive.
- Parked: the Tessans may spawn for a moment if Grath dies before they arrive on the talking way.
- Not tested in game (compile, install and decompile checks only): the approach and opening of the talks by script (`Dialogue(Player1)` at range 12), Pell's warning from his stall, `ChangeEnemyAlly` making the dogs fight the raiders, Joram's surrender dialogue in the middle of a fight, `GiveGoldForce(9)` from a dialogue action, the search-map points on screen, and the EET areas' behaviour on arrival in Larswood (it has no entrance).

### In-game checklist (story)

Install with `EM_MATURE=1 tools/dev-install.sh ~/Games/EET/bg2ee-evelyn`. Start a new game, in Chapter 2 or later (`CLUAConsole:SetGlobal("CHAPTER","GLOBAL",3)`), with Evelyn in the party, and use `CLUAConsole:SetGlobal("NAME","GLOBAL",N)` for the shortcuts. Open the journal after each step. Save before each step so the branches can be repeated.

1. **Joram.** Walk in Beregost. Joram walks up and opens the talk. Teasing, accepting and declining all work. Decline: `EM#Q` 1, Evelyn's "hear him out" line once (`EM#QDecl` 1), and he offers again if you click him; decline twice (no second Evelyn line); then accept. Accept: `EM#Q` 2, journal entry, Joram leaves. Talk to Pell before you go: he warns once (`EM#QPellW` 2). Skip Pell on another run.
2. **The farm.** Go to the Coast Way with `EM#Q` 2: four raiders turn hostile on sight. With `EM#Q` 0 or 1, nothing spawns. Joram walks in after the fight and Evelyn's clue talk starts (it only starts on the Coast Way with Joram alive: if the party leaves first, the quest and component 1's jokes wait until it comes back) (shortcut: `EM#Q` 2, `EM#QSp2` 1, `EM#QSp2J` 1, then `EM#QTalk` 1 with Joram in the area). Answer both ways. `EM#Q` 3, journal.
3. **The camp, talking.** Larswood with `EM#Q` 3. Grath opens his dialogue. Talk: Elara's and Isolde's lines play if they are in the party, `EM#QGrath` 1, journal; six raiders and Joram arrive, the dogs and Grath fight with you. When the six are dead, `EM#Q` 5, `EM#QTalk` 2. Repeat: let Grath die in the fight, `EM#QGrath` 3 and the line about it in the after-fight talk.
4. **The camp, attacking.** Reload before Grath's talk and attack him: `EM#QGrath` 2, the Tessans flee, you lose reputation once when he dies (`EM#QRep`), the raiders still arrive.
5. **After the fight.** Evelyn's talk (`EM#QTalk` 2), the good version, the dark version (`EM#QGrath` 2), all three replies. `EM#Q` 6, journal.
6. **The cave.** `BG3802` with `EM#Q` 6: six raiders and Joram. His "Evelyn. You know me." and her answer. Three outcomes of the cave: (a) kill him (or let him fall): `EM#QJoram` 1; (b) bring him under 25% and choose to spare him, then take him to Beregost: `EM#QJoram` 2; (c) Joram killed before the cave (see 8). `EM#Q` 7 when the six are dead.
7. **The close, three outcomes.** (A) Grath spared, Joram killed: Beregost `BG3300`, Grath, the Tessans and Pell wait; Grath restrings the bow (`EM#BOW2` replaces `EM#BOW`, check +2 THAC0 and +2 damage); Pell pays nine gold if `EM#Pell` was 2, says "told you so" if it was 1; the closing talk starts, with the talk-10 sentence when `EM#Talk` is above 19. (B) Grath spared, Joram handed over: the Fist guard takes him away, the rest as (A). (C) Grath killed: no Grath, no bow, Evelyn's closing talk is sombre and she stays in the party. In each, `EM#Q` 8, the close journal entry, 2500 XP for the party and, in (A) and (B) and when Grath fell, 1 reputation (none in (C)); the open entries are gone. A child dead at the camp: the farmer's thanks is the short one. Also: Grath fell in the fight (`EM#QGrath` 3), and Grath never met (`EM#QGrath` 0 with `EM#QJoram` 3).
8. **Early-kill fallback.** Kill Joram in Beregost, on the Coast Way (also before and after the clue talk is raised) and in Larswood: the quest goes on to the cave with a note in the journal; in Beregost and on the Coast Way you lose 2 extra reputation. Kill Joram before accepting (`EM#Q` 0 or 1): the reputation loss only, the quest never starts. Check on a run that the bow swap leaves her armed (`EM#BOW2` equipped or equippable).
9. **Dismissed mid-quest.** Dismiss and re-recruit Evelyn at each step: nothing is created twice, and the step goes on where it stopped.
10. **Component 1.** With `EM#QTalk` 1, 2 or 3 pending, no 18+ joke or scene starts.
11. **End of BG1.** Set `CHAPTER` to 8 with the quest at 3 to 7: no creature appears, no talk starts, the journal entries are gone (`EM#QEnd` 1).
12. **Uninstall.** The patched files and `EM#EVELJ`, `EM#PELL.*` are restored.
