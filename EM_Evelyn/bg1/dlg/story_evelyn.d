// Evelyn's quest talks "Tracks the Wrong Way" (v0.3.0), appended to EM#EVELJ. Her script
// (bg1/baf/story.baf) starts the dialogue when EM#QTalk is 1, 2 or 3; the later tasks of the
// quest set it. The three states are placeholders for now: one short line and one reply each,
// and the reply sets EM#QTalk back to 0. Text: bg1_story.tra (@2014 and up).
//
// WEIGHT #-5 puts each state before every ordinary talk (weight 0) and before talk 9
// (weight -1), so a ready quest talk is never taken by another talk. Every start state carries
// the gates of the script block (CHAPTER below 8, SOD_fromimport 0).

APPEND ~EM#EVELJ~
IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk1
  SAY @2014
  IF ~~ THEN REPLY @2017 DO ~SetGlobal("EM#QTalk","GLOBAL",0)~ EXIT
END

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk2
  SAY @2015
  IF ~~ THEN REPLY @2018 DO ~SetGlobal("EM#QTalk","GLOBAL",0)~ EXIT
END

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk3
  SAY @2016
  IF ~~ THEN REPLY @2019 DO ~SetGlobal("EM#QTalk","GLOBAL",0)~ EXIT
END
END
