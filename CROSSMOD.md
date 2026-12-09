# Evelyn Marlowe: notes for other mods (crossmod)

This file is for modders who want to write content that involves Evelyn, for example a banter, an interjection or a scene from another companion. It describes the names you can rely on. The names are stable: a later version of Evelyn, including a later Shadows of Amn and Throne of Bhaal part, will not rename them.

## Components

| # | Name | Needs |
|---|---|---|
| 0 | `EM_Evelyn_EET`: Evelyn Marlowe, the Hunter, for EET | EET; refuses to install if `EET_end` is installed |
| 1 | `EM_Evelyn_Mature`: mature jokes and scenes (18+) | component 0 and a local text file that is not distributed; refuses without it |

Evelyn exists only on EET. She has no BG:EE and no BG2:EE component. Install order: EET, Elara, Isolde, Evelyn, `EET_end`.

## Names

| What | Name |
|---|---|
| Script name (CRE, dialogue, override script) | `EM#EVELY` |
| Creature | `EM#EVELY.CRE` |
| First meeting dialogue (also her `DIALOG` field) | `EM#EVELY.DLG` |
| Post (dismissed) / joined / banter dialogue | `EM#EVELP.DLG`, `EM#EVELJ.DLG`, `EM#EVELB.DLG` |
| Override script, dream script (empty) | `EM#EVELY.BCS`, `EM#EVELD.BCS` |
| Marlowe's Hunting Bow | `EM#BOW.ITM`, restricted by opcode 319 to `EM#EVELY` |
| Marlowe's Hunting Bow, Restrung | `EM#BOW2.ITM`, the quest's reward, same restriction; it replaces `EM#BOW` for her |
| Pell the trader | `EM#PELL.CRE`, `EM#PELL.DLG`, `EM#PELL.BCS`, script name `EM#PELL` |
| Portraits | `EM#EVELL`, `EM#EVELM`, `EM#EVELS` (BMP); the quest's characters have `EM#JORAL/S`, `EM#GRATL/S`, `EM#ALDOL/S`, `EM#PELLL/S` |

The `EM#` prefix is on every new resource and global. Her rows are in `BGDIALOG.2DA` and `BGBANTER.2DA` (EET's BG1 tables) and, from v0.8.0, in `BDDIALOG.2DA` and `BDBANTER.2DA` (SoD), key `EM#EVELY`. Her join file is `EM#EVELJ` in both, and her banter file `EM#EVELB`. SoA and ToB have no row for her yet.

On EET the BG1 areas are `BGxxxx`. She is created in Beregost, `BG3300`, near [1608.2670], the first time the party enters the area (`EM#Spawned` guards it).

## Where she exists

- **Chapters 1 to 7 of Baldur's Gate** (`CHAPTER` below 8). She can be met from the first chapter.
- **Siege of Dragonspear (from v0.8.0).** She goes on with the party. A former companion who is alive and out of the party is moved to the Ducal Palace (`BD0101`) or a camp of the march (`BD7100`, `BD3000`) and greets the party once; dismissed in SoD she waits at the palace or the current camp. An Evelyn who was never recruited is destroyed once `CHAPTER` is above 7 and cannot be met in SoD.
- **The end of SoD.** At the arrest (`BDCUT61`) the party is emptied. At EET's move to SoA (`K#TELBGT`) she leaves the party before EET destroys it and stays alive, out of reach, until an SoA component exists. `EM#EETParting` records how she and the player parted.
- **Shadows of Amn and Throne of Bhaal.** Not yet. Do not write content that needs her there.

Gate BG1 content that involves her with `GlobalLT("CHAPTER","GLOBAL",8)` and `Global("SOD_fromimport","GLOBAL",0)`. Gate SoD content with `GlobalGT("CHAPTER","GLOBAL",7)` (or `Global("SOD_fromimport","GLOBAL",1)` for SoD's chapter 7) and `GlobalLT("CHAPTER","GLOBAL",13)`, and check `InParty("EM#EVELY")`.

## Globals you can read

All in `GLOBAL`. Read them, never write them.

| Global | Meaning |
|---|---|
| `EM#Spawned` | 1 once she and Pell have been created |
| `EM#SoDMet` | SoD: 1 once she has been met in SoD (in the party when SoD reached Baldur's Gate, or greeted at a rejoin point) |
| `EM#EETParting` | How she and the player parted at the end of SoD: 0 never in the party, 1 after BG1, 2 left behind in SoD, 3 with the party at the arrest |
| `EM#Met` | 1 once the meeting scene has been played |
| `EM#Pell` | How the player took the scene: 0 none, 1 helped, 2 watched or stayed out |
| `EM#KickedOut` | 1 while she is dismissed and waiting |
| `EM#Talk` | Talk counter: even = waiting, odd = a talk is ready (talk n is 2n-1), 28 = all fourteen done |
| `EM#Flirt` | Flirt replies chosen in her talks 2, 5, 7, 8, 9 and 14: 0 to 6 |
| `EM#FlirtEnd` | The result of talk 9: 0 not reached, 1 romance confirmed (kiss), 2 friendship (including the queue ending) |
| `EM#Talk9` | Talk 9 (Chapter 7): 0 not ready, 1 ready, 2 done |
| `EM#TalkTimerStarted` | 1 = she has joined the party at least once. Set to 1 on her first pass in the party, never reset. Stable: Elara's and Isolde's talks about her read it as "has joined". Read it, do not write it |
| `EM#BElara`, `EM#BIsolde` | Banters with Elara and Isolde played: 0 to 6 |
| `EM#BTrio` | Banters with both played: 0 to 2 |
| `EM#BElara2`, `EM#BIsolde2` | The five extra banters with each, after the six (v0.4.0): 0 to 5 |
| `EM#BTrio2` | The eight extra banters with both (v0.4.0): 0 to 8 |
| `EM#BTrio3` | The three trio banters C, opened by Elara, Isolde and Evelyn in turn: 0 to 3 |
| `EM#Story1`-`EM#Story8` | Story scenes with the party (Evelyn build): 0 not yet, 1 ready, 2 played, 3 dropped. Read by Isolde's build (`IS#Story1-8` is read here the same way) |

The quest globals (v0.3.0, *Tracks the Wrong Way*), also read only:

| Global | Meaning |
|---|---|
| `EM#Q` | The quest: 0 not started, 1 declined, 2 accepted, 3 to 7 under way, 8 closed (the quest is over; closing talk played) |
| `EM#QGrath` | What the player did with Grath: 0 not met, 1 spared, 2 attacked or killed, 3 spared but he fell in the fight |
| `EM#QJoram` | Joram's end: 0 alive or not yet, 1 killed in the cave, 2 handed over to the Flaming Fist, 3 killed before the cave |

`EM#Q` 8 means the quest is closed. `EM#QGrath` 1 and 3 are the good branch, 2 the dark one. `EM#QJoram` is 1 to 3 only once Joram's end is decided. Use `GlobalLT("CHAPTER","GLOBAL",8)` as for everything else: a quest left open when BG1 ends is dropped. The creatures and items of the quest (`EM#JORAM`, `EM#GRATH`, `EM#BOW2`, ...) are not part of the stable names.

The other globals (`EM#TalkTimer` and `EM#Talk9Timer*` (`EM#TalkTimerStarted` is the stable one above), `EM#BTimer`, `EM#TalkE`, `EM#TalkI`, `EM#TalkG` (the three group talks), `EM#Tease1` to `EM#Tease3` (flirt teasing), `EM#STease1` to `EM#STease4` (component 1), `EM#BQueueE`, `EM#BQueueI`, `EM#V<Name>` (banters with vanilla BG1 companions), `EM#W<Name>`, `EM#WD<Name>`, `EM#WTimer*` (world comments), the interjection globals `EM#I<Name>`, `EM#Mature`, `EM#Scene1` to `EM#Scene4`) are bookkeeping and may change meaning.

To ask whether she is in the party, use `InParty("EM#EVELY")`. To ask whether the romance with the player is confirmed, use `Global("EM#FlirtEnd","GLOBAL",1)`.

## What Evelyn reads of other mods

Only these, and only to wait her turn or to name who she lost to. She never writes any global of another mod.

| Global | From | Used for |
|---|---|---|
| `ED#ElaraFlirt`, `ED#ElaraFlirtEnd`, `ED#ElaraTalk9` | Elara Dawnshield (`ED#ELARA`, banter file `ED#ELARB`) | The queue banter, talk 9's ending, and her talk 9 waiting for Elara's |
| `IS#Flirt`, `IS#FlirtEnd`, `IS#Talk9` | Isolde Ashveil (`IS#ISOL`, banter file `IS#ISOLB`) | The same |

Her banters with the vanilla BG1 companions are appended the same way to their own banter files, when those exist. Her banters with Elara and Isolde are appended with `CHAIN` to `ED#ELARB` and `IS#ISOLB` and compile only if that file exists when Evelyn is installed. If you install Evelyn first, they are left out. The same holds for her Siege of Dragonspear banters with them (v0.8.0), which also add states to their SoD join files (`ED#E2J`, `IS#I2J` on EET, read from `BDDIALOG.2DA`) for four answers in her interjections. In SoD she banters with Jaheira, Minsc, Corwin, Glint, Voghiln, M'Khiin, Dorn and Neera; their lines go into their SoD join files.

## Writing a banter with Evelyn

Her banter file is `EM#EVELB.DLG`, empty by default. Banters that open with her line are appended to it with `CHAIN`; banters that open with yours go in your file, with an `EXTERN` or a `== EM#EVELB` for her side. The timer `EM#BTimer` is hers: start your own timer so you do not block hers.

Do not start a dialogue with her while `EM#Talk9` is 1 (her talk 9 is ready) or while `EM#Talk` is odd (one of her talks is ready): her script starts those on its own.

## Dialogue names on EET

On EET the BG1 dialogues that clash with BG2 names are renamed with a trailing `_`. Evelyn's resources have no clash and keep their names. The vanilla dialogues she patches (`TARNES`, `BRAGE`, `BASSIL`, `NEB_`, `PRISM`, `MULAHE`, `TRANZI`, `TAZOK_`, `DAVAEO`, `KOVERA`, `BELT`, `SAREVO` and fifteen more, listed in `DEVELOPMENT.md`) are resolved at install time, the way `lib/platform.tpa` does it. Install her before `EET_end`: the component refuses once it is there.
