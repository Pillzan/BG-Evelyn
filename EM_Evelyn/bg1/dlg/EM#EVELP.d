// Evelyn Marlowe - post dialogue (BGDIALOG.2DA POST_DIALOG_FILE), used when
// the player dismisses her and talks to her afterwards.
//
// Compiled with EVALUATE_BUFFER: %em_wait_*% come from lib/config.tpa and
// %em_candlekeep_check% from lib/evelyn.tpa (every BG26xx area of the game).
//
// Globals:
//   EM#KickedOut  0 = in party (or never joined), 1 = dismissed and waiting
//
// Candlekeep closes behind the party after the prologue, so inside any BG26xx
// area she is never offered "wait here": only "stay with us" and "go back to
// Beregost" (the waiting point of lib/config.tpa). Elsewhere she may wait in
// place, or go back to Beregost.
BEGIN ~EM#EVELP~

IF ~Global("EM#KickedOut","GLOBAL",0)
%em_candlekeep_check%~ THEN BEGIN dismissed_in_candlekeep
  SAY @200
  IF ~~ THEN REPLY @201 GOTO stay_in_party
  IF ~~ THEN REPLY @203 GOTO go_back
END

IF ~Global("EM#KickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @200
  IF ~~ THEN REPLY @201 GOTO stay_in_party
  IF ~~ THEN REPLY @202 GOTO wait_here
  IF ~~ THEN REPLY @203 GOTO go_back
END

IF ~~ THEN BEGIN stay_in_party
  SAY @206
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @207
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN go_back
  SAY @208
  IF ~~ THEN DO ~MoveGlobal("%em_wait_area%",Myself,[%em_wait_x%.%em_wait_y%])
SetGlobal("EM#KickedOut","GLOBAL",1)~ EXIT
END

// Waiting (in Beregost or where the player left her): rejoin, if there is room.
IF ~Global("EM#KickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @209
  IF ~NumInPartyLT(6)~ THEN REPLY @210 GOTO rejoin
  IF ~NumInPartyGT(5)~ THEN REPLY @210 GOTO rejoin_full
  IF ~~ THEN REPLY @211 GOTO keep_waiting
END

IF ~~ THEN BEGIN rejoin
  SAY @214
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN rejoin_full
  SAY @213
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN keep_waiting
  SAY @212
  IF ~~ THEN EXIT
END
