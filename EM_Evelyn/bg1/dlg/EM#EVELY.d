// Evelyn Marlowe - first meeting and recruitment.
//
// EM#EVELY : pre-recruitment dialogue (CRE dialog file), the meeting with
//            Pell (section 1 of docs/dialogues.md)
// EM#EVELJ : joined dialogue (empty here; later talks are appended to it)
//
// Compiled with EVALUATE_BUFFER after EM#PELL.d (the scene chains into Pell's
// lines). The post dialogue EM#EVELP is in EM#EVELP.d.
//
// Globals:
//   EM#Met        0 = scene not played, 1 = played (she is still in Beregost)
//   EM#Pell       0 = none, 1 = the player helped (haggled), 2 = watched or stayed out
//   EM#KickedOut  0 = in party (or never joined), 1 = dismissed and waiting
//
// The scene opens with Evelyn, the dialogue owner; Pell's line follows. Every
// way through the trader moment reaches "would you happen to be one" and the
// join offer. Joining is offered only while the party has room (NumInPartyLT(6));
// with a full party she declines kindly and stays, and can be recruited later.
BEGIN ~EM#EVELY~

// ---------------------------------------------------------------------------
// The meeting
// ---------------------------------------------------------------------------
CHAIN IF ~Global("EM#Met","GLOBAL",0)~ THEN EM#EVELY first_meeting
  @120
  == EM#PELL @121
  == EM#EVELY @122
END
  ++ @123 DO ~SetGlobal("EM#Pell","GLOBAL",1) SetGlobal("EM#Met","GLOBAL",1)~ EXTERN EM#PELL trader_helped
  ++ @124 DO ~SetGlobal("EM#Pell","GLOBAL",2) SetGlobal("EM#Met","GLOBAL",1)~ GOTO trader_watched
  ++ @125 DO ~SetGlobal("EM#Pell","GLOBAL",2) SetGlobal("EM#Met","GLOBAL",1)~ GOTO trader_watched

// The player steps in: Pell backs down.
CHAIN EM#PELL trader_helped
  @126
  == EM#EVELY @127
  == EM#PELL @128
  == EM#EVELY @129
END EM#EVELY intro

// The player stays out of it.
CHAIN EM#EVELY trader_watched
  @130
END EM#EVELY intro

APPEND EM#EVELY

IF ~~ THEN BEGIN intro
  SAY @131
  IF ~~ THEN REPLY @132 GOTO shoot
  IF ~~ THEN REPLY @133 GOTO trouble
  IF ~~ THEN REPLY @134 GOTO not_looking
END

IF ~~ THEN BEGIN shoot
  SAY @135
  IF ~~ THEN GOTO join_offer
END

IF ~~ THEN BEGIN trouble
  SAY @136
  IF ~~ THEN GOTO join_offer
END

// "Not looking for anyone": she stays where she is, until Chapter 7.
IF ~~ THEN BEGIN not_looking
  SAY @137
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// Join offer
// ---------------------------------------------------------------------------
IF ~~ THEN BEGIN join_offer
  SAY @138
  IF ~NumInPartyLT(6)~ THEN REPLY @139 GOTO accept
  IF ~NumInPartyGT(5)~ THEN REPLY @139 GOTO party_full
  IF ~~ THEN REPLY @140 GOTO not_yet
END

IF ~~ THEN BEGIN accept
  SAY @141
  IF ~~ THEN DO ~SetGlobal("EM#KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN party_full
  SAY @142
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN not_yet
  SAY @143
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// Back again before Chapter 8: the offer once more (never joined, still in Beregost)
// ---------------------------------------------------------------------------
IF ~Global("EM#Met","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8)~ THEN BEGIN meet_again
  SAY @144
  IF ~NumInPartyLT(6)~ THEN REPLY @145 GOTO accept
  IF ~NumInPartyGT(5)~ THEN REPLY @145 GOTO party_full
  IF ~~ THEN REPLY @146 GOTO not_yet
END

END

// ---------------------------------------------------------------------------
// Joined dialogue: talks and interjections are appended to this file.
// ---------------------------------------------------------------------------
BEGIN ~EM#EVELJ~
