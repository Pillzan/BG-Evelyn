// Evelyn's quest talks "Tracks the Wrong Way" (v0.3.0), appended to EM#EVELJ. Her script
// (bg1/baf/story.baf) starts the dialogue when EM#QTalk is 1, 2 or 3; the later tasks of the
// quest set it. State 3 is a placeholder for now (one short line and one reply that sets EM#QTalk back to 0).
// States 1 (the farm clues) and 2 (after the camp fight) are written (below). Text: bg1_story.tra (@2014 and up).
//
// WEIGHT #-5 puts each state before every ordinary talk (weight 0) and before talk 9
// (weight -1), so a ready quest talk is never taken by another talk. Every start state carries
// the gates of the script block (CHAPTER below 8, SOD_fromimport 0).

// EM#QTalk 1 (step 2, Task 4): the farm clues. Joram stands next to her (his own script raises
// EM#QTalk once he has walked up to the party, EM#JORAM.baf) and answers each clue through CHAIN
// lines. Evelyn reads the ground right; she accepts his answers because she wants to. Every path
// ends in em_q_t1_end: EM#Q 3, EM#QTalk 0 and the journal entry. Text: @2014, @2040-@2053.
// Exists("EM#JORAM"): the talk never opens without Joram to answer. If Joram dies at the farm,
// EM#QTalk 1 stays set and EM#Q stays 2; Task 6's early-kill fallback clears it (EM#QTalk back to 0).
CHAIN IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",1) Exists("EM#JORAM") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_q_talk1
  @2014
  == EM#JORAM @2040
  == EM#EVELJ @2041
  == EM#JORAM @2042
  == EM#EVELJ @2043
  == EM#JORAM @2044
  == EM#EVELJ @2045
END
  ++ @2046 EXTERN EM#EVELJ em_q_t1_doubt
  ++ @2047 EXTERN EM#JORAM em_q_t1_ask

APPEND EM#EVELJ

// The player doubts Joram: Evelyn laughs it off, half joking.
IF ~~ THEN BEGIN em_q_t1_doubt
  SAY @2048
  IF ~~ THEN EXTERN EM#JORAM em_q_t1_calm
END

// The end of the talk on every path: the quest moves on to Larswood.
IF ~~ THEN BEGIN em_q_t1_end
  SAY @2051
  IF ~~ THEN DO ~SetGlobal("EM#Q","GLOBAL",3) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2052,QUEST)~ EXIT
END
END

APPEND EM#JORAM

IF ~~ THEN BEGIN em_q_t1_calm
  SAY @2049
  IF ~~ THEN GOTO em_q_t1_ask
END

// His request: the tracker is the only one who can follow Grath.
IF ~~ THEN BEGIN em_q_t1_ask
  SAY @2050
  IF ~~ THEN EXTERN EM#EVELJ em_q_t1_end
END
END

// EM#QTalk 2 (step 4, Task 6): the after-fight talk. No jokes. Two opening states, exclusive on EM#QGrath: the
// good branch (1 spared, 3 spared but fell in the fight) and the dark branch (2, the party attacked or killed
// Grath). She sees that her skill and her trust together nearly got people killed, turns angry and clear-headed
// (not cynical), reads Joram's trail backwards and names the cave off the South Beregost Road. The dark branch
// learns it from the captain's order if the party holds it, else from the dead men's trail. Three replies
// (agree, a word of advice, "it was not your fault": she disagrees); every path ends in EM#Q 6, EM#QTalk 0 and
// the journal entry of its branch. Text: @2085-@2099.
APPEND ~EM#EVELJ~

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",2) OR(2) Global("EM#QGrath","GLOBAL",1) Global("EM#QGrath","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk2
  SAY @2085
  IF ~Global("EM#QGrath","GLOBAL",3)~ THEN GOTO em_q_t2_fell
  IF ~!Global("EM#QGrath","GLOBAL",3) !Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan
  IF ~!Global("EM#QGrath","GLOBAL",3) Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan_dead
END

IF ~~ THEN BEGIN em_q_t2_fell
  SAY @2086
  IF ~!Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan
  IF ~Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan_dead
END

IF ~~ THEN BEGIN em_q_t2_plan
  SAY @2087
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

// Joram is already dead (EM#QJoram 3, killed at the edge of Larswood): the same plan without him.
IF ~~ THEN BEGIN em_q_t2_plan_dead
  SAY @2115
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",2) Global("EM#QGrath","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk2_dark
  SAY @2088
  IF ~PartyHasItem("EM#ORDER")~ THEN GOTO em_q_t2_order
  IF ~!PartyHasItem("EM#ORDER")~ THEN GOTO em_q_t2_trail
END

IF ~~ THEN BEGIN em_q_t2_order
  SAY @2089
  IF ~!Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan
  IF ~Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan_dead
END

IF ~~ THEN BEGIN em_q_t2_trail
  SAY @2090
  IF ~!Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan
  IF ~Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan_dead
END

IF ~~ THEN BEGIN em_q_t2_dplan
  SAY @2091
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

IF ~~ THEN BEGIN em_q_t2_dplan_dead
  SAY @2116
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

// Her three answers, shared. Each ends the talk: EM#Q 6, EM#QTalk 0 and the journal entry of the branch.
IF ~~ THEN BEGIN em_q_t2_agree
  SAY @2095
  IF ~Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2099,QUEST)~ EXIT
  IF ~Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2114,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2098,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2113,QUEST)~ EXIT
END

IF ~~ THEN BEGIN em_q_t2_advice
  SAY @2096
  IF ~Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2099,QUEST)~ EXIT
  IF ~Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2114,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2098,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2113,QUEST)~ EXIT
END

IF ~~ THEN BEGIN em_q_t2_fault
  SAY @2097
  IF ~Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2099,QUEST)~ EXIT
  IF ~Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2114,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2098,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2113,QUEST)~ EXIT
END

// EM#QTalk 3 (step 6, Task 7): still a placeholder.
IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk3
  SAY @2016
  IF ~~ THEN REPLY @2019 DO ~SetGlobal("EM#QTalk","GLOBAL",0)~ EXIT
END
END
