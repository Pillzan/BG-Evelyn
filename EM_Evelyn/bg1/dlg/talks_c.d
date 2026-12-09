// Evelyn's talks C, nine more joined talks, appended to EM#EVELJ (text: bg1_talks_c.tra @7000-@7179).
//
// EM#TalkC counts them: even = waiting, odd = talk ready (talk n is 2n-1; 18 = all nine done).
// Her override script (bg1/baf/EM#EVELY.baf) makes it odd and starts the dialogue; every
// opening reply below makes it even again and restarts EM#TalkTimer. None writes EM#Talk,
// EM#Flirt or EM#FlirtEnd, and none offers a flirt reply. Compiled with EVALUATE_BUFFER
// (%em_talk_delay% from lib/config.tpa).
//
//   talk  EM#TalkC  gate        topic
//   1     1         any         rabbit stew: she cooks, you skin (humour)
//   2     3         any         the archery contest she lost at home
//   3     5         CHAPTER 3+  lost in a city, lost in the woods
//   4     7         CHAPTER 3+  one purse of her own: what she would buy
//   5     9         CHAPTER 5+  the Cloakwood and the Iron Throne's logging
//   6     11        CHAPTER 5+  her brothers: what she wants to show them
//   7     13        CHAPTER 6+  a scout's map of the road so far (a line more when EM#Q is 8)
//   8     15        CHAPTER 6+  who she has become since she left home
//   9     17        CHAPTER 7   the Bhaal blood, lived with (only after her talk 9, EM#Talk9 2)
//
// Each start state carries the gates of the script blocks (CHAPTER below 8, SOD_fromimport 0):
// a player who clicks her uses this file directly, so a talk left ready at the end of BG1 would
// otherwise play in SoD. Text number of talk n is 7000 + 20 * (n - 1); see the tra header.

APPEND ~EM#EVELJ~
// --- Talk C1: rabbit stew ---
IF ~Global("EM#TalkC","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc1
  SAY @7000
  IF ~~ THEN REPLY @7001 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc1_a
  IF ~~ THEN REPLY @7002 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc1_b
  IF ~~ THEN REPLY @7003 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc1_c
END

IF ~~ THEN BEGIN tc1_a
  SAY @7004 = @7007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc1_b
  SAY @7005 = @7007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc1_c
  SAY @7006
  IF ~~ THEN REPLY @7008 GOTO tc1_x
  IF ~~ THEN REPLY @7009 GOTO tc1_y
END

IF ~~ THEN BEGIN tc1_x
  SAY @7010 = @7007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc1_y
  SAY @7011 = @7007
  IF ~~ THEN EXIT
END


// --- Talk C2: the contest ---
IF ~Global("EM#TalkC","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc2
  SAY @7020
  IF ~~ THEN REPLY @7021 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc2_a
  IF ~~ THEN REPLY @7022 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc2_b
  IF ~~ THEN REPLY @7023 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc2_c
END

IF ~~ THEN BEGIN tc2_a
  SAY @7024
  IF ~~ THEN REPLY @7028 GOTO tc2_x
  IF ~~ THEN REPLY @7029 GOTO tc2_y
END

IF ~~ THEN BEGIN tc2_x
  SAY @7030 = @7027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc2_y
  SAY @7031 = @7027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc2_b
  SAY @7025 = @7027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc2_c
  SAY @7026 = @7027
  IF ~~ THEN EXIT
END


// --- Talk C3: lost ---
IF ~Global("EM#TalkC","GLOBAL",5) GlobalGT("CHAPTER","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc3
  SAY @7040
  IF ~~ THEN REPLY @7041 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc3_a
  IF ~~ THEN REPLY @7042 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc3_b
  IF ~~ THEN REPLY @7043 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc3_c
END

IF ~~ THEN BEGIN tc3_a
  SAY @7044
  IF ~~ THEN REPLY @7048 GOTO tc3_x
  IF ~~ THEN REPLY @7049 GOTO tc3_y
END

IF ~~ THEN BEGIN tc3_x
  SAY @7050 = @7047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc3_y
  SAY @7051 = @7047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc3_b
  SAY @7045 = @7047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc3_c
  SAY @7046 = @7047
  IF ~~ THEN EXIT
END


// --- Talk C4: purse ---
IF ~Global("EM#TalkC","GLOBAL",7) GlobalGT("CHAPTER","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc4
  SAY @7060
  IF ~~ THEN REPLY @7061 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc4_a
  IF ~~ THEN REPLY @7062 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc4_b
  IF ~~ THEN REPLY @7063 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc4_c
END

IF ~~ THEN BEGIN tc4_a
  SAY @7064
  IF ~~ THEN REPLY @7068 GOTO tc4_x
  IF ~~ THEN REPLY @7069 GOTO tc4_y
END

IF ~~ THEN BEGIN tc4_x
  SAY @7070 = @7067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc4_y
  SAY @7071 = @7067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc4_b
  SAY @7065 = @7067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc4_c
  SAY @7066 = @7067
  IF ~~ THEN EXIT
END


// --- Talk C5: Cloakwood ---
IF ~Global("EM#TalkC","GLOBAL",9) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc5
  SAY @7080
  IF ~~ THEN REPLY @7081 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc5_a
  IF ~~ THEN REPLY @7082 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc5_b
  IF ~~ THEN REPLY @7083 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc5_c
END

IF ~~ THEN BEGIN tc5_a
  SAY @7084
  IF ~~ THEN REPLY @7088 GOTO tc5_x
  IF ~~ THEN REPLY @7089 GOTO tc5_y
END

IF ~~ THEN BEGIN tc5_x
  SAY @7090 = @7087
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc5_y
  SAY @7091 = @7087
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc5_b
  SAY @7085 = @7087
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc5_c
  SAY @7086 = @7087
  IF ~~ THEN EXIT
END


// --- Talk C6: brothers ---
IF ~Global("EM#TalkC","GLOBAL",11) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc6
  SAY @7100
  IF ~~ THEN REPLY @7101 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc6_a
  IF ~~ THEN REPLY @7102 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc6_b
  IF ~~ THEN REPLY @7103 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc6_c
END

IF ~~ THEN BEGIN tc6_a
  SAY @7104
  IF ~~ THEN REPLY @7108 GOTO tc6_x
  IF ~~ THEN REPLY @7109 GOTO tc6_y
END

IF ~~ THEN BEGIN tc6_x
  SAY @7110 = @7107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc6_y
  SAY @7111 = @7107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc6_b
  SAY @7105 = @7107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc6_c
  SAY @7106 = @7107
  IF ~~ THEN EXIT
END

// --- Talk C7: a scout's map ---
IF ~Global("EM#TalkC","GLOBAL",13) GlobalGT("CHAPTER","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc7
  SAY @7120
  IF ~~ THEN REPLY @7121 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc7_a
  IF ~~ THEN REPLY @7122 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc7_b
  IF ~~ THEN REPLY @7123 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc7_c
END

IF ~~ THEN BEGIN tc7_a
  SAY @7124 = @7127
  IF ~Global("EM#Q","GLOBAL",8)~ THEN GOTO tc7_q
  IF ~!Global("EM#Q","GLOBAL",8)~ THEN EXIT
END

IF ~~ THEN BEGIN tc7_b
  SAY @7125 = @7127
  IF ~Global("EM#Q","GLOBAL",8)~ THEN GOTO tc7_q
  IF ~!Global("EM#Q","GLOBAL",8)~ THEN EXIT
END

IF ~~ THEN BEGIN tc7_c
  SAY @7126 = @7127
  IF ~Global("EM#Q","GLOBAL",8)~ THEN GOTO tc7_q
  IF ~!Global("EM#Q","GLOBAL",8)~ THEN EXIT
END

IF ~~ THEN BEGIN tc7_q
  SAY @7132
  IF ~~ THEN EXIT
END

// --- Talk C8: who she has become ---
IF ~Global("EM#TalkC","GLOBAL",15) GlobalGT("CHAPTER","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc8
  SAY @7140
  IF ~~ THEN REPLY @7141 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc8_a
  IF ~~ THEN REPLY @7142 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc8_b
  IF ~~ THEN REPLY @7143 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc8_c
END

IF ~~ THEN BEGIN tc8_a
  SAY @7144
  IF ~~ THEN REPLY @7148 GOTO tc8_x
  IF ~~ THEN REPLY @7149 GOTO tc8_y
END

IF ~~ THEN BEGIN tc8_x
  SAY @7150 = @7147
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc8_y
  SAY @7151 = @7147
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc8_b
  SAY @7145 = @7147
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc8_c
  SAY @7146 = @7147
  IF ~~ THEN EXIT
END

// --- Talk C9: the Bhaal blood ---
IF ~Global("EM#TalkC","GLOBAL",17) Global("CHAPTER","GLOBAL",7) Global("EM#Talk9","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN tc9
  SAY @7160
  IF ~~ THEN REPLY @7161 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc9_a
  IF ~~ THEN REPLY @7162 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc9_b
  IF ~~ THEN REPLY @7163 DO ~IncrementGlobal("EM#TalkC","GLOBAL",1) RealSetGlobalTimer("EM#TalkTimer","GLOBAL",%em_talk_delay%)~ GOTO tc9_c
END

IF ~~ THEN BEGIN tc9_a
  SAY @7164
  IF ~~ THEN REPLY @7168 GOTO tc9_x
  IF ~~ THEN REPLY @7169 GOTO tc9_y
END

IF ~~ THEN BEGIN tc9_x
  SAY @7170 = @7167
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc9_y
  SAY @7171 = @7167
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc9_b
  SAY @7165 = @7167
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN tc9_c
  SAY @7166 = @7167
  IF ~~ THEN EXIT
END
END
