// Evelyn's nine small world dialogues (five of the first visit, four of late places: catacombs, the maze, Ulgoth's Beard, Balduran's Isle), appended to EM#EVELJ (text: bg1_world.tra
// @1300-@1349). Started by bg1/baf/world.baf: a raise block sets EM#WD<Name> to 1
// on the first visit of the place, a start block runs StartDialogueNoSet(Player1)
// once it is safe to talk. Every way through a dialogue sets EM#WD<Name> to 2 on
// the first transition (so it never plays twice, even if the player closes the
// window) and restarts EM#WTimer (em_w_gap2 seconds) so no one-liner follows at once.
//
//   EM#WDNashkel, EM#WDCloakwood, EM#WDBaldur, EM#WDCandle, EM#WDDurlag
//   EM#WDCatacomb, EM#WDMaze, EM#WDUlgoth, EM#WDIsle (each state and its start block repeat the area, so they open nowhere else)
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

// --- Candlekeep catacombs: she will not trust a friendly face ---
IF ~Global("EM#WDCatacomb","GLOBAL",1) AreaCheck("%em_ar%2619") GlobalGT("CHAPTER","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_catacomb
  SAY @1350 = @1351
  IF ~~ THEN REPLY @1352 DO ~SetGlobal("EM#WDCatacomb","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_catacomb_1
  IF ~~ THEN REPLY @1353 DO ~SetGlobal("EM#WDCatacomb","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_catacomb_2
  IF ~~ THEN REPLY @1354 DO ~SetGlobal("EM#WDCatacomb","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_catacomb_3
END

IF ~~ THEN BEGIN wd_catacomb_1
  SAY @1355
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_catacomb_2
  SAY @1356
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_catacomb_3
  SAY @1357
  IF ~~ THEN EXIT
END

// --- The maze under Baldur's Gate: the end is close ---
IF ~Global("EM#WDMaze","GLOBAL",1) AreaCheck("%em_ar%0123") GlobalGT("CHAPTER","GLOBAL",6) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_maze
  SAY @1360 = @1361
  IF ~~ THEN REPLY @1362 DO ~SetGlobal("EM#WDMaze","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_maze_1
  IF ~~ THEN REPLY @1363 DO ~SetGlobal("EM#WDMaze","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_maze_2
  IF ~~ THEN REPLY @1364 DO ~SetGlobal("EM#WDMaze","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_maze_3
END

IF ~~ THEN BEGIN wd_maze_1
  SAY @1365
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_maze_2
  SAY @1366
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_maze_3
  SAY @1367
  IF ~~ THEN EXIT
END

// --- Ulgoth's Beard: the sea ---
IF ~Global("EM#WDUlgoth","GLOBAL",1) AreaCheck("%em_ar%1000") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_ulgoth
  SAY @1370 = @1371
  IF ~~ THEN REPLY @1372 DO ~SetGlobal("EM#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_ulgoth_1
  IF ~~ THEN REPLY @1373 DO ~SetGlobal("EM#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_ulgoth_2
  IF ~~ THEN REPLY @1374 DO ~SetGlobal("EM#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_ulgoth_3
END

IF ~~ THEN BEGIN wd_ulgoth_1
  SAY @1375
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_ulgoth_2
  SAY @1376
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_ulgoth_3
  SAY @1377
  IF ~~ THEN EXIT
END

// --- Balduran's Isle: wolves that are people ---
IF ~Global("EM#WDIsle","GLOBAL",1) AreaCheck("%em_ar%2000") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_isle
  SAY @1380 = @1381
  IF ~~ THEN REPLY @1382 DO ~SetGlobal("EM#WDIsle","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_isle_1
  IF ~~ THEN REPLY @1383 DO ~SetGlobal("EM#WDIsle","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_isle_2
  IF ~~ THEN REPLY @1384 DO ~SetGlobal("EM#WDIsle","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_isle_3
END

IF ~~ THEN BEGIN wd_isle_1
  SAY @1385
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_isle_2
  SAY @1386
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_isle_3
  SAY @1387
  IF ~~ THEN EXIT
END

END
