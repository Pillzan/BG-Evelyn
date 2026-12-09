# Evelyn in Siege of Dragonspear: plan

Date: 2026-12-09. Status: waves 1 to 4 built (component 1 in SoD still open) on `feat/sod-wave1` (see "Wave 1 as built" below; wave 2 leaves out Rasaad and Baeloth, and the six scout scenes are listed in `DEVELOPMENT.md`). Target releases: v0.8.0 (waves 1–2) and v0.9.0 (waves 3–4).

## Goal

Evelyn stays with the party into Siege of Dragonspear (SoD) on EET, and she has at least as much SoD content as Elara and Isolde. Today her script makes her leave and destroys her at the BG1 to SoD transition (`bg1/baf/EM#EVELY.baf`, the `SOD_fromimport` blocks). That exit goes away.

Shadows of Amn and Throne of Bhaal stay out of scope. At the end of SoD she leaves as every EET party member does, but the mod records how she and the player parted, so a later BG2 component can greet the player by it.

## What Elara and Isolde have in SoD (the bar)

| Content | Elara (`ED_Elara/lib/sod.tpa`) | Isolde (`IS_Isolde/lib/sod.tpa`) |
|---|---|---|
| Rejoin points (BD0101, BD7100, BD3000) and reunion greeting | yes | yes |
| SoD dismissal to the palace or the current camp | yes | yes, and she refuses to leave in the closing areas of chapter 12 |
| Flirt follow-up (reunion line or a talk on the march) | 1 | 1 |
| Banters with SoD companions | 10 (Corwin, Glint, Voghiln, M'Khiin, Dorn, Neera, Rasaad, Minsc, Baeloth) | 9 + 1 life-arc banter with Jaheira |
| Banters with the player | 0 | 2 (life arc) |
| Banters with the other mod NPC | 0 (Isolde's mod holds them) | 8 with Elara, following `bd_plot` |
| Interjections | 11 | 11 (4 with an Elara branch) |
| Life-arc floor | `ED#Arc` 10 | `IS#Arc` 10 |

Evelyn's target is the sum of what makes each of them full, adjusted to what the author plays: the party is PC mage, Elara, Isolde, Evelyn, Jaheira and Minsc, and the author prefers talks with the player over banters with vanilla companions they rarely take along.

## Evelyn's SoD target

| Content | Count | Wave |
|---|---|---|
| Rejoin, reunion greeting, SoD dismissal, chapter 12 refusal | 1 system | 1 |
| Romance follow-up after talk 9 (kiss, fair loss, friendship) | 3 variants | 2 |
| Talks with the player on the march | 6 | 3 |
| Interjections in SoD scenes | 12 | 2 |
| Banters with SoD companions | 10 (2 each with Jaheira and Minsc) | 2 |
| Banters with Elara (if installed) | 6 | 3 |
| Banters with Isolde (if installed) | 6 | 3 |
| Trio banters (all three) | 3 | 3 |
| Interjection branches for Elara and Isolde | 4 | 3 |
| Scout senses in SoD (places, creature warnings, camp remarks) | about 25 lines | 4 |
| 18+ component 1 in SoD | open question | 4 |

That gives her about 50 dialogue pieces in SoD against Elara's 23 and Isolde's 32, with the weight on the player and on the people in the author's party.

## Wave 1: she survives the transition (no new text except dismissal)

1. **Research on the EET test clone** (`~/Games/EET/bg2ee-evelyn`). Decompile `BDSODTRN`, `BD0120`, `BD0103`, `BDCUT61`, `K#TELBGT` and the camp scripts. Confirm that nothing in vanilla or EET destroys a mod NPC before the arrest. Record the findings in `DEVELOPMENT.md`.
2. **The join-file name.** Elara learned that EET_end appends every (join file, campaign) pair to the first campaign's join file and shifts EXTERNs if one file is in two tables (`ED_Elara/lib/eet.tpa`). Evelyn has no SoA row yet. Decide the SoD join file now so a later BG2 component does not break saves:
   - Recommended: a new file `EM#EV2J` as her SoD join file (and later her SoA join file), as Elara uses `ED#E2J`. Her BG1 join file `EM#EVELJ` stays in `BGDIALOG` only.
   - Test what EET_end does with a row that is in `BGDIALOG` and `BDDIALOG` but not in `PDIALOG`, before committing to it.
3. **Tables.** Add `BDDIALOG.2DA` (`EM#EVELY EM#EVELP EM#EV2J EM#EVELD`) and `BDBANTER.2DA` (`EM#EVELY EM#EVELB`) rows in `lib/evelyn.tpa`, with `UNLESS`. Create the empty banter files `BDCORWIB`, `BDGLINTB`, `BDDORNB`, `BDNEERAB` only where missing (Elara and Isolde create them too).
4. **Script.** Replace the exit blocks in `EM#EVELY.baf`:
   - Keep the cleanup for an Evelyn who never joined (`EM#TalkTimerStarted` 0, `CHAPTER` above 7): she cannot be met for the first time in SoD.
   - Remove the destroy for a dismissed Evelyn and the `LeaveParty() DestroySelf()` block for one in the party.
   - Add the SoD talk scheduler: `GlobalGT("CHAPTER","GLOBAL",7)`, `GlobalLT("CHAPTER","GLOBAL",13)`, own counter `EM#SoDTalk` and timer `EM#SoDTalkTimer`. The BG1 blocks keep their gates.
5. **Rejoin points.** New `lib/sod.tpa` and `bg1/baf/sod_move.baf`, built on Elara's `ED_SOD_MOVE` function: BD0101 (chapter 7), BD7100 (chapter 9), BD3000 (chapters 10–12). Globals `EM#SoDMoved` and `EM#SoDMet`. Points go in `lib/config.tpa` (`em_sod_*`) and are checked against each area's search map, actors and doors. Do not stand her on Elara's or Isolde's point.
6. **Dismissal in SoD.** Post-dialogue states in `EM#EVELP` (`bg1/dlg/sod.d`): go to the Ducal Palace (chapter 7) or the current camp, as the vanilla SoD companions do. In chapter 12, in the areas that close behind the party, she refuses to leave (as Isolde does).
7. **The end of SoD.** Extend `BDCUT61` (the arrest: `EM#EETParting` 3 while she is in the party) and `K#TELBGT` (she leaves the party first; 1 or 2 if nothing was recorded). No SoA spawn yet; she is gone in SoA, silently, as today.
8. **Scout kit in SoD.** Check `SODCLTXT.2DA`, her `CLAB` table and her high-level ability table at SoD levels. Check Marlowe's Hunting Bow, Restrung, survives the import.
9. **Gates in existing content.** Every BG1 talk, banter, world line and scout line keeps `GlobalLT("CHAPTER","GLOBAL",8)` and `SOD_fromimport` 0. Write `tools/tests/sod-gate.py` (as Elara's `wave3-gate.py`): it fails if any BG1 block lacks the gate.

### Wave 1 as built (2026-12-09)

Three changes from the steps above:

- **Join file.** `BDDIALOG` names `EM#EVELJ`, the BG1 join file, not a new `EM#EV2J`. Reading EET_end showed that a join file equal to the main one is never appended, and with no `PDIALOG` row the main one is `EM#EVELJ`. A later SoA component keeps `EM#EVELJ` in `PDIALOG`.
- **The SoD talk scheduler** moves to wave 3, with the talks it schedules.
- **At the end of SoD** she leaves the party before `K#TELBGT` destroys it and stays alive, as Elara does, so a later SoA component can move her with her items and experience.

Details: `DEVELOPMENT.md`, "Siege of Dragonspear (v0.8.0)".

## Wave 2: reunion, romance follow-up, companions, interjections

1. **Reunion greeting** for a dismissed Evelyn at a rejoin point, with three tones from talk 9 (`EM#FlirtEnd`):
   - 1 (kiss): warm, and a line about the kiss that she has been waiting to say.
   - 2 after a fair loss to Elara or Isolde: a joke that she is still a good loser.
   - 2 as friendship, or talk 9 never played: a plain cheerful greeting.
2. **Romance follow-up on the march** for an Evelyn who stayed in the party (`EM#SoDFlirt`), the same three tones. The romance stays light in SoD; it is a bridge to BG2.
3. **Twelve interjections.** Text in `tra/english/sod.tra`. Six in the scenes Elara and Isolde both use (all I_C_T chains stack in install order):
   - BDLIIA 2: Liia on Imoen's poisoning.
   - BDCAELAR 26: the Dragonspear dead at the Winding Water.
   - BDBENCE 55: the crusade attacks the coalition camp.
   - BDCAELAR 50: Caelar in the vault, "all of them worthwhile".
   - BDHEPHER 19: Aun Argent.
   - BDBENCE 68: the arrest after Skie's death.
   
   Six in scenes that suit a scout: find them by decompiling SoD's dialogues (scouting reports at Bridgefort, the trails out of Coast Way Crossing, Dead Man's Pass, the refugees, the dwarves of Troll Claw, Coldhearth). Use `I_C_T2` on states whose transitions carry actions or `Enemy()`.
4. **Ten banters with SoD companions**, in `EM#EVELB` or the companion's banter file: Jaheira 2, Minsc 2, Corwin 1 (a fellow archer in the Flaming Fist), Glint 1 (a gnome thief who likes her bow), Voghiln 1 (he sings, she laughs), M'Khiin 1 (a goblin shaman she does not fear), Dorn 1, Neera 1. Rasaad and Baeloth only if the author wants them. Use EET's join files (`JAHEIRAJ`, `MINSCJ`, `DORNJ`, `NEERAJ`, `RASAADJ`, `BAELOTHJ`) through `lib/platform.tpa`, as Elara's `ed_sod_j_<NAME>` does.

## Wave 3: talks with the player, Elara, Isolde and the trio

1. **Six talks with the player**, gated by chapter and `bd_plot`:
   1. Chapter 7: Baldur's Gate after Sarevok; she never thought she would see a hero up close.
   2. Chapter 8: the march; she counts the soldiers and the boots that will not last.
   3. Chapter 9: Bridgefort; scouting for an army is not hunting for a family.
   4. Chapter 10: the coalition camp; the Bhaal symbol on the bridge, and what she thinks of it.
   5. Chapter 11: Dragonspear; she asks the player what they will do after.
   6. Chapter 12, after Avernus: Caelar and her uncle; Evelyn on people who trust too much. This ties to her BG1 quest theme ("she can trust people without being naive").
2. **Six banters with Elara and six with Isolde**, only if `ED#ELARB` or `IS#ISOLB` exists. Own counters (`EM#BElaraSoD`, `EM#BIsoldeSoD`) independent of the BG1 series. Follow the campaign by `bd_plot` as Isolde's `sod_elara.d` does. Elara and Isolde speak from their SoD join files (`ED#E2J`, `IS#I2J`).
3. **Three trio banters** (Evelyn, Elara and Isolde), including one about the jealousy if two or three romances are active (see the Elara–Isolde jealousy plan: words only, nobody leaves).
4. **Four interjection branches** where Elara or Isolde answers Evelyn's line, built as Isolde's `sod_interjections2.d` does.

## Wave 4: scout senses and the 18+ component

1. **Scout senses in SoD** (as v0.6.0 did for BG1): about ten place lines in SoD areas, warnings before fights for SoD creature types (crusaders, undead, trolls, devils), and remarks at the three camps. Area and creature names come from the decompiled game, not from memory.
2. **18+ component 1.** Open question for the author: one SoD scene or joke after `EM#Mature` 4, or nothing in SoD. Text stays in the gitignored `bg1_mature.tra`.

## Globals (new)

| Global | Values |
|---|---|
| `EM#SoDMoved` | 0 not placed, 1 Ducal Palace, 2–4 the camp of `bd_npc_camp_chapter` 2–4 |
| `EM#SoDMet` | 1 after the reunion greeting, or if she was in the party |
| `EM#SoDFlirt` | 1 after the romance follow-up |
| `EM#SoDTalk`, `EM#SoDTalkTimer` | talk counter (even waiting, odd ready) and timer |
| `EM#BElaraSoD`, `EM#BIsoldeSoD`, `EM#BTrioSoD` | banter counters |
| `EM#SoDI1`–`EM#SoDI12` | interjections played |
| `EM#EETParting` | 1 left in BG1, 2 left in SoD, 3 with the party at the arrest |

## Tests (every wave)

- Compile every `.tp2`, `.d` and `.baf`; install, uninstall and reinstall on `bg2ee-evelyn` and `bg2ee-evelyn-bare`; check that uninstall restores `BDDIALOG.2DA`, `BDBANTER.2DA`, the area scripts and the patched dialogues.
- Run the EET_end reinstall cycle; decompile `EM#EV2J` after EET_end and check that no EXTERN points past the end of the file.
- `tools/tests/check-install.sh` gets SoD checks: rows present, the SoD exit block gone, the BG1 gate on every BG1 block (`sod-gate.py`).
- Install with and without Elara and Isolde: no Elara or Isolde content compiles without their mods.
- In-game checklist in `DEVELOPMENT.md`: a new game through BDSODTRN with her in the party, and one with her dismissed in Beregost.

## Docs to update

`CROSSMOD.md` (she is in SoD now; new gates and rows), `README.md`, `DEVELOPMENT.md`, `ROADMAP.md`.

## Open decisions for the author

1. Romance in SoD: only the follow-up (recommended, as Elara and Isolde), or a longer romance track in SoD.
2. Banters with Rasaad and Baeloth: in or out.
3. The 18+ component in SoD: one piece, or nothing.
4. The end of SoD: silent as everyone on EET (recommended until BG2), or a short goodbye line at the arrest.
