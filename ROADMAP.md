# Evelyn Marlowe: roadmap

What is done, what comes next and what comes later. Every task that changes the mod updates this file. The story and character notes are in `Evelyn-Marlowe-Companion-Design.md`, the design of version 1 in `docs/superpowers/specs/`.

## Done

### v0.1.0

- [x] Evelyn the Archer: a level 1 human Ranger (Archer kit), Neutral Good, with the design's abilities (a Thief with the Scout kit from v0.5.0). Script name `EM#EVELY`, EET only.
- [x] Marlowe's Hunting Bow, a plain longbow that only she can use, her short sword, armor, arrows and two Potions of Healing.
- [x] Portraits (large, medium and small), made from one source image. The built-in female voice `BGFEML3`.
- [x] The meeting in Beregost outside Feldepost's Inn, with the trader Pell: the player helps, watches or walks away, and she offers to join in every case.
- [x] Recruitment, dismissal (wait where she is, or go back to Beregost; never "wait here" in Candlekeep), rejoining, and a full party handled kindly.
- [x] Eight talks with the player, and a ninth in Chapter 7 with three endings: a kiss, a fair loss to Elara or Isolde, or friendship.
- [x] Six banters with Elara, six with Isolde, two with both, and one queue banter for each of the two (only if their mods are installed before Evelyn).
- [x] Fourteen interjections in twelve BG1 dialogues.
- [x] She leaves silently at the start of Siege of Dragonspear, and no copy of her is left in a BG1 area.
- [x] Component 1: two jokes and four scenes (18+), with text that is not distributed.
- [x] `README.md`, `CROSSMOD.md`, `DEVELOPMENT.md`, the packaging script, and the install and check scripts.

### v0.2.0

- [x] World comments: thirty one-liners and five small dialogues tied to places, events and resting.
- [x] Six more talks with the player: fourteen in all, plus the Chapter 7 talk. Talks 1 to 5 any time, 6 to 10 from Chapter 3, 11 to 14 from Chapter 5.
- [x] Twenty-five banters with seventeen companions of the original game.
- [x] Fifteen more interjections: twenty-nine in twenty-seven BG1 dialogues in all.

### v0.3.0

- [x] **A personal quest**, *Tracks the Wrong Way*: six steps on four vanilla areas (Beregost, the Coast Way, Larswood and the cave off the South Beregost Road), three fights, journal entries, three outcomes and an early-kill fallback.
- [x] Marlowe's Hunting Bow, Restrung, her father's bow made better, as a reward, with 2,500 experience points at the end of the quest (and a little reputation if Grath is spared).
- [x] New characters: Joram, Grath and his dogs, the Tessans, raiders and a Flaming Fist guard.
- [x] Portraits of the quest's characters: Joram, Grath, Aldo Tessan and Pell.
- [x] Evelyn's skin is now light, matching her portrait.
- [x] Two lines each from Elara and Isolde in the quest, the twist and the close, if their mods are installed. The twist line plays on the talking way only; the close line plays on every ending.

### v0.4.0

- [x] **Group dialogue.** Three talks about the group: Elara, Isolde and all three (Chapter 5 and later).
- [x] Five more banters with each of Elara and Isolde, and eight more with both.
- [x] Three light flirt teases (Evelyn teases Elara, Evelyn teases Isolde, Isolde and Elara tease Evelyn).
- [x] Eight story scenes with Elara and/or Isolde, from Chapter 3 to the Elder City, played once even if the pair's own build in the partner mods has played them.
- [x] Component 1: a teasing banter after each of its four scenes, with a little envy if the partner is being courted.

### v0.5.0

- [x] **The Scout kit.** Evelyn is a level 1 Thief with the hidden kit Scout (`EM#SCOUT`): thief skills without Pick Pockets and Set Traps, backstab x2, the longbow, nine abilities of her own (`EM#SC01` to `EM#SC09`) and her own high-level ability table, level 1 to 40. See `docs/scout-kit-draft.md`.
- [x] Her two bows can be used by a thief; no other longbow can.
- [x] Dialogue reworded: "scout" where she was a ranger or an archer, in her introduction, the recruitment, her talks, banters and jokes.
- [x] The kit is game-neutral and idempotent (`lib/scout.tpa`), so a later BG2:EE, SoA or ToB component can include it.

### v0.6.0

- [x] **Scout dialogue in BG1.** Talk only. Fourteen more place lines, warnings about twelve dangerous creature types before a fight, eight camp remarks, four small dialogues (a camp, a deer trail, the Carnival's pickpockets, an ambush site), thirteen banters (hunting with Minsc, Jaheira, Kivan and Faldorn; theft and killing for pay with Safana, Coran, Montaron, Edwin, Shar-Teel, Alora and Eldoth), Imoen's banter 1 rewritten so Evelyn picks the lock, and two interjections with Alatos in the Thieves' Guild. See `docs/superpowers/specs/2026-12-09-evelyn-scout-dialogue-design.md`.

Not yet: Shadows of Amn and Throne of Bhaal.

## Next

- [ ] **Siege of Dragonspear.** She stays with the party into SoD, with a reunion, a romance follow-up, talks, banters and interjections at least on a par with Elara and Isolde. Plan: `docs/superpowers/plans/2026-12-09-evelyn-sod.md`.
  - [x] Wave 1 (v0.8.0, branch `feat/sod-wave1`): she stays in the party; rejoin at the Ducal Palace and the camps; dismissal in SoD; she refuses to leave in the closing areas of chapter 12; the end of SoD recorded in `EM#EETParting`.
  - [x] Wave 2 (v0.8.0): reunion tones and romance follow-up, twelve interjections, ten banters with SoD companions (Rasaad and Baeloth left out).
  - [x] Wave 3 (v0.8.0): six talks with the player, six banters each with Elara and Isolde, three with the trio (one about jealousy), four answers from them in her interjections.
  - [x] Wave 4 (v0.8.0): scout senses in SoD (11 places, 8 creature warnings, 6 camp remarks).
  - [x] Component 1 in SoD (v0.8.0): the author's scenes 5-7, local text.

Nothing else is planned for Baldur's Gate. Possible later in BG1: banters with the Enhanced Edition companions (Neera, Rasaad, Dorn, Baeloth).

## Later

- [ ] **Shadows of Amn and Throne of Bhaal.** The design continues her story there: the character document describes the whole arc. It needs a BG2:EE component and an EET component that carries her out of Siege of Dragonspear instead of destroying her. The names in `CROSSMOD.md` are stable for it.
- [ ] **More answers remembered** from her talks, in later content.
