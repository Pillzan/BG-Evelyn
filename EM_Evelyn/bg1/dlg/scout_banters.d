// Evelyn's Scout banters with the BG1 companions (v0.6.0): hunting talk with the
// rangers and druids, and her unease about theft and killing for pay. Built like
// vanilla_banters.d and compiled after it by lib/banters.tpa with EVALUATE_BUFFER.
// Each companion's part sits between %em_vb_o_<FILE>% and %em_vb_c_<FILE>%
// (lib/platform.tpa): a companion whose banter file is not in the game is left out.
//
//   Third banters (Minsc, Jaheira, Kivan, Coran, Edwin): after the second, Chapter 4+.
//   Second banters (Safana, Montaron): after the first, Chapter 3+.
//   New companions: Faldorn and Shar-Teel two each (the second Chapter 3+),
//   Alora and Eldoth one each.
//   EM#V<Name> counts the banters played with each; EM#BTimer is the shared delay.
// Text: bg1_scout_talk.tra @6250-@6999, 16 numbers per banter.

%em_vb_o_BMINSC%
// --- Minsc 3 (Minsc opens, Chapter 4+): Boo the tracker ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",3)
Global("EM#VMinsc","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BMINSC%~ em_sb_minsc3
  @6250 DO ~IncrementGlobal("EM#VMinsc","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6251
  == ~%em_dlg_BMINSC%~ @6252
  == ~EM#EVELB~ @6253
  == ~%em_dlg_BMINSC%~ @6254
  == ~EM#EVELB~ @6255
  == ~%em_dlg_BMINSC%~ @6256
EXIT

%em_vb_c_BMINSC%

%em_vb_o_BJAHEI%
// --- Jaheira 3 (Jaheira opens, Chapter 4+): reading what isn't there ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",3)
Global("EM#VJaheira","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BJAHEI%~ em_sb_jaheira3
  @6266 DO ~IncrementGlobal("EM#VJaheira","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6267
  == ~%em_dlg_BJAHEI%~ @6268
  == ~EM#EVELB~ @6269
  == ~%em_dlg_BJAHEI%~ @6270
  == ~EM#EVELB~ @6271
  == ~%em_dlg_BJAHEI%~ @6272
  == ~EM#EVELB~ @6273
  == ~%em_dlg_BJAHEI%~ @6274
EXIT

%em_vb_c_BJAHEI%

%em_vb_o_BKIVAN%
// --- Kivan 3 (Evelyn opens, Chapter 4+): the shot you don't take ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("KIVAN")
IsValidForPartyDialogue("KIVAN")
See("KIVAN")
GlobalGT("CHAPTER","GLOBAL",3)
Global("EM#VKivan","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sb_kivan3
  @6282 DO ~IncrementGlobal("EM#VKivan","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BKIVAN%~ @6283
  == ~EM#EVELB~ @6284
  == ~%em_dlg_BKIVAN%~ @6285
  == ~EM#EVELB~ @6286
  == ~%em_dlg_BKIVAN%~ @6287
  == ~EM#EVELB~ @6288
  == ~%em_dlg_BKIVAN%~ @6289
EXIT

%em_vb_c_BKIVAN%

%em_vb_o_BFALDO%
// --- Faldorn 1 (Faldorn opens): a hunter, not a city thief ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VFaldorn","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BFALDO%~ em_sb_faldorn1
  @6298 DO ~IncrementGlobal("EM#VFaldorn","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6299
  == ~%em_dlg_BFALDO%~ @6300
  == ~EM#EVELB~ @6301
  == ~%em_dlg_BFALDO%~ @6302
  == ~EM#EVELB~ @6303
  == ~%em_dlg_BFALDO%~ @6304
EXIT

// --- Faldorn 2 (Evelyn opens, Chapter 3+): one path through the Cloakwood ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("FALDORN")
IsValidForPartyDialogue("FALDORN")
See("FALDORN")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VFaldorn","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sb_faldorn2
  @6314 DO ~IncrementGlobal("EM#VFaldorn","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BFALDO%~ @6315
  == ~EM#EVELB~ @6316
  == ~%em_dlg_BFALDO%~ @6317
  == ~EM#EVELB~ @6318
  == ~%em_dlg_BFALDO%~ @6319
  == ~EM#EVELB~ @6320
  == ~%em_dlg_BFALDO%~ @6321
EXIT

%em_vb_c_BFALDO%

%em_vb_o_BSHART%
// --- Shar-Teel 1 (Shar-Teel opens): no knife for coin ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VSharteel","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BSHART%~ em_sb_sharteel1
  @6330 DO ~IncrementGlobal("EM#VSharteel","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6331
  == ~%em_dlg_BSHART%~ @6332
  == ~EM#EVELB~ @6333
  == ~%em_dlg_BSHART%~ @6334
  == ~EM#EVELB~ @6335
  == ~%em_dlg_BSHART%~ @6336
  == ~EM#EVELB~ @6337
EXIT

// --- Shar-Teel 2 (Evelyn opens, Chapter 3+): a blister, seen from behind ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("SHARTEEL")
IsValidForPartyDialogue("SHARTEEL")
See("SHARTEEL")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VSharteel","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sb_sharteel2
  @6346 DO ~IncrementGlobal("EM#VSharteel","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BSHART%~ @6347
  == ~EM#EVELB~ @6348
  == ~%em_dlg_BSHART%~ @6349
  == ~EM#EVELB~ @6350
  == ~%em_dlg_BSHART%~ @6351
  == ~EM#EVELB~ @6352
  == ~%em_dlg_BSHART%~ @6353
EXIT

%em_vb_c_BSHART%

%em_vb_o_BSAFAN%
// --- Safana 2 (Safana opens, Chapter 3+): clean hands ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VSafana","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BSAFAN%~ em_sb_safana2
  @6362 DO ~IncrementGlobal("EM#VSafana","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6363
  == ~%em_dlg_BSAFAN%~ @6364
  == ~EM#EVELB~ @6365
  == ~%em_dlg_BSAFAN%~ @6366
  == ~EM#EVELB~ @6367
  == ~%em_dlg_BSAFAN%~ @6368
EXIT

%em_vb_c_BSAFAN%

%em_vb_o_BCORAN%
// --- Coran 3 (Coran opens, Chapter 4+): the comb goes back ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",3)
Global("EM#VCoran","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BCORAN%~ em_sb_coran3
  @6378 DO ~IncrementGlobal("EM#VCoran","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6379
  == ~%em_dlg_BCORAN%~ @6380
  == ~EM#EVELB~ @6381
  == ~%em_dlg_BCORAN%~ @6382
  == ~EM#EVELB~ @6383
  == ~%em_dlg_BCORAN%~ @6384
  == ~EM#EVELB~ @6385
  == ~%em_dlg_BCORAN%~ @6386
  == ~EM#EVELB~ @6387
EXIT

%em_vb_c_BCORAN%

%em_vb_o_BMONTA%
// --- Montaron 2 (Montaron opens, Chapter 3+): she won't sell the quiet ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VMontaron","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BMONTA%~ em_sb_montaron2
  @6394 DO ~IncrementGlobal("EM#VMontaron","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6395
  == ~%em_dlg_BMONTA%~ @6396
  == ~EM#EVELB~ @6397
  == ~%em_dlg_BMONTA%~ @6398
  == ~EM#EVELB~ @6399
  == ~%em_dlg_BMONTA%~ @6400
  == ~EM#EVELB~ @6401
EXIT

%em_vb_c_BMONTA%

%em_vb_o_BEDWIN%
// --- Edwin 3 (Edwin opens, Chapter 4+): not a knife in the dark ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",3)
Global("EM#VEdwin","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BEDWIN%~ em_sb_edwin3
  @6410 DO ~IncrementGlobal("EM#VEdwin","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6411
  == ~%em_dlg_BEDWIN%~ @6412
  == ~EM#EVELB~ @6413
  == ~%em_dlg_BEDWIN%~ @6414
  == ~EM#EVELB~ @6415
  == ~%em_dlg_BEDWIN%~ @6416
EXIT

%em_vb_c_BEDWIN%

%em_vb_o_BALORA%
// --- Alora 1 (Alora opens): the plum pie ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VAlora","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BALORA%~ em_sb_alora1
  @6426 DO ~IncrementGlobal("EM#VAlora","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @6427
  == ~%em_dlg_BALORA%~ @6428
  == ~EM#EVELB~ @6429
  == ~%em_dlg_BALORA%~ @6430
  == ~EM#EVELB~ @6431
  == ~%em_dlg_BALORA%~ @6432
EXIT

%em_vb_c_BALORA%

%em_vb_o_BELDOT%
// --- Eldoth 1 (Evelyn opens): bitter almonds ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("ELDOTH")
IsValidForPartyDialogue("ELDOTH")
See("ELDOTH")
Global("EM#VEldoth","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_sb_eldoth1
  @6442 DO ~IncrementGlobal("EM#VEldoth","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BELDOT%~ @6443
  == ~EM#EVELB~ @6444
  == ~%em_dlg_BELDOT%~ @6445
  == ~EM#EVELB~ @6446
  == ~%em_dlg_BELDOT%~ @6447
  == ~EM#EVELB~ @6448
  == ~%em_dlg_BELDOT%~ @6449
EXIT

%em_vb_c_BELDOT%
