# Evelyn v0.6.0: Scout dialogue in BG1 – design

Date: 2026-12-09. Status: approved by the author, 2026-12-09. Built as v0.6.0; see the plan for the rulings made while building (global names `EM#WX`/`EM#WZ`, Alatos instead of Black Lily). Builds on v0.5.0 (`2026-12-09-evelyn-scout-kit-design.md`).

## Intent

v0.5.0 made Evelyn a Thief with the hidden Scout kit. Nothing she says shows it yet. This release gives her dialogue that makes her sound like a wilderness scout who happens to have a thief's skills, not like a city thief. She reads tracks, spots enemies and ambushes, picks camps, names beasts and knows other routes. She talks shop with the rangers and druids, finds city life funny, and is uneasy about theft and killing for pay. BG1 on EET only. Scout dialogue in SoD, SoA and ToB comes with the later port (`docs/scout-kit-draft.md`, "Evelyn Marlowe Integration", lists the topics).

Tone: as everywhere else in the mod. She is warm and cheeky, with light flirting. She is sharp about the wilds and naive about people, and she stops joking when something is not funny.

## Decisions taken with the author

1. **Talk only.** Nothing she says changes the game: no revealed map, no found items, no rest or combat effects. Each line is flavour.
2. **Approach 2, "scout's senses".** The existing systems get more content, and two new kinds of trigger make her react to what the party meets: a warning when she first sees a dangerous creature type before a fight, and repeating camp remarks when the party rests outdoors.

## Approaches considered

1. **More of the same.** New place one-liners, small dialogues, banters and interjections on the triggers that exist (first visit of an area, fixed events). Lowest risk. She would only speak when a new map loads, so the scouting never reacts to what the party meets there.
2. **More of the same plus scout's senses (chosen).** As 1, plus creature warnings and repeating camp remarks. She reacts to the game, which is what makes a scout. It costs one new script section with its own timer and rules.
3. **A scout talk track.** A few long talks with the player (she teaches the protagonist to track or read a camp), like talks 1 to 14. It goes deep, but it is heavy, overlaps with her talk counter and gives no feeling of the moment.

## Goals

All text in a new `tra/english/bg1_scout_talk.tra`, range `@6000-@6999` (free today; `@4000-@4027` is the kit, `@5000-@5339` component 1).

### 1. Place one-liners (14), `@6000-@6049`

The same rules as v0.2.0's one-liners (`world.baf`: `em_w_safe`, the shared `EM#WTimer`, a once-global `EM#W<Name>` set only when the line plays). Areas that have no comment yet, each with a scout's angle:

| Area | Place | Angle |
|---|---|---|
| `BG0400` | Upper Chionthar (farms) | Farm dogs, fences, where the deer cross |
| `BG0900` | Wyrm's Crossing | City humour: a bridge with a toll and a queue |
| `BG3400` | Temple of Lathander | Morning light; pilgrims' feet have worn the path |
| `BG3500` | Sharp Teeth Plain (basilisk) | Statues that were people; no birds |
| `BG3600` | Seawatcher (lighthouse) | Tide, wind, gulls as a warning system |
| `BG3700` | Red Canyons | Dry gullies, no water, bad ground to be chased on |
| `BG3900` | Ulcaster | Ruins, rubble, an owl's pellets: something big hunts here |
| `BG4000` | Gullykin | Halfling burrows; she is taller than the doors |
| `BG4100` | Ancient Ruins | Dig trenches; no tracks newer than a week |
| `BG4600` | Bear River | Claw marks on the bank, ogre prints in the mud |
| `BG4700` | Xvart Village | Small feet, many of them, all in a hurry |
| `BG5000` | Valley of the Tombs | Nothing grazes here; the grass is wrong |
| `BG5300` | Fire Leaf Forest | A forest she would like to stay in |
| `BG5500` | Gibberling Mountains | Torn ground: a gibberling pack passed |

None repeats a v0.2.0 line. `BG2800` (Coast Way) is left out: her quest's farm fight is there. `BG3800` (Trade Way North) has the ambush dialogue instead of a one-liner (builder's call: both would say the same thing on the same visit).

### 2. Creature warnings (12), `@6050-@6099`

New. The first time she sees a creature of a dangerous type that is hostile and no fight has started yet, she says one line over her head (`DisplayStringHead`). One line per type, once per game.

Types (`RACE.IDS`): `WOLF`, `ANKHEG`, `BASILISK`, `GIBBERLING`, `SPIDER`, `ETTERCAP`, `OGRE`, `BEAR`, `WYVERN`, `HOBGOBLIN`, `CARRIONCRAWLER`, `DOPPLEGANGER`. Example: "Basilisk. Don't look at its eyes. Look at its feet; that's where it'll go."

Rules:
- `See([ENEMY.0.<RACE>])`, `!ActuallyInCombat()`, she is in the party and awake, `CHAPTER` below 8, `SOD_fromimport` 0, no talk or talk 9 ready.
- Its own once-global per type, `EM#WZ<Type>`, set when the line plays.
- Its own real-time timer `EM#WZTimer` (setting `em_ws_gap` in `lib/config.tpa`, about 60 s), so two warnings never come back to back. A warning does not use or restart `EM#WTimer`, so it never takes a place line's turn, and the reverse.
- The player need not be valid for dialogue (no window opens). She must be: `IsValidForPartyDialogue(Myself)`, which rules out asleep, dead, held or charmed.
- Fights started by the enemy at once may beat the line. That is accepted: the line is a bonus, not a promise.

### 3. Camp remarks (8), `@6100-@6149`

New. After the first outdoor rest (v0.2.0's `EM#WRestOut` line has played), each later outdoor rest may play the next camp remark, in order, once each: what makes this a good or a bad site, the weather tomorrow, tracks around the camp in the morning, who keeps watch. `EM#WCamp` counts 0 to 8. A remark needs `em_w_safe` and the shared `EM#WTimer` like the place lines, plus its own gap `EM#WCampTimer` (`em_wc_gap`, about 2 hours real time), so they are spread over the game. A rest that misses the window just plays nothing.

### 4. Small dialogues (4), `@6150-@6249`

Like v0.2.0's five (`world.d`, appended to `EM#EVELJ`; a raise block on the first visit, a start block once it is safe; `EM#WD<Name>` 0/1/2; every reply sets 2 and restarts `EM#WTimer` with `em_w_gap2`). Two replies each, one of them a light flirt where it fits (hidden if `EM#FlirtEnd` is 2). None touches `EM#Talk`, `EM#Flirt` or `EM#FlirtEnd`.

| Name | Trigger | Content |
|---|---|---|
| `EM#WDCamp` | first night (`TimeOfDay(NIGHT)`) in an outdoor wilderness area, Chapter 2+ | She picks a camp: the hollow out of the wind or the ridge with a view. She explains which and why, and teases the protagonist's choice |
| `EM#WDRoute` | Nashkel Pass `BG4300`, first visit | She points out a deer trail that cuts the road's bend. Answer "lead the way" or "stay on the road"; she talks about it either way. No travel changes |
| `EM#WDCarnival` | Nashkel Carnival `BG4900`, first visit | City life and theft: crowds, a pickpocket she spots at work, and her unease at being taken for one of them. Humour, then a serious beat |
| `EM#WDAmbush` | Trade Way North `BG3800` (also the South Beregost Road), first visit outside quest steps 6 and 7 (`EM#Q`) | She reads an ambush site: trampled grass, a cold fire, a broken arrow. Somebody waited here for travellers, and not long ago |

### 5. Banters (13 new, 1 rewritten), `@6250-@6999`

In a new `bg1/dlg/scout_banters.d`, built like `vanilla_banters.d`: the `em_vb_o_/em_vb_c_` guards (extend `lib/platform.tpa` with `BFALDO BSHART BALORA BELDOT`), the shared `EM#BTimer`, `CHAPTER` below 8, `SOD_fromimport` 0, valid, in sight. 16 numbers per banter.

| Companion (script name) | New | Topic | Counter and gate |
|---|---|---|---|
| Minsc | 1 (3rd) | Hunting in Rashemen; Boo as a tracker | `EM#VMinsc` 2, Chapter 4+ |
| Jaheira | 1 (3rd) | Tracking lesson both ways; a druid's view of the hunt | `EM#VJaheira` 2, Chapter 4+ |
| Kivan | 1 (3rd) | Stillness, wind, the shot you don't take | `EM#VKivan` 2, Chapter 4+ |
| Faldorn (`FALDORN`) | 2 | 1: Faldorn calls her a city thief; she says she's a hunter. 2 (Chapter 3+): what each would do with Cloakwood | `EM#VFaldorn` 0 to 2 |
| Shar-Teel (`SHARTEEL`) | 2 | 1: Shar-Teel mocks sneaking; Evelyn says she has never knifed anyone for coin (she can backstab, as the kit allows; she won't do it for pay). 2 (Chapter 3+): a grudging respect | `EM#VSharteel` 0 to 2 |
| Safana | 1 (2nd) | Safana offers to teach her to lift a purse; she refuses, kindly and firmly | `EM#VSafana` 1, Chapter 3+ |
| Coran | 1 (3rd) | Coran's "borrowed" things; she makes him give something back | `EM#VCoran` 2, Chapter 4+ |
| Montaron | 1 (2nd) | Killing for pay; she will not, and says so | `EM#VMontaron` 1, Chapter 3+ |
| Edwin | 1 (3rd) | Edwin suggests she quietly remove a rival; she is not that kind of thief | `EM#VEdwin` 2, Chapter 4+ |
| Alora (`ALORA`) | 1 | Two "thieves" who don't steal much; light | `EM#VAlora` 0 to 1 |
| Eldoth (`ELDOTH`) | 1 | Poison and pickpocketing; she dislikes him openly | `EM#VEldoth` 0 to 1 |
| Imoen | rewrite of banter 1 (`@1500-@1515`) | Evelyn is the lockpick now: Imoen asks her to open the DO NOT OPEN chest, and the joke turns the other way. Imoen opens (the CHAIN moves to `BIMOEN` and checks Evelyn), and the text may use the free `@1507-@1515` (builder's call) | unchanged (`EM#VImoen` 0) |

Third banters with Minsc, Jaheira, Kivan, Coran and Edwin come after their second (counter 2) and need Chapter 4+. The new companions follow the existing pattern (banter 2 needs Chapter 3+).

### 6. Interjections (2), `@1028-@1039` in `bg1_interjections.tra`

In `interjections.d`, `I_C_T` as the 29 that exist, guarded by `EM#I<Name>`:

- **Alatos Thuibuld** (`ALATOS`, the Thieves' Guild master): she makes it plain she is a scout, not a guild thief, with a joke.
- **Black Lily** (`BLACKL`, the guild job about a killing or theft): unease, no joke.

The builder picks the states by decompiling the two dialogues, the same way as the existing interjections, and adds both names to the `em_dlg_` list in `lib/platform.tpa`.

### 7. Documents and release

The release is a **draft** GitHub release (`gh release create v0.6.0 --draft`) on the merged work, so the author reviews it before anyone sees it (builder's call). `README.md` (what's new), `DEVELOPMENT.md` (text ranges, globals, the warning and camp rules, the in-game checklist), `ROADMAP.md` (v0.6.0 done; the "Next" item ticked), and a release v0.6.0 for the author to review. No "Not tested" or "Testing" section in the release notes.

## Non-goals

- Any game effect (decided: talk only).
- New talks with the player, or anything that touches `EM#Talk`, `EM#Flirt` or `EM#FlirtEnd`.
- SoD, SoA and ToB content.
- Reactions to found traps or picked locks: the engine has no script trigger for either.
- Changes to the v0.2.0 lines (except the Imoen rewrite).
- Banters with the EE companions (Neera, Rasaad, Dorn, Baeloth). Possible later.

## Anti-goals

- She must not sound like a city thief, or proud of stealing.
- The warnings must not spam: one per type per game, with a gap.
- No line may play in a cutscene or a dialogue, or while she is asleep.
- No repeat of what she already says (gnoll marks, ankheg holes, webs, the Cloakwood path, the bandit camp).

## Constraints

- EET only. Areas `BG<nnnn>` via `%em_ar%`. Every new block and state carries the BG1 gates.
- All text in `.tra`. Vanilla resources are patched in place (`I_C_T`, `CHAIN` into banter files, `EXTEND_BOTTOM`).
- The new script blocks go to the bottom of `EM#EVELY.BCS`, after `world.baf`, so the SoD exit, the talk blocks, the story quest and component 1 keep their places.
- Bare EET (no Elara, no Isolde) must install and pass, like today.
- Do not install on `~/Games/EET/bg2ee` with `dev-install.sh reinstall`: Evelyn sits mid-stack there. Test on `bg2ee-evelyn` and `bg2ee-evelyn-bare` with `tools/tests/check-install.sh`.

## Samples of the voice

- Place, Bear River: "Claw marks on that alder, higher than my head. And ogre prints in the mud beside them. Something here eats bears. Let's not be bears."
- Warning, wolf: "Wolves. Four at least: one's limping, so they'll be hungry. Keep together; they pick off whoever lags."
- Camp: "Good camp. Water close, wind at our backs, and the only way in is past me. Sleep; I'll wake you if the owls stop."
- Carnival, theft: "That boy just took a purse from the man with the hat. Quick hands. (A pause.) My father taught me to take a snare off a rabbit's leg that fast. Never a purse. I never wanted to learn. Should I tell the man, or would that make it worse?"
- Safana: "Darling, three fingers, one breath, and his purse is yours." / "It's his, Safana. That's rather the point of it."

## Left to the builder

- The exact wording of every line, in her voice, checked against the existing tra so nothing repeats.
- The interjection states in `ALATOS` and `BLACKL`.
- Which outdoor areas count as "wilderness" for `EM#WDCamp` (not the cities, not Ulgoth's Beard, not Candlekeep).
- Whether the scout script is a new `bg1/baf/scout.baf` with its own `EXTEND_BOTTOM` after `world.baf`, or added to `world.baf`; and whether the new small dialogues go in `world.d` or a new `.d`.
- Test helpers: extend `tools/tests/eet-checks.sh` and the expect file so the new blocks, states and banter chains are checked after install, the same way as the existing content.
