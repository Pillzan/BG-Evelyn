// Evelyn's talks with the player, appended to EM#EVELJ (text: bg1_talks.tra).
//
// EM#Talk counts talks: even = waiting for the timer, odd = talk ready (talk n
// is 2n-1). Her override script (bg1/baf/EM#EVELY.baf) makes it odd and starts
// the dialogue; every opening reply below makes it even again and restarts
// EM#TalkTimer. Compiled with EVALUATE_BUFFER (%em_talk_delay% from lib/config.tpa).
//
//   talk  EM#Talk  gate        topic
//   1     1        any         why she left home; the nickname
//   2     3        any         her father's bow, the wager (flirt, light)
//   3     5        any         the campfire kiss joke (flirt)
//   4     7        CHAPTER 3+  fooled again; Gorion (no jokes)
//   5     9        CHAPTER 3+  letters home; Candlekeep (flirt)
//   6     11       CHAPTER 3+  night watch, Mielikki (flirt)
//   7     13       CHAPTER 5+  Baldur's Gate and the poor quarter
//   8     15       CHAPTER 5+  her fear after a hard fight (no jokes)
//
// Flirt talks (2, 3, 5, 6): a flirt reply adds 1 to EM#Flirt (0-4) and a friendship
// reply sets EM#FlirtEnd 2. Both are offered only while EM#FlirtEnd is 0. They are
// open to every protagonist. The other talks never touch either global.
//
// Each start state carries the gates of the script blocks (CHAPTER below 8,
// SOD_fromimport 0): a player who clicks her uses this file directly, so a talk
// left ready (odd) at the end of BG1 would otherwise play in SoD. Talks unfinished
// at the end of BG1 simply stop.

APPEND ~EM#EVELJ~
// --- Talk 1 ---
IF ~Global("EM#Talk","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk1
  SAY @300
  IF ~~ THEN REPLY @301 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk1_home
  IF ~~ THEN REPLY @302 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk1_trees
  IF ~~ THEN REPLY @303 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk1_family
END

IF ~~ THEN BEGIN talk1_home
  SAY @304 = @307
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk1_trees
  SAY @305 = @307
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk1_family
  SAY @306 = @307
  IF ~~ THEN EXIT
END

// --- Talk 2 ---
IF ~Global("EM#Talk","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk2
  SAY @320
  IF ~~ THEN REPLY @321 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk2_bet
  IF ~~ THEN REPLY @322 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk2_old
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @323 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk2_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @324 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk2_friends
END

IF ~~ THEN BEGIN talk2_bet
  SAY @326 = @329
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk2_old
  SAY @327 = @329
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk2_flirt
  SAY @328 = @329 = @330
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk2_friends
  SAY @331 = @329
  IF ~~ THEN EXIT
END

// --- Talk 3 ---
IF ~Global("EM#Talk","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk3
  SAY @340
  IF ~~ THEN REPLY @341 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk3_ask
  IF ~~ THEN REPLY @342 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk3_joke
END

IF ~~ THEN BEGIN talk3_joke
  SAY @344
  IF ~~ THEN GOTO talk3_ask
END

IF ~~ THEN BEGIN talk3_ask
  SAY @343
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @345 DO ~IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk3_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @346 DO ~IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk3_tease
  IF ~~ THEN REPLY @347 GOTO talk3_horse
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @348 DO ~SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk3_friends
END

IF ~~ THEN BEGIN talk3_flirt
  SAY @349
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_tease
  SAY @350
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_horse
  SAY @351
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_friends
  SAY @352
  IF ~~ THEN EXIT
END

// --- Talk 4 ---
IF ~Global("EM#Talk","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk4
  SAY @360
  IF ~~ THEN REPLY @361 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk4_trust
  IF ~~ THEN REPLY @362 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk4_teach
  IF ~~ THEN REPLY @363 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk4_save
END

IF ~~ THEN BEGIN talk4_trust
  SAY @364
  IF ~~ THEN GOTO talk4_gorion
END

IF ~~ THEN BEGIN talk4_teach
  SAY @365
  IF ~~ THEN GOTO talk4_gorion
END

IF ~~ THEN BEGIN talk4_save
  SAY @366
  IF ~~ THEN GOTO talk4_gorion
END

IF ~~ THEN BEGIN talk4_gorion
  SAY @367
  IF ~~ THEN REPLY @368 GOTO talk4_miss
  IF ~~ THEN REPLY @369 GOTO talk4_silent
  IF ~~ THEN REPLY @370 GOTO talk4_why
END

IF ~~ THEN BEGIN talk4_miss
  SAY @371
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_silent
  SAY @372
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_why
  SAY @373
  IF ~~ THEN EXIT
END

// --- Talk 5 ---
IF ~Global("EM#Talk","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk5
  SAY @380
  IF ~~ THEN REPLY @381 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk5_sky
  IF ~~ THEN REPLY @382 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk5_monks
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @383 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk5_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @384 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk5_friends
END

IF ~~ THEN BEGIN talk5_sky
  SAY @385
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_monks
  SAY @386
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_flirt
  SAY @387
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_friends
  SAY @388
  IF ~~ THEN EXIT
END

// --- Talk 6 ---
IF ~Global("EM#Talk","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk6
  SAY @400
  IF ~~ THEN REPLY @401 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk6_answer
  IF ~~ THEN REPLY @402 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk6_lanterns
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @403 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk6_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @404 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk6_friends
END

IF ~~ THEN BEGIN talk6_answer
  SAY @405
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_lanterns
  SAY @406
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_flirt
  SAY @407
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_friends
  SAY @408
  IF ~~ THEN EXIT
END

// --- Talk 7 ---
IF ~Global("EM#Talk","GLOBAL",13) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",4)~ THEN BEGIN talk7
  SAY @420 = @421
  IF ~~ THEN REPLY @422 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk7_cities
  IF ~~ THEN REPLY @423 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk7_help
  IF ~~ THEN REPLY @424 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk7_grow
END

IF ~~ THEN BEGIN talk7_cities
  SAY @425
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_help
  SAY @426
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_grow
  SAY @427
  IF ~~ THEN EXIT
END

// --- Talk 8 ---
IF ~Global("EM#Talk","GLOBAL",15) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",4)~ THEN BEGIN talk8
  SAY @440 = @441
  IF ~~ THEN REPLY @442 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk8_together
  IF ~~ THEN REPLY @443 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk8_worth
  IF ~~ THEN REPLY @444 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk8_listen
END

IF ~~ THEN BEGIN talk8_together
  SAY @445
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_worth
  SAY @446
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_listen
  SAY @447
  IF ~~ THEN EXIT
END

END
