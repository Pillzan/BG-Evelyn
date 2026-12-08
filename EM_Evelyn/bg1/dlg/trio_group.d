// Eight more trio banters (Evelyn opens all; both partners must be in the party,
// valid for dialogue and in sight). Compiled only if both ED#ELARB.DLG and
// IS#ISOLB.DLG exist (lib/banters.tpa), with EVALUATE_BUFFER.
// Text: bg1_group.tra @3300-@3499.
//
//   EM#BTrio2  these eight, 0-8 (EM# global; only this file writes it)
//
// 1-2 any chapter (stiff, polite). 3-4 CHAPTER above 2 and EM#BTrio above 0 (the
// first old trio banter has played). 5-8 CHAPTER above 4 and EM#BTrio 2 (both old
// trio banters). Same timer and BG1 gates as trio.d. No quest is mentioned.

// --- 1 (Evelyn opens, any chapter: fire rules and manners) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
Global("EM#BTrio2","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_1
  @3300 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3301
  == ~IS#ISOLB~ @3302
  == ~EM#EVELB~ @3303
  == ~IS#ISOLB~ @3304
  == ~ED#ELARB~ @3305
  == ~EM#EVELB~ @3306
  == ~IS#ISOLB~ @3307
  == ~ED#ELARB~ @3308
  == ~EM#EVELB~ @3309
EXIT

// --- 2 (Evelyn opens, any chapter: who takes which watch) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
Global("EM#BTrio2","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_2
  @3316 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3317
  == ~IS#ISOLB~ @3318
  == ~EM#EVELB~ @3319
  == ~ED#ELARB~ @3320
  == ~IS#ISOLB~ @3321
  == ~EM#EVELB~ @3322
  == ~ED#ELARB~ @3323
  == ~IS#ISOLB~ @3324
  == ~EM#EVELB~ @3325
EXIT

// --- 3 (Evelyn opens, Chapter 3+: who cooks) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
GlobalGT("EM#BTrio","GLOBAL",0)
Global("EM#BTrio2","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_3
  @3332 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3333
  == ~IS#ISOLB~ @3334
  == ~EM#EVELB~ @3335
  == ~IS#ISOLB~ @3336
  == ~ED#ELARB~ @3337
  == ~EM#EVELB~ @3338
  == ~IS#ISOLB~ @3339
  == ~EM#EVELB~ @3340
  == ~ED#ELARB~ @3341
  == ~EM#EVELB~ @3342
EXIT

// --- 4 (Evelyn opens, Chapter 3+: what each is afraid of) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
GlobalGT("EM#BTrio","GLOBAL",0)
Global("EM#BTrio2","GLOBAL",3)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_4
  @3348 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3349
  == ~EM#EVELB~ @3350
  == ~IS#ISOLB~ @3351
  == ~EM#EVELB~ @3352
  == ~ED#ELARB~ @3353
  == ~EM#EVELB~ @3354
  == ~IS#ISOLB~ @3355
  == ~ED#ELARB~ @3356
  == ~EM#EVELB~ @3357
EXIT

// --- 5 (Evelyn opens, Chapter 5+: a song swap) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BTrio","GLOBAL",2)
Global("EM#BTrio2","GLOBAL",4)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_5
  @3364 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3365
  == ~IS#ISOLB~ @3366
  == ~EM#EVELB~ @3367
  == ~IS#ISOLB~ @3368
  == ~ED#ELARB~ @3369
  == ~EM#EVELB~ @3370
  == ~ED#ELARB~ @3371
  == ~IS#ISOLB~ @3372
  == ~EM#EVELB~ @3373
EXIT

// --- 6 (Evelyn opens, Chapter 5+: the one useless thing in each pack) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BTrio","GLOBAL",2)
Global("EM#BTrio2","GLOBAL",5)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_6
  @3380 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3381
  == ~IS#ISOLB~ @3382
  == ~EM#EVELB~ @3383
  == ~IS#ISOLB~ @3384
  == ~ED#ELARB~ @3385
  == ~EM#EVELB~ @3386
  == ~IS#ISOLB~ @3387
  == ~EM#EVELB~ @3388
  == ~ED#ELARB~ @3389
EXIT

// --- 7 (Evelyn opens, Chapter 5+: ghost stories) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BTrio","GLOBAL",2)
Global("EM#BTrio2","GLOBAL",6)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_7
  @3396 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~IS#ISOLB~ @3397
  == ~ED#ELARB~ @3398
  == ~IS#ISOLB~ @3399
  == ~EM#EVELB~ @3400
  == ~ED#ELARB~ @3401
  == ~EM#EVELB~ @3402
  == ~ED#ELARB~ @3403
  == ~IS#ISOLB~ @3404
  == ~EM#EVELB~ @3405
  == ~IS#ISOLB~ @3406
EXIT

// --- 8 (Evelyn opens, Chapter 5+: a toast) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
InParty("%em_isolde_dv%")
IsValidForPartyDialogue("%em_isolde_dv%")
See("%em_isolde_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BTrio","GLOBAL",2)
Global("EM#BTrio2","GLOBAL",7)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_trio2_8
  @3412 DO ~IncrementGlobal("EM#BTrio2","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~ED#ELARB~ @3413
  == ~IS#ISOLB~ @3414
  == ~EM#EVELB~ @3415
  == ~ED#ELARB~ @3416
  == ~IS#ISOLB~ @3417
  == ~EM#EVELB~ @3418
  == ~ED#ELARB~ @3419
  == ~IS#ISOLB~ @3420
  == ~EM#EVELB~ @3421
EXIT
