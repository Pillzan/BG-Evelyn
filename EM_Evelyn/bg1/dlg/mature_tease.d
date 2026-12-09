// Component 1 (18+): Elara and Isolde tease Evelyn after each of her four scenes, and she teases
// back. Four banters CHAINed from her banter file EM#EVELB, compiled with EVALUATE_BUFFER by
// lib/mature.tpa, only if ED#ELARB.DLG or IS#ISOLB.DLG exists. Text: the local bg1_mature.tra
// (tease n at 5300 + 10 * (n - 1)).
//
//   EM#STease1 to EM#STease4  0/1, played (only this file writes them)
//   EM#BTimer                 the shared banter timer, restarted by each opening
//
// Tease n opens on EM#Scene<n> 2 (the scene has played), with a male protagonist, her in the party
// and at least one installed partner in the party, valid and in sight (em_ts_open, built in
// lib/mature.tpa), the BG1 gates and no combat. Each partner's lines sit behind InParty, IsValidForPartyDialogue and See of that
// partner (a partner who is not valid or not in sight is skipped silently) and in the guard comment of lib/mature.tpa (em_ts_eo/em_ts_ec for Elara, em_ts_io/em_ts_ic
// for Isolde): without her banter file they become a comment, so no ED#ELARB or IS#ISOLB name is
// compiled without it. Evelyn's lines are never conditional, never name a partner and answer no
// particular line of one, so the banter reads whole with Elara only, Isolde only or both.
//
// Envy: the last line of each partner is behind her own flirt counter (ED#ElaraFlirt or IS#Flirt
// above 0, her flirt not ended as friendship). Without it she only teases. The envy is a pause, a
// line sharper than meant, a joke that falls flat; nobody quarrels, nobody leaves and nobody is
// asked to choose. Elara's and Isolde's globals are only read.

// --- Tease 1: the inn (scene 1) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
Global("EM#Scene1","GLOBAL",2)
Global("EM#STease1","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
CombatCounter(0)
!See([ENEMY])
%em_ts_open%
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_stease1
  @5300 DO ~SetGlobal("EM#STease1","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5301 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5302 %em_ts_ic%
  == ~EM#EVELB~ @5303
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5304 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5305 %em_ts_ic%
  == ~EM#EVELB~ @5306
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA") GlobalGT("ED#ElaraFlirt","GLOBAL",0) !Global("ED#ElaraFlirtEnd","GLOBAL",2)~ THEN @5307 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL") GlobalGT("IS#Flirt","GLOBAL",0) !Global("IS#FlirtEnd","GLOBAL",2)~ THEN @5308 %em_ts_ic%
  == ~EM#EVELB~ @5309
EXIT

// --- Tease 2: the tent (scene 2) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
Global("EM#Scene2","GLOBAL",2)
Global("EM#STease2","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
CombatCounter(0)
!See([ENEMY])
%em_ts_open%
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_stease2
  @5310 DO ~SetGlobal("EM#STease2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5311 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5312 %em_ts_ic%
  == ~EM#EVELB~ @5313
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5314 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5315 %em_ts_ic%
  == ~EM#EVELB~ @5316
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA") GlobalGT("ED#ElaraFlirt","GLOBAL",0) !Global("ED#ElaraFlirtEnd","GLOBAL",2)~ THEN @5317 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL") GlobalGT("IS#Flirt","GLOBAL",0) !Global("IS#FlirtEnd","GLOBAL",2)~ THEN @5318 %em_ts_ic%
  == ~EM#EVELB~ @5319
EXIT

// --- Tease 3: the little blue bottle (scene 3) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
Global("EM#Scene3","GLOBAL",2)
Global("EM#STease3","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
CombatCounter(0)
!See([ENEMY])
%em_ts_open%
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_stease3
  @5320 DO ~SetGlobal("EM#STease3","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5321 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5322 %em_ts_ic%
  == ~EM#EVELB~ @5323
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5324 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5325 %em_ts_ic%
  == ~EM#EVELB~ @5326
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA") GlobalGT("ED#ElaraFlirt","GLOBAL",0) !Global("ED#ElaraFlirtEnd","GLOBAL",2)~ THEN @5327 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL") GlobalGT("IS#Flirt","GLOBAL",0) !Global("IS#FlirtEnd","GLOBAL",2)~ THEN @5328 %em_ts_ic%
  == ~EM#EVELB~ @5329
EXIT

// --- Tease 4: within earshot (scene 4) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
Global("EM#Scene4","GLOBAL",2)
Global("EM#STease4","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
CombatCounter(0)
!See([ENEMY])
%em_ts_open%
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_stease4
  @5330 DO ~SetGlobal("EM#STease4","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5331 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5332 %em_ts_ic%
  == ~EM#EVELB~ @5333
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA")~ THEN @5334 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL")~ THEN @5335 %em_ts_ic%
  == ~EM#EVELB~ @5336
  %em_ts_eo% == ~ED#ELARB~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA") See("ED#ELARA") GlobalGT("ED#ElaraFlirt","GLOBAL",0) !Global("ED#ElaraFlirtEnd","GLOBAL",2)~ THEN @5337 %em_ts_ec%
  %em_ts_io% == ~IS#ISOLB~ IF ~InParty("IS#ISOL") IsValidForPartyDialogue("IS#ISOL") See("IS#ISOL") GlobalGT("IS#Flirt","GLOBAL",0) !Global("IS#FlirtEnd","GLOBAL",2)~ THEN @5338 %em_ts_ic%
  == ~EM#EVELB~ @5339
EXIT
