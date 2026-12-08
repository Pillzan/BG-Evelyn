// Grath's camp in Larswood, step 3 (text: bg1_story.tra @2060-@2078). Grath opens the talk
// (EM#GFOE.baf, EM#Q 4): two ways.
//
//   The talking way: Grath shows the Tessans, the farmer (EM#TESSA) tells the raid and names Joram,
//   Evelyn understands (no jokes from here on) and Grath hears the raiders coming. The last
//   transition sets EM#QGrath 1 and writes the journal; Evelyn's script then brings Joram's men
//   (bg1/baf/story.baf).
//   The hostile way: the second reply sets EM#QGrath 2, and Grath turns Enemy(); his dogs follow
//   from his script (EM#GFOE.baf), the Tessans flee from Evelyn's script.
//
// Evelyn speaks through CHAIN lines and a few EM#EVELJ states appended below. Elara's and
// Isolde's lines on the reveal are story_elara.d and story_isolde.d (compiled only when their
// joined dialogues exist). Every start state carries the BG1 gates.
BEGIN ~EM#GRATH~
BEGIN ~EM#TESSA~
// The Flaming Fist guard of the close in Beregost (Task 7), below: a CHAIN with Evelyn.
BEGIN ~EM#QFIST~

// Grath meets the party. Evelyn found his camp herself.
CHAIN IF ~Global("EM#Q","GLOBAL",4) Global("EM#QGrath","GLOBAL",0) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#GRATH g_open
  @2060
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2061
  == EM#GRATH @2062
END
  + ~!Dead("EM#TESSA") Exists("EM#TESSA")~ + @2063 EXTERN EM#GRATH g_talk
  + ~OR(2) Dead("EM#TESSA") !Exists("EM#TESSA")~ + @2063 EXTERN EM#GRATH g_relay
  ++ @2064 DO ~SetGlobal("EM#QGrath","GLOBAL",2)~ EXTERN EM#GRATH g_attack

// The talking way: the farmer's account, ending in Evelyn's understanding.
CHAIN EM#TESSA g_account
  @2066
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2067
  == EM#TESSA @2068
  == EM#TESSA @2069
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2070
  == EM#TESSA @2071
END EM#EVELJ em_q_c_reveal

APPEND EM#GRATH

IF ~~ THEN BEGIN g_talk
  SAY @2065
  IF ~~ THEN EXTERN EM#TESSA g_account
END

// The farmer is gone (dead before the talk): Grath tells it himself, and the same twist follows.
IF ~~ THEN BEGIN g_relay
  SAY @2081
  IF ~~ THEN EXTERN EM#EVELJ em_q_c_reveal
END

// Clicked after the talk, while the fight is coming or going (EM#QGrath 1, EM#Q 4 or 5): nothing new.
// Exclusive with his first start state (EM#QGrath 0).
IF ~Global("EM#Q","GLOBAL",4) Global("EM#QGrath","GLOBAL",1) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN g_back4
  SAY @2082
  IF ~~ THEN EXIT
END

IF ~Global("EM#Q","GLOBAL",5) Global("EM#QGrath","GLOBAL",1) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN g_back5
  SAY @2084
  IF ~~ THEN EXIT
END

// After the reveal: the dogs hear Joram's men. The talk is over: EM#QGrath 1 and the journal.
// Evelyn's script (story.baf) brings the raiders.
IF ~~ THEN BEGIN g_warn
  SAY @2074
  IF ~~ THEN DO ~SetGlobal("EM#QGrath","GLOBAL",1) AddJournalEntry(@2079,QUEST)~ EXTERN EM#EVELJ em_q_c_ready
END

// The hostile way: Grath turns on the party (the dogs follow from his script).
IF ~~ THEN BEGIN g_attack
  SAY @2077
  IF ~~ THEN DO ~Enemy()~ EXIT
END
END

APPEND EM#EVELJ

// The twist: Joram never needed Grath, he needed a tracker. Elara may speak here (story_elara.d).
IF ~~ THEN BEGIN em_q_c_reveal
  SAY @2072
  IF ~~ THEN EXTERN EM#GRATH g_warn
END

IF ~~ THEN BEGIN em_q_c_ready
  SAY @2076
  IF ~~ THEN EXIT
END
END

// The farmer, if he is clicked after the talk: before the fight (EM#Q 4) and after it (EM#Q 5).
APPEND EM#TESSA
IF ~Global("EM#QGrath","GLOBAL",1) Global("EM#Q","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN g_later
  SAY @2078
  IF ~~ THEN EXIT
END

IF ~Global("EM#QGrath","GLOBAL",1) Global("EM#Q","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN g_after
  SAY @2083
  IF ~~ THEN EXIT
END
END

// -----------------------------------------------------------------------------
// The close in Beregost, step 6 (Task 7), text @2117-@2131. Every start state carries the BG1 gates.
//
// Grath (EM#QGrath 1, created by Evelyn's script, opens the talk himself: EM#GFOE.baf): the farmer thanks them if
// he is alive (@2118 when the whole family is alive; the short @2162, which does not mention the children, when one of the
// children died at the camp; no thanks when he is dead), then Grath asks for her father's bow, "good wood, tired string". If the party holds it
// (PartyHasItem EM#BOW) it is taken, destroyed and replaced by EM#BOW2, Marlowe's Hunting Bow, Restrung, which only
// Evelyn can use; if not, he says another line and gives her the same bow. The two transitions are exclusive. Then
// the dog line she will remember, and he leaves (EscapeAreaDestroy, and the Tessans with him).
// -----------------------------------------------------------------------------
CHAIN IF ~AreaCheck("%em_q_close_area%") OR(2) Global("EM#Q","GLOBAL",7) Global("EM#Q","GLOBAL",8) Global("EM#QGrath","GLOBAL",1) Global("EM#QGClose","GLOBAL",0) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#GRATH g_close
  @2117
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2119
  == EM#TESSA IF ~Exists("EM#TESSA") !Dead("EM#TESSA") !Dead("EM#TESS2") !Dead("EM#TESS3")~ THEN @2118
  == EM#TESSA IF ~Exists("EM#TESSA") !Dead("EM#TESSA") OR(2) Dead("EM#TESS2") Dead("EM#TESS3")~ THEN @2162
END EM#GRATH g_ask

APPEND EM#GRATH

IF ~~ THEN BEGIN g_ask
  SAY @2120
  IF ~PartyHasItem("EM#BOW")~ THEN DO ~TakePartyItem("EM#BOW") DestroyItem("EM#BOW") GiveItemCreate("EM#BOW2","EM#EVELY",0,0,0)~ GOTO g_bow_a
  IF ~!PartyHasItem("EM#BOW")~ THEN DO ~GiveItemCreate("EM#BOW2","EM#EVELY",0,0,0)~ GOTO g_bow_b
END

IF ~~ THEN BEGIN g_bow_a
  SAY @2121
  IF ~~ THEN GOTO g_dog
END

IF ~~ THEN BEGIN g_bow_b
  SAY @2122
  IF ~~ THEN GOTO g_dog
END

IF ~~ THEN BEGIN g_dog
  SAY @2123
  IF ~~ THEN EXTERN EM#EVELJ em_q_c_dog
END

// The end of Grath's close: done (EM#QGClose 1), and he leaves with the Tessans.
IF ~~ THEN BEGIN g_done
  SAY @2125
  IF ~~ THEN DO ~SetGlobal("EM#QGClose","GLOBAL",1) ActionOverride("EM#TESSA",EscapeAreaDestroy(30)) ActionOverride("EM#TESS2",EscapeAreaDestroy(30)) ActionOverride("EM#TESS3",EscapeAreaDestroy(30)) EscapeAreaDestroy(30)~ EXIT
END
END

APPEND EM#EVELJ

// Her one line about the dogs.
IF ~~ THEN BEGIN em_q_c_dog
  SAY @2124
  IF ~~ THEN EXTERN EM#GRATH g_done
END
END

// The farmer alone, when Grath fell in the fight (EM#QGrath 3): he has the thanks to give, and Grath's name. His own
// script opens the talk (EM#TESSA.baf). The Tessans leave afterwards.
CHAIN IF ~AreaCheck("%em_q_close_area%") OR(2) Global("EM#Q","GLOBAL",7) Global("EM#Q","GLOBAL",8) Global("EM#QGrath","GLOBAL",3) Global("EM#QGClose","GLOBAL",0) !Dead("EM#TESS2") !Dead("EM#TESS3") InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#TESSA f_close
  @2126
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2127
END EM#TESSA f_close_end

// The same when a child died at the camp (EM#TESS2 or EM#TESS3 is dead): the short thanks, nothing about the children.
CHAIN IF ~AreaCheck("%em_q_close_area%") OR(2) Global("EM#Q","GLOBAL",7) Global("EM#Q","GLOBAL",8) Global("EM#QGrath","GLOBAL",3) Global("EM#QGClose","GLOBAL",0) OR(2) Dead("EM#TESS2") Dead("EM#TESS3") InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#TESSA f_close_b
  @2163
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2127
END EM#TESSA f_close_end

APPEND EM#TESSA
IF ~~ THEN BEGIN f_close_end
  SAY @2128
  IF ~~ THEN DO ~SetGlobal("EM#QGClose","GLOBAL",1) ActionOverride("EM#TESS2",EscapeAreaDestroy(30)) ActionOverride("EM#TESS3",EscapeAreaDestroy(30)) EscapeAreaDestroy(30)~ EXIT
END
END

// The Flaming Fist guard (EM#QJoram 2, created by Evelyn's script): Joram is in the cells. One short exchange, then he
// leaves.
CHAIN IF ~AreaCheck("%em_q_close_area%") OR(2) Global("EM#Q","GLOBAL",7) Global("EM#Q","GLOBAL",8) Global("EM#QJoram","GLOBAL",2) Global("EM#QFClose","GLOBAL",0) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#QFIST f_open
  @2129
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2130
END EM#QFIST f_done

APPEND EM#QFIST
IF ~~ THEN BEGIN f_done
  SAY @2131
  IF ~~ THEN DO ~SetGlobal("EM#QFClose","GLOBAL",1) EscapeAreaDestroy(30)~ EXIT
END
END
