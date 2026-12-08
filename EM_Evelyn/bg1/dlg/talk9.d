// The Chapter 7 talk (talk9.d): Evelyn's answer to the Bhaal reveal, Chapter 7. Appended to EM#EVELJ
// (compiled after talks.d; text: bg1_talks.tra @450-). Started by
// bg1/baf/EM#EVELY.baf (EM#Talk9 1).
//
// She cares about the person, not the blood. The WEIGHT puts this state before
// the ordinary talks: with the Chapter 7 talk and one of talks 11 to 14 ready together,
// the Chapter 7 talk plays (her start block in the script also waits for Elara's and
// Isolde's talk 9).
//
// Three endings, all words (and one kiss):
//   kiss        EM#Flirt 3 or more, EM#FlirtEnd 0, neither ED#ElaraFlirtEnd nor
//               IS#FlirtEnd is 1, and the player accepts: EM#FlirtEnd 1
//   queue       EM#Flirt 1 or more, EM#FlirtEnd 0, and ED#ElaraFlirtEnd or
//               IS#FlirtEnd is 1: a warm joke that she lost the race fair and
//               square. It names Elara (ED#ElaraFlirtEnd 1) or else Isolde, and
//               nothing else about them. EM#FlirtEnd 2
//   friendship  everything else, or the player declines the kiss: EM#FlirtEnd 2
//               if it was 0
// The transitions of talk9_choose and talk9_queue exclude each other. Globals of
// an absent mod are unset and read 0, so they never block.
//
// Each opening reply also restarts EM#TalkTimer (%em_talk9_delay% s): the ordinary
// talks and the optional 18+ scene 2 (component 1) wait that long after her answer
// instead of following it in the same breath. Compiled with EVALUATE_BUFFER.

APPEND ~EM#EVELJ~

IF WEIGHT #-1 ~Global("EM#Talk9","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk9
  SAY @450 = @451
  IF ~~ THEN REPLY @452 DO ~SetGlobal("EM#Talk9","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk9_delay%)~ GOTO talk9_afraid
  IF ~~ THEN REPLY @453 DO ~SetGlobal("EM#Talk9","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk9_delay%)~ GOTO talk9_leave
  IF ~~ THEN REPLY @454 DO ~SetGlobal("EM#Talk9","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk9_delay%)~ GOTO talk9_matter
END

IF ~~ THEN BEGIN talk9_afraid
  SAY @455
  IF ~~ THEN GOTO talk9_choose
END

IF ~~ THEN BEGIN talk9_leave
  SAY @456
  IF ~~ THEN GOTO talk9_choose
END

IF ~~ THEN BEGIN talk9_matter
  SAY @457
  IF ~~ THEN GOTO talk9_choose
END

// Her answer, then the ending that fits. The Infinity Engine does not promise
// that the first true non-reply transition wins (it tends to take the last), so
// the conditions are mutually exclusive: for every combination of the globals
// exactly one transition is true (tools/tests/talks_check.py walks them all).
IF ~~ THEN BEGIN talk9_choose
  SAY @458
  IF ~GlobalGT("EM#Flirt","GLOBAL",2) Global("EM#FlirtEnd","GLOBAL",0) !Global("ED#ElaraFlirtEnd","GLOBAL",1) !Global("IS#FlirtEnd","GLOBAL",1)~ THEN GOTO talk9_peak
  IF ~GlobalGT("EM#Flirt","GLOBAL",0) Global("EM#FlirtEnd","GLOBAL",0) OR(2) Global("ED#ElaraFlirtEnd","GLOBAL",1) Global("IS#FlirtEnd","GLOBAL",1)~ THEN DO ~SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk9_queue
  // friendship, EM#FlirtEnd 0: no flirt at all, or too little of it, and nobody ahead of her
  IF ~Global("EM#FlirtEnd","GLOBAL",0) !GlobalGT("EM#Flirt","GLOBAL",0)~ THEN DO ~SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk9_friend
  IF ~Global("EM#FlirtEnd","GLOBAL",0) GlobalGT("EM#Flirt","GLOBAL",0) !GlobalGT("EM#Flirt","GLOBAL",2) !Global("ED#ElaraFlirtEnd","GLOBAL",1) !Global("IS#FlirtEnd","GLOBAL",1)~ THEN DO ~SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk9_friend
  // friendship, EM#FlirtEnd already decided (1 or 2): leave it alone
  IF ~!Global("EM#FlirtEnd","GLOBAL",0)~ THEN GOTO talk9_friend
END

// Friendship: warm, no pressure.
IF ~~ THEN BEGIN talk9_friend
  SAY @459
  IF ~~ THEN EXIT
END

// Kiss: she asks, the player may decline without any guilt.
IF ~~ THEN BEGIN talk9_peak
  SAY @460 = @461
  IF ~~ THEN REPLY @462 DO ~SetGlobal("EM#FlirtEnd","GLOBAL",1)~ GOTO talk9_kiss
  IF ~~ THEN REPLY @463 DO ~SetGlobal("EM#FlirtEnd","GLOBAL",2)~ GOTO talk9_decline
END

IF ~~ THEN BEGIN talk9_kiss
  SAY @464 = @465
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk9_decline
  SAY @466 = @467
  IF ~~ THEN EXIT
END

// Queue: lost fair and square, still a friend.
IF ~~ THEN BEGIN talk9_queue
  SAY @468
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN GOTO talk9_queue_elara
  IF ~!Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN GOTO talk9_queue_isolde
END

IF ~~ THEN BEGIN talk9_queue_elara
  SAY @469 = @471
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk9_queue_isolde
  SAY @470 = @471
  IF ~~ THEN EXIT
END

END
