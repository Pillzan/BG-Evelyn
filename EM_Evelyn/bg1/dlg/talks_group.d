// Evelyn's three talks about the group, appended to EM#EVELJ (text: bg1_group.tra).
//
// Independent once-globals, each 0 not ready, 1 ready, 2 done:
//   EM#TalkE  about Elara   (Elara in the party, EM#BElara above 1)
//   EM#TalkI  about Isolde  (Isolde in the party, EM#BIsolde above 1)
//   EM#TalkG  the group     (both in the party, both bonds, CHAPTER above 4)
// Her script (bg1/baf/EM#EVELY.baf) raises one only when her ordinary talks wait
// (EM#Talk at its cap) and starts it when its subject is in the party. Every opening
// reply sets the once-global to 2 and restarts EM#TalkTimer; none writes EM#Talk,
// EM#Flirt or EM#FlirtEnd. Each start state also names its subject, so a talk
// left ready after the subject went never starts without her. Compiled with
// EVALUATE_BUFFER (%em_talk_delay% from lib/config.tpa).

APPEND ~EM#EVELJ~
// --- Talk E: Elara ---
IF ~Global("EM#TalkE","GLOBAL",1) InParty("ED#ELARA") GlobalGT("EM#BElara","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN group_E
  SAY @3000
  IF ~~ THEN REPLY @3001 DO ~SetGlobal("EM#TalkE","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_E_1
  IF ~~ THEN REPLY @3002 DO ~SetGlobal("EM#TalkE","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_E_2
  IF ~~ THEN REPLY @3003 DO ~SetGlobal("EM#TalkE","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_E_3
END

IF ~~ THEN BEGIN group_E_1
  SAY @3004
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN group_E_2
  SAY @3005
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN group_E_3
  SAY @3006
  IF ~~ THEN EXIT
END

// --- Talk I: Isolde ---
IF ~Global("EM#TalkI","GLOBAL",1) InParty("IS#ISOL") GlobalGT("EM#BIsolde","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN group_I
  SAY @3010
  IF ~~ THEN REPLY @3011 DO ~SetGlobal("EM#TalkI","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_I_1
  IF ~~ THEN REPLY @3012 DO ~SetGlobal("EM#TalkI","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_I_2
  IF ~~ THEN REPLY @3013 DO ~SetGlobal("EM#TalkI","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_I_3
END

IF ~~ THEN BEGIN group_I_1
  SAY @3014
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN group_I_2
  SAY @3015
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN group_I_3
  SAY @3016
  IF ~~ THEN EXIT
END

// --- Talk G: the group ---
IF ~Global("EM#TalkG","GLOBAL",1) InParty("ED#ELARA") InParty("IS#ISOL") GlobalGT("EM#BElara","GLOBAL",1) GlobalGT("EM#BIsolde","GLOBAL",1) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN group_G
  SAY @3020
  IF ~~ THEN REPLY @3021 DO ~SetGlobal("EM#TalkG","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_G_1
  IF ~~ THEN REPLY @3022 DO ~SetGlobal("EM#TalkG","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_G_2
  IF ~~ THEN REPLY @3023 DO ~SetGlobal("EM#TalkG","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO group_G_3
END

IF ~~ THEN BEGIN group_G_1
  SAY @3024
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN group_G_2
  SAY @3025
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN group_G_3
  SAY @3026
  IF ~~ THEN EXIT
END
END
