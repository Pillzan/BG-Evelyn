// Evelyn's quest talks "Tracks the Wrong Way" (v0.3.0), appended to EM#EVELJ. Her script
// (bg1/baf/story.baf) starts the dialogue when EM#QTalk is 1, 2 or 3; the later tasks of the
// quest set it. States 2 and 3 are placeholders for now: one short line and one reply each,
// and the reply sets EM#QTalk back to 0. State 1 (the farm clues) is written (below). Text: bg1_story.tra (@2014 and up).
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

APPEND ~EM#EVELJ~
IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk2
  SAY @2015
  IF ~~ THEN REPLY @2018 DO ~SetGlobal("EM#QTalk","GLOBAL",0)~ EXIT
END

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk3
  SAY @2016
  IF ~~ THEN REPLY @2019 DO ~SetGlobal("EM#QTalk","GLOBAL",0)~ EXIT
END
END
