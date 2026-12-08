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

// Pell's close, step 6 (text @2132-@2137): new start states, before his others (WEIGHT #-5), for EM#Q 7 or 8 and
// EM#QPell 0 (his script starts them, bg1/baf/story_pell.baf; a click plays them too). Exclusive on EM#Pell:
// 2 (she watched him cheat her: twelve gold for three-gold arrows) he hands her nine gold, grudgingly, the nearest he
// comes to an apology, and she apologises in her own way; 1 (the player haggled for her) "told you so", no gold.
// Both need EM#QPellW 2 (his warning played: if it never did he was never right, his part is skipped) and set EM#QPell 1. Pell stays Pell.
CHAIN IF WEIGHT #-5 ~OR(2) Global("EM#Q","GLOBAL",7) Global("EM#Q","GLOBAL",8) Global("EM#QPell","GLOBAL",0) Global("EM#QPellW","GLOBAL",2) InParty("EM#EVELY") Global("EM#Pell","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#PELL pell_close2
  @2132
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2133
END EM#PELL pell_close2_end

CHAIN IF WEIGHT #-5 ~OR(2) Global("EM#Q","GLOBAL",7) Global("EM#Q","GLOBAL",8) Global("EM#QPell","GLOBAL",0) Global("EM#QPellW","GLOBAL",2) InParty("EM#EVELY") Global("EM#Pell","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#PELL pell_close1
  @2135
  == EM#EVELJ IF ~InParty("EM#EVELY") IsValidForPartyDialogue("EM#EVELY")~ THEN @2136
END EM#PELL pell_close1_end

APPEND EM#PELL
IF ~~ THEN BEGIN pell_close2_end
  SAY @2134
  IF ~~ THEN DO ~SetGlobal("EM#QPell","GLOBAL",1) GiveGoldForce(9)~ EXIT
END

IF ~~ THEN BEGIN pell_close1_end
  SAY @2137
  IF ~~ THEN DO ~SetGlobal("EM#QPell","GLOBAL",1)~ EXIT
END
END
