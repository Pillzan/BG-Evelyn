# Evelyn v0.3.0: "Tracks the Wrong Way", her BG1 story – design

Date: 2026-12-08. Status: draft, waiting for the author's approval. Builds on v0.1.0 (`2026-12-08-evelyn-bg1-eet-design.md`) and v0.2.0 (`2026-12-08-evelyn-bg1-expansion-design.md`, in progress on `feat/v0.2`).

Working title: **Tracks the Wrong Way** (Swedish working name in the brainstorm: "Spår i fel riktning"). The final quest title is a `.tra` string and can change.

## Intent

v0.1.0 and v0.2.0 left Evelyn's personal story out on purpose. This release gives her one, set in the BG1 part of EET.

What the player should understand about her when it is over (author): **she can trust people without being naive.** The story must not end in "don't trust anyone". It ends with her learning *whom* to trust and *how to tell*: by what people do and what the tracks show, not by how they talk or how they look.

The author asked for:

- a real quest with fights, not only conversation;
- a twist;
- her humour, and her being a little gullible and wide-eyed, without being stupid;
- some combat and some conversation.

The character design's quest "A Letter from Home" (family, Trademeet) stays reserved for Shadows of Amn: her home is in Amn, far from the Sword Coast. Nothing here uses her family beyond the usual fond mentions.

## The story

Three new people:

- **Joram**, a charming caravan captain. Warm, generous with praise, quick with an explanation for everything. He leads the raiders.
- **Grath**, a half-orc trapper who lives alone in Larswood with his war dogs. Rude, suspicious, ugly to deal with. Honest.
- **The Tessan family** (working name), a farmer and his grown son and daughter, the survivors of the raid. Grath hides them because they saw Joram's face.

And one old acquaintance: **Pell**, the trader who overcharged her at the first meeting in Beregost (v0.1.0).

### Step 1. Beregost: flattery and warnings

With Evelyn in the party, in Beregost (`BG3300`), Joram approaches. A farmstead west of town was raided and burned; he is gathering people to hunt the raiders, and he has a name: Grath, "the half-orc in Larswood". He praises Evelyn's bow lavishly ("the best shot I've seen on this coast") and she visibly glows. The player can tease her about it.

As they leave, Pell mutters a warning: "Don't buy anything from that one." Evelyn waves it off: Pell is the man who charged her twelve gold for three-gold arrows. ("Are you charging twelve gold for the warning as well?") Conversation and humour; no fight.

Journal: quest opened, Joram, Beregost, the raided farm on the Coast Way.

### Step 2. Coast Way: the raided farm

On the Coast Way (`BG2800`), at the raid site, a few raiders are still picking through what is left. **Fight.**

Afterwards Evelyn reads the ground, and she reads it right: boots, not a trapper's soft shoes; cart ruts heading away; the goods were carried off, not burned. Joram, who arrives after the fight, has an easy answer for each point, and she accepts it. The player can push back; she answers, half joking, "Now you sound like Pell." She is not stupid: the clues are in her own words. She wants to believe the friendly man.

Joram asks her to track Grath to his camp: "You're the only one here who could." She is delighted to be needed.

Journal: the site, what she saw, Joram's answer, on to Larswood.

### Step 3. Larswood: the twist

In Larswood (`BG2900`), Evelyn finds Grath's camp, because she is brilliant in the woods. Grath meets them with his dogs growling and is as unpleasant as Joram promised. Two ways:

- **Talk.** He shows them the Tessans, hidden in the camp. They describe the raid, and the man who led it: Joram. **Joram never needed Grath. He needed a tracker to find the witnesses.** Then Joram's men arrive, following Evelyn's own trail. **Big fight**: the party, Grath and his dogs against Joram's swordsmen and archers. Joram himself slips away.
- **Attack Grath** (the player picks the hostile reply, or attacks). Grath and his dogs fight; the Tessans flee into the woods. When the fight is over, Joram's men arrive anyway and the truth comes out from them, too late. The quest continues on the darker branch (see Outcomes).

If Elara or Isolde is in the party, each gets one line here.

Journal: Grath's camp, the witnesses, the trap, Joram fled.

### Step 4. After the fight: Evelyn

A short joined dialogue with no jokes. Evelyn sees that her skill and her trust together nearly got people killed. She does not turn cynical; she turns angry and clear-headed. Then she reads Joram's trail *backwards*: the cart ruts, the boots, the route the men came in by. She names the place (the cave off the South Beregost Road) and lays out her own plan. The protagonist can agree, add a word of advice, or tell her it was not her fault; she is allowed to disagree with that last one.

Journal: Evelyn's plan, the cave on the South Beregost Road.

### Step 5. South Beregost Road: the hideout

The cave off the South Beregost Road (`BG3802`), which is empty in vanilla apart from bats and rats. Raiders, archers, the stolen goods, and Joram last. **Fight.**

Before the fight Joram tries to charm her one last time: "Evelyn. You know me." Her answer shows what she learned: she trusts what people do, not how they sound. The player then chooses Joram's end: he fights to the death, or he surrenders and is handed to the Flaming Fist in Beregost.

Journal: the cave, Joram's end.

### Step 6. Beregost: the close

Back in Beregost:

- **Grath** (good branch only) is waiting with the Tessans, gruff as ever. He asks for her father's bow, which he noticed in Larswood ("good wood, tired string"), and gives it back restrung, with new sinew and horn: **Marlowe's Hunting Bow, Restrung**. She keeps what she brought from home, made better by what she learned. One dog-related line she will remember forever.
- **Pell** meets her. If he cheated her at the first meeting (`EM#Pell` 2), he hands her nine gold, the difference between twelve and three, which is as close to an apology as Pell gets. She apologises too, in her own way: "You were right. It won't cost you anything to hear it, for once." On the helped branch (`EM#Pell` 1) he just says "told you so".
- A closing joined talk with the protagonist: she laughs at herself ("I led a bandit straight to the only honest man in the woods. Mother will be thrilled") and then says, plainly, what she will do differently, and what she will not give up.

Journal: quest closed, with a line that differs per outcome.

## Outcomes

| Outcome | What changes |
|---|---|
| Grath spared, Joram killed | Good close: her father's bow restrung, the Tessans thank them, Evelyn's closing talk is warm |
| Grath spared, Joram handed over | As above; Joram is taken away by the Flaming Fist in Beregost; Evelyn's talk mentions him |
| Grath killed | The Tessans are gone; the bow stays as it was; Evelyn's closing talk is sombre and she says so. She does not leave the party |

Reputation and XP follow the usual BG1 scale for a quest of this size (the builder sets them; killing Grath costs reputation like any innocent).

## Goals

- One quest of six steps on four vanilla BG1 maps (`BG3300`, `BG2800`, `BG2900`, `BG3802`), three fights, about six conversations, a journal entry at every step that names its place.
- New creatures (Joram, Grath and two war dogs, the three Tessans, raiders) with existing animations only.
- The reward (author): **Marlowe's Hunting Bow, Restrung** (`EM#BOW2`), replacing her plain father's bow (`EM#BOW`). A longbow +1 with +1 to hit and +1 damage on top (so +2 to hit, +2 damage in all), no other effects, usable only by Evelyn (opcode 319, as `EM#BOW`). Plus Pell's nine gold.
- One line each from Elara and Isolde at the twist and at the close, if their mods are installed and they are in the party.
- Released as **v0.3.0**, after v0.2.0.

## Non-goals

- "A Letter from Home", the family, Trademeet, Shadows of Amn and Throne of Bhaal content, SoD.
- New graphics or sounds. No new area.
- Banters about the quest with vanilla companions (later, if wanted).
- A path where Evelyn leaves the party over the quest.

## Anti-goals

- The lesson must not be "trust no one". She stays warm and generous; she learns judgement.
- She must not be made to look stupid. She sees every clue herself; her mistake is wanting to believe a friendly man, not failing to see.
- No jokes during the twist or the after-fight talk (step 3 after the reveal, step 4).
- Pell must stay Pell: greedy, petty, and right this once. He does not become a good man.

## Constraints

- **Approach A (author's pick):** the quest is part of the main component. Every quest creature is created from Evelyn's own override script when the party enters the right map (as Isolde's "The Body Trade"). **No vanilla area script is patched.**
- Everything from v0.1.0's and v0.2.0's constraints: prefix `EM#`, resource names at most 8 characters, all text in `.tra`, `CHAPTER` below 8 and `SOD_fromimport` 0 on every quest block and dialogue, EET area names, mutually exclusive conditions on non-reply transitions, never write `ED#` or `IS#` globals.
- **Start:** Chapter 2 to 6, Evelyn in the party, the party in Beregost. It never starts from Chapter 7. Every step is reachable before the end of BG1; the journal is closed at the end of BG1 like Elara's Ravine Road (`BALDUR`-level clean-up or Evelyn's own script, builder's choice, still no area script).
- **Evelyn absent:** the quest pauses. Joram, Grath and the hideout do not start a step without her in the party; quest creatures already placed wait where they are.
- The quest must also work without Elara or Isolde installed (bare EET).
- Tested like v0.2.0 plus the quest: compile, one install/uninstall cycle on `bg2ee-evelyn` and one on `bg2ee-evelyn-bare`, `eet-checks.sh` passing; and an in-game walkthrough of all three outcomes.
- Text ranges: a new `bg1_story.tra`, proposed `@2000-@2999`, above whatever v0.2.0 ends up using and below `@5000`. The builder checks v0.2.0's final ranges first.

## Approaches considered

- **A. Isolde's way (chosen by the author).** In the main component; all quest creatures from Evelyn's own script; no area scripts patched. Least conflict risk, already proven in "The Body Trade".
- B. Elara's way. A block on top of each quest area's script (`EXTEND_TOP`). Exact timing at the entrance, but three patched vanilla scripts and more conflict risk.
- C. As A, as an optional component. Players could skip it, but two install paths to test, and later content could not rely on the quest.

## Decisions

From the author:

- Theme: she can trust people without being naive.
- The story above (version 2 of the brainstorm): Joram, Grath, Pell, the twist in Larswood, three fights.
- Approach A.
- The defaults below, approved together.

Proposed by Claude and approved by the author:

- Start in Chapters 2 to 6, in Beregost, with Evelyn in the party; pause while she is away.
- Attacking Grath: the Tessans flee, a darker close with no bow upgrade, she stays.
- Joram: killed, or handed to the Flaming Fist.
- The reward is her father's bow, restrung by Grath (the author's choice of two: a new longbow, or her father's bow made magical). The fur cloak of the first draft is dropped so the bow is the real reward. Pell's nine gold if he cheated her.
- One line each from Elara and Isolde at the twist and the close.
- v0.2.0's talk about trusting the wrong person stays; the quest's closing talk refers back to it if it has played.
- Version v0.3.0.

Claude's calls while writing this document (open to correction):

- **The farm site is a looted farm camp on the Coast Way, not a burned building.** No burned-farmstead tile exists there, and no new graphics are allowed. The site is a wrecked cart, the farm's goods strewn, and the raiders picking through it, placed near the road. The dialogue says "the Tessan farm" and the journal says "on the Coast Way, where the Tessans' farm was raided".
- **Names** Joram, Grath and Tessan are working names.
- **Fights:** about 4 raiders at the farm; about 6 men (swordsmen and archers) at Grath's camp; about 6 plus Joram in the cave. Levels and numbers scale like Elara's Ravine Road fights (levels 3–6), tuned by the builder.
- **Joram's fate:** he surrenders when badly hurt, and a reply then hands him over; otherwise he fights to the death.

Rulings after the builder check (Claude's calls, open to correction):

- **Elara's and Isolde's lines** use the v0.1.0 pattern: they are `CHAIN` lines in Evelyn's quest dialogues (`== ED#ELARJ IF ~InParty("ED#ELARA") ...~`, the same for Isolde), compiled only when `ED#ELARJ.DLG` / `IS#ISOLJ.DLG` exist at install time (`FILE_EXISTS_IN_GAME`, as in `lib/banters.tpa`). The install order stays Elara, Isolde, Evelyn, `EET_end`. No `ED#`/`IS#` global is written.
- **Pell.** `EM#Pell` is always 1 or 2 once the meeting has played, and the quest needs `EM#Met` 1 (she cannot be in the party otherwise). If Pell is dead, his lines are skipped (`Exists`/`!Dead` check) and the quest goes on.
- **The Tessans are kept out of the fight.** When Joram's men arrive they hide (moved off to the back of the camp, out of the raiders' targets). If one dies anyway, the close drops their thanks; the rest of the good close is unchanged. Grath's dogs can die; that changes nothing.
- **Attack-Grath branch.** Joram's men arrive hostile and fight. The truth comes from an item on their leader's body (an order in Joram's hand, like Elara's Crumpled Order), and Evelyn's after-fight talk (step 4) reads it.
- **Joram is a neutral creature until the reveal.** At Larswood he does not fight: he is created at the edge of the camp and leaves the area by script when his men turn hostile. If the player kills him before the cave (in Beregost or on the Coast Way), the quest skips to the cave on a fallback: his men still hold it, the order on his body gives the cave, and Evelyn's lines note it. Killing him before the reveal costs reputation like any innocent.
- **Declining.** The player can turn Joram down in step 1. He stays in Beregost and offers again on each talk until Chapter 7; Evelyn adds one line the first time ("We could at least hear him out"). From Chapter 7 he is gone and the quest never starts.
- **Areas checked against EET's own name table** (`EET/other/cpmvars/eet_cpmvars.tpa`): `BG2800` Coast Way, `BG2900` Larswood, `BG3800` South Beregost Road, `BG3802` its cave (vanilla actors: bats and rats only).
- **Pace.** Each step is gated only on the previous step's global; the party can leave and come back. No forced travel.
- **The bow swap.** Grath's close takes `EM#BOW` from whoever in the party carries it (`TakePartyItem` then `DestroyItem`) and gives `EM#BOW2` to Evelyn (`GiveItemCreate`, to the party if her inventory is full). If no one carries `EM#BOW` (sold or lost), he gives `EM#BOW2` anyway, with a different line ("I'd have liked to see the old one. This is made the same way.").
- **v0.2.0 hooks** (the global of the "trusted the wrong person" talk and the last tra string) are read from v0.2.0 as merged, before this work starts.

## Content plan

| Part | Count | Notes |
|---|---|---|
| Joram (Beregost, farm, cave) | 3 dialogues | Charm, the explanations, the last attempt and surrender |
| Pell | 2 short additions | The warning (step 1) and the nine gold (step 6), appended to `EM#PELL` |
| Grath | 2 dialogues | The meeting (talk or attack) and the close |
| The Tessans | 1 short dialogue | The witness account in step 3 |
| Evelyn (joined) | 4 | Step 1 reaction, the clues at the farm, the after-fight talk (step 4), the closing talk |
| Elara and Isolde | 2 lines each | Only if installed and in the party |
| Fights | 3 | Farm, Grath's camp, cave |
| Journal | ~8 entries | One per step, three closes |
| Items | 1 | `EM#BOW2`, Marlowe's Hunting Bow, Restrung |

## Left to the builder

- Exact spawn points on `BG3300`, `BG2800`, `BG2900` and `BG3802`, checked against each area's search map, actors, doors and entrances, and stored in `lib/config.tpa`.
- Creature stats, animations (vanilla only: a charming human fighter, a half-orc, war dogs, farmers, bandits), equipment and XP.
- How the Flaming Fist hand-over is shown (a guard spawned in Beregost, or a line and a fade).
- Global names (`EM#Q...`), the journal clean-up, dialogue states, and string numbers.
- Whether Evelyn's step-1 and step-2 lines are in Joram's dialogue (`CHAIN`) or her joined file.
- Updating `README.md`, `DEVELOPMENT.md`, `ROADMAP.md` and `CROSSMOD.md` (new stable globals for a later BG2 part: the quest's outcome).
