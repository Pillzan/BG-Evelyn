// Pell the trader - dialogue.
//
// EM#PELL : Pell's own dialogue (CRE dialog file). The meeting scene itself
// starts from Evelyn (bg1/dlg/EM#EVELY.d), which chains to his lines
// (trader_helped is a state of this file, added there with CHAIN).
// This file must be compiled before EM#EVELY.d.
//
// Globals (written by EM#EVELY.d):
//   EM#Met   0 = scene not played, 1 = played
//   EM#Pell  0 = none, 1 = the player helped (haggled), 2 = watched or stayed out
BEGIN ~EM#PELL~

IF ~Global("EM#Met","GLOBAL",0)~ THEN BEGIN pell_before
  SAY @190
  IF ~~ THEN EXIT
END

IF ~Global("EM#Pell","GLOBAL",1)~ THEN BEGIN pell_helped
  SAY @191
  IF ~~ THEN EXIT
END

IF ~Global("EM#Met","GLOBAL",1)~ THEN BEGIN pell_after
  SAY @192
  IF ~~ THEN EXIT
END
