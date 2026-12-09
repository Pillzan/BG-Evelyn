// Siege of Dragonspear (v0.8.0, wave 3): six banters between Evelyn and Isolde Ashveil,
// compiled by lib/sod.tpa only if IS#ISOLB.DLG exists (the IS_Isolde mod, installed before her),
// with EVALUATE_BUFFER. Isolde's banter file is IS#ISOLB in SoD too (BDBANTER.2DA).
// Text in tra/english/sod.tra (@8800-@8895, 16 numbers each).
//
// Own counter, EM#BIsoldeSoD (0 -> 6), independent of the BG1 series (EM#BIsolde), so a BG1
// series that stalled does not hold these back. They share the BG1 banter timer
// EM#BTimer (%em_banter_delay% s): every opening restarts it. The timer is
// tested with !RealGlobalTimerNotExpired, which is also true for a timer that was
// never set (a party that had no BG1 banter with her). They alternate openers
// (Isolde 1, 3, 5 in IS#ISOLB; Evelyn 2, 4, 6 in EM#EVELB) and follow the campaign by
// CHAPTER and bd_plot (read from SoD's scripts by Isolde's sod_elara.d: 174 the
// parley is over, 279 the crusaders leave Boareskyr Bridge, 300 the coalition
// camp, 405 the siege, 500 the Hells, 585 back from Avernus). The gates are
// lower bounds only, so a skipped scene never holds a banter back.

// --- Isolde1 (Isolde opens, CHAPTER 8+, bd_plot > 174): the dead of Dragonspear ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",174)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BIsoldeSoD","GLOBAL",0)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_sod_isolde1
  @8800 DO ~IncrementGlobal("EM#BIsoldeSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @8801
  == ~IS#ISOLB~ @8802
  == ~EM#EVELB~ @8803
  == ~IS#ISOLB~ @8804
  == ~EM#EVELB~ @8805
EXIT

// --- Isolde2 (Evelyn opens, CHAPTER 9+, bd_plot > 279): the bridge dead ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",8)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",279)
InParty("IS#ISOL")
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("EM#BIsoldeSoD","GLOBAL",1)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_isolde2
  @8816 DO ~IncrementGlobal("EM#BIsoldeSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @8817
  == ~EM#EVELB~ @8818
  == ~IS#ISOLB~ @8819
  == ~EM#EVELB~ @8820
  == ~IS#ISOLB~ @8821
EXIT

// --- Isolde3 (Isolde opens, CHAPTER 10+, bd_plot > 300): laughing in camp ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",9)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",300)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BIsoldeSoD","GLOBAL",2)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_sod_isolde3
  @8832 DO ~IncrementGlobal("EM#BIsoldeSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @8833
  == ~IS#ISOLB~ @8834
  == ~EM#EVELB~ @8835
  == ~IS#ISOLB~ @8836
  == ~EM#EVELB~ @8837
EXIT

// --- Isolde4 (Evelyn opens, CHAPTER 11+, bd_plot > 405): before the siege ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",10)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",405)
InParty("IS#ISOL")
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("EM#BIsoldeSoD","GLOBAL",3)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_isolde4
  @8848 DO ~IncrementGlobal("EM#BIsoldeSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @8849
  == ~EM#EVELB~ @8850
  == ~IS#ISOLB~ @8851
  == ~EM#EVELB~ @8852
  == ~IS#ISOLB~ @8853
EXIT

// --- Isolde5 (Isolde opens, CHAPTER 12+, bd_plot > 500): Avernus ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",11)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",500)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BIsoldeSoD","GLOBAL",4)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_sod_isolde5
  @8864 DO ~IncrementGlobal("EM#BIsoldeSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @8865
  == ~IS#ISOLB~ @8866
  == ~EM#EVELB~ @8867
  == ~IS#ISOLB~ @8868
  == ~EM#EVELB~ @8869
EXIT

// --- Isolde6 (Evelyn opens, CHAPTER 12+, bd_plot > 585): the last night ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",11)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",585)
InParty("IS#ISOL")
IsValidForPartyDialogue("IS#ISOL")
See("IS#ISOL")
Global("EM#BIsoldeSoD","GLOBAL",5)
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_isolde6
  @8880 DO ~IncrementGlobal("EM#BIsoldeSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @8881
  == ~EM#EVELB~ @8882
  == ~IS#ISOLB~ @8883
  == ~EM#EVELB~ @8884
  == ~IS#ISOLB~ @8885
EXIT
