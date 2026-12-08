# Evelyn Marlowe v1: a BG1 companion for EET – design

Date: 2026-12-08. Status: draft, waiting for the author's approval.

Character reference: `Evelyn/Evelyn-Marlowe-Companion-Design.md` (personality, profile, family). Tone sample: `Evelyn/docs/dialogues.md`.

## Intent

Evelyn Marlowe is the author's fourth NPC mod, after Elara, Isolde and Roderick. The first version makes her a working, joinable companion in the **BG1 part of EET**, with the things the author named as priority 1:

1. Meeting and recruitment in Beregost.
2. Joined talks with the protagonist, with a BG1 flirt track like Elara's.
3. Interjections at BG1 events.
4. Banters with Elara and Isolde, when their mods are installed.

Her personality is the point of the mod. Every line must sound like her: warm, playful, cheeky, a little naive about people (never about the wilderness), and hungry for adventure. Her flirting is joking: open teasing up to plain "so, are we going to kiss or not?" jokes, and she is surprised and a little flustered when the protagonist answers in earnest. She is humorous and trusting with everyone, not only with the protagonist.

## Goals

- One main installer component for EET (plus the optional 18+ component below) (`GAME_IS eet`), installed before `EET_end`, refused once `EET_end` is installed (as Elara's component 3).
- Spawn in Beregost (`BG3300` on EET), early in the game, guarded by `EM#Spawned`.
- First-meeting scene: she is haggling with a trader who is overcharging her. She judged the goods right and the trader's honesty wrong. The protagonist can help, advise, or watch; she can be recruited after any outcome, or declined and recruited later.
- Dismissal and rejoining: "wait here" or "go back to Beregost". No "wait here" in Candlekeep (`BG26xx`).
- About 8 joined talks with the protagonist on a counter plus real-time timer, gated on `CHAPTER`, and a talk 9 in Chapter 7 as the peak of the flirt track (Elara's pattern: flirt replies counted, then confirmed or kept as friendship).
- About 6 banters each with Elara and Isolde, alternating who opens, and 2–3 banters with all three in the party. Each set is compiled only if that mod's banter file exists (`ED#ELARB.DLG`, `IS#ISOLB.DLG`).
- 10–15 interjections at BG1 events (main plot and places where her ranger side fits).
- Portraits from `Evelyn/Evelyn.png` (210×330, 169×266, 54×84, 24-bit BMP).
- `README.md`, `DEVELOPMENT.md` and `CROSSMOD.md` like Elara's, and the tools (`dev-install.sh`, `package.sh`, `make_portraits.py`).

## Non-goals (v1)

- No story: no personal quest, no "A Letter from Home", no family visit.
- No BG:EE stand-alone component, no BG2:EE component.
- No Siege of Dragonspear, Shadows of Amn or Throne of Bhaal content. She does not continue past BG1.
- No banters with vanilla companions and no Roderick content (he exists only in BG2).
- No new graphics except portraits. No new sounds.

## Anti-goals

- She must not read as comic relief, a mascot, or a character who exists to be attractive to the protagonist. She has her own opinions and pushes back when underestimated.
- Her jokes must not land on grief or real danger. When one misfires, she notices and apologises.
- She must not be helpless or repeatedly made to fail to show her inexperience. Her naivety is social, not practical.
- Nothing she installs may break Elara or Isolde, change their globals, or touch the Elara–Isolde rivalry.

## Constraints

- Follow `Baldursgate1Mods/CLAUDE.md` conventions: prefix `EM#` on every resource and global, all player-visible text in `.tra`, patch vanilla in place (`APPEND`, `EXTEND_TOP`, `CHAIN`, `I_C_T`), `CREATE CRE`, settings in `lib/config.tpa`.
- EET names: BG1 areas use the `BG` prefix; BG1 tables are `BGDIALOG.2DA` (post dialogue) and `BGBANTER.2DA` (banter). EET renames some BG1 dialogues (`NEB_`, `TAZOK_`, `BEDWIN_`, `BMINSC_`); resolve each patched vanilla dialogue the way Elara's `ed_dlg_<NAME>` does. Imoen's BG1 script name is `IMOEN2`. Voice uses the `BGFEMLn` columns of EET's `CHARSND.2DA`.
- Every BG1 talk, banter and interjection also needs `GlobalLT("CHAPTER","GLOBAL",8)` and `Global("SOD_fromimport","GLOBAL",0)`, because on EET the party can return to BG1 areas later.
- Crossmod: reach Elara's BG1 banter file through `ED#ELARB` and Isolde's through `IS#ISOLB`, both with script names `ED#ELARA` and `IS#ISOL`. Read only the globals listed in their `CROSSMOD.md`. Install order on EET: Elara, Isolde, Evelyn, then `EET_end`.
- Target version: WeiDU v251 (macOS ARM64), as in the other mods.

## Approaches considered

1. **New mod with Elara's EET component as the template (chosen).** Own repo `Evelyn/` with `EM_Evelyn/EM_Evelyn.tp2` and the same layout (`lib/`, `tra/english/`, `bg1/dlg/`, `bg1/baf/`, `portraits/`). One component, EET values only. Clean code with only what she needs; somewhat more setup than copying.
2. **Copy all of ED_Elara and rename.** Fastest to a compiling mod, but drags in SoD, SoA, ToB, the quest and four components; easy to leave a stray global or patched script behind.
3. **Generate the `.d` files from a data table.** Worth it for hundreds of banters; overkill for v1, and branching talks fit a table badly.

The author picked 1.

## Decisions

From the author:

- EET only, BG1 only, for now. Ignore BG2.
- She is met in Beregost.
- Priority 1: the protagonist (talks), interjections, banters with Isolde and Elara.
- A BG1 flirt track like Elara's, in her joking voice ("so, are we kissing or not?").
- Write a tone sample first; the author reads it before the rest is written.

Proposed by the builder (Claude), open to correction:

- Prefix `EM#`, script name `EM#EVELYN`, files `EM#EVELYN.CRE/DLG`, `EM#EVELP` (post), `EM#EVELJ` (joined), `EM#EVELB` (banter), `EM#EVELYN.BCS` (override), `EM#EVELD.BCS` (dream, empty). File names are at most 8 characters.
- Stats: Ranger, Archer kit, level 1 like Elara, Neutral Good, human female. Ability scores from the character design but WIS 14 and INT 12 (the design's own fallback, because the Archer kit needs WIS 14): STR 15 DEX 18 CON 16 INT 12 WIS 14 CHA 13.
- Equipment: her father's hunting bow, a copy of the plain BG1 longbow with its own name and description, no magic, usable only by her (opcode 319); a short sword; leather armour; arrows.
- Voice: a built-in female soundset (a `BGFEMLn` column), picked in `lib/config.tpa`.
- Flirt with other companions (author: side by side): all three flirt tracks can run at once until Chapter 7. When the protagonist has picked 2+ flirt replies with Elara (`ED#ElaraFlirt`) or Isolde (`IS#Flirt`), a banter lets Evelyn joke about it ("I'll take a number and wait in line"), without jealousy. If Elara's or Isolde's flirt is confirmed (`ED#ElaraFlirtEnd` or `IS#FlirtEnd` 1, set in their talk 9) when Evelyn's talk 9 starts, her talk 9 ends in a joking friendship instead of the kiss. Nothing in Elara's or Isolde's mods changes.
- Talk timer: 2700 s like Elara, talk 9 delay 600 s. If Elara's or Isolde's talk 9 is pending, Evelyn's waits behind it.
- Talk 9 is her answer to the Bhaal reveal in Chapter 7, the same hook as Elara's: she cares about the person, not the divine blood. It confirms the flirt (words and a held hand or a kiss, nothing more) or keeps it a friendship.
- Flirt replies are open to every protagonist, whatever sex, race or class, as in Elara's mod.
- After BG1 (author: she stays behind): no farewell dialogue. She is not carried into SoD, like a vanilla BG1 NPC without SoD content. A BG2 continuation may come later, so her BG1 globals (`EM#FlirtEnd` and the others) are documented in `CROSSMOD.md` as stable.
- 18+ joke (author asked for it): a suggestive, adult joke in the flirt track, with no crude words. It follows the established rule that repos and release zips stay SFW: the text lives only in a gitignored `tra/english/bg1_mature.tra`, behind an optional component "Mature jokes (18+)" that refuses to install without that file (`REQUIRE_PREDICATE FILE_EXISTS`), and `package.sh` never ships it. Draft: `docs/dialogues_mature.md`, also gitignored.
- Spawn: on the first entry to `BG3300` while `EM#Spawned` is 0, no chapter minimum. If she is declined, she stays at her spot in Beregost until Chapter 7 and can be recruited any time. A full party gets a "come back when you have room" line.

## Content plan (v1)

| Part | Count | Notes |
|---|---|---|
| First meeting in Beregost | 1 scene | Haggling with a trader; three ways in; recruit now or later |
| Post dialogue | 1 | Wait here / go back to Beregost / rejoin |
| Joined talks | 8 + talk 9 | Flirt replies in about 4 of them; talk 9 in Chapter 7 confirms or keeps friendship |
| Banters with Elara | ~6 | Alternate openers; some need `CHAPTER` 3+ |
| Banters with Isolde | ~6 | Same pattern |
| Three-way banters | 2–3 | Need both mods and both in the party |
| Interjections | 10–15 | Main plot plus wilderness places; targets chosen from the dialogues Elara and Isolde already use (`MULAHE`, `TRANZI`, `TAZOK`, `DAVAEO`, `BASSIL`, `BRAGE`, `NEB`, `SAREVO`, `BELT`, `KOVERA`, ...) and a few of her own |

## Left to the builder

- The exact spawn point in `BG3300` (checked against `BG3300SR.BMP`, actors, doors and entrances), and whether the trader is a new creature or a vanilla Beregost merchant.
- Exact `I_C_T` states, after decompiling each target dialogue.
- String ranges per `.tra` file, global names beyond those above, and the exact chapter gates.
- Proficiencies, saves and class innates (opcode 233, `CLAB*.2DA`, `SAVE*.2DA`).
- Testing per `CLAUDE.md`: compile all, install, uninstall, reinstall on an EET clone (never the shared `bg2ee` while another session installs there), decompile to verify.
