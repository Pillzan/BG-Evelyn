// Evelyn's four small Scout dialogues (v0.6.0), appended to EM#EVELJ (text:
// bg1_scout_talk.tra @6150-@6189). Started by bg1/baf/scout.baf exactly as world.d's
// five are started by world.baf: a raise block sets EM#WD<Name> to 1, a start block
// runs StartDialogueNoSet(Player1) once it is safe to talk. Every reply sets
// EM#WD<Name> to 2 (so it never plays twice) and restarts EM#WTimer (em_w_gap2).
// Each start state repeats its place (night outdoors for the camp), as its start block
// in scout.baf does, so it never opens anywhere else.
//
//   EM#WDCamp, EM#WDRoute, EM#WDCarnival, EM#WDAmbush: 0 not yet, 1 ready, 2 done
//
// Talk only: no reply changes the game. The flirt replies (camp, route) are hidden once
// the flirt track has ended in friendship (EM#FlirtEnd 2). Nothing here touches
// EM#Talk, EM#Flirt or EM#FlirtEnd. Compiled with EVALUATE_BUFFER.

APPEND ~EM#EVELJ~

// --- Choosing a camp: the hollow or the ridge ---
IF ~Global("EM#WDCamp","GLOBAL",1) TimeOfDay(NIGHT) AreaType(OUTDOOR) !AreaType(CITY) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_camp
  SAY @6150 = @6151
  IF ~!Global("EM#FlirtEnd","GLOBAL",2)~ THEN REPLY @6152 DO ~SetGlobal("EM#WDCamp","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_camp_flirt
  IF ~~ THEN REPLY @6153 DO ~SetGlobal("EM#WDCamp","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_camp_ridge
END

IF ~~ THEN BEGIN wd_camp_flirt
  SAY @6154
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_camp_ridge
  SAY @6155
  IF ~~ THEN EXIT
END

// --- A deer trail in Peldvale ---
IF ~Global("EM#WDRoute","GLOBAL",1) AreaCheck("%em_ar%2400") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_route
  SAY @6160 = @6161
  IF ~!Global("EM#FlirtEnd","GLOBAL",2)~ THEN REPLY @6162 DO ~SetGlobal("EM#WDRoute","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_route_flirt
  IF ~~ THEN REPLY @6163 DO ~SetGlobal("EM#WDRoute","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_route_road
END

IF ~~ THEN BEGIN wd_route_flirt
  SAY @6164
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_route_road
  SAY @6165
  IF ~~ THEN EXIT
END

// --- Pickpockets at the Nashkel Carnival: humour, then unease ---
IF ~Global("EM#WDCarnival","GLOBAL",1) AreaCheck("%em_ar%4900") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_carnival
  SAY @6170 = @6171
  IF ~~ THEN REPLY @6172 DO ~SetGlobal("EM#WDCarnival","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_carnival_stop
  IF ~~ THEN REPLY @6173 DO ~SetGlobal("EM#WDCarnival","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_carnival_leave
END

IF ~~ THEN BEGIN wd_carnival_stop
  SAY @6174
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_carnival_leave
  SAY @6175
  IF ~~ THEN EXIT
END

// --- An ambush site on the Trade Way ---
IF ~Global("EM#WDAmbush","GLOBAL",1) AreaCheck("%em_ar%3800") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_ambush
  SAY @6180 = @6181
  IF ~~ THEN REPLY @6182 DO ~SetGlobal("EM#WDAmbush","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_ambush_near
  IF ~~ THEN REPLY @6183 DO ~SetGlobal("EM#WDAmbush","GLOBAL",2) RealSetGlobalTimer("EM#WTimer","GLOBAL",%em_w_gap2%)~ GOTO wd_ambush_coast
END

IF ~~ THEN BEGIN wd_ambush_near
  SAY @6184
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_ambush_coast
  SAY @6185
  IF ~~ THEN EXIT
END

END
