// Isolde's line at the reveal in Larswood (text: bg1_story.tra @2075), after Evelyn's answer to Grath's
// warning. Compiled only if IS#ISOLJ.DLG exists, in the same COMPILE as story_grath.d (lib/story.tpa,
// FILE_EXISTS_IN_GAME), with EVALUATE_BUFFER, so no IS# name appears anywhere without her mod. It
// hooks the next state of Evelyn's, not the one Elara hooks: each I_C_T adds its own transition to the
// state it hooks and only one of them is taken, so two lines on one state would never both be spoken.
// Plain I_C_T: that state has one action-free EXIT. The line is spoken once (EM#QIsolde, set by
// WeiDU), only while she is in the party, awake and able to talk, and only in BG1 (the chapter gate
// and SOD_fromimport 0). Never writes her globals.
I_C_T EM#EVELJ %em_q_st_ready% EM#QIsolde
  == IS#ISOLJ IF ~InParty("%em_isolde_dv%") IsValidForPartyDialogue("%em_isolde_dv%") !StateCheck("%em_isolde_dv%",STATE_SLEEPING) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @2075
END

// Isolde's line in the closing talk (text: bg1_story.tra @2158), on Evelyn's second shared closing state, so that she has
// a state of her own to hook (as at the reveal). Once (EM#QIsolde2), only while she is in the party, awake and able to
// talk, only in BG1; never writes her globals.
I_C_T EM#EVELJ %em_q_st_tail2% EM#QIsolde2
  == IS#ISOLJ IF ~InParty("%em_isolde_dv%") IsValidForPartyDialogue("%em_isolde_dv%") !StateCheck("%em_isolde_dv%",STATE_SLEEPING) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @2158
END
