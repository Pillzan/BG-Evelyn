// Evelyn's quest talks "Tracks the Wrong Way" (v0.3.0), appended to EM#EVELJ. Her script
// (bg1/baf/story.baf) starts the dialogue when EM#QTalk is 1, 2 or 3; the later tasks of the
// quest set it. States 1 (the farm clues), 2 (after the camp fight) and 3 (the closing talk) are written (below). Text: bg1_story.tra (@2014 and up).
//
// WEIGHT #-5 puts each state before every ordinary talk (weight 0) and before talk 9
// (weight -1), so a ready quest talk is never taken by another talk. Every start state carries
// the gates of the script block (CHAPTER below 8, SOD_fromimport 0).

// EM#QTalk 1 (step 2, Task 4): the farm clues. Joram stands next to her (his own script raises
// EM#QTalk once he has walked up to the party, EM#JORAM.baf) and answers each clue through CHAIN
// lines. Evelyn reads the ground right; she accepts his answers because she wants to. Every path
// ends in em_q_t1_end: EM#Q 3, EM#QTalk 0 and the journal entry. Text: @2014, @2040-@2053.
// Exists("EM#JORAM") !Dead("EM#JORAM"): the talk never opens without Joram alive to answer. If Joram dies at the farm,
// EM#QTalk 1 stays set and EM#Q stays 2; Task 6's early-kill fallback clears it (EM#QTalk back to 0).
CHAIN IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",1) Exists("EM#JORAM") !Dead("EM#JORAM") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_q_talk1
  @2014
  == EM#JORAM @2040
  == EM#EVELJ @2041
  == EM#JORAM @2042
  == EM#EVELJ @2043
  == EM#JORAM @2044
  == EM#EVELJ @2045
END
  ++ @2046 EXTERN EM#EVELJ em_q_t1_doubt
  ++ @2047 EXTERN EM#JORAM em_q_t1_ask

APPEND EM#EVELJ

// The player doubts Joram: Evelyn laughs it off, half joking.
IF ~~ THEN BEGIN em_q_t1_doubt
  SAY @2048
  IF ~~ THEN EXTERN EM#JORAM em_q_t1_calm
END

// The end of the talk on every path: the quest moves on to Larswood.
IF ~~ THEN BEGIN em_q_t1_end
  SAY @2051
  IF ~~ THEN DO ~SetGlobal("EM#Q","GLOBAL",3) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2052,QUEST)~ EXIT
END
END

APPEND EM#JORAM

IF ~~ THEN BEGIN em_q_t1_calm
  SAY @2049
  IF ~~ THEN GOTO em_q_t1_ask
END

// His request: the tracker is the only one who can follow Grath.
IF ~~ THEN BEGIN em_q_t1_ask
  SAY @2050
  IF ~~ THEN EXTERN EM#EVELJ em_q_t1_end
END
END

// EM#QTalk 2 (step 4, Task 6): the after-fight talk. No jokes. Two opening states, exclusive on EM#QGrath: the
// good branch (1 spared, 3 spared but fell in the fight) and the dark branch (2, the party attacked or killed
// Grath). She sees that her skill and her trust together nearly got people killed, turns angry and clear-headed
// (not cynical), reads Joram's trail backwards and names the cave off the South Beregost Road. The dark branch
// learns it from the captain's order if the party holds it, else from the dead men's trail. Three replies
// (agree, a word of advice, "it was not your fault": she disagrees); every path ends in EM#Q 6, EM#QTalk 0 and
// the journal entry of its branch. Text: @2085-@2099.
APPEND ~EM#EVELJ~

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",2) OR(2) Global("EM#QGrath","GLOBAL",1) Global("EM#QGrath","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk2
  SAY @2085
  IF ~Global("EM#QGrath","GLOBAL",3)~ THEN GOTO em_q_t2_fell
  IF ~!Global("EM#QGrath","GLOBAL",3) !Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan
  IF ~!Global("EM#QGrath","GLOBAL",3) Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan_dead
END

IF ~~ THEN BEGIN em_q_t2_fell
  SAY @2086
  IF ~!Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan
  IF ~Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_plan_dead
END

IF ~~ THEN BEGIN em_q_t2_plan
  SAY @2087
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

// Joram is already dead (EM#QJoram 3, killed at the edge of Larswood): the same plan without him.
IF ~~ THEN BEGIN em_q_t2_plan_dead
  SAY @2115
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",2) Global("EM#QGrath","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk2_dark
  SAY @2088
  IF ~PartyHasItem("EM#ORDER")~ THEN GOTO em_q_t2_order
  IF ~!PartyHasItem("EM#ORDER")~ THEN GOTO em_q_t2_trail
END

IF ~~ THEN BEGIN em_q_t2_order
  SAY @2089
  IF ~!Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan
  IF ~Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan_dead
END

IF ~~ THEN BEGIN em_q_t2_trail
  SAY @2090
  IF ~!Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan
  IF ~Global("EM#QJoram","GLOBAL",3)~ THEN GOTO em_q_t2_dplan_dead
END

IF ~~ THEN BEGIN em_q_t2_dplan
  SAY @2091
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

IF ~~ THEN BEGIN em_q_t2_dplan_dead
  SAY @2116
  IF ~~ THEN REPLY @2092 GOTO em_q_t2_agree
  IF ~~ THEN REPLY @2093 GOTO em_q_t2_advice
  IF ~~ THEN REPLY @2094 GOTO em_q_t2_fault
END

// Her three answers, shared. Each ends the talk: EM#Q 6, EM#QTalk 0 and the journal entry of the branch.
IF ~~ THEN BEGIN em_q_t2_agree
  SAY @2095
  IF ~Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2099,QUEST)~ EXIT
  IF ~Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2114,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2098,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2113,QUEST)~ EXIT
END

IF ~~ THEN BEGIN em_q_t2_advice
  SAY @2096
  IF ~Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2099,QUEST)~ EXIT
  IF ~Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2114,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2098,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2113,QUEST)~ EXIT
END

IF ~~ THEN BEGIN em_q_t2_fault
  SAY @2097
  IF ~Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2099,QUEST)~ EXIT
  IF ~Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2114,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) !Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2098,QUEST)~ EXIT
  IF ~!Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",3)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",6) SetGlobal("EM#QTalk","GLOBAL",0) AddJournalEntry(@2113,QUEST)~ EXIT
END

// EM#QTalk 3 (step 6, Task 7): the closing talk, once the close in Beregost is done (or the party left Beregost). Three
// opening states, exclusive on EM#QGrath and EM#QJoram and together covering every end the quest can reach at EM#Q 7:
// Joram dead (EM#QJoram 1 or 3), Joram in the Fist's cells (2), and the dark end (the party attacked Grath, EM#QGrath 2).
// The good ends laugh at herself first (Grath alive, Grath fell, or never met when Joram was killed before the reveal),
// the dark end is sombre and she says she is not leaving. If the v0.2.0 talk about trusting the wrong man has played
// (EM#Talk above 19: talk 10 is ready at 19) one sentence refers back to it. Then what she will do differently and
// what she will not give up, two replies, her answer, and the end: EM#Q 8, EM#QTalk 0, every open journal entry
// erased (%em_q_erase%, lib/story.tpa) and the close entry of the outcome (QUEST_DONE). Elara and Isolde speak once each
// at the two shared closing states (story_elara.d, story_isolde.d). Text: @2138-@2158.
IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",3) !Global("EM#QGrath","GLOBAL",2) OR(2) Global("EM#QJoram","GLOBAL",1) Global("EM#QJoram","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk3
  SAY @2138
  IF ~Global("EM#QGrath","GLOBAL",1)~ THEN GOTO em_q_t3_laugh1
  IF ~Global("EM#QGrath","GLOBAL",3)~ THEN GOTO em_q_t3_laugh3
  IF ~Global("EM#QGrath","GLOBAL",0)~ THEN GOTO em_q_t3_laugh0
END

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",3) !Global("EM#QGrath","GLOBAL",2) Global("EM#QJoram","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk3_fist
  SAY @2139
  IF ~Global("EM#QGrath","GLOBAL",1)~ THEN GOTO em_q_t3_laugh1
  IF ~Global("EM#QGrath","GLOBAL",3)~ THEN GOTO em_q_t3_laugh3
  IF ~Global("EM#QGrath","GLOBAL",0)~ THEN GOTO em_q_t3_laugh0
END

IF WEIGHT #-5 ~Global("EM#QTalk","GLOBAL",3) Global("EM#QGrath","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN em_q_talk3_dark
  SAY @2140
  IF ~GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_wrong
  IF ~!GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_plan_dark
END

// She laughs at herself: Grath alive, Grath fell, never met (Joram was killed before the reveal).
IF ~~ THEN BEGIN em_q_t3_laugh1
  SAY @2141
  IF ~GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_wrong
  IF ~!GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_plan
END

IF ~~ THEN BEGIN em_q_t3_laugh3
  SAY @2142
  IF ~GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_wrong
  IF ~!GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_plan
END

IF ~~ THEN BEGIN em_q_t3_laugh0
  SAY @2143
  IF ~GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_wrong
  IF ~!GlobalGT("EM#Talk","GLOBAL",19)~ THEN GOTO em_q_t3_plan
END

// v0.2.0's talk about the man she trusted too far (talk 10) has played: one sentence refers back to it.
IF ~~ THEN BEGIN em_q_t3_wrong
  SAY @2144
  IF ~Global("EM#QGrath","GLOBAL",2)~ THEN GOTO em_q_t3_plan_dark
  IF ~!Global("EM#QGrath","GLOBAL",2)~ THEN GOTO em_q_t3_plan
END

// What she will do differently and what she will not give up.
IF ~~ THEN BEGIN em_q_t3_plan
  SAY @2145
  IF ~~ THEN REPLY @2147 GOTO em_q_t3_ans_a
  IF ~~ THEN REPLY @2148 GOTO em_q_t3_ans_b
END

IF ~~ THEN BEGIN em_q_t3_plan_dark
  SAY @2146
  IF ~~ THEN REPLY @2149 GOTO em_q_t3_ans_c
  IF ~~ THEN REPLY @2150 GOTO em_q_t3_ans_d
END

// Her answers end the quest: EM#Q 8, EM#QTalk 0, every open entry erased, the close entry of the outcome, and the
// reward: 2500 XP to the party on every end, and ReputationInc(1) on the good ends (Grath spared, alive or fallen: a, b);
// the dark end (Grath killed: c, d) gives XP only.
IF ~~ THEN BEGIN em_q_t3_ans_a
  SAY @2151
  IF ~!Global("EM#QJoram","GLOBAL",2)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",8) AddexperienceParty(2500) ReputationInc(1) SetGlobal("EM#QTalk","GLOBAL",0) %em_q_erase% AddJournalEntry(@2159,QUEST_DONE)~ GOTO em_q_t3_tail1
  IF ~Global("EM#QJoram","GLOBAL",2)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",8) AddexperienceParty(2500) ReputationInc(1) SetGlobal("EM#QTalk","GLOBAL",0) %em_q_erase% AddJournalEntry(@2160,QUEST_DONE)~ GOTO em_q_t3_tail1
END

IF ~~ THEN BEGIN em_q_t3_ans_b
  SAY @2152
  IF ~!Global("EM#QJoram","GLOBAL",2)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",8) AddexperienceParty(2500) ReputationInc(1) SetGlobal("EM#QTalk","GLOBAL",0) %em_q_erase% AddJournalEntry(@2159,QUEST_DONE)~ GOTO em_q_t3_tail1
  IF ~Global("EM#QJoram","GLOBAL",2)~ THEN DO ~SetGlobal("EM#Q","GLOBAL",8) AddexperienceParty(2500) ReputationInc(1) SetGlobal("EM#QTalk","GLOBAL",0) %em_q_erase% AddJournalEntry(@2160,QUEST_DONE)~ GOTO em_q_t3_tail1
END

IF ~~ THEN BEGIN em_q_t3_ans_c
  SAY @2153
  IF ~~ THEN DO ~SetGlobal("EM#Q","GLOBAL",8) AddexperienceParty(2500) SetGlobal("EM#QTalk","GLOBAL",0) %em_q_erase% AddJournalEntry(@2161,QUEST_DONE)~ GOTO em_q_t3_tail1
END

IF ~~ THEN BEGIN em_q_t3_ans_d
  SAY @2154
  IF ~~ THEN DO ~SetGlobal("EM#Q","GLOBAL",8) AddexperienceParty(2500) SetGlobal("EM#QTalk","GLOBAL",0) %em_q_erase% AddJournalEntry(@2161,QUEST_DONE)~ GOTO em_q_t3_tail1
END

// The two shared closing states: Elara hooks the first, Isolde the second (story_elara.d, story_isolde.d).
IF ~~ THEN BEGIN em_q_t3_tail1
  SAY @2155
  IF ~~ THEN GOTO em_q_t3_tail2
END

IF ~~ THEN BEGIN em_q_t3_tail2
  SAY @2156
  IF ~~ THEN EXIT
END
END
