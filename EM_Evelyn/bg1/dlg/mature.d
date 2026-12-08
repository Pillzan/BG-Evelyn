// Component 1 (18+): two jokes and four scenes, appended to EM#EVELJ. Text:
// tra/english/bg1_mature.tra (local only, @5000-@5299). Compiled with
// EVALUATE_BUFFER (em_talk_delay, em_talk9_delay, em_mature_inn from
// lib/mature.tpa). Started by bg1/baf/mature.baf.
//
//   EM#Mature  1 joke 1 ready, 2 done, 3 joke 2 ready, 4 done
//   EM#Scene1 to EM#Scene4  0 none, 1 ready, 2 played
//
// Every start state carries the gates of the script blocks, so a player who
// clicks her directly gets the same conditions. The scenes are written for a
// male protagonist (Gender(Player1,MALE)). A scene counts as played (global 2)
// from the first reply of its opening state, so an interrupted scene (a fight, a
// quit to the menu) never replays; the jokes do the same. Each scene has two
// choices near the end: Continue plays it, End plays a short closing line; both
// set 2 again. Every one of these replies restarts EM#TalkTimer so the ordinary
// talks wait.

APPEND ~EM#EVELJ~

// --- Joke 1: the bowstring (EM#Mature 1 -> 2) ---
IF ~Global("EM#Mature","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN mature_joke1
  SAY @5000 = @5001 = @5002
  IF ~~ THEN REPLY @5003 DO ~SetGlobal("EM#Mature","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_joke1_a
  IF ~~ THEN REPLY @5004 DO ~SetGlobal("EM#Mature","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_joke1_b
  IF ~~ THEN REPLY @5005 DO ~SetGlobal("EM#Mature","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_joke1_c
END

IF ~~ THEN BEGIN mature_joke1_a
  SAY @5006
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_joke1_b
  SAY @5007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_joke1_c
  SAY @5008
  IF ~~ THEN EXIT
END

// --- Joke 2: the river (EM#Mature 3 -> 4), CHAPTER 4+ ---
IF ~Global("EM#Mature","GLOBAL",3) GlobalGT("CHAPTER","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN mature_joke2
  SAY @5010 = @5011
  IF ~~ THEN REPLY @5012 DO ~SetGlobal("EM#Mature","GLOBAL",4) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_joke2_a
  IF ~~ THEN REPLY @5013 DO ~SetGlobal("EM#Mature","GLOBAL",4) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_joke2_b
  IF ~~ THEN REPLY @5014 DO ~SetGlobal("EM#Mature","GLOBAL",4) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_joke2_c
END

IF ~~ THEN BEGIN mature_joke2_a
  SAY @5015
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_joke2_b
  SAY @5016 = @5017 = @5018
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_joke2_c
  SAY @5019 = @5020
  IF ~~ THEN EXIT
END

// --- Scene 1: Shoot Away from the Stairs (inn, CHAPTER 4-7, after the river joke) ---
IF ~Global("EM#Scene1","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
GlobalGT("EM#Flirt","GLOBAL",2)
!Global("EM#FlirtEnd","GLOBAL",2)
Global("EM#Mature","GLOBAL",4)
GlobalGT("CHAPTER","GLOBAL",3)
%em_mature_inn%~ THEN BEGIN mature_s1
  SAY @5100 = @5101
  IF ~~ THEN REPLY @5102 DO ~SetGlobal("EM#Scene1","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s1_b
END

IF ~~ THEN BEGIN mature_s1_b
  SAY @5103
  IF ~~ THEN REPLY @5104 GOTO mature_s1_c
END

IF ~~ THEN BEGIN mature_s1_c
  SAY @5105 = @5106
  IF ~~ THEN REPLY @5107 DO ~SetGlobal("EM#Scene1","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s1_d
  IF ~~ THEN REPLY @5108 DO ~SetGlobal("EM#Scene1","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s1_end
END

IF ~~ THEN BEGIN mature_s1_end
  SAY @5109
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_s1_d
  SAY @5110
  IF ~~ THEN REPLY @5111 GOTO mature_s1_e
END

IF ~~ THEN BEGIN mature_s1_e
  SAY @5112 = @5113 = @5114 = @5115 = @5116 = @5117
  IF ~~ THEN REPLY @5118 GOTO mature_s1_f
END

IF ~~ THEN BEGIN mature_s1_f
  SAY @5119
  IF ~~ THEN EXIT
END

// --- Scene 2: When We Get There (outdoors, after the Chapter 7 talk and the kiss) ---
IF ~Global("EM#Scene2","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
Global("EM#FlirtEnd","GLOBAL",1)
Global("EM#Talk9","GLOBAL",2)
AreaType(OUTDOOR)~ THEN BEGIN mature_s2
  SAY @5150
  IF ~~ THEN REPLY @5151 DO ~SetGlobal("EM#Scene2","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk9_delay%)~ GOTO mature_s2_b
END

IF ~~ THEN BEGIN mature_s2_b
  SAY @5152 = @5153 = @5154
  IF ~~ THEN REPLY @5155 GOTO mature_s2_c
END

IF ~~ THEN BEGIN mature_s2_c
  SAY @5156
  IF ~~ THEN REPLY @5157 GOTO mature_s2_d
END

IF ~~ THEN BEGIN mature_s2_d
  SAY @5158 = @5159
  IF ~~ THEN REPLY @5160 DO ~SetGlobal("EM#Scene2","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk9_delay%)~ GOTO mature_s2_e
  IF ~~ THEN REPLY @5161 DO ~SetGlobal("EM#Scene2","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk9_delay%)~ GOTO mature_s2_end
END

IF ~~ THEN BEGIN mature_s2_end
  SAY @5162
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_s2_e
  SAY @5163 = @5164 = @5165 = @5166 = @5167 = @5168 = @5169
  IF ~~ THEN REPLY @5170 GOTO mature_s2_f
END

IF ~~ THEN BEGIN mature_s2_f
  SAY @5171
  IF ~~ THEN EXIT
END

// --- Scene 3: A Fair Price (inn, after scene 2 and the kiss) ---
IF ~Global("EM#Scene3","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
Global("EM#Scene2","GLOBAL",2)
Global("EM#FlirtEnd","GLOBAL",1)
%em_mature_inn%~ THEN BEGIN mature_s3
  SAY @5200 = @5201
  IF ~~ THEN REPLY @5202 DO ~SetGlobal("EM#Scene3","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s3_b
END

IF ~~ THEN BEGIN mature_s3_b
  SAY @5203 = @5204 = @5205
  IF ~~ THEN REPLY @5206 DO ~SetGlobal("EM#Scene3","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s3_c
  IF ~~ THEN REPLY @5207 DO ~SetGlobal("EM#Scene3","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s3_end
END

IF ~~ THEN BEGIN mature_s3_end
  SAY @5208
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_s3_c
  SAY @5209 = @5210 = @5211 = @5212 = @5213
  IF ~~ THEN REPLY @5214 GOTO mature_s3_d
END

IF ~~ THEN BEGIN mature_s3_d
  SAY @5215 = @5216 = @5217 = @5218 = @5219
  IF ~~ THEN EXIT
END

// --- Scene 4: Within Earshot (outdoors, not in a city, dusk to dawn; any BG1 chapter
// once joke 1 is done and the romance is active) ---
IF ~Global("EM#Scene4","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)
Gender(Player1,MALE)
GlobalGT("EM#Flirt","GLOBAL",2)
!Global("EM#FlirtEnd","GLOBAL",2)
GlobalGT("EM#Mature","GLOBAL",1)
AreaType(OUTDOOR)
!AreaType(CITY)
!TimeOfDay(DAY)~ THEN BEGIN mature_s4
  SAY @5250 = @5251
  IF ~~ THEN REPLY @5252 DO ~SetGlobal("EM#Scene4","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s4_b
END

IF ~~ THEN BEGIN mature_s4_b
  SAY @5253 = @5254 = @5255
  IF ~~ THEN REPLY @5256 GOTO mature_s4_c
END

IF ~~ THEN BEGIN mature_s4_c
  SAY @5257 = @5258 = @5259
  IF ~~ THEN REPLY @5260 DO ~SetGlobal("EM#Scene4","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s4_d
  IF ~~ THEN REPLY @5261 DO ~SetGlobal("EM#Scene4","GLOBAL",2) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO mature_s4_end
END

IF ~~ THEN BEGIN mature_s4_end
  SAY @5262
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN mature_s4_d
  SAY @5263 = @5264
  IF ~~ THEN REPLY @5265 GOTO mature_s4_e
END

IF ~~ THEN BEGIN mature_s4_e
  SAY @5266 = @5267 = @5268 = @5269
  IF ~~ THEN GOTO mature_s4_f
END

IF ~~ THEN BEGIN mature_s4_f
  SAY @5270 = @5271 = @5272 = @5273
  IF ~~ THEN GOTO mature_s4_g
END

IF ~~ THEN BEGIN mature_s4_g
  SAY @5274 = @5275 = @5276
  IF ~~ THEN GOTO mature_s4_h
END

IF ~~ THEN BEGIN mature_s4_h
  SAY @5277 = @5278 = @5279
  IF ~~ THEN EXIT
END

END
