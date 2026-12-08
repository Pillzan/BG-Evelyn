// Five more banters between Evelyn and Isolde, after the six in isolde.d. Compiled
// only if IS#ISOLB.DLG exists (lib/banters.tpa), with EVALUATE_BUFFER.
// Text: bg1_group.tra @3200-@3299.
//
//   EM#BIsolde2  these five, 0-5 (EM# global; only this file writes it)
//
// Banter n needs the old counter EM#BIsolde at 6 and EM#BIsolde2 at n-1. Banters
// 1-2 need CHAPTER above 2, 3-5 above 4. Evelyn opens 1, 3 and 5, Isolde 2 and 4.
// Same timer EM#BTimer and same BG1 gates as isolde.d. No quest is mentioned.

// --- 1 (Evelyn opens, Chapter 3+: a grave that grows) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BIsolde","GLOBAL",6)
Global("EM#BIsolde2","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_isolde2_1
  @3200 DO ~%em_bisolde2_next%~
  == ~IS#ISOLB~ @3201
  == ~EM#EVELB~ @3202
  == ~IS#ISOLB~ @3203
  == ~EM#EVELB~ @3204
  == ~IS#ISOLB~ @3205
  == ~EM#EVELB~ @3206
  == ~IS#ISOLB~ @3207
  == ~EM#EVELB~ @3208
  == ~IS#ISOLB~ @3209
EXIT

// --- 2 (Isolde opens, Chapter 3+: a wager about silence) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BIsolde","GLOBAL",6)
Global("EM#BIsolde2","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_isolde2_2
  @3216 DO ~%em_bisolde2_next%~
  == ~EM#EVELB~ @3217
  == ~IS#ISOLB~ @3218
  == ~EM#EVELB~ @3219
  == ~IS#ISOLB~ @3220
  == ~EM#EVELB~ @3221
  == ~IS#ISOLB~ @3222
  == ~EM#EVELB~ @3223
  == ~IS#ISOLB~ @3224
  == ~EM#EVELB~ @3225
  == ~IS#ISOLB~ @3226
EXIT

// --- 3 (Evelyn opens, Chapter 5+: say the name) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BIsolde","GLOBAL",6)
Global("EM#BIsolde2","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_isolde2_3
  @3232 DO ~%em_bisolde2_next%~
  == ~IS#ISOLB~ @3233
  == ~EM#EVELB~ @3234
  == ~IS#ISOLB~ @3235
  == ~EM#EVELB~ @3236
  == ~IS#ISOLB~ @3237
  == ~EM#EVELB~ @3238
  == ~IS#ISOLB~ @3239
EXIT

// --- 4 (Isolde opens, Chapter 5+: nothing is wasted in a forest) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BIsolde","GLOBAL",6)
Global("EM#BIsolde2","GLOBAL",3)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~IS#ISOLB~ em_isolde2_4
  @3248 DO ~%em_bisolde2_next%~
  == ~EM#EVELB~ @3249
  == ~IS#ISOLB~ @3250
  == ~EM#EVELB~ @3251
  == ~IS#ISOLB~ @3252
  == ~EM#EVELB~ @3253
  == ~IS#ISOLB~ @3254
EXIT

// --- 5 (Evelyn opens, Chapter 5+: Isolde practises laughing) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BIsolde","GLOBAL",6)
Global("EM#BIsolde2","GLOBAL",4)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_isolde2_5
  @3264 DO ~%em_bisolde2_next%~
  == ~IS#ISOLB~ @3265
  == ~EM#EVELB~ @3266
  == ~IS#ISOLB~ @3267
  == ~EM#EVELB~ @3268
  == ~IS#ISOLB~ @3269
  == ~EM#EVELB~ @3270
  == ~IS#ISOLB~ @3271
  == ~EM#EVELB~ @3272
  == ~IS#ISOLB~ @3273
  == ~EM#EVELB~ @3274
  == ~IS#ISOLB~ @3275
  == ~EM#EVELB~ @3276
EXIT
