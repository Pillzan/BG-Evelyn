// Three more trio banters, each opened by a different one of the three (Elara, Isolde,
// Evelyn), all three talking. Compiled only if both ED#ELARB.DLG and IS#ISOLB.DLG exist
// (lib/banters.tpa), with EVALUATE_BUFFER. Text: bg1_group.tra @3428-@3475.
//
//   EM#BTrio3  these three, 0-3 (EM# global; only this file writes it)
//   EM#BTimer  the shared banter timer, restarted by each opening
//
// The opener's own banter file holds the CHAIN (as tease_trio.d does with IS#ISOLB), so the
// trigger runs there and checks the other two: InParty, IsValidForPartyDialogue and See.
// Evelyn's script name is written out (EM#EVELY), as in the tease files.
// 1 Elara opens, any chapter, after the first two old trio banters (EM#BTrio2 above 1): hair.
// 2 Isolde opens, CHAPTER above 2, after EM#BTrio2 4: the habits of the protagonist (no flirt).
// 3 Evelyn opens, CHAPTER above 4, after EM#BTrio2 8: a dance at the ducal palace.
// Each also needs the one before it (EM#BTrio3 0, 1, 2) and the BG1 gates of trio.d.
// None mentions a quest or the flirt track.

// --- 1 (Elara opens, any chapter: hair) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("EM#BTrio2","GLOBAL",1)
Global("EM#BTrio3","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_trio3_1
  @3428 DO ~IncrementGlobal("EM#BTrio3","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @3429
  == ~EM#EVELB~ @3430
  == ~ED#ELARB~ @3431
  == ~EM#EVELB~ @3432
  == ~IS#ISOLB~ @3433
  == ~ED#ELARB~ @3434
  == ~EM#EVELB~ @3435
  == ~IS#ISOLB~ @3436
  == ~ED#ELARB~ @3437
EXIT

// --- 2 (Isolde opens, Chapter 3+: the protagonist's habits) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
GlobalGT("EM#BTrio2","GLOBAL",3)
Global("EM#BTrio3","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_trio3_2
  @3444 DO ~IncrementGlobal("EM#BTrio3","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3445
  == ~EM#EVELB~ @3446
  == ~IS#ISOLB~ @3447
  == ~ED#ELARB~ @3448
  == ~IS#ISOLB~ @3449
  == ~EM#EVELB~ @3450
  == ~ED#ELARB~ @3451
  == ~IS#ISOLB~ @3452
  == ~ED#ELARB~ @3453
  == ~EM#EVELB~ @3454
  == ~IS#ISOLB~ @3455
EXIT

// --- 3 (Evelyn opens, Chapter 5+: a dance at the ducal palace) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
GlobalGT("EM#BTrio2","GLOBAL",7)
Global("EM#BTrio3","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio3_3
  @3460 DO ~IncrementGlobal("EM#BTrio3","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3461
  == ~IS#ISOLB~ @3462
  == ~EM#EVELB~ @3463
  == ~ED#ELARB~ @3464
  == ~IS#ISOLB~ @3465
  == ~EM#EVELB~ @3466
  == ~ED#ELARB~ @3467
  == ~IS#ISOLB~ @3468
  == ~EM#EVELB~ @3469
  == ~ED#ELARB~ @3470
  == ~IS#ISOLB~ @3471
  == ~EM#EVELB~ @3472
EXIT
