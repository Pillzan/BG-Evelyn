// Evelyn's five small world dialogues, appended to EM#EVELJ (text: bg1_world.tra
// @1300-@1349). Started by bg1/baf/world.baf: a raise block sets EM#WD<Name> to 1
// on the first visit of the place, a start block runs StartDialogueNoSet(Player1)
// once it is safe to talk. Every way through a dialogue sets EM#WD<Name> to 2 on
// the first transition (so it never plays twice, even if the player closes the
// window) and restarts EM#WTimer (em_w_gap2 seconds) so no one-liner follows at once.
//
//   EM#WDNashkel, EM#WDCloakwood, EM#WDBaldur, EM#WDCandle, EM#WDDurlag
//   0 not yet, 1 ready, 2 done
//
// Each start state carries the BG1 gates (CHAPTER below 8, SOD_fromimport 0): a
// player who clicks her uses this file directly. These dialogues never touch
// EM#Talk, EM#Flirt or EM#FlirtEnd. Compiled with EVALUATE_BUFFER.

APPEND ~EM#EVELJ~

// --- Nashkel: worried miners ---
IF ~Global("EM#WDNashkel","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_nashkel
  SAY @1300 = @1301
  IF ~~ THEN REPLY @1302 DO ~SetGlobal("EM#WDNashkel","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_nashkel_yes
  IF ~~ THEN REPLY @1303 DO ~SetGlobal("EM#WDNashkel","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_nashkel_no
END

IF ~~ THEN BEGIN wd_nashkel_yes
  SAY @1304
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_nashkel_no
  SAY @1305
  IF ~~ THEN EXIT
END

// --- Cloakwood: her element, with a flirt option ---
IF ~Global("EM#WDCloakwood","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_cloak
  SAY @1310 = @1311
  IF ~!Global("EM#FlirtEnd","GLOBAL",2)~ THEN REPLY @1312 DO ~SetGlobal("EM#WDCloakwood","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_cloak_flirt
  IF ~~ THEN REPLY @1313 DO ~SetGlobal("EM#WDCloakwood","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_cloak_plain
END

IF ~~ THEN BEGIN wd_cloak_flirt
  SAY @1314
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_cloak_plain
  SAY @1315
  IF ~~ THEN EXIT
END

// --- Baldur's Gate: overwhelmed and delighted ---
IF ~Global("EM#WDBaldur","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_baldur
  SAY @1320 = @1321
  IF ~~ THEN REPLY @1322 DO ~SetGlobal("EM#WDBaldur","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_baldur_close
  IF ~~ THEN REPLY @1323 DO ~SetGlobal("EM#WDBaldur","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_baldur_just
END

IF ~~ THEN BEGIN wd_baldur_close
  SAY @1324
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_baldur_just
  SAY @1325
  IF ~~ THEN EXIT
END

// --- Candlekeep, Chapter 6 return: quiet, no reply ---
IF ~Global("EM#WDCandle","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_candle
  SAY @1330 = @1331
  IF ~~ THEN DO ~SetGlobal("EM#WDCandle","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ EXIT
END

// --- Durlag's Tower: dread, with a nervous joke ---
IF ~Global("EM#WDDurlag","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_durlag
  SAY @1340 = @1341
  IF ~~ THEN REPLY @1342 DO ~SetGlobal("EM#WDDurlag","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_durlag_first
  IF ~~ THEN REPLY @1343 DO ~SetGlobal("EM#WDDurlag","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_durlag_skip
END

IF ~~ THEN BEGIN wd_durlag_first
  SAY @1344
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_durlag_skip
  SAY @1345
  IF ~~ THEN EXIT
END

END
