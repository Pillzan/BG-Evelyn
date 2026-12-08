// Banters between Evelyn and Elara Dawnshield (the ED_Elara mod).
// Compiled only if ED#ELARB.DLG exists (lib/banters.tpa), with EVALUATE_BUFFER.
//
// Six banters in a fixed order that alternate who opens. Evelyn's openings are
// appended to her banter file EM#EVELB, Elara's to hers (ED#ELARB), so each fires
// when the engine picks the one who speaks first. Text: bg1_banters.tra @700-799.
//
//   EM#BElara   banters played, 0-6 (this file reads and writes only EM# globals)
//   EM#BTimer   real-time delay between banters (%em_banter_delay% s), shared by
//               the Elara and Isolde banters; every opening line restarts it
//   EM#BQueueE  0/1, the queue banter has played
//
// Banters 1-2 any time, 3-4 CHAPTER 3+, 5-6 CHAPTER 5+. Elara's script name is
// ED#ELARA (%em_elara_dv%). Every opening also needs CHAPTER below 8 and
// SOD_fromimport 0: on EET the party can return to BG1 areas in SoD, SoA and ToB,
// and BG1 content closes after chapter 7 (ED#ELARB is her banter file in SoD
// too). The partner must be in the party, valid for dialogue and in sight.
// Never writes Elara's globals (ED#ElaraFlirt is only read).

// --- Queue (Evelyn opens, once): she takes a number and waits in line. Elara's
// flirt with the protagonist has started (ED#ElaraFlirt 2 or more), Evelyn's
// has too (EM#Flirt 1 or more), and Evelyn's own romance has not been decided.
// First in the file, so it wins over the numbered banters when both are ready.
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
GlobalGT("ED#ElaraFlirt","GLOBAL",1)
GlobalGT("EM#Flirt","GLOBAL",0)
Global("EM#FlirtEnd","GLOBAL",0)
Global("EM#BQueueE","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_queue_e
  @932 DO ~SetGlobal("EM#BQueueE","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @933
  == ~EM#EVELB~ @934
  == ~ED#ELARB~ @935
  == ~EM#EVELB~ @936
  == ~ED#ELARB~ @937
  == ~EM#EVELB~ @938
EXIT

// --- 1 (Evelyn opens): do paladins have fun ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
Global("EM#BElara","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_elara1
  @700 DO ~%em_belara_next%~
  == ~ED#ELARB~ @701
  == ~EM#EVELB~ @702
  == ~ED#ELARB~ @703
  == ~EM#EVELB~ @704
  == ~ED#ELARB~ @705
  == ~EM#EVELB~ @706
  == ~ED#ELARB~ @707
  == ~EM#EVELB~ @708
  == ~ED#ELARB~ @709
  == ~EM#EVELB~ @710
EXIT

// --- 2 (Elara opens): an arrow past a friend's shoulder ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BElara","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_elara2
  @716 DO ~%em_belara_next%~
  == ~EM#EVELB~ @717
  == ~ED#ELARB~ @718
  == ~EM#EVELB~ @719
  == ~ED#ELARB~ @720
  == ~EM#EVELB~ @721
  == ~ED#ELARB~ @722
  == ~EM#EVELB~ @723
EXIT

// --- 3 (Evelyn opens, Chapter 3+): Shiny ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BElara","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_elara3
  @732 DO ~%em_belara_next%~
  == ~ED#ELARB~ @733
  == ~EM#EVELB~ @734
  == ~ED#ELARB~ @735
  == ~EM#EVELB~ @736
  == ~ED#ELARB~ @737
  == ~EM#EVELB~ @738
  == ~ED#ELARB~ @739
  == ~EM#EVELB~ @740
EXIT

// --- 4 (Elara opens, Chapter 3+): Torm and Mielikki ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BElara","GLOBAL",3)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_elara4
  @748 DO ~%em_belara_next%~
  == ~EM#EVELB~ @749
  == ~ED#ELARB~ @750
  == ~EM#EVELB~ @751
  == ~ED#ELARB~ @752
  == ~EM#EVELB~ @753
  == ~ED#ELARB~ @754
  == ~EM#EVELB~ @755
EXIT

// --- 5 (Evelyn opens, Chapter 5+): the scar and the joke she does not tell ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BElara","GLOBAL",4)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_elara5
  @764 DO ~%em_belara_next%~
  == ~ED#ELARB~ @765
  == ~EM#EVELB~ @766
  == ~ED#ELARB~ @767
  == ~EM#EVELB~ @768
  == ~ED#ELARB~ @769
  == ~EM#EVELB~ @770
  == ~ED#ELARB~ @771
EXIT

// --- 6 (Elara opens, Chapter 5+): she envies Evelyn's lightness ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BElara","GLOBAL",5)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_elara6
  @780 DO ~%em_belara_next%~
  == ~EM#EVELB~ @781
  == ~ED#ELARB~ @782
  == ~EM#EVELB~ @783
  == ~ED#ELARB~ @784
  == ~EM#EVELB~ @785
  == ~ED#ELARB~ @786
  == ~EM#EVELB~ @787
EXIT
