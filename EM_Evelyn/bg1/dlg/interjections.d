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
// Elara and Isolde interject on most of the same states; each I_C_T adds its own
// transition to the state, so all chains stay reachable (tools/tests/interjections_check.py walks every one).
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
