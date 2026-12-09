// Siege of Dragonspear (v0.8.0, wave 2): Evelyn's interjections in SoD scenes.
// Compiled by lib/sod.tpa with EVALUATE_BUFFER. Her lines go into EM#EVELJ, her
// join file in BG1 and SoD (lib/sod.tpa explains why it is the same file).
// Text in tra/english/sod.tra (@8200-@8299).
//
// INTERJECT_COPY_TRANS inserts her line after the state and copies the state's
// transitions, so the scene goes on unchanged; on a state with replies, she
// speaks before the player answers. Each plays once (EM#SoDI1-EM#SoDI12) and
// only while she is in the party and can talk. Elara and Isolde (installed
// before her) interject in some of the same states; the lines follow one
// another in install order.
//
// 1-6: the scenes Elara and Isolde use (their bg1/dlg/sod_interjections*.d,
// which record how the states were checked). 7-12: scenes for a scout, found by
// decompiling EET's SoD dialogues (DEVELOPMENT.md, "Siege of Dragonspear").
//
// Wave 3: four of them get an answer from Elara or Isolde, when that mod is
// installed and she is in the party: the variables em_sod_br_3 (Isolde, 3),
// em_sod_br_6 (Elara, 6), em_sod_br_8 (Elara, 8), em_sod_br_10 (Isolde, 10),
// placed before each END below. lib/sod.tpa
// sets each to the partner's line (from her SoD join file, read from
// BDDIALOG.2DA) and Evelyn's reply, or to nothing.

// 1. Ducal Palace (bd0103), chapter 7: Liia Jannath believes she can save
//    Imoen from the poison. State 2 has the player's replies (EXTERN and GOTO,
//    no actions).
I_C_T ~BDLIIA~ 2 EM#SoDI1
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8200
END

// 2. The parley with Caelar at the Winding Water (bd1000), chapter 8: the
//    Dragonspear dead who are taken to the Nine Hells and cannot die. The
//    replies are GOTOs without actions.
I_C_T ~BDCAELAR~ 26 EM#SoDI2
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8201
END

// 3. The coalition camp (bd3000): Corporal Duncan, the crusade attacks and the
//    northern edge of the camp is on fire. Three replies, no actions.
I_C_T ~BDBENCE~ 55 EM#SoDI3
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8202
%em_sod_br_3%END

// 4. Dragonspear's vault (bd4300): Caelar, every sacrifice worthwhile. The
//    replies only set bd_plot.
I_C_T ~BDCAELAR~ 50 EM#SoDI4
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8203
END

// 5. Avernus (bd4700): Hephernaan reveals Aun Argent, who gave himself in
//    Caelar's place. Replies are EXTERN and GOTO, no actions.
I_C_T ~BDHEPHER~ 19 EM#SoDI5
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8204
END

// 6. Skie's death: Bence Duncan arrests the hero for her murder (state 68, at
//    any reputation, before the player answers).
I_C_T ~BDBENCE~ 68 EM#SoDI6
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8205
%em_sod_br_6%END

// Scenes for a scout. States read from EET's decompiled SoD dialogues (override/
// BD*.DLG, 2026-12-09). On each, every copied transition was read: none has
// Enemy(), EscapeArea, DestroySelf, CreateCreature, an item change or an action
// on the speaker. Journal entries and globals on the transitions run once, on
// whichever path the scene takes (her line or the original), as I_C_T moves
// them, so nothing is repeated.

// 7. Coast Way Crossing (bd1000), chapter 8: the Flaming Fist scout says
//    Boareskyr Bridge is the best crossing now, a tenday away. One EXIT with two
//    journal entries, and conditional EXTERNs to Corwin and Glint.
I_C_T ~BDFSCOUT~ 2 EM#SoDI7
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8206
END

// 8. Boareskyr Bridge (bd2000), chapter 9: Dugraf says the crusade still holds
//    the bridge, and to take a look. One EXIT with a journal entry. States 0 and
//    1 lead here through every reply.
I_C_T ~BDDUGRAF~ 2 EM#SoDI8
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8207
%em_sod_br_8%END

// 9. The coalition camp (bd3000), chapter 10: De Lancie, caverns beneath the
//    castle and a way in from below. Three replies, GOTO and EXTERN, no actions.
I_C_T ~BDDELANC~ 11 EM#SoDI9
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8208
END

// 10. Dead Man's Pass, chapter 10: Brother Deepvein thanks the party after the
//     wights. Three replies, each sets BD_DOD_KNOW_DEEPVEIN 1 (speaker-neutral).
I_C_T ~BDDEEP~ 13 EM#SoDI10
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8209
%em_sod_br_10%END

// 11. The siege of Dragonspear (bd4000), chapter 11: Nederlok, someone must
//     stop the troops from the crusader camp. Three replies, GOTOs only.
I_C_T ~BDNEDERL~ 56 EM#SoDI11
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8210
END

// 12. Avernus, chapter 12: Darnas, Caelar went toward the gray stone tower in
//     pursuit of Hephernaan. Three replies, GOTOs only.
I_C_T ~BDDARNAS~ 5 EM#SoDI12
  == ~EM#EVELJ~ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @8211
END
