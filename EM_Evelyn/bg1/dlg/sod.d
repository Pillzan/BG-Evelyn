// Siege of Dragonspear (v0.8.0): reunion and dismissal in EM#EVELP, Evelyn's
// post dialogue (BDDIALOG.2DA row) while she is out of the party in SoD.
// Compiled by lib/sod.tpa with EVALUATE_BUFFER after bg1/dlg/EM#EVELP.d has
// created EM#EVELP. Text in tra/english/sod.tra. Adapted from Elara's
// bg1/dlg/sod.d (ED_Elara), which found the SoD rules used here.
//
// The WEIGHTs put these states before the BG1 states of EM#EVELP, whose
// "go back to Beregost" choice cannot work once the party has left BG1.
// In SoD = CHAPTER above 7, or SOD_fromimport 1 (set by the BG1 to SoD
// transition, BDSODTRN), for SoD's own part of chapter 7.
//
// Globals:
//   EM#KickedOut  0 in the party, 1 dismissed and waiting (as in BG1)
//   EM#SoDMet     1 after the SoD reunion greeting (or if she was in the party
//                 when SoD reached Baldur's Gate, bg1/baf/sod_move.baf)
//   EM#SoDMoved   where she has been placed for SoD (bg1/baf/sod_move.baf)
//   EM#SoDFlirt   0 not yet, 1 march talk ready (bg1/baf/sod.baf), 2 the romance
//                 follow-up was seen (here or bg1/dlg/sod_flirt.d)
//   bd_joined     SoD's own LOCALS flag of a dismissed companion; set back to 0
//                 when she stays out of the party, as the vanilla SoD
//                 companions' dialogues do, so SoD's BDPARTY script lets her be.
//
// Rejoining after the reunion uses the BG1 state rejoin_offer (@209). From
// CHAPTER 13 (the arrest) em_sod_closed comes first and offers no rejoin.

APPEND ~EM#EVELP~

// After the arrest: she cannot follow.
IF WEIGHT #-12 ~GlobalGT("CHAPTER","GLOBAL",12)~ THEN BEGIN em_sod_closed
  SAY @8020
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)
SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

// The romance follow-up (v0.8.0, wave 2): after the kiss of talk 9
// (EM#FlirtEnd 1), or after she lost the race fair and square (the queue ending:
// EM#FlirtEnd 2, EM#Flirt above 0, and Elara's or Isolde's romance confirmed),
// her reunion opens with one more line and then goes on as the plain reunion.
// Both set EM#SoDFlirt 2, so a rejoined Evelyn does not also play the march
// talk (bg1/dlg/sod_flirt.d). The friendship tone is the plain reunion itself.
// WEIGHTs -11 and -10: after em_sod_closed (-12), before the plain reunion (-5).
IF WEIGHT #-11 ~Global("EM#KickedOut","GLOBAL",1)
Global("EM#SoDMet","GLOBAL",0)
Global("EM#FlirtEnd","GLOBAL",1)
Global("EM#SoDFlirt","GLOBAL",0)
GlobalLT("CHAPTER","GLOBAL",13)
OR(2)
  GlobalGT("CHAPTER","GLOBAL",7)
  Global("SOD_fromimport","GLOBAL",1)~ THEN BEGIN em_sod_reunion_kiss
  SAY @8100
  IF ~~ THEN DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_reunion
END

IF WEIGHT #-10 ~Global("EM#KickedOut","GLOBAL",1)
Global("EM#SoDMet","GLOBAL",0)
Global("EM#FlirtEnd","GLOBAL",2)
GlobalGT("EM#Flirt","GLOBAL",0)
OR(2)
  Global("ED#ElaraFlirtEnd","GLOBAL",1)
  Global("IS#FlirtEnd","GLOBAL",1)
Global("EM#SoDFlirt","GLOBAL",0)
GlobalLT("CHAPTER","GLOBAL",13)
OR(2)
  GlobalGT("CHAPTER","GLOBAL",7)
  Global("SOD_fromimport","GLOBAL",1)~ THEN BEGIN em_sod_reunion_queue
  SAY @8101
  IF ~~ THEN DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_reunion
END

// Dismissed in chapter 12 in an area that closes behind the party: Avernus and
// the descent (BD4400-BD4700) and, after Avernus, the undercroft and keep of
// Dragonspear Castle (BD4300, BD4100). Nothing would ever collect her there, so
// she refuses and stays in the party, as the vanilla companions refuse in
// BD4700. The list: Elara's DEVELOPMENT.md, "SoD areas that close behind the
// party".
IF WEIGHT #-9 ~Global("EM#KickedOut","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",11)
OR(7)
  AreaCheck("BD4100")
  AreaCheck("BD4300")
  AreaCheck("BD4400")
  AreaCheck("BD4500")
  AreaCheck("BD4600")
  AreaCheck("BD4601")
  AreaCheck("BD4700")~ THEN BEGIN em_sod_dismissed_closed
  SAY @8019
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

// Dismissed from chapter 8 on: as the vanilla SoD companions (BDGLINT,
// BDPARTY), she can go to the current camp of the march (bd_npc_camp_chapter
// 2 = BD1000, 3 = BD7100, 4 = BD3000), unless she is already in it; from 5 on
// (chapters 11-12) there is no camp. She can always stay where she is.
// EM#SoDMoved takes the camp's number either way, so the camp scripts
// (bg1/baf/sod_move.baf) only collect her from an earlier stage of the march.
IF WEIGHT #-8 ~Global("EM#KickedOut","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",7)~ THEN BEGIN em_sod_dismissed_march
  SAY @8010
  IF ~~ THEN REPLY @8011 GOTO em_sod_stay
  IF ~Global("bd_npc_camp_chapter","GLOBAL",2)
!AreaCheck("%em_sod_camp2_area%")~ THEN REPLY @8015 GOTO em_sod_go_to_camp2
  IF ~Global("bd_npc_camp_chapter","GLOBAL",3)
!AreaCheck("%em_sod_camp3_area%")~ THEN REPLY @8015 GOTO em_sod_go_to_camp3
  IF ~Global("bd_npc_camp_chapter","GLOBAL",4)
!AreaCheck("%em_sod_camp_area%")~ THEN REPLY @8015 GOTO em_sod_go_to_camp
  IF ~GlobalLT("bd_npc_camp_chapter","GLOBAL",2)~ THEN REPLY @8012 GOTO em_sod_wait_here
  IF ~Global("bd_npc_camp_chapter","GLOBAL",2)~ THEN REPLY @8012 DO ~SetGlobal("EM#SoDMoved","GLOBAL",2)~ GOTO em_sod_wait_here
  IF ~Global("bd_npc_camp_chapter","GLOBAL",3)~ THEN REPLY @8012 DO ~SetGlobal("EM#SoDMoved","GLOBAL",3)~ GOTO em_sod_wait_here
  IF ~GlobalGT("bd_npc_camp_chapter","GLOBAL",3)~ THEN REPLY @8012 DO ~SetGlobal("EM#SoDMoved","GLOBAL",4)~ GOTO em_sod_wait_here
END

// Dismissed in SoD's part of chapter 7, in the Ducal Palace: she stays.
IF WEIGHT #-7 ~Global("EM#KickedOut","GLOBAL",0)
Global("SOD_fromimport","GLOBAL",1)
AreaCheck("%em_sod_area%")~ THEN BEGIN em_sod_dismissed_at_palace
  SAY @8010
  IF ~~ THEN REPLY @8011 GOTO em_sod_stay
  IF ~~ THEN REPLY @8012 GOTO em_sod_wait_at_palace
END

// Dismissed elsewhere in SoD's chapter 7 (Korlasz's tomb, the city): she
// waits at the palace.
IF WEIGHT #-6 ~Global("EM#KickedOut","GLOBAL",0)
Global("SOD_fromimport","GLOBAL",1)~ THEN BEGIN em_sod_dismissed_city
  SAY @8010
  IF ~~ THEN REPLY @8011 GOTO em_sod_stay
  IF ~~ THEN REPLY @8013 GOTO em_sod_go_to_palace
END

// First talk in SoD after she was moved to a rejoin point.
IF WEIGHT #-5 ~Global("EM#KickedOut","GLOBAL",1)
Global("EM#SoDMet","GLOBAL",0)
OR(2)
  GlobalGT("CHAPTER","GLOBAL",7)
  Global("SOD_fromimport","GLOBAL",1)~ THEN BEGIN em_sod_reunion
  SAY @8000
  IF ~NumInPartyLT(6)~ THEN REPLY @8001 DO ~SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("EM#KickedOut","GLOBAL",0)
JoinParty()~ EXIT
  IF ~NumInPartyGT(5)~ THEN REPLY @8001 DO ~SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ GOTO em_sod_reunion_full
  IF ~~ THEN REPLY @8002 DO ~SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ GOTO em_sod_reunion_wait
END

// Party full: as the BG1 state rejoin_full (labels of another COMPILE cannot be named here).
IF ~~ THEN BEGIN em_sod_reunion_full
  SAY @213
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_reunion_wait
  SAY @8003
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_stay
  SAY @8018
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN em_sod_wait_here
  SAY @8017
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)
SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

IF ~~ THEN BEGIN em_sod_go_to_camp2
  SAY @8016
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)
SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("EM#SoDMoved","GLOBAL",2)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%em_sod_camp2_area%",Myself,[%em_sod_camp2_x%.%em_sod_camp2_y%])~ EXIT
END

IF ~~ THEN BEGIN em_sod_go_to_camp3
  SAY @8016
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)
SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("EM#SoDMoved","GLOBAL",3)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%em_sod_camp3_area%",Myself,[%em_sod_camp3_x%.%em_sod_camp3_y%])~ EXIT
END

IF ~~ THEN BEGIN em_sod_go_to_camp
  SAY @8016
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)
SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("EM#SoDMoved","GLOBAL",4)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%em_sod_camp_area%",Myself,[%em_sod_camp_x%.%em_sod_camp_y%])~ EXIT
END

IF ~~ THEN BEGIN em_sod_wait_at_palace
  SAY @8017
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)
SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("EM#SoDMoved","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

IF ~~ THEN BEGIN em_sod_go_to_palace
  SAY @8014
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)
SetGlobal("EM#SoDMet","GLOBAL",1)
SetGlobal("EM#SoDMoved","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%em_sod_area%",Myself,[%em_sod_x%.%em_sod_y%])~ EXIT
END

END
