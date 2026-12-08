// Banters with Elara and Isolde together (Evelyn opens; both must be in the
// party). Compiled only if both ED#ELARB.DLG and IS#ISOLB.DLG exist
// (lib/banters.tpa), with EVALUATE_BUFFER. Text: bg1_banters.tra @900-931.
//
//   EM#BTrio   trio banters played, 0-2
//   EM#BTimer  the shared banter timer (%em_banter_delay% s), restarted by each
//
// Trio 1 (a bet on who can make Elara laugh) needs CHAPTER 3+ and the first two
// banters with each of them; trio 2 (what each would do after the adventure)
// CHAPTER 5+ and the first four. The BG1 gates are as in elara.d.

// --- Trio 1 (Chapter 3+): who can make Elara laugh ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
GlobalGT("EM#BElara","GLOBAL",1)
GlobalGT("EM#BIsolde","GLOBAL",1)
Global("EM#BTrio","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio1
  @900 DO ~IncrementGlobal("EM#BTrio","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @901
  == ~ED#ELARB~ @902
  == ~EM#EVELB~ @903
  == ~ED#ELARB~ @904
  == ~EM#EVELB~ @905
  == ~IS#ISOLB~ @906
  == ~ED#ELARB~ @907
  == ~EM#EVELB~ @908
  == ~IS#ISOLB~ @909
EXIT

// --- Trio 2 (Chapter 5+): what each would do after the adventure ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
GlobalGT("EM#BElara","GLOBAL",3)
GlobalGT("EM#BIsolde","GLOBAL",3)
Global("EM#BTrio","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2
  @916 DO ~IncrementGlobal("EM#BTrio","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @917
  == ~IS#ISOLB~ @918
  == ~EM#EVELB~ @919
  == ~IS#ISOLB~ @920
  == ~EM#EVELB~ @921
  == ~ED#ELARB~ @922
  == ~IS#ISOLB~ @923
  == ~EM#EVELB~ @924
  == ~ED#ELARB~ @925
  == ~IS#ISOLB~ @926
EXIT
