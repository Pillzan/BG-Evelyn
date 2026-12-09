// Component 1 (18+): one trio banter, opened by Isolde (her banter file IS#ISOLB), in which the
// three talk frankly about finding the protagonist attractive. No act is described and nobody
// claims a romance. Compiled with EVALUATE_BUFFER by lib/mature.tpa, only if both ED#ELARB.DLG
// and IS#ISOLB.DLG exist. Text: the local bg1_mature.tra @5500-@5512.
//
//   EM#MTrio    0/1, played (only this file writes it)
//   EM#BTimer   the shared banter timer, restarted by the opening
//
// Needs CHAPTER above 4 and the second ordinary trio banter C (EM#BTrio3 above 1; read only,
// component 0 writes it), the BG1 gates, Elara and Evelyn in the party, valid for dialogue and
// in sight. Any protagonist, any flirt state: <CHARNAME> and gender tokens only.

CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",4)
GlobalGT("EM#BTrio3","GLOBAL",1)
Global("EM#MTrio","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_mtrio
  @5500 DO ~SetGlobal("EM#MTrio","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @5501
  == ~EM#EVELB~ @5502
  == ~IS#ISOLB~ @5503
  == ~ED#ELARB~ @5504
  == ~IS#ISOLB~ @5505
  == ~EM#EVELB~ @5506
  == ~ED#ELARB~ @5507
  == ~EM#EVELB~ @5508
  == ~IS#ISOLB~ @5509
  == ~ED#ELARB~ @5510
  == ~EM#EVELB~ @5511
  == ~IS#ISOLB~ @5512
EXIT
