// Evelyn teases Isolde about the flirting (Tease 2). Compiled only if IS#ISOLB.DLG
// exists (lib/banters.tpa), with EVALUATE_BUFFER. Text: bg1_group.tra @3516-@3531.
//
//   EM#Tease2  0/1, played (EM# global; only this file writes it)
//   EM#BTimer  the shared banter timer, restarted by the opening
//
// Needs CHAPTER above 2, the first two banters with Isolde (EM#BIsolde above 1),
// IS#Flirt above 0 and one of ED#ElaraFlirt / EM#Flirt above 0 (read only), and
// Isolde's flirt not ended as friendship (IS#FlirtEnd not 2). Evelyn jokes,
// Isolde stays dry and a little flustered; no jealousy and nobody is asked to
// choose. The same BG1 gates and safety lines as isolde.d.

CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
GlobalGT("EM#BIsolde","GLOBAL",1)
GlobalGT("IS#Flirt","GLOBAL",0)
OR(2)
GlobalGT("ED#ElaraFlirt","GLOBAL",0)
GlobalGT("EM#Flirt","GLOBAL",0)
!Global("IS#FlirtEnd","GLOBAL",2)
Global("EM#Tease2","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_tease2
  @3516 DO ~SetGlobal("EM#Tease2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @3517
  == ~EM#EVELB~ @3518
  == ~IS#ISOLB~ @3519
  == ~EM#EVELB~ @3520
  == ~IS#ISOLB~ @3521
  == ~EM#EVELB~ @3522
  == ~IS#ISOLB~ @3523
  == ~EM#EVELB~ @3524
  == ~IS#ISOLB~ @3525
EXIT
