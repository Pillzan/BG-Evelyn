# Evelyn v0.2.0: more of her in BG1 – design

Date: 2026-12-08. Status: draft, waiting for the author's approval. Builds on v0.1.0 (`2026-12-08-evelyn-bg1-eet-design.md`).

## Intent

The author wants Evelyn to **feel more alive and to comment more on the world**. v0.1.0 gives her talks, banters with Elara and Isolde, and 12 interjections, but she is silent in most places and with every vanilla companion. v0.2.0 fills that silence in BG1 on EET. Her personal story (quest, family) is planned separately and is out of scope here.

Tone for all new text (author): **a mix of humour, seriousness and flirting**, in the voice of `docs/dialogues.md`. No one piece should be only jokes.

## Goals

1. **World comments** (new):
   - About 30 floating one-liners (`DisplayStringHead` over her head, no dialogue window) on the first visit to an area or on an event. Each plays once.
   - 5 small dialogues (2–4 lines, sometimes one player reply) at the big places: Nashkel, Cloakwood, first arrival in Baldur's Gate, the return to Candlekeep, Durlag's Tower.
   - Driven from her own override script (`AreaCheck` plus a played-global per comment). No vanilla area scripts are patched.
2. **Banters with vanilla BG1 companions**: about 24.
   - Two each with Imoen, Jaheira, Khalid, Minsc (and Boo), Kivan, Coran, Viconia, Edwin.
   - One each with Dynaheir, Branwen, Ajantis, Safana, Garrick, Xzar, Montaron, Kagain, Tiax.
   - Either side may open; the companion's lines are appended to its banter file with `CHAIN`.
3. **More talks with the player**: 6 new talks, so 15 in all, merged into the existing `EM#Talk` sequence (one counter; the author has not started a game, so renumbering is fine). Two of them add flirt steps between today's talks 6 and 9.
4. **More interjections**: 14–16 new, about 27 in all, focused on side quests where her naivety or her feel for nature shows.
5. Release as **v0.2.0**.

## Non-goals

- Her personal quest, family and story (separate session).
- SoD, SoA, ToB. EE companions (Neera, Dorn, Rasaad, Baeloth). Roderick.
- New graphics or sounds.
- An option to switch the world comments off.

## Anti-goals

- She must not chatter: one-liners play once each, never on top of combat, and at most one per area entry.
- She must not joke on grief or cruelty (Neb-like moments stay quiet).
- Vanilla companions must sound like themselves (Minsc booming, Edwin contemptuous, Jaheira stern, Viconia cold, Imoen bubbly).

## Constraints

- Everything from v0.1.0's `Global Constraints` (prefix `EM#`, 8-char names, `.tra` only, `CHAPTER` < 8 and `SOD_fromimport` 0 on all BG1 content, EET names, `I_C_T2` where the copied transition has `Enemy()` or other hostile actions, never write `ED#`/`IS#` globals).
- EET renames some BG1 vanilla banter files (for example `BMINSC_`, `BEDWIN_`). Resolve each one through `platform.tpa` like `$em_dlg(~NAME~)`. Vanilla `BIMOEN` is empty in BG:EE (Imoen's BG1 banter file is checked on EET before use).
- Non-reply transitions are evaluated bottom-up: any state with several conditional transitions uses mutually exclusive conditions.
- **Speed over test depth (author):** this release is conversations only. Test by compiling, one install/uninstall cycle on `bg2ee-evelyn` and one on `bg2ee-evelyn-bare`, plus the existing `eet-checks.sh`. No new Python checkers. Update a few existing assertions where counts change.

## Approaches considered

- **A. Extend the main component (chosen).** New files `world.baf`/`world.d`, `vanilla_banters.d`, more `interjections.d`; world comments from her own script; v0.2.0. Simplest for players and for the story work that follows.
- B. Everything new as an optional component. Players could choose, but two install paths to test, and the story would have two bases.
- C. As A, but world comments in each area's own script. Exact timing at the entrance, but about 35 patched vanilla scripts and more conflict risk.

## Decisions

From the author: approach A; the mix of one-liners and small dialogues; the companion list and counts above; humour, seriousness and flirting mixed; one talk counter (renumber); light testing.

Proposed by Claude:

- **World comment list (one-liners).** First visit to each area unless noted. EET codes are resolved by the builder.
  - **Sword Coast:** Friendly Arm Inn, Beregost (if she was recruited elsewhere), Lion's Way, the Gnoll Stronghold, High Hedge, Larswood, Peldvale, Ulgoth's Beard, the Ankheg area (first Ankheg seen), Fishing Village, Firewine Bridge, Lonely Peaks, Bandit Camp, the Werewolf Isle (Durlag's area excluded).
  - **Mines and dungeons:** Nashkel Mines level 1, Mulahey's level, Cloakwood Mines, the Ice Island.
  - **Baldur's Gate districts:** the docks, the Undercity, the Thieves' Guild, the Iron Throne tower, the Elfsong, the High Hall.
  - **Events:** first rest outdoors, first rest in an inn, first time she drops to low health, Chapter 3/5/6 starts.
  - About 30 in all.
- **Small dialogues:** Nashkel (worried miners; she wants to help), Cloakwood (her element; she leads, with a flirt option), Baldur's Gate (overwhelmed and delighted), Candlekeep return (a quiet line about Gorion's home), Durlag's Tower (dread, with a nervous joke).
- **New talk topics** (inserted in chapter order, 15 talks in all):
  - Teaching the protagonist to track (flirt step).
  - A song by the fire.
  - A quarrel after she trusted the wrong person (serious).
  - Her asking the protagonist's dreams.
  - A near miss in combat that scares her into honesty (flirt step).
  - Writing a letter home together (humour).
- **New interjection targets** (the builder verifies each dialogue and state on EET):
  - Druids and Faldorn's grove; the hermit druid in Larswood; Kagain's caravan request.
  - Firebead Elvenhair (Tymora's bow and the skeletons); Charleston Nib; Ulgoth's Beard's Mendas/Ice Island.
  - Drienne (the cat Tenya); Albert and Rufie in the Cloakwood.
  - Bassilus' victims at the temple; the Ogre-mage at Gullykin.
  - The Iron Throne's Rieltar; Ramazith; Brielbara.
  - The Flaming Fist arrest at Bhaal's reveal.
  - 14–16 in all.
- **Flirt counter**: `EM#Flirt` can now reach 6; talk 9's kiss stays at `EM#Flirt` ≥ 3, scene 1 stays at ≥ 3.

## Left to the builder

- Exact areas, dialogue states and EET file names. Drop any target that does not exist or does not fit, and pick a nearby one.
- The order of the 15 talks and their chapter gates (the Chapter 7 Bhaal-reveal talk stays last; 14 ordinary talks plus it make 15).
- Banter openers per pair, timer reuse (`EM#BTimer`), and string ranges (v0.1.0 ranges stay; new files get new ranges above @1200 and below @5000).
- Update `README.md`, `DEVELOPMENT.md` and `ROADMAP.md`; package; release v0.2.0 (author approved repo, merge and release steps).
