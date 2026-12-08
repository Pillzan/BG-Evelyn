// Elara's line at the reveal in Larswood (text: bg1_story.tra @2073). Compiled only if
// ED#ELARJ.DLG exists (lib/story.tpa, FILE_EXISTS_IN_GAME), with EVALUATE_BUFFER, so no
// ED# name appears anywhere without her mod. Plain I_C_T: Evelyn's state has one action-free
// transition. The line is spoken once (EM#QElara, set by WeiDU), only while she is in the party,
// awake and able to talk, and only in BG1 (the chapter gate and SOD_fromimport 0). Never writes her
// globals.
I_C_T EM#EVELJ %em_q_st_reveal% EM#QElara
  == ED#ELARJ IF ~InParty("%em_elara_dv%") IsValidForPartyDialogue("%em_elara_dv%") !StateCheck("%em_elara_dv%",STATE_SLEEPING) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @2073
END
