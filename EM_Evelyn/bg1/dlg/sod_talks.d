// Siege of Dragonspear (v0.8.0, wave 3): six talks with the player, one per
// stage of the campaign. Appended to EM#EVELJ (her BG1 and SoD join file).
// Started by bg1/baf/sod.baf, which raises EM#SoDTalk to 2n-1 for talk n when
// its gate holds and the delay has run out (the gates are listed there). Each
// talk sets 2n and restarts the delay. Text in tra/english/sod.tra
// (@8500-@8619, 20 numbers each: +0 opening, +1 to +3 replies, +4 to +6 answers).
// Every start state also needs SOD_fromimport 1 and CHAPTER below 13, so no
// talk starts in BG1 or after the arrest.

APPEND ~EM#EVELJ~

// Talk 1, SoD's chapter 7: the city after Sarevok
IF ~Global("EM#SoDTalk","GLOBAL",1)
Global("SOD_fromimport","GLOBAL",1)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN em_sod_talk1
  SAY @8500
  IF ~~ THEN REPLY @8501 DO ~SetGlobal("EM#SoDTalk","GLOBAL",2) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk1_1
  IF ~~ THEN REPLY @8502 DO ~SetGlobal("EM#SoDTalk","GLOBAL",2) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk1_2
  IF ~~ THEN REPLY @8503 DO ~SetGlobal("EM#SoDTalk","GLOBAL",2) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk1_3
END

IF ~~ THEN BEGIN em_sod_talk1_1
  SAY @8504
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk1_2
  SAY @8505
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk1_3
  SAY @8506
  IF ~~ THEN EXIT
END

// Talk 2, chapter 8: counting the army
IF ~Global("EM#SoDTalk","GLOBAL",3)
Global("SOD_fromimport","GLOBAL",1)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN em_sod_talk2
  SAY @8520
  IF ~~ THEN REPLY @8521 DO ~SetGlobal("EM#SoDTalk","GLOBAL",4) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk2_1
  IF ~~ THEN REPLY @8522 DO ~SetGlobal("EM#SoDTalk","GLOBAL",4) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk2_2
  IF ~~ THEN REPLY @8523 DO ~SetGlobal("EM#SoDTalk","GLOBAL",4) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk2_3
END

IF ~~ THEN BEGIN em_sod_talk2_1
  SAY @8524
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk2_2
  SAY @8525
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk2_3
  SAY @8526
  IF ~~ THEN EXIT
END

// Talk 3, chapter 9: scouting for an army
IF ~Global("EM#SoDTalk","GLOBAL",5)
Global("SOD_fromimport","GLOBAL",1)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN em_sod_talk3
  SAY @8540
  IF ~~ THEN REPLY @8541 DO ~SetGlobal("EM#SoDTalk","GLOBAL",6) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk3_1
  IF ~~ THEN REPLY @8542 DO ~SetGlobal("EM#SoDTalk","GLOBAL",6) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk3_2
  IF ~~ THEN REPLY @8543 DO ~SetGlobal("EM#SoDTalk","GLOBAL",6) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk3_3
END

IF ~~ THEN BEGIN em_sod_talk3_1
  SAY @8544
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk3_2
  SAY @8545
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk3_3
  SAY @8546
  IF ~~ THEN EXIT
END

// Talk 4, chapter 10: the Bhaal symbol on the bridge
IF ~Global("EM#SoDTalk","GLOBAL",7)
Global("SOD_fromimport","GLOBAL",1)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN em_sod_talk4
  SAY @8560
  IF ~~ THEN REPLY @8561 DO ~SetGlobal("EM#SoDTalk","GLOBAL",8) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk4_1
  IF ~~ THEN REPLY @8562 DO ~SetGlobal("EM#SoDTalk","GLOBAL",8) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk4_2
  IF ~~ THEN REPLY @8563 DO ~SetGlobal("EM#SoDTalk","GLOBAL",8) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk4_3
END

IF ~~ THEN BEGIN em_sod_talk4_1
  SAY @8564
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk4_2
  SAY @8565
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk4_3
  SAY @8566
  IF ~~ THEN EXIT
END

// Talk 5, chapter 11: after the war
IF ~Global("EM#SoDTalk","GLOBAL",9)
Global("SOD_fromimport","GLOBAL",1)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN em_sod_talk5
  SAY @8580
  IF ~~ THEN REPLY @8581 DO ~SetGlobal("EM#SoDTalk","GLOBAL",10) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk5_1
  IF ~~ THEN REPLY @8582 DO ~SetGlobal("EM#SoDTalk","GLOBAL",10) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk5_2
  IF ~~ THEN REPLY @8583 DO ~SetGlobal("EM#SoDTalk","GLOBAL",10) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk5_3
END

IF ~~ THEN BEGIN em_sod_talk5_1
  SAY @8584
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk5_2
  SAY @8585
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk5_3
  SAY @8586
  IF ~~ THEN EXIT
END

// Talk 6, chapter 12, after Avernus: people who trust too much
IF ~Global("EM#SoDTalk","GLOBAL",11)
Global("SOD_fromimport","GLOBAL",1)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN em_sod_talk6
  SAY @8600
  IF ~~ THEN REPLY @8601 DO ~SetGlobal("EM#SoDTalk","GLOBAL",12) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk6_1
  IF ~~ THEN REPLY @8602 DO ~SetGlobal("EM#SoDTalk","GLOBAL",12) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk6_2
  IF ~~ THEN REPLY @8603 DO ~SetGlobal("EM#SoDTalk","GLOBAL",12) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_talk6_3
END

IF ~~ THEN BEGIN em_sod_talk6_1
  SAY @8604
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk6_2
  SAY @8605
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_talk6_3
  SAY @8606
  IF ~~ THEN EXIT
END

END
