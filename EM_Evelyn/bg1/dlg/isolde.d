// Banters between Evelyn and Isolde Ashveil (the IS_Isolde mod).
// Compiled only if IS#ISOLB.DLG exists (lib/banters.tpa), with EVALUATE_BUFFER.
//
// Six banters that alternate who opens: Evelyn's openings are appended to her
// banter file EM#EVELB, Isolde's to hers (IS#ISOLB). Text: bg1_banters.tra
// @800-899.
//
//   EM#BIsolde  banters played, 0-6 (this file reads and writes only EM# globals)
//   EM#BTimer   real-time delay between banters (%em_banter_delay% s), shared by
//               the Elara and Isolde banters; every opening line restarts it
//   EM#BQueueI  0/1, the queue banter has played
//
// Banters 1-2 any time, 3-4 CHAPTER 3+, 5-6 CHAPTER 5+. Isolde's script name is
// IS#ISOL (%em_isolde_dv%). The BG1 gates are as in elara.d. Never writes
// Isolde's globals (IS#Flirt is only read).

// --- Queue (Evelyn opens, once): she takes a number and waits in line, as with
// Elara (see elara.d). IS#Flirt is Isolde's flirt counter.
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("IS#Flirt","GLOBAL",1)
GlobalGT("EM#Flirt","GLOBAL",0)
Global("EM#FlirtEnd","GLOBAL",0)
Global("EM#BQueueI","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_queue_i
  @948 DO ~SetGlobal("EM#BQueueI","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @949
  == ~EM#EVELB~ @950
  == ~IS#ISOLB~ @951
  == ~EM#EVELB~ @952
  == ~IS#ISOLB~ @953
  == ~EM#EVELB~ @954
  == ~IS#ISOLB~ @955
EXIT

// --- 1 (Evelyn opens): the optimist bet ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
Global("EM#BIsolde","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_isolde1
  @800 DO ~%em_bisolde_next%~
  == ~IS#ISOLB~ @801
  == ~EM#EVELB~ @802
  == ~IS#ISOLB~ @803
  == ~EM#EVELB~ @804
  == ~IS#ISOLB~ @805
  == ~EM#EVELB~ @806
  == ~IS#ISOLB~ @807
  == ~EM#EVELB~ @808
EXIT

// --- 2 (Isolde opens): who would bury you ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#BIsolde","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_isolde2
  @816 DO ~%em_bisolde_next%~
  == ~EM#EVELB~ @817
  == ~IS#ISOLB~ @818
  == ~EM#EVELB~ @819
  == ~IS#ISOLB~ @820
  == ~EM#EVELB~ @821
  == ~IS#ISOLB~ @822
EXIT

// --- 3 (Evelyn opens, Chapter 3+): a harmless prank ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BIsolde","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_isolde3
  @832 DO ~%em_bisolde_next%~
  == ~IS#ISOLB~ @833
  == ~EM#EVELB~ @834
  == ~IS#ISOLB~ @835
  == ~EM#EVELB~ @836
  == ~IS#ISOLB~ @837
  == ~EM#EVELB~ @838
  == ~IS#ISOLB~ @839
  == ~EM#EVELB~ @840
EXIT

// --- 4 (Isolde opens, Chapter 3+): a clean kill ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BIsolde","GLOBAL",3)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_isolde4
  @848 DO ~%em_bisolde_next%~
  == ~EM#EVELB~ @849
  == ~IS#ISOLB~ @850
  == ~EM#EVELB~ @851
  == ~IS#ISOLB~ @852
  == ~EM#EVELB~ @853
  == ~IS#ISOLB~ @854
  == ~EM#EVELB~ @855
  == ~IS#ISOLB~ @856
EXIT

// --- 5 (Evelyn opens, Chapter 5+): is Isolde afraid of dying ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BIsolde","GLOBAL",4)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_isolde5
  @864 DO ~%em_bisolde_next%~
  == ~IS#ISOLB~ @865
  == ~EM#EVELB~ @866
  == ~IS#ISOLB~ @867
  == ~EM#EVELB~ @868
  == ~IS#ISOLB~ @869
  == ~EM#EVELB~ @870
  == ~IS#ISOLB~ @871
EXIT

// --- 6 (Isolde opens, Chapter 5+): Evelyn's smiles are in the ledger ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BIsolde","GLOBAL",5)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_isolde6
  @880 DO ~%em_bisolde_next%~
  == ~EM#EVELB~ @881
  == ~IS#ISOLB~ @882
  == ~EM#EVELB~ @883
  == ~IS#ISOLB~ @884
  == ~EM#EVELB~ @885
  == ~IS#ISOLB~ @886
EXIT
