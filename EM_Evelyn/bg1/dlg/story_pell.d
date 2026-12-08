// Pell's warning, step 1 (text: bg1_story.tra @2037-@2039). A new start state of his dialogue,
// before his ordinary ones (WEIGHT #-5), gated on the accepted offer (EM#Q 2, Joram created:
// EM#QSp1 1) and a once-only latch (EM#QPellW: 0 not started, 1 started by his script, 2 played). His script
// (bg1/baf/story_pell.baf) starts it. Evelyn's answer is a CHAIN line of EM#EVELJ: it fits both
// meetings (EM#Pell 1 and 2), she remembers the price either way. Pell stays Pell.
CHAIN IF WEIGHT #-5 ~Global("EM#Q","GLOBAL",2) Global("EM#QSp1","GLOBAL",1) Global("EM#QPellW","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#PELL pell_warning
  @2037
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2038
END EM#PELL pell_warned

APPEND EM#PELL
IF ~~ THEN BEGIN pell_warned
  SAY @2039
  IF ~~ THEN DO ~SetGlobal("EM#QPellW","GLOBAL",2)~ EXIT
END
END
