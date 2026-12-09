// Evelyn's interjections into vanilla BG1 conversations (text: bg1_interjections.tra).
//
// INTERJECT_COPY_TRANS2 (I_C_T2) inserts her line after the given state and copies
// that state's original transitions, so the vanilla conversation continues
// unchanged. Unlike plain I_C_T, the original actions (Enemy(), SetGlobal with
// LOCALS, TriggerActivation...) stay with the original speaker (WeiDU readme,
// 8.6) instead of running on Evelyn: DAVAEO 0 would otherwise make her hostile.
// Folding is exact here because every target state's replies carry the same
// action, so the copied transitions behave as the originals did. Each fires once
// (the named global EM#I<Name> is set by WeiDU), only while she is in the party
// and able to talk, and only in BG1: the chapter gate and SOD_fromimport 0 keep
// it out of SoD, SoA and ToB, where the party can return to these dialogues.
// v0.2.0 adds fifteen more (side quests and nature). Elara and Isolde interject on most of the old
// states; each I_C_T adds its own transition to the state, so all chains stay reachable
// (tools/tests/interjections_check.py walks every one).
//
// The dialogue names come from lib/platform.tpa (%em_dlg_<NAME>%): on EET the BG1
// versions of NEB and TAZOK are NEB_ and TAZOK_. State numbers were checked against
// the decompiled dialogues of the installed EET game.

// Tarnesh greets the party at the Friendly Arm Inn, before he attacks.
I_C_T2 ~%em_dlg_TARNES%~ 0 EM#ITarnesh
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1000
END

// Brage learns what he has done (docs/dialogues.md section 6).
I_C_T2 ~%em_dlg_BRAGE%~ 2 EM#IBrage
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1001
END

// Bassilus speaks to his undead "family".
I_C_T2 ~%em_dlg_BASSIL%~ 2 EM#IBassilus
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1002
END

// Neb boasts of the street children he killed. No joke.
I_C_T2 ~%em_dlg_NEB%~ 2 EM#INeb
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1003
END

// Prism carves his masterpiece in the emerald-eyed rock.
I_C_T2 ~%em_dlg_PRISM%~ 0 EM#IPrism
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1004
END

// Mulahey, charmed, boasts that his kobolds poisoned the iron (docs/dialogues.md
// section 5). No joke. This is the only state where he admits it.
I_C_T2 ~%em_dlg_MULAHE%~ 7 EM#IMulahey
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1005
END

// Tranzig gives up and offers to talk.
I_C_T2 ~%em_dlg_TRANZI%~ 7 EM#ITranzig
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1006
END

// Tazok demands to know who the party are.
I_C_T2 ~%em_dlg_TAZOK%~ 5 EM#ITazok
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1007
END

// Davaeorn's opening speech in the Cloakwood mines.
I_C_T2 ~%em_dlg_DAVAEO%~ 0 EM#IDavaeorn
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1008
END

// Koveras offers the ring. States 3 and 9 are the two versions of the offer
// (9 sets Criminal); one global, so she speaks once.
I_C_T2 ~%em_dlg_KOVERA%~ 3 EM#IKoveras
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1009
END

I_C_T2 ~%em_dlg_KOVERA%~ 9 EM#IKoveras
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1009
END

// Duke Belt at the Ducal Palace, after the evidence has unmasked Sarevok.
I_C_T2 ~%em_dlg_BELT%~ 11 EM#IBelt
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1010
END

// Sarevok's coronation speech.
I_C_T2 ~%em_dlg_SAREVO%~ 7 EM#ISarevok
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1011
END

// Mulahey yields and points to his letters: the same line as @1005, opening on
// the letters because he has not admitted anything yet. Same global as state 7.
I_C_T2 ~%em_dlg_MULAHE%~ 5 EM#IMulahey
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1012
END

// Faldorn asks the party to join her against the Iron Throne.
I_C_T2 ~%em_dlg_FALDOR%~ 0 EM#IFaldorn
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1013
END

// A druid asks why strangers have come to the sacred grove.
I_C_T2 ~%em_dlg_DRUIDC%~ 1 EM#IDruidGrove
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1014
END

// Firebead Elvenhair knows Gorion's ward and offers his condolences.
I_C_T2 ~%em_dlg_FIREBE%~ 3 EM#IFirebead
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1015
END

// Charleston Nib explains his dig at the ruined settlement.
I_C_T2 ~%em_dlg_CHARLE%~ 8 EM#INib
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1016
END

// Mendas tells of Balduran's wreck on the island. The merchants' side is not hers to judge.
I_C_T2 ~%em_dlg_MENDA1%~ 5 EM#IMendas
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1017
END

// Drienne's cat has slipped into the waterfall. No joke.
I_C_T2 ~%em_dlg_DRIENN%~ 1 EM#IDrienne
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1018
END

// Albert asks for help with his lost dog.
I_C_T2 ~%em_dlg_ALBERT%~ 1 EM#IAlbert
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1019
END

// The ogre mage boasts of what he did to the people of Gullykin. No joke.
I_C_T2 ~%em_dlg_OGRMA3%~ 0 EM#IOgreMage
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1020
END

// Rieltar politely tells the party to leave Candlekeep. Elara hooks the same state.
I_C_T2 ~%em_dlg_RIELTA%~ 1 EM#IRieltar
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1021
END

// Ramazith gloats over Abela as a spell component. No joke.
I_C_T2 ~%em_dlg_RAMAZI%~ 15 EM#IRamazith
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1022
END

// Brielbara offers every coin she has to save her daughter. No joke.
I_C_T2 ~%em_dlg_BRIELB%~ 5 EM#IBrielbara
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1023
END

// A Flaming Fist patrol arrests the party for banditry on the Coast Way. No joke. Hooked on state 2
// ("Really now, why should we believe you?"), whose replies carry no actions: state 0's replies carry
// the Enemy() actions of the fight, which I_C_T2 would move off the player's reply.
I_C_T2 ~%em_dlg_FLAM5%~ 2 EM#IArrest
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1024
END

// Shoal the nereid is alone in the woods and asks for help. (States 1 and 2 cannot be hooked: their
// replies carry ReallyForceSpellRES and Enemy().)
I_C_T2 ~%em_dlg_SHOAL%~ 0 EM#IShoal
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1025
END

// A wanderer (Elminster) asks his riddle.
I_C_T2 ~%em_dlg_ELMINS%~ 0 EM#IElminster
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1026
END

// Karlat the assassin announces the party's end. No joke.
I_C_T2 ~%em_dlg_KARLAT%~ 0 EM#IKarlat
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1027
END

// v0.6.0 (Scout dialogue): Alatos Thuibuld, master of the Thieves' Guild in Baldur's Gate.
// State 0 is his greeting (one transition: an action, then state 1, whose replies are
// gated on Alatos's reaction and so must stay in his own dialogue). State 10 follows every
// way of accepting the burglary; its one transition keeps its action with Alatos.
I_C_T2 ~%em_dlg_ALATOS%~ 0 EM#IAlatos
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1028
END

I_C_T2 ~%em_dlg_ALATOS%~ 10 EM#IAlatos2
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1029
END

// Side quests (v0.7.x): Melicamp the chicken, and Landrin's spider-ridden house.
// MELICA 10: Melicamp, still a chicken, says who he is and how he got that way (replies carry no actions).
I_C_T2 ~%em_dlg_MELICA%~ 10 EM#IMelicamp
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1030
END

// MELICA 23: Thalantyr has changed him back ("I have arms!"); one transition, its action stays with Melicamp.
I_C_T2 ~%em_dlg_MELICA%~ 23 EM#IMelicamp2
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1031
END

// Landrin at the Friendly Arm Inn asks the party to clear the spiders out of her house in Beregost. States 0, 1 and 2 are
// the three versions of the request by reaction (one global, so she speaks once); each has one non-reply transition.
I_C_T2 ~%em_dlg_LANDRI%~ 0 EM#ILandrin
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1032
END

I_C_T2 ~%em_dlg_LANDRI%~ 1 EM#ILandrin
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1032
END

I_C_T2 ~%em_dlg_LANDRI%~ 2 EM#ILandrin
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @1032
END
