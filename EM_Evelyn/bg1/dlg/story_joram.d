// Joram, step 1 in Beregost (text: bg1_story.tra @2022-@2036). Evelyn speaks in his talk with
// CHAIN lines of EM#EVELJ (she is in the party, or the first transition would not exist) and with
// the few EM#EVELJ states appended at the end of this file.
//
// EM#Q 0 not offered or not answered, 1 declined (he waits and offers again when clicked),
// 2 accepted. EM#Q 6, in the cave (step 5, Task 6): his last charm and the surrender, below.
// EM#QDecl 1 once Evelyn's "hear him out" line has played. Every start state carries
// the BG1 gates and needs Evelyn in the party (the quest pauses without her).
BEGIN ~EM#JORAM~

// The first offer. The praise lands, and Evelyn glows.
CHAIN IF ~Global("EM#Q","GLOBAL",0) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#JORAM j_offer
  @2022
  == EM#JORAM @2023
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2024
  == EM#JORAM @2025
END
  ++ @2026 EXTERN EM#EVELJ j_tease
  ++ @2027 DO ~SetGlobal("EM#Q","GLOBAL",2) AddJournalEntry(@2021,QUEST)~ GOTO j_accept
  ++ @2028 DO ~SetGlobal("EM#Q","GLOBAL",1)~ GOTO j_decline

// Step 5, the cave (EM#Q 6, in the cave, text @2100-@2108). His last charm: "Evelyn. You know me." She answers
// (CHAIN into EM#EVELJ: she trusts what people do, not how they sound); then he draws and is an enemy
// (Enemy() on his own transition, so no hostile action is on a copied state). His own script opens it when he
// sees the party (EM#JORAM.baf, LOCALS EM#Opened). EM#Surr (LOCALS) is 0 until his surrender.
CHAIN IF ~Global("EM#Q","GLOBAL",6) AreaCheck("%em_q_cave_area%") Global("EM#QJoram","GLOBAL",0) Global("EM#Surr","LOCALS",0) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#JORAM j_cave
  @2100
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2101
END EM#JORAM j_cave_draw

APPEND EM#JORAM

// His surrender (below 25 percent of his hit points, once; his script sets EM#Surr and starts this talk, and the
// talk can be started again by clicking him until he is answered). Kill him: he fights to the death (EM#QJoram 1,
// Enemy() again). Hand him over: EM#QJoram 2 and his script takes him out of the cave (the Flaming Fist guard
// takes him from Beregost, Task 7).
IF ~Global("EM#Q","GLOBAL",6) AreaCheck("%em_q_cave_area%") Global("EM#QJoram","GLOBAL",0) Global("EM#Surr","LOCALS",1) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN j_surrender
  SAY @2103
  IF ~~ THEN REPLY @2104 DO ~SetGlobal("EM#QJoram","GLOBAL",1)~ GOTO j_cave_fight
  IF ~~ THEN REPLY @2105 DO ~SetGlobal("EM#QJoram","GLOBAL",2) ClearAllActions()~ GOTO j_cave_bound
END

IF ~~ THEN BEGIN j_cave_draw
  SAY @2102
  IF ~~ THEN DO ~Enemy()~ EXIT
END

IF ~~ THEN BEGIN j_cave_fight
  SAY @2106
  IF ~~ THEN DO ~Enemy()~ EXIT
END

IF ~~ THEN BEGIN j_cave_bound
  SAY @2107
  IF ~IsValidForPartyDialogue("EM#EVELY")~ THEN EXTERN EM#EVELJ j_cave_bound_ev
  IF ~!IsValidForPartyDialogue("EM#EVELY")~ THEN EXIT
END

// After the teasing: the same choice again, without the teasing.
IF ~~ THEN BEGIN j_menu
  SAY @2030
  IF ~~ THEN REPLY @2027 DO ~SetGlobal("EM#Q","GLOBAL",2) AddJournalEntry(@2021,QUEST)~ GOTO j_accept
  IF ~~ THEN REPLY @2028 DO ~SetGlobal("EM#Q","GLOBAL",1)~ GOTO j_decline
END

// Accepted. Evelyn answers; his script then sends him out of Beregost.
IF ~~ THEN BEGIN j_accept
  SAY @2031
  IF ~IsValidForPartyDialogue("EM#EVELY")~ THEN EXTERN EM#EVELJ j_go
  IF ~!IsValidForPartyDialogue("EM#EVELY")~ THEN EXIT
END

// Declined. The first time only, Evelyn says her line (EM#QDecl 0 -> 1).
IF ~~ THEN BEGIN j_decline
  SAY @2033
  IF ~Global("EM#QDecl","GLOBAL",0) IsValidForPartyDialogue("EM#EVELY")~ THEN DO ~SetGlobal("EM#QDecl","GLOBAL",1)~ EXTERN EM#EVELJ j_decl
  IF ~OR(2) !Global("EM#QDecl","GLOBAL",0) !IsValidForPartyDialogue("EM#EVELY")~ THEN EXIT
END

// The offer again, when the player clicks him (EM#Q 1).
IF ~Global("EM#Q","GLOBAL",1) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN j_reoffer
  SAY @2035
  IF ~~ THEN REPLY @2027 DO ~SetGlobal("EM#Q","GLOBAL",2) AddJournalEntry(@2021,QUEST)~ GOTO j_accept
  IF ~~ THEN REPLY @2028 GOTO j_decline_again
END

IF ~~ THEN BEGIN j_decline_again
  SAY @2036
  IF ~~ THEN EXIT
END

// Step 2: after the clue talk on the Coast Way (EM#Q 3), if he is clicked before he has left.
// Nothing new. (EM#Q 0, 1 and 3 are mutually exclusive.)
IF ~Global("EM#Q","GLOBAL",3) InParty("EM#EVELY") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN j_after_clues
  SAY @2053
  IF ~~ THEN EXIT
END
END

APPEND EM#EVELJ

IF ~~ THEN BEGIN j_tease
  SAY @2029
  IF ~~ THEN EXTERN EM#JORAM j_menu
END

// After he is handed over (EM#QJoram 2): her one line. The talk ends; his script takes him away.
IF ~~ THEN BEGIN j_cave_bound_ev
  SAY @2108
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN j_go
  SAY @2032
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN j_decl
  SAY @2034
  IF ~~ THEN EXIT
END
END
