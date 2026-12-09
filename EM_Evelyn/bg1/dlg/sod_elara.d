// Siege of Dragonspear (v0.8.0, wave 3): six banters between Evelyn and Elara Dawnshield,
// compiled by lib/sod.tpa only if ED#ELARB.DLG exists (the ED_Elara mod, installed before her),
// with EVALUATE_BUFFER. Elara's banter file is ED#ELARB in SoD too (BDBANTER.2DA).
// Text in tra/english/sod.tra (@8700-@8795, 16 numbers each).
//
// Own counter, EM#BElaraSoD (0 -> 6), independent of the BG1 series (EM#BElara), so a BG1
// series that stalled does not hold these back. They share the BG1 banter timer
// EM#BTimer (%em_banter_delay% s): every opening restarts it. The timer is
// tested with !RealGlobalTimerNotExpired, which is also true for a timer that was
// never set (a party that had no BG1 banter with her). They alternate openers
// (Evelyn 1, 3, 5 in EM#EVELB; Elara 2, 4, 6 in ED#ELARB) and follow the campaign by
// CHAPTER and bd_plot (read from SoD's scripts by Isolde's sod_elara.d: 174 the
// parley is over, 279 the crusaders leave Boareskyr Bridge, 300 the coalition
// camp, 405 the siege, 500 the Hells, 585 back from Avernus). The gates are
// lower bounds only, so a skipped scene never holds a banter back.

// --- Elara1 (Evelyn opens, CHAPTER 8+, bd_plot > 174): Caelar's shine ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",174)
InParty("ED#ELARA")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("EM#BElaraSoD","GLOBAL",0)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_elara1
  @8700 DO ~IncrementGlobal("EM#BElaraSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @8701
  == ~EM#EVELB~ @8702
  == ~ED#ELARB~ @8703
  == ~EM#EVELB~ @8704
  == ~ED#ELARB~ @8705
EXIT

// --- Elara2 (Elara opens, CHAPTER 9+, bd_plot > 279): after the bridge ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",8)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",279)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BElaraSoD","GLOBAL",1)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_sod_elara2
  @8716 DO ~IncrementGlobal("EM#BElaraSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @8717
  == ~ED#ELARB~ @8718
  == ~EM#EVELB~ @8719
  == ~ED#ELARB~ @8720
  == ~EM#EVELB~ @8721
EXIT

// --- Elara3 (Evelyn opens, CHAPTER 10+, bd_plot > 300): moving quietly in plate ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",9)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",300)
InParty("ED#ELARA")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("EM#BElaraSoD","GLOBAL",2)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_elara3
  @8732 DO ~IncrementGlobal("EM#BElaraSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @8733
  == ~EM#EVELB~ @8734
  == ~ED#ELARB~ @8735
  == ~EM#EVELB~ @8736
  == ~ED#ELARB~ @8737
EXIT

// --- Elara4 (Elara opens, CHAPTER 11+, bd_plot > 405): before the siege ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",10)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",405)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BElaraSoD","GLOBAL",3)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_sod_elara4
  @8748 DO ~IncrementGlobal("EM#BElaraSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @8749
  == ~ED#ELARB~ @8750
  == ~EM#EVELB~ @8751
  == ~ED#ELARB~ @8752
  == ~EM#EVELB~ @8753
EXIT

// --- Elara5 (Evelyn opens, CHAPTER 12+, bd_plot > 500): Avernus ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",11)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",500)
InParty("ED#ELARA")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("EM#BElaraSoD","GLOBAL",4)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_elara5
  @8764 DO ~IncrementGlobal("EM#BElaraSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @8765
  == ~EM#EVELB~ @8766
  == ~ED#ELARB~ @8767
  == ~EM#EVELB~ @8768
  == ~ED#ELARB~ @8769
EXIT

// --- Elara6 (Elara opens, CHAPTER 12+, bd_plot > 585): the last night ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",11)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",585)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BElaraSoD","GLOBAL",5)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_sod_elara6
  @8780 DO ~IncrementGlobal("EM#BElaraSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @8781
  == ~ED#ELARB~ @8782
  == ~EM#EVELB~ @8783
  == ~ED#ELARB~ @8784
  == ~EM#EVELB~ @8785
EXIT
