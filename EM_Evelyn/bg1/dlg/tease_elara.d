// Evelyn teases Elara about the flirting (Tease 1). Compiled only if ED#ELARB.DLG
// exists (lib/banters.tpa), with EVALUATE_BUFFER. Text: bg1_group.tra @3500-@3515.
//
//   EM#Tease1  0/1, played (EM# global; only this file writes it)
//   EM#BTimer  the shared banter timer, restarted by the opening
//
// Needs CHAPTER above 2, the first two banters with Elara (EM#BElara above 1),
// ED#ElaraFlirt above 0 and one of IS#Flirt / EM#Flirt above 0 (read only), and
// Elara's flirt not ended as friendship (ED#ElaraFlirtEnd not 2). Evelyn jokes,
// Elara is flustered; no jealousy and nobody is asked to choose. The same BG1
// gates and safety lines as elara.d.

CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
GlobalGT("EM#BElara","GLOBAL",1)
GlobalGT("ED#ElaraFlirt","GLOBAL",0)
OR(2)
GlobalGT("IS#Flirt","GLOBAL",0)
GlobalGT("EM#Flirt","GLOBAL",0)
!Global("ED#ElaraFlirtEnd","GLOBAL",2)
Global("EM#Tease1","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_tease1
  @3500 DO ~SetGlobal("EM#Tease1","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3501
  == ~EM#EVELB~ @3502
  == ~ED#ELARB~ @3503
  == ~EM#EVELB~ @3504
  == ~ED#ELARB~ @3505
  == ~EM#EVELB~ @3506
  == ~ED#ELARB~ @3507
  == ~EM#EVELB~ @3508
EXIT
