// Siege of Dragonspear (v0.8.0, wave 2): the follow-up to talk 9 for an Evelyn
// who is in the party. One talk on the march, started by bg1/baf/sod.baf
// (chapters 8-12: EM#SoDFlirt 0 -> 1 after a delay, then the talk sets 2). Appended to her join file
// EM#EVELJ (also her SoD join file, lib/sod.tpa). The reunion lines in
// bg1/dlg/sod.d set EM#SoDFlirt too, so the player sees at most one of the two.
// Text in tra/english/sod.tra (@8110-@8124).
//
// Three tones, from talk 9 (bg1/dlg/talk9.d):
//   kiss        EM#FlirtEnd 1
//   queue       EM#FlirtEnd 2, EM#Flirt above 0, and ED#ElaraFlirtEnd or
//               IS#FlirtEnd 1 (she lost the race fair and square)
//   friendship  everything else, also when talk 9 never played (EM#FlirtEnd 0)
// The five start states exclude each other. No WEIGHT is needed: the other
// states of EM#EVELJ need CHAPTER below 8 and SOD_fromimport 0.

APPEND ~EM#EVELJ~

IF ~Global("EM#SoDFlirt","GLOBAL",1)
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
Global("EM#FlirtEnd","GLOBAL",1)~ THEN BEGIN em_sod_flirt_kiss
  SAY @8110
  IF ~~ THEN REPLY @8111 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_kiss_yes
  IF ~~ THEN REPLY @8112 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_kiss_later
END

IF ~~ THEN BEGIN em_sod_flirt_kiss_yes
  SAY @8113
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_flirt_kiss_later
  SAY @8114
  IF ~~ THEN EXIT
END

IF ~Global("EM#SoDFlirt","GLOBAL",1)
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
Global("EM#FlirtEnd","GLOBAL",2)
GlobalGT("EM#Flirt","GLOBAL",0)
OR(2)
  Global("ED#ElaraFlirtEnd","GLOBAL",1)
  Global("IS#FlirtEnd","GLOBAL",1)~ THEN BEGIN em_sod_flirt_queue
  SAY @8115
  IF ~~ THEN REPLY @8116 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_queue_best
  IF ~~ THEN REPLY @8117 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_queue_sulk
END

IF ~~ THEN BEGIN em_sod_flirt_queue_best
  SAY @8118
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_flirt_queue_sulk
  SAY @8119
  IF ~~ THEN EXIT
END

// Friendship: three start states with the same text, for the three ways of
// not being the kiss or the queue (a trigger cannot negate an OR):
// talk 9 never ended the track, a friendship with no flirt, or a declined kiss
// with neither partner's romance confirmed.
IF ~Global("EM#SoDFlirt","GLOBAL",1)
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
Global("EM#FlirtEnd","GLOBAL",0)~ THEN BEGIN em_sod_flirt_friend
  SAY @8120
  IF ~~ THEN REPLY @8121 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_friend_letter
  IF ~~ THEN REPLY @8122 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_friend_steps
END

IF ~Global("EM#SoDFlirt","GLOBAL",1)
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
Global("EM#FlirtEnd","GLOBAL",2)
!GlobalGT("EM#Flirt","GLOBAL",0)~ THEN BEGIN em_sod_flirt_friend2
  SAY @8120
  IF ~~ THEN REPLY @8121 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_friend_letter
  IF ~~ THEN REPLY @8122 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_friend_steps
END

IF ~Global("EM#SoDFlirt","GLOBAL",1)
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
Global("EM#FlirtEnd","GLOBAL",2)
GlobalGT("EM#Flirt","GLOBAL",0)
!Global("ED#ElaraFlirtEnd","GLOBAL",1)
!Global("IS#FlirtEnd","GLOBAL",1)~ THEN BEGIN em_sod_flirt_friend3
  SAY @8120
  IF ~~ THEN REPLY @8121 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_friend_letter
  IF ~~ THEN REPLY @8122 DO ~SetGlobal("EM#SoDFlirt","GLOBAL",2)~ GOTO em_sod_flirt_friend_steps
END

IF ~~ THEN BEGIN em_sod_flirt_friend_letter
  SAY @8123
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_flirt_friend_steps
  SAY @8124
  IF ~~ THEN EXIT
END

END
