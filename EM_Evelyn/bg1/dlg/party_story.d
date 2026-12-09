// The eight story scenes with the party, Evelyn build. Compiled by lib/party_story.tpa with
// EVALUATE_BUFFER, only if ED#ELARJ.DLG or IS#ISOLJ.DLG exists (a partner mod is installed).
// Started by bg1/baf/party_story.baf (StartDialogueNoSet(Player1) from EM#EVELY.BCS); text in
// bg1_group.tra @3600-@3999 reserved (the scenes use @3600-@3919), scene n at @3600 + 40 * (n - 1).
//
// Each scene is a CHAIN of EM#EVELJ that opens on EM#Story<n> 1 (and not on IS#Story<n> 2, the
// Isolde build's scene), one of Elara and Isolde in the party, no talk 9 ready, both BG1 gates.
// Its first transition sets EM#Story<n> 2, so a scene never plays twice however the window is
// closed. WEIGHT #-1 puts it ahead of the ordinary talks; the script never starts a scene while a
// talk 9 or a quest talk is ready. Evelyn speaks first, each partner who is in the party answers
// (Elara's lines in ED#ELARJ behind InParty("ED#ELARA"), Isolde's in IS#ISOLJ behind
// InParty("IS#ISOL")), Evelyn closes; then the player picks one of two or three replies, each of
// which leads to Evelyn, the partners again and Evelyn. So the scene reads whole as Evelyn with
// Elara, with Isolde, or with both. A partner's lines are wrapped in the guard macros of
// lib/party_story.tpa (em_st_eo/em_st_ec for Elara, em_st_io/em_st_ic for Isolde): without her
// join file they become a comment, so no ED#ELARJ or IS#ISOLJ name is compiled without it.
// The scenes write no other global: not EM#Talk, EM#Flirt, EM#FlirtEnd or any partner's.

// --- Scene 1: the Nashkel mines ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story1","GLOBAL",1) !Global("IS#Story1","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story1
  @3600 DO ~SetGlobal("EM#Story1","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3601 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3602 %em_st_ic%
  == EM#EVELJ @3603
END
  ++ @3604 EXTERN EM#EVELJ em_story1a
  ++ @3605 EXTERN EM#EVELJ em_story1b
  ++ @3606 EXTERN EM#EVELJ em_story1c

CHAIN EM#EVELJ em_story1a
  @3608
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3609 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3610 %em_st_ic%
  == EM#EVELJ @3611
EXIT

CHAIN EM#EVELJ em_story1b
  @3612
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3613 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3614 %em_st_ic%
  == EM#EVELJ @3615
EXIT

CHAIN EM#EVELJ em_story1c
  @3616
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3617 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3618 %em_st_ic%
  == EM#EVELJ @3619
EXIT

// --- Scene 2: Tazok's letters ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story2","GLOBAL",1) !Global("IS#Story2","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story2
  @3640 DO ~SetGlobal("EM#Story2","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3641 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3642 %em_st_ic%
  == EM#EVELJ @3643
END
  ++ @3644 EXTERN EM#EVELJ em_story2a
  ++ @3645 EXTERN EM#EVELJ em_story2b

CHAIN EM#EVELJ em_story2a
  @3648
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3649 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3650 %em_st_ic%
  == EM#EVELJ @3651
EXIT

CHAIN EM#EVELJ em_story2b
  @3652
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3653 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3654 %em_st_ic%
  == EM#EVELJ @3655
EXIT

// --- Scene 3: the flooded Cloakwood mine ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story3","GLOBAL",1) !Global("IS#Story3","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story3
  @3680 DO ~SetGlobal("EM#Story3","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3681 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3682 %em_st_ic%
  == EM#EVELJ @3683
END
  ++ @3684 EXTERN EM#EVELJ em_story3a
  ++ @3685 EXTERN EM#EVELJ em_story3b
  ++ @3686 EXTERN EM#EVELJ em_story3c

CHAIN EM#EVELJ em_story3a
  @3688
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3689 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3690 %em_st_ic%
  == EM#EVELJ @3691
EXIT

CHAIN EM#EVELJ em_story3b
  @3692
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3693 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3694 %em_st_ic%
  == EM#EVELJ @3695
EXIT

CHAIN EM#EVELJ em_story3c
  @3696
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3697 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3698 %em_st_ic%
  == EM#EVELJ @3699
EXIT

// --- Scene 4: the first night in Baldur's Gate ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story4","GLOBAL",1) !Global("IS#Story4","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story4
  @3720 DO ~SetGlobal("EM#Story4","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3721 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3722 %em_st_ic%
  == EM#EVELJ @3723
END
  ++ @3724 EXTERN EM#EVELJ em_story4a
  ++ @3725 EXTERN EM#EVELJ em_story4b

CHAIN EM#EVELJ em_story4a
  @3728
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3729 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3730 %em_st_ic%
  == EM#EVELJ @3731
EXIT

CHAIN EM#EVELJ em_story4b
  @3732
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3733 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3734 %em_st_ic%
  == EM#EVELJ @3735
EXIT

// --- Scene 5: the cells beneath Candlekeep ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story5","GLOBAL",1) !Global("IS#Story5","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story5
  @3760 DO ~SetGlobal("EM#Story5","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3761 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3762 %em_st_ic%
  == EM#EVELJ @3763
END
  ++ @3764 EXTERN EM#EVELJ em_story5a
  ++ @3765 EXTERN EM#EVELJ em_story5b

CHAIN EM#EVELJ em_story5a
  @3768
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3769 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3770 %em_st_ic%
  == EM#EVELJ @3771
EXIT

CHAIN EM#EVELJ em_story5b
  @3772
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3773 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3774 %em_st_ic%
  == EM#EVELJ @3775
EXIT

// --- Scene 6: what Bhaal was ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story6","GLOBAL",1) !Global("IS#Story6","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story6
  @3800 DO ~SetGlobal("EM#Story6","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3801 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3802 %em_st_ic%
  == EM#EVELJ @3803
END
  ++ @3804 EXTERN EM#EVELJ em_story6a
  ++ @3805 EXTERN EM#EVELJ em_story6b
  ++ @3806 EXTERN EM#EVELJ em_story6c

CHAIN EM#EVELJ em_story6a
  @3808
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3809 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3810 %em_st_ic%
  == EM#EVELJ @3811
EXIT

CHAIN EM#EVELJ em_story6b
  @3812
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3813 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3814 %em_st_ic%
  == EM#EVELJ @3815
EXIT

CHAIN EM#EVELJ em_story6c
  @3816
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3817 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3818 %em_st_ic%
  == EM#EVELJ @3819
EXIT

// --- Scene 7: Sarevok unmasked ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story7","GLOBAL",1) !Global("IS#Story7","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story7
  @3840 DO ~SetGlobal("EM#Story7","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3841 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3842 %em_st_ic%
  == EM#EVELJ @3843
END
  ++ @3844 EXTERN EM#EVELJ em_story7a
  ++ @3845 EXTERN EM#EVELJ em_story7b

CHAIN EM#EVELJ em_story7a
  @3848
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3849 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3850 %em_st_ic%
  == EM#EVELJ @3851
EXIT

CHAIN EM#EVELJ em_story7b
  @3852
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3853 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3854 %em_st_ic%
  == EM#EVELJ @3855
EXIT

// --- Scene 8: the Undercity, before the last fight ---

CHAIN IF WEIGHT #-1 ~Global("EM#Story8","GLOBAL",1) !Global("IS#Story8","GLOBAL",2) !Global("EM#Talk9","GLOBAL",1) OR(2) !Global("ED#ElaraTalk9","GLOBAL",1) !InParty("%em_elara_dv%") OR(2) !Global("IS#Talk9","GLOBAL",1) !InParty("%em_isolde_dv%") OR(2) InParty("%em_elara_dv%") InParty("%em_isolde_dv%") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN EM#EVELJ em_story8
  @3880 DO ~SetGlobal("EM#Story8","GLOBAL",2)~
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3881 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3882 %em_st_ic%
  == EM#EVELJ @3883
END
  ++ @3884 EXTERN EM#EVELJ em_story8a
  ++ @3885 EXTERN EM#EVELJ em_story8b
  ++ @3886 EXTERN EM#EVELJ em_story8c

CHAIN EM#EVELJ em_story8a
  @3888
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3889 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3890 %em_st_ic%
  == EM#EVELJ @3891
EXIT

CHAIN EM#EVELJ em_story8b
  @3892
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3893 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3894 %em_st_ic%
  == EM#EVELJ @3895
EXIT

CHAIN EM#EVELJ em_story8c
  @3896
  %em_st_eo% == ED#ELARJ IF ~InParty("%em_elara_dv%")~ THEN @3897 %em_st_ec%
  %em_st_io% == IS#ISOLJ IF ~InParty("%em_isolde_dv%")~ THEN @3898 %em_st_ic%
  == EM#EVELJ @3899
EXIT
