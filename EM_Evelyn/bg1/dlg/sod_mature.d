// Component 1 (18+), Siege of Dragonspear (v0.8.0): the author's scenes 5-7
// (Evelyn-Romance-Scenes-5-7.txt, local only), appended to EM#EVELJ. Started by
// bg1/baf/sod_mature.baf (on top of her script). Text: tra/english/bg1_mature.tra
// (local only, @5600-@5699).
//
// The author's rules hold: a male protagonist and a confirmed romance
// (EM#FlirtEnd 1). Each scene can be declined at the author's choice point;
// the scene counts as played from its first reply.
//
//   EM#SoDScene  even = waiting, odd = ready (scene n is 2n-1), 6 = all played
//
// Scenes 5 and 7 (a private room) play where Thaird rents rooms in SoD's camps;
// scene 6 (the riverbank) outdoors by day. See bg1/baf/sod_mature.baf.

APPEND ~EM#EVELJ~

// --- Scene 5: The Quiet Room ---
IF ~Global("EM#SoDScene","GLOBAL",1) Global("SOD_fromimport","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",13)
Gender(Player1,MALE)
Global("EM#FlirtEnd","GLOBAL",1)~ THEN BEGIN em_sod_mat1
  SAY @5600
  IF ~~ THEN REPLY @5601 DO ~SetGlobal("EM#SoDScene","GLOBAL",2) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_mat1_b
END

IF ~~ THEN BEGIN em_sod_mat1_b
  SAY @5602 = @5603 = @5604
  IF ~~ THEN REPLY @5605 GOTO em_sod_mat1_c
  IF ~~ THEN REPLY @5606 GOTO em_sod_mat1_end
END

IF ~~ THEN BEGIN em_sod_mat1_end
  SAY @5607
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_mat1_c
  SAY @5608 = @5609 = @5610 = @5611
  IF ~~ THEN REPLY @5612 GOTO em_sod_mat1_d
END

IF ~~ THEN BEGIN em_sod_mat1_d
  SAY @5613 = @5614 = @5615
  IF ~~ THEN EXIT
END

// --- Scene 6: The Afternoon Ferry ---
IF ~Global("EM#SoDScene","GLOBAL",3) Global("SOD_fromimport","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",13)
Gender(Player1,MALE)
Global("EM#FlirtEnd","GLOBAL",1)~ THEN BEGIN em_sod_mat2
  SAY @5620
  IF ~~ THEN REPLY @5621 DO ~SetGlobal("EM#SoDScene","GLOBAL",4) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_mat2_b
END

IF ~~ THEN BEGIN em_sod_mat2_b
  SAY @5622 = @5623 = @5624
  IF ~~ THEN REPLY @5625 GOTO em_sod_mat2_c
  IF ~~ THEN REPLY @5626 GOTO em_sod_mat2_end
END

IF ~~ THEN BEGIN em_sod_mat2_end
  SAY @5627
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_mat2_c
  SAY @5628 = @5629 = @5630 = @5631 = @5632 = @5633 = @5634 = @5635
  IF ~~ THEN EXIT
END

// --- Scene 7: The Letter That Got Away ---
IF ~Global("EM#SoDScene","GLOBAL",5) Global("SOD_fromimport","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",13)
Gender(Player1,MALE)
Global("EM#FlirtEnd","GLOBAL",1)~ THEN BEGIN em_sod_mat3
  SAY @5640
  IF ~~ THEN REPLY @5641 DO ~SetGlobal("EM#SoDScene","GLOBAL",6) RealSetGlobalTimer("EM#SoDTalkTimer","GLOBAL",%em_sod_talk_delay%)~ GOTO em_sod_mat3_b
END

IF ~~ THEN BEGIN em_sod_mat3_b
  SAY @5642 = @5643 = @5644
  IF ~~ THEN REPLY @5645 GOTO em_sod_mat3_c
END

IF ~~ THEN BEGIN em_sod_mat3_c
  SAY @5646
  IF ~~ THEN REPLY @5647 GOTO em_sod_mat3_d
  IF ~~ THEN REPLY @5648 GOTO em_sod_mat3_end
END

IF ~~ THEN BEGIN em_sod_mat3_end
  SAY @5649
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN em_sod_mat3_d
  SAY @5650 = @5651 = @5652 = @5653 = @5654 = @5655
  IF ~~ THEN REPLY @5656 GOTO em_sod_mat3_e
END

IF ~~ THEN BEGIN em_sod_mat3_e
  SAY @5657
  IF ~~ THEN EXIT
END

END
