// Five more banters between Evelyn and Elara, after the six in elara.d. Compiled
// only if ED#ELARB.DLG exists (lib/banters.tpa), with EVALUATE_BUFFER.
// Text: bg1_group.tra @3100-@3199.
//
//   EM#BElara2  these five, 0-5 (EM# global; only this file writes it)
//
// Banter n needs the old counter EM#BElara at 6 (all six played) and EM#BElara2 at
// n-1. Banters 1-2 need CHAPTER above 2, 3-5 above 4. Evelyn opens 1, 3 and 5, Elara
// 2 and 4. Same timer EM#BTimer and same BG1 gates as elara.d. No quest is mentioned.

// --- 1 (Evelyn opens, Chapter 3+: calluses, hammer and bowstring) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BElara","GLOBAL",6)
Global("EM#BElara2","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_elara2_1
  @3100 DO ~%em_belara2_next%~
  == ~ED#ELARB~ @3101
  == ~EM#EVELB~ @3102
  == ~ED#ELARB~ @3103
  == ~EM#EVELB~ @3104
  == ~ED#ELARB~ @3105
  == ~EM#EVELB~ @3106
  == ~ED#ELARB~ @3107
  == ~EM#EVELB~ @3108
  == ~ED#ELARB~ @3109
EXIT

// --- 2 (Elara opens, Chapter 3+: the letter she cannot write home) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#BElara","GLOBAL",6)
Global("EM#BElara2","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_elara2_2
  @3116 DO ~%em_belara2_next%~
  == ~EM#EVELB~ @3117
  == ~ED#ELARB~ @3118
  == ~EM#EVELB~ @3119
  == ~ED#ELARB~ @3120
  == ~EM#EVELB~ @3121
  == ~ED#ELARB~ @3122
  == ~EM#EVELB~ @3123
  == ~ED#ELARB~ @3124
  == ~EM#EVELB~ @3125
EXIT

// --- 3 (Evelyn opens, Chapter 5+: a trade of lessons) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BElara","GLOBAL",6)
Global("EM#BElara2","GLOBAL",2)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_elara2_3
  @3132 DO ~%em_belara2_next%~
  == ~ED#ELARB~ @3133
  == ~EM#EVELB~ @3134
  == ~ED#ELARB~ @3135
  == ~EM#EVELB~ @3136
  == ~ED#ELARB~ @3137
  == ~EM#EVELB~ @3138
  == ~ED#ELARB~ @3139
  == ~EM#EVELB~ @3140
  == ~ED#ELARB~ @3141
EXIT

// --- 4 (Elara opens, Chapter 5+: the oath she has not taken yet) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BElara","GLOBAL",6)
Global("EM#BElara2","GLOBAL",3)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~ED#ELARB~ em_elara2_4
  @3148 DO ~%em_belara2_next%~
  == ~EM#EVELB~ @3149
  == ~ED#ELARB~ @3150
  == ~EM#EVELB~ @3151
  == ~ED#ELARB~ @3152
  == ~EM#EVELB~ @3153
  == ~ED#ELARB~ @3154
  == ~EM#EVELB~ @3155
  == ~ED#ELARB~ @3156
EXIT

// --- 5 (Evelyn opens, Chapter 5+: Elara tells a joke) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("%em_elara_dv%")
IsValidForPartyDialogue("%em_elara_dv%")
See("%em_elara_dv%")
GlobalGT("CHAPTER","GLOBAL",4)
Global("EM#BElara","GLOBAL",6)
Global("EM#BElara2","GLOBAL",4)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_elara2_5
  @3164 DO ~%em_belara2_next%~
  == ~ED#ELARB~ @3165
  == ~EM#EVELB~ @3166
  == ~ED#ELARB~ @3167
  == ~EM#EVELB~ @3168
  == ~ED#ELARB~ @3169
  == ~EM#EVELB~ @3170
  == ~ED#ELARB~ @3171
  == ~EM#EVELB~ @3172
  == ~ED#ELARB~ @3173
EXIT
