// Siege of Dragonspear (v0.8.0, wave 2): Evelyn's ten banters with the SoD
// companions. Compiled by lib/sod.tpa with EVALUATE_BUFFER, after
// bg1/dlg/EM#EVELY.d has created EM#EVELB (her banter file, BGBANTER.2DA and
// BDBANTER.2DA row). Text in tra/english/sod.tra (@8300-@8459, 16 numbers each).
//
// She opens all ten, so they live in EM#EVELB and need no companion banter
// file. The companions speak from their SoD join files, the dialogue files they
// have while in the party (BDDIALOG.2DA), named by %em_sod_j_<NAME>% (lib/sod.tpa
// reads them from BDDIALOG.2DA). Each plays once, guarded by its own
// EM#SoDB<Name> global, only in SoD's march (CHAPTER 8 to 12), with both
// speakers valid and in sight. The second banters with Jaheira and Minsc wait
// for the first and for chapter 10. The engine's own banter timer spaces them.
// Her BG1 banters in EM#EVELB need CHAPTER below 8, so none overlaps.

// --- Jaheira 1: Mielikki and Silvanus ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("JAHEIRA")
See("JAHEIRA")
Global("EM#SoDBJaheira","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_jaheira
  @8300 DO ~SetGlobal("EM#SoDBJaheira","GLOBAL",1)~
  == ~%em_sod_j_JAHEIRA%~ @8301
  == ~EM#EVELB~ @8302
  == ~%em_sod_j_JAHEIRA%~ @8303
  == ~EM#EVELB~ @8304
  == ~%em_sod_j_JAHEIRA%~ @8305
EXIT

// --- Jaheira 2: trusting people (chapter 10 on, after the first) ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",9)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("JAHEIRA")
See("JAHEIRA")
Global("EM#SoDBJaheira","GLOBAL",1)
Global("EM#SoDBJaheira2","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_jaheira2
  @8316 DO ~SetGlobal("EM#SoDBJaheira2","GLOBAL",1)~
  == ~%em_sod_j_JAHEIRA%~ @8317
  == ~EM#EVELB~ @8318
  == ~%em_sod_j_JAHEIRA%~ @8319
  == ~EM#EVELB~ @8320
  == ~%em_sod_j_JAHEIRA%~ @8321
EXIT

// --- Minsc 1: Boo the scout ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("MINSC")
See("MINSC")
Global("EM#SoDBMinsc","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_minsc
  @8332 DO ~SetGlobal("EM#SoDBMinsc","GLOBAL",1)~
  == ~%em_sod_j_MINSC%~ @8333
  == ~EM#EVELB~ @8334
  == ~%em_sod_j_MINSC%~ @8335
  == ~EM#EVELB~ @8336
  == ~%em_sod_j_MINSC%~ @8337
EXIT

// --- Minsc 2: the small ones (chapter 10 on, after the first) ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",9)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("MINSC")
See("MINSC")
Global("EM#SoDBMinsc","GLOBAL",1)
Global("EM#SoDBMinsc2","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_minsc2
  @8348 DO ~SetGlobal("EM#SoDBMinsc2","GLOBAL",1)~
  == ~%em_sod_j_MINSC%~ @8349
  == ~EM#EVELB~ @8350
  == ~%em_sod_j_MINSC%~ @8351
  == ~EM#EVELB~ @8352
  == ~%em_sod_j_MINSC%~ @8353
EXIT

// --- Corwin: two archers ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("CORWIN")
See("CORWIN")
Global("EM#SoDBCorwin","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_corwin
  @8364 DO ~SetGlobal("EM#SoDBCorwin","GLOBAL",1)~
  == ~%em_sod_j_CORWIN%~ @8365
  == ~EM#EVELB~ @8366
  == ~%em_sod_j_CORWIN%~ @8367
  == ~EM#EVELB~ @8368
  == ~%em_sod_j_CORWIN%~ @8369
EXIT

// --- Glint: a fellow thief ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("GLINT")
See("GLINT")
Global("EM#SoDBGlint","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_glint
  @8380 DO ~SetGlobal("EM#SoDBGlint","GLOBAL",1)~
  == ~%em_sod_j_GLINT%~ @8381
  == ~EM#EVELB~ @8382
  == ~%em_sod_j_GLINT%~ @8383
  == ~EM#EVELB~ @8384
  == ~%em_sod_j_GLINT%~ @8385
EXIT

// --- Voghiln: a marriage proposal ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("VOGHILN")
See("VOGHILN")
Global("EM#SoDBVoghiln","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_voghiln
  @8396 DO ~SetGlobal("EM#SoDBVoghiln","GLOBAL",1)~
  == ~%em_sod_j_VOGHILN%~ @8397
  == ~EM#EVELB~ @8398
  == ~%em_sod_j_VOGHILN%~ @8399
  == ~EM#EVELB~ @8400
  == ~%em_sod_j_VOGHILN%~ @8401
EXIT

// --- M'Khiin: the goblin ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("MKHIIN")
See("MKHIIN")
Global("EM#SoDBMKhiin","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_mkhiin
  @8412 DO ~SetGlobal("EM#SoDBMKhiin","GLOBAL",1)~
  == ~%em_sod_j_MKHIIN%~ @8413
  == ~EM#EVELB~ @8414
  == ~%em_sod_j_MKHIIN%~ @8415
  == ~EM#EVELB~ @8416
  == ~%em_sod_j_MKHIIN%~ @8417
EXIT

// --- Dorn: the cheerful one ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("DORN")
See("DORN")
Global("EM#SoDBDorn","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_dorn
  @8428 DO ~SetGlobal("EM#SoDBDorn","GLOBAL",1)~
  == ~%em_sod_j_DORN%~ @8429
  == ~EM#EVELB~ @8430
  == ~%em_sod_j_DORN%~ @8431
  == ~EM#EVELB~ @8432
  == ~%em_sod_j_DORN%~ @8433
EXIT

// --- Neera: wild magic ---
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("EM#EVELY")
IsValidForPartyDialogue("NEERA")
See("NEERA")
Global("EM#SoDBNeera","GLOBAL",0)~ THEN ~EM#EVELB~ em_sod_b_neera
  @8444 DO ~SetGlobal("EM#SoDBNeera","GLOBAL",1)~
  == ~%em_sod_j_NEERA%~ @8445
  == ~EM#EVELB~ @8446
  == ~%em_sod_j_NEERA%~ @8447
  == ~EM#EVELB~ @8448
  == ~%em_sod_j_NEERA%~ @8449
EXIT
