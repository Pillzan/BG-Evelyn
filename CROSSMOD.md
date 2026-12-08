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
| Pell the trader | `EM#PELL.CRE`, `EM#PELL.DLG`, `EM#PELL.BCS`, script name `EM#PELL` |
| Portraits | `EM#EVELL`, `EM#EVELM`, `EM#EVELS` (BMP) |

The `EM#` prefix is on every new resource and global. Her rows are in `BGDIALOG.2DA` and `BGBANTER.2DA` (EET's BG1 tables), key `EM#EVELY`. SoD, SoA and ToB have no row for her: she is gone before them (see below).

On EET the BG1 areas are `BGxxxx`. She is created in Beregost, `BG3300`, near [1608.2670], the first time the party enters the area (`EM#Spawned` guards it).

## Where she exists

- **Chapters 1 to 7 of Baldur's Gate** (`CHAPTER` below 8). She can be met from the first chapter.
- **Siege of Dragonspear.** She is never part of it. When the party arrives in the first SoD area (`SOD_fromimport` 1) with her in it, her script makes her leave the party and destroys her. An Evelyn who was dismissed, or never recruited, is destroyed whenever her area is loaded once `CHAPTER` is above 7. No copy of her is left in any area. Do not write content that needs her in SoD, SoA or ToB.

Gate any content that involves her with `GlobalLT("CHAPTER","GLOBAL",8)` and `Global("SOD_fromimport","GLOBAL",0)`.

## Globals you can read

All in `GLOBAL`. Read them, never write them.

| Global | Meaning |
|---|---|
| `EM#Spawned` | 1 once she and Pell have been created |
| `EM#Met` | 1 once the meeting scene has been played |
| `EM#Pell` | How the player took the scene: 0 none, 1 helped, 2 watched or stayed out |
| `EM#KickedOut` | 1 while she is dismissed and waiting |
| `EM#Talk` | Talk counter: even = waiting, odd = a talk is ready (talk n is 2n-1), 28 = all fourteen done |
| `EM#Flirt` | Flirt replies chosen in her talks 2, 5, 7, 8, 9 and 14: 0 to 6 |
| `EM#FlirtEnd` | The result of talk 9: 0 not reached, 1 romance confirmed (kiss), 2 friendship (including the queue ending) |
| `EM#Talk9` | Talk 9 (Chapter 7): 0 not ready, 1 ready, 2 done |
| `EM#BElara`, `EM#BIsolde` | Banters with Elara and Isolde played: 0 to 6 |
| `EM#BTrio` | Banters with both played: 0 to 2 |

The other globals (`EM#TalkTimer*`, `EM#Talk9Timer*`, `EM#BTimer`, `EM#BQueueE`, `EM#BQueueI`, `EM#V<Name>` (banters with vanilla BG1 companions), `EM#W<Name>`, `EM#WD<Name>`, `EM#WTimer*` (world comments), the interjection globals `EM#I<Name>`, `EM#Mature`, `EM#Scene1` to `EM#Scene3`) are bookkeeping and may change meaning.

To ask whether she is in the party, use `InParty("EM#EVELY")`. To ask whether the romance with the player is confirmed, use `Global("EM#FlirtEnd","GLOBAL",1)`.

## What Evelyn reads of other mods

Only these, and only to wait her turn or to name who she lost to. She never writes any global of another mod.

| Global | From | Used for |
|---|---|---|
| `ED#ElaraFlirt`, `ED#ElaraFlirtEnd`, `ED#ElaraTalk9` | Elara Dawnshield (`ED#ELARA`, banter file `ED#ELARB`) | The queue banter, talk 9's ending, and her talk 9 waiting for Elara's |
| `IS#Flirt`, `IS#FlirtEnd`, `IS#Talk9` | Isolde Ashveil (`IS#ISOL`, banter file `IS#ISOLB`) | The same |

Her banters with the vanilla BG1 companions are appended the same way to their own banter files, when those exist. Her banters with Elara and Isolde are appended with `CHAIN` to `ED#ELARB` and `IS#ISOLB` and compile only if that file exists when Evelyn is installed. If you install Evelyn first, they are left out.

## Writing a banter with Evelyn

Her banter file is `EM#EVELB.DLG`, empty by default. Banters that open with her line are appended to it with `CHAIN`; banters that open with yours go in your file, with an `EXTERN` or a `== EM#EVELB` for her side. The timer `EM#BTimer` is hers: start your own timer so you do not block hers.

Do not start a dialogue with her while `EM#Talk9` is 1 (her talk 9 is ready) or while `EM#Talk` is odd (one of her talks is ready): her script starts those on its own.

## Dialogue names on EET

On EET the BG1 dialogues that clash with BG2 names are renamed with a trailing `_`. Evelyn's resources have no clash and keep their names. The vanilla dialogues she patches (`TARNES`, `BRAGE`, `BASSIL`, `NEB_`, `PRISM`, `MULAHE`, `TRANZI`, `TAZOK_`, `DAVAEO`, `KOVERA`, `BELT`, `SAREVO` and fifteen more, listed in `DEVELOPMENT.md`) are resolved at install time, the way `lib/platform.tpa` does it. Install her before `EET_end`: the component refuses once it is there.
