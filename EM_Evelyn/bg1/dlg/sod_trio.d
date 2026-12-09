// Siege of Dragonspear (v0.8.0, wave 3): three banters with Evelyn, Elara and
// Isolde together. Compiled by lib/sod.tpa only if both ED#ELARB.DLG and
// IS#ISOLB.DLG exist, with EVALUATE_BUFFER. Text in tra/english/sod.tra
// (@8900-@8959, 20 numbers each). They share EM#BTimer with the pair banters.
//
//   EM#BTrioSoD  0 -> 2: the camp wager (CHAPTER 9+, bd_plot > 279, Evelyn opens),
//                then who carries whom (CHAPTER 11+, bd_plot > 405, Isolde opens)
//   EM#BTrioSoDJ 0/1: the jealousy banter (CHAPTER 10+, bd_plot > 300, Evelyn
//                opens), only when Evelyn's romance (EM#FlirtEnd 1) and Elara's
//                or Isolde's (ED#ElaraFlirtEnd 1, IS#FlirtEnd 1) are both
//                confirmed: words only, as the Elara-Isolde rivalry is; nobody
//                leaves and nothing changes.
// Each opener needs all three in the party, valid and in sight of the opener.

// --- the camp wager ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",8)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",279)
Global("EM#BTrioSoD","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_trio1
  @8900 DO ~IncrementGlobal("EM#BTrioSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @8901
  == ~IS#ISOLB~ @8902
  == ~ED#ELARB~ @8903
  == ~EM#EVELB~ @8904
  == ~IS#ISOLB~ @8905
  == ~ED#ELARB~ @8906
  == ~IS#ISOLB~ @8907
EXIT

// --- who carries whom ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",10)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",405)
Global("EM#BTrioSoD","GLOBAL",1)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_sod_trio2
  @8920 DO ~IncrementGlobal("EM#BTrioSoD","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @8921
  == ~IS#ISOLB~ @8922
  == ~ED#ELARB~ @8923
  == ~EM#EVELB~ @8924
  == ~ED#ELARB~ @8925
  == ~IS#ISOLB~ @8926
  == ~EM#EVELB~ @8927
EXIT

// --- jealousy ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",9)
GlobalLT("CHAPTER","GLOBAL",13)
GlobalGT("bd_plot","GLOBAL",300)
Global("EM#FlirtEnd","GLOBAL",1)
OR(2)
  Global("ED#ElaraFlirtEnd","GLOBAL",1)
  Global("IS#FlirtEnd","GLOBAL",1)
Global("EM#BTrioSoDJ","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
!RealGlobalTimerNotExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sod_trio_j
  @8940 DO ~SetGlobal("EM#BTrioSoDJ","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @8941
  == ~IS#ISOLB~ @8942
  == ~EM#EVELB~ @8943
  == ~IS#ISOLB~ @8944
  == ~ED#ELARB~ @8945
  == ~EM#EVELB~ @8946
EXIT
