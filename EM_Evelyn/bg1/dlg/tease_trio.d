// Isolde and Elara tease Evelyn about the flirting (Tease 3). Compiled only if both
// ED#ELARB.DLG and IS#ISOLB.DLG exist (lib/banters.tpa), with EVALUATE_BUFFER.
// Text: bg1_group.tra @3532-@3547.
//
//   EM#Tease3  0/1, played (EM# global; only this file writes it)
//   EM#BTimer  the shared banter timer, restarted by the opening
//
// Isolde opens (her banter file). Needs CHAPTER above 2, EM#BTrio above 0 (the
// first trio banter), EM#Flirt above 0 and one of ED#ElaraFlirt / IS#Flirt above 0
// (read only), and Evelyn's flirt not ended as friendship (EM#FlirtEnd not 2).
// They tease, she jokes back; no jealousy and nobody is asked to choose.

CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
GlobalGT("EM#BTrio","GLOBAL",0)
GlobalGT("EM#Flirt","GLOBAL",0)
OR(2)
GlobalGT("ED#ElaraFlirt","GLOBAL",0)
GlobalGT("IS#Flirt","GLOBAL",0)
!Global("EM#FlirtEnd","GLOBAL",2)
Global("EM#Tease3","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_tease3
  @3532 DO ~SetGlobal("EM#Tease3","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3533
  == ~EM#EVELB~ @3534
  == ~IS#ISOLB~ @3535
  == ~ED#ELARB~ @3536
  == ~EM#EVELB~ @3537
  == ~IS#ISOLB~ @3538
  == ~EM#EVELB~ @3539
  == ~ED#ELARB~ @3540
  == ~IS#ISOLB~ @3541
  == ~EM#EVELB~ @3542
EXIT
