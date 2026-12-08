// Evelyn's talks with the player, appended to EM#EVELJ (text: bg1_talks.tra).
//
// EM#Talk counts talks: even = waiting for the timer, odd = talk ready (talk n
// is 2n-1; 28 = all 14 done). Her override script (bg1/baf/EM#EVELY.baf) makes it
// odd and starts the dialogue; every opening reply below makes it even again and
// restarts EM#TalkTimer. Compiled with EVALUATE_BUFFER (%em_talk_delay% from
// lib/config.tpa).
//
//   talk  EM#Talk  gate        topic
//   1     1        any         why she left home; the nickname
//   2     3        any         her father's bow, the wager (flirt, light)
//   3     5        any         a song by the fire; the lullaby
//   4     7        any         a letter to her brothers (humour)
//   5     9        any         the campfire kiss joke (flirt)
//   6     11       CHAPTER 3+  fooled again; Gorion (no jokes)
//   7     13       CHAPTER 3+  letters home; Candlekeep (flirt)
//   8     15       CHAPTER 3+  night watch, Mielikki (flirt)
//   9     17       CHAPTER 3+  teaching the protagonist to track (flirt)
//   10    19       CHAPTER 3+  the quarrel after she trusted the wrong man (no jokes)
//   11    21       CHAPTER 5+  Baldur's Gate and the poor quarter
//   12    23       CHAPTER 5+  her fear after a hard fight (no jokes)
//   13    25       CHAPTER 5+  the protagonist's dreams
//   14    27       CHAPTER 5+  a near miss in combat; she says it plainly (flirt, no jokes)
//
// Flirt talks (2, 5, 7, 8, 9, 14): a flirt reply adds 1 to EM#Flirt (0-6) and a
// friendship reply sets EM#FlirtEnd 2. Both are offered only while EM#FlirtEnd is 0.
// They are open to every protagonist. The other talks never touch either global.
// (The labels talk_track* are talk 9; talk9* belong to the Chapter 7 talk in talk9.d.)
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
  SAY @480
  IF ~~ THEN REPLY @481 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk3_drink
  IF ~~ THEN REPLY @482 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk3_hunt
  IF ~~ THEN REPLY @483 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk3_miller
END

IF ~~ THEN BEGIN talk3_drink
  SAY @484
  IF ~~ THEN GOTO talk3_lullaby
END

IF ~~ THEN BEGIN talk3_hunt
  SAY @485
  IF ~~ THEN GOTO talk3_lullaby
END

IF ~~ THEN BEGIN talk3_miller
  SAY @486
  IF ~~ THEN GOTO talk3_lullaby
END

IF ~~ THEN BEGIN talk3_lullaby
  SAY @487
  IF ~~ THEN REPLY @488 GOTO talk3_hum
  IF ~~ THEN REPLY @489 GOTO talk3_finish
  IF ~~ THEN REPLY @490 GOTO talk3_home
END

IF ~~ THEN BEGIN talk3_hum
  SAY @491
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_finish
  SAY @492
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_home
  SAY @493
  IF ~~ THEN EXIT
END

// --- Talk 4 ---
IF ~Global("EM#Talk","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk4
  SAY @500
  IF ~~ THEN REPLY @501 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk4_legend
  IF ~~ THEN REPLY @502 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk4_goose
  IF ~~ THEN REPLY @503 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk4_busy
END

IF ~~ THEN BEGIN talk4_legend
  SAY @504 = @507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_goose
  SAY @505 = @507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_busy
  SAY @506 = @507
  IF ~~ THEN EXIT
END

// --- Talk 5 ---
IF ~Global("EM#Talk","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk5
  SAY @340
  IF ~~ THEN REPLY @341 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk5_ask
  IF ~~ THEN REPLY @342 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk5_joke
END

IF ~~ THEN BEGIN talk5_joke
  SAY @344
  IF ~~ THEN GOTO talk5_ask
END

IF ~~ THEN BEGIN talk5_ask
  SAY @343
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @345 DO ~IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk5_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @346 DO ~IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk5_tease
  IF ~~ THEN REPLY @347 GOTO talk5_horse
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @348 DO ~SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk5_friends
END

IF ~~ THEN BEGIN talk5_flirt
  SAY @349
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_tease
  SAY @350
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_horse
  SAY @351
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_friends
  SAY @352
  IF ~~ THEN EXIT
END

// --- Talk 6 ---
IF ~Global("EM#Talk","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk6
  SAY @360
  IF ~~ THEN REPLY @361 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk6_trust
  IF ~~ THEN REPLY @362 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk6_teach
  IF ~~ THEN REPLY @363 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk6_save
END

IF ~~ THEN BEGIN talk6_trust
  SAY @364
  IF ~~ THEN GOTO talk6_gorion
END

IF ~~ THEN BEGIN talk6_teach
  SAY @365
  IF ~~ THEN GOTO talk6_gorion
END

IF ~~ THEN BEGIN talk6_save
  SAY @366
  IF ~~ THEN GOTO talk6_gorion
END

IF ~~ THEN BEGIN talk6_gorion
  SAY @367
  IF ~~ THEN REPLY @368 GOTO talk6_miss
  IF ~~ THEN REPLY @369 GOTO talk6_silent
  IF ~~ THEN REPLY @370 GOTO talk6_why
END

IF ~~ THEN BEGIN talk6_miss
  SAY @371
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_silent
  SAY @372
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_why
  SAY @373
  IF ~~ THEN EXIT
END

// --- Talk 7 ---
IF ~Global("EM#Talk","GLOBAL",13) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk7
  SAY @380
  IF ~~ THEN REPLY @381 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk7_sky
  IF ~~ THEN REPLY @382 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk7_monks
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @383 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk7_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @384 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk7_friends
END

IF ~~ THEN BEGIN talk7_sky
  SAY @385
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_monks
  SAY @386
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_flirt
  SAY @387
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_friends
  SAY @388
  IF ~~ THEN EXIT
END

// --- Talk 8 ---
IF ~Global("EM#Talk","GLOBAL",15) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk8
  SAY @400
  IF ~~ THEN REPLY @401 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk8_answer
  IF ~~ THEN REPLY @402 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk8_lanterns
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @403 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk8_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @404 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk8_friends
END

IF ~~ THEN BEGIN talk8_answer
  SAY @405
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_lanterns
  SAY @406
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_flirt
  SAY @407
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_friends
  SAY @408
  IF ~~ THEN EXIT
END

// --- Talk 9 ---
IF ~Global("EM#Talk","GLOBAL",17) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk_track
  SAY @520
  IF ~~ THEN REPLY @521 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk_track_deer
  IF ~~ THEN REPLY @522 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk_track_walk
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @523 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk_track_flirt
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @524 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk_track_friends
END

IF ~~ THEN BEGIN talk_track_deer
  SAY @526 = @529
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk_track_walk
  SAY @527 = @529
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk_track_flirt
  SAY @528 = @529 = @530
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk_track_friends
  SAY @531 = @529
  IF ~~ THEN EXIT
END

// --- Talk 10 ---
IF ~Global("EM#Talk","GLOBAL",19) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",2)~ THEN BEGIN talk10
  SAY @540
  IF ~~ THEN REPLY @541 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk10_hard
  IF ~~ THEN REPLY @542 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk10_sorry
  IF ~~ THEN REPLY @543 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk10_alive
  IF ~~ THEN REPLY @544 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk10_space
END

IF ~~ THEN BEGIN talk10_hard
  SAY @545 = @549
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk10_sorry
  SAY @546 = @549
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk10_alive
  SAY @547 = @549
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk10_space
  SAY @548
  IF ~~ THEN EXIT
END

// --- Talk 11 ---
IF ~Global("EM#Talk","GLOBAL",21) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",4)~ THEN BEGIN talk11
  SAY @420 = @421
  IF ~~ THEN REPLY @422 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk11_cities
  IF ~~ THEN REPLY @423 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk11_help
  IF ~~ THEN REPLY @424 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk11_grow
END

IF ~~ THEN BEGIN talk11_cities
  SAY @425
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk11_help
  SAY @426
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk11_grow
  SAY @427
  IF ~~ THEN EXIT
END

// --- Talk 12 ---
IF ~Global("EM#Talk","GLOBAL",23) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",4)~ THEN BEGIN talk12
  SAY @440 = @441
  IF ~~ THEN REPLY @442 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk12_together
  IF ~~ THEN REPLY @443 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk12_worth
  IF ~~ THEN REPLY @444 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk12_listen
END

IF ~~ THEN BEGIN talk12_together
  SAY @445
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk12_worth
  SAY @446
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk12_listen
  SAY @447
  IF ~~ THEN EXIT
END

// --- Talk 13 ---
IF ~Global("EM#Talk","GLOBAL",25) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",4)~ THEN BEGIN talk13
  SAY @560
  IF ~~ THEN REPLY @562 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk13_dark
  IF ~~ THEN REPLY @563 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk13_old
  IF ~~ THEN REPLY @564 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk13_food
END

IF ~~ THEN BEGIN talk13_dark
  SAY @565 = @568
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk13_old
  SAY @566 = @568
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk13_food
  SAY @567 = @568
  IF ~~ THEN EXIT
END

// --- Talk 14 ---
// The shared opener (@580) leads to one of three second lines, chosen by EM#FlirtEnd (0, 1, 2:
// mutually exclusive). Before the Chapter 7 talk she only hints, so that talk stays the real
// confession; after the kiss, or in friendship, she says what she would say to that person.
IF ~Global("EM#Talk","GLOBAL",27) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",4)~ THEN BEGIN talk14
  SAY @580
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN GOTO talk14_hint
  IF ~Global("EM#FlirtEnd","GLOBAL",1)~ THEN GOTO talk14_kissed
  IF ~Global("EM#FlirtEnd","GLOBAL",2)~ THEN GOTO talk14_friend
END

IF ~~ THEN BEGIN talk14_hint
  SAY @581
  IF ~~ THEN REPLY @582 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk14_here
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @583 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk14_flirt
  IF ~~ THEN REPLY @584 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk14_careful
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @585 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk14_friends
END

IF ~~ THEN BEGIN talk14_kissed
  SAY @590
  IF ~~ THEN REPLY @582 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk14_here
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @583 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk14_flirt
  IF ~~ THEN REPLY @584 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk14_careful
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @585 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk14_friends
END

IF ~~ THEN BEGIN talk14_friend
  SAY @591
  IF ~~ THEN REPLY @582 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk14_here
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @583 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) IncrementGlobal("EM#Flirt","GLOBAL",1)~ GOTO talk14_flirt
  IF ~~ THEN REPLY @584 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO talk14_careful
  IF ~Global("EM#FlirtEnd","GLOBAL",0)~ THEN REPLY @585 DO ~IncrementGlobal("EM#Talk","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%) SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk14_friends
END

IF ~~ THEN BEGIN talk14_here
  SAY @586
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk14_flirt
  SAY @587
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk14_careful
  SAY @588
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk14_friends
  SAY @589
  IF ~~ THEN EXIT
END

END
