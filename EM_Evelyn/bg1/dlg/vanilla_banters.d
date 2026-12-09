// Banters between Evelyn and the vanilla BG1 companions (EET).
// Compiled by lib/banters.tpa with EVALUATE_BUFFER. Each companion's part sits
// between %em_vb_o_<DLG>% and %em_vb_c_<DLG>%, which lib/platform.tpa sets to
// nothing when that companion's banter file is in the game and to a comment
// opener / closer when it is not: a missing or renamed file just drops the pair.
//
// Imoen opens both of hers (banter 1 rewritten in v0.6.0: Evelyn is the lockpick now).
// Eight companions have two banters (Imoen, Jaheira, Khalid, Minsc, Kivan, Coran,
// Viconia, Edwin), nine have one (Dynaheir, Branwen, Ajantis, Safana, Garrick,
// Xzar, Montaron, Kagain, Tiax). Evelyn's openings are appended to her banter
// file EM#EVELB, the companion's to the companion's own file (BGBANTER.2DA; some
// carry a "_" on EET: BMINSC_, BEDWIN_). Banter 2 of a pair needs CHAPTER 3+.
//
//   EM#V<Name>  banters played with that companion, 0-2 (only EM# globals are
//               written). EM#BTimer is the shared real-time delay.
//
// Every opening has CHAPTER below 8 and SOD_fromimport 0 (BG1 content only), the
// partner in the party, valid for dialogue and in sight. Imoen's BG1 script name
// on EET is IMOEN2 (%em_imoen%). Text: bg1_vbanters.tra @1500-1999, 16 per banter.

%em_vb_o_BIMOEN%
// ===== Imoen =====
// --- Imoen 1 (Imoen opens; v0.6.0: Evelyn is the party's lockpick now) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VImoen","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BIMOEN%~ em_vb_imoen1
  @1500 DO ~IncrementGlobal("EM#VImoen","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1501
  == ~%em_dlg_BIMOEN%~ @1502
  == ~EM#EVELB~ @1503
  == ~%em_dlg_BIMOEN%~ @1504
  == ~EM#EVELB~ @1505
  == ~%em_dlg_BIMOEN%~ @1506
  == ~EM#EVELB~ @1507
  == ~%em_dlg_BIMOEN%~ @1508
EXIT

// --- Imoen 2 (Imoen opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VImoen","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BIMOEN%~ em_vb_imoen2
  @1516 DO ~IncrementGlobal("EM#VImoen","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1517
  == ~%em_dlg_BIMOEN%~ @1518
  == ~EM#EVELB~ @1519
  == ~%em_dlg_BIMOEN%~ @1520
  == ~EM#EVELB~ @1521
EXIT

%em_vb_c_BIMOEN%

%em_vb_o_BJAHEI%
// ===== Jaheira =====
// --- Jaheira 1 (Jaheira opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VJaheira","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BJAHEI%~ em_vb_jaheira1
  @1532 DO ~IncrementGlobal("EM#VJaheira","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1533
  == ~%em_dlg_BJAHEI%~ @1534
  == ~EM#EVELB~ @1535
  == ~%em_dlg_BJAHEI%~ @1536
  == ~EM#EVELB~ @1537
  == ~%em_dlg_BJAHEI%~ @1538
EXIT

// --- Jaheira 2 (Evelyn opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("JAHEIRA")
IsValidForPartyDialogue("JAHEIRA")
See("JAHEIRA")
InParty("KHALID")
IsValidForPartyDialogue("KHALID")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VJaheira","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_jaheira2
  @1548 DO ~IncrementGlobal("EM#VJaheira","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BJAHEI%~ @1549
  == ~EM#EVELB~ @1550
  == ~%em_dlg_BJAHEI%~ @1551
  == ~EM#EVELB~ @1552
  == ~%em_dlg_BJAHEI%~ @1553
  == ~EM#EVELB~ @1554
  == ~%em_dlg_BJAHEI%~ @1555
EXIT

%em_vb_c_BJAHEI%

%em_vb_o_BKHALI%
// ===== Khalid =====
// --- Khalid 1 (Khalid opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VKhalid","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BKHALI%~ em_vb_khalid1
  @1564 DO ~IncrementGlobal("EM#VKhalid","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1565
  == ~%em_dlg_BKHALI%~ @1566
  == ~EM#EVELB~ @1567
  == ~%em_dlg_BKHALI%~ @1568
  == ~EM#EVELB~ @1569
  == ~%em_dlg_BKHALI%~ @1570
EXIT

// --- Khalid 2 (Evelyn opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("KHALID")
IsValidForPartyDialogue("KHALID")
See("KHALID")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VKhalid","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_khalid2
  @1580 DO ~IncrementGlobal("EM#VKhalid","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BKHALI%~ @1581
  == ~EM#EVELB~ @1582
  == ~%em_dlg_BKHALI%~ @1583
  == ~EM#EVELB~ @1584
  == ~%em_dlg_BKHALI%~ @1585
  == ~EM#EVELB~ @1586
EXIT

%em_vb_c_BKHALI%

%em_vb_o_BMINSC%
// ===== Minsc =====
// --- Minsc 1 (Minsc opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VMinsc","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BMINSC%~ em_vb_minsc1
  @1596 DO ~IncrementGlobal("EM#VMinsc","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1597
  == ~%em_dlg_BMINSC%~ @1598
  == ~EM#EVELB~ @1599
  == ~%em_dlg_BMINSC%~ @1600
  == ~EM#EVELB~ @1601
EXIT

// --- Minsc 2 (Evelyn opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("MINSC")
IsValidForPartyDialogue("MINSC")
See("MINSC")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VMinsc","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_minsc2
  @1612 DO ~IncrementGlobal("EM#VMinsc","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BMINSC%~ @1613
  == ~EM#EVELB~ @1614
  == ~%em_dlg_BMINSC%~ @1615
  == ~EM#EVELB~ @1616
  == ~%em_dlg_BMINSC%~ @1617
EXIT

%em_vb_c_BMINSC%

%em_vb_o_BKIVAN%
// ===== Kivan =====
// --- Kivan 1 (Kivan opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VKivan","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BKIVAN%~ em_vb_kivan1
  @1628 DO ~IncrementGlobal("EM#VKivan","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1629
  == ~%em_dlg_BKIVAN%~ @1630
  == ~EM#EVELB~ @1631
  == ~%em_dlg_BKIVAN%~ @1632
  == ~EM#EVELB~ @1633
  == ~%em_dlg_BKIVAN%~ @1634
  == ~EM#EVELB~ @1635
EXIT

// --- Kivan 2 (Evelyn opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("KIVAN")
IsValidForPartyDialogue("KIVAN")
See("KIVAN")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VKivan","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_kivan2
  @1644 DO ~IncrementGlobal("EM#VKivan","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BKIVAN%~ @1645
  == ~EM#EVELB~ @1646
  == ~%em_dlg_BKIVAN%~ @1647
  == ~EM#EVELB~ @1648
  == ~%em_dlg_BKIVAN%~ @1649
  == ~EM#EVELB~ @1650
  == ~%em_dlg_BKIVAN%~ @1651
EXIT

%em_vb_c_BKIVAN%

%em_vb_o_BCORAN%
// ===== Coran =====
// --- Coran 1 (Coran opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VCoran","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BCORAN%~ em_vb_coran1
  @1660 DO ~IncrementGlobal("EM#VCoran","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1661
  == ~%em_dlg_BCORAN%~ @1662
  == ~EM#EVELB~ @1663
  == ~%em_dlg_BCORAN%~ @1664
  == ~EM#EVELB~ @1665
  == ~%em_dlg_BCORAN%~ @1666
EXIT

// --- Coran 2 (Evelyn opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("CORAN")
IsValidForPartyDialogue("CORAN")
See("CORAN")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VCoran","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_coran2
  @1676 DO ~IncrementGlobal("EM#VCoran","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BCORAN%~ @1677
  == ~EM#EVELB~ @1678
  == ~%em_dlg_BCORAN%~ @1679
  == ~EM#EVELB~ @1680
  == ~%em_dlg_BCORAN%~ @1681
  == ~EM#EVELB~ @1682
EXIT

%em_vb_c_BCORAN%

%em_vb_o_BVICON%
// ===== Viconia =====
// --- Viconia 1 (Viconia opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VViconia","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BVICON%~ em_vb_viconia1
  @1692 DO ~IncrementGlobal("EM#VViconia","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1693
  == ~%em_dlg_BVICON%~ @1694
  == ~EM#EVELB~ @1695
  == ~%em_dlg_BVICON%~ @1696
EXIT

// --- Viconia 2 (Evelyn opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("VICONIA")
IsValidForPartyDialogue("VICONIA")
See("VICONIA")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VViconia","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_viconia2
  @1708 DO ~IncrementGlobal("EM#VViconia","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BVICON%~ @1709
  == ~EM#EVELB~ @1710
  == ~%em_dlg_BVICON%~ @1711
  == ~EM#EVELB~ @1712
  == ~%em_dlg_BVICON%~ @1713
  == ~EM#EVELB~ @1714
  == ~%em_dlg_BVICON%~ @1715
  == ~EM#EVELB~ @1716
EXIT

%em_vb_c_BVICON%

%em_vb_o_BEDWIN%
// ===== Edwin =====
// --- Edwin 1 (Edwin opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VEdwin","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BEDWIN%~ em_vb_edwin1
  @1724 DO ~IncrementGlobal("EM#VEdwin","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1725
  == ~%em_dlg_BEDWIN%~ @1726
  == ~EM#EVELB~ @1727
  == ~%em_dlg_BEDWIN%~ @1728
EXIT

// --- Edwin 2 (Evelyn opens, Chapter 3+) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EDWIN")
IsValidForPartyDialogue("EDWIN")
See("EDWIN")
GlobalGT("CHAPTER","GLOBAL",2)
Global("EM#VEdwin","GLOBAL",1)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_edwin2
  @1740 DO ~IncrementGlobal("EM#VEdwin","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BEDWIN%~ @1741
  == ~EM#EVELB~ @1742
  == ~%em_dlg_BEDWIN%~ @1743
  == ~EM#EVELB~ @1744
  == ~%em_dlg_BEDWIN%~ @1745
EXIT

%em_vb_c_BEDWIN%

%em_vb_o_BDYNAH%
// ===== Dynaheir =====
// --- Dynaheir 1 (Dynaheir opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VDynaheir","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BDYNAH%~ em_vb_dynaheir1
  @1756 DO ~IncrementGlobal("EM#VDynaheir","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1757
  == ~%em_dlg_BDYNAH%~ @1758
  == ~EM#EVELB~ @1759
  == ~%em_dlg_BDYNAH%~ @1760
  == ~EM#EVELB~ @1761
EXIT

%em_vb_c_BDYNAH%

%em_vb_o_BBRANW%
// ===== Branwen =====
// --- Branwen 1 (Evelyn opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("BRANWEN")
IsValidForPartyDialogue("BRANWEN")
See("BRANWEN")
Global("EM#VBranwen","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_branwen1
  @1772 DO ~IncrementGlobal("EM#VBranwen","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BBRANW%~ @1773
  == ~EM#EVELB~ @1774
  == ~%em_dlg_BBRANW%~ @1775
  == ~EM#EVELB~ @1776
  == ~%em_dlg_BBRANW%~ @1777
EXIT

%em_vb_c_BBRANW%

%em_vb_o_BAJANT%
// ===== Ajantis =====
// --- Ajantis 1 (Ajantis opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VAjantis","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BAJANT%~ em_vb_ajantis1
  @1788 DO ~IncrementGlobal("EM#VAjantis","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1789
  == ~%em_dlg_BAJANT%~ @1790
  == ~EM#EVELB~ @1791
  == ~%em_dlg_BAJANT%~ @1792
  == ~EM#EVELB~ @1793
EXIT

%em_vb_c_BAJANT%

%em_vb_o_BSAFAN%
// ===== Safana =====
// --- Safana 1 (Evelyn opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("SAFANA")
IsValidForPartyDialogue("SAFANA")
See("SAFANA")
Global("EM#VSafana","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_safana1
  @1804 DO ~IncrementGlobal("EM#VSafana","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BSAFAN%~ @1805
  == ~EM#EVELB~ @1806
  == ~%em_dlg_BSAFAN%~ @1807
  == ~EM#EVELB~ @1808
  == ~%em_dlg_BSAFAN%~ @1809
EXIT

%em_vb_c_BSAFAN%

%em_vb_o_BGARRI%
// ===== Garrick =====
// --- Garrick 1 (Garrick opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VGarrick","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BGARRI%~ em_vb_garrick1
  @1820 DO ~IncrementGlobal("EM#VGarrick","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1821
  == ~%em_dlg_BGARRI%~ @1822
  == ~EM#EVELB~ @1823
  == ~%em_dlg_BGARRI%~ @1824
  == ~EM#EVELB~ @1825
EXIT

%em_vb_c_BGARRI%

%em_vb_o_BXZAR%
// ===== Xzar =====
// --- Xzar 1 (Xzar opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VXzar","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BXZAR%~ em_vb_xzar1
  @1836 DO ~IncrementGlobal("EM#VXzar","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1837
  == ~%em_dlg_BXZAR%~ @1838
  == ~EM#EVELB~ @1839
  == ~%em_dlg_BXZAR%~ @1840
EXIT

%em_vb_c_BXZAR%

%em_vb_o_BMONTA%
// ===== Montaron =====
// --- Montaron 1 (Evelyn opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("MONTARON")
IsValidForPartyDialogue("MONTARON")
See("MONTARON")
Global("EM#VMontaron","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_montaron1
  @1852 DO ~IncrementGlobal("EM#VMontaron","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BMONTA%~ @1853
  == ~EM#EVELB~ @1854
  == ~%em_dlg_BMONTA%~ @1855
  == ~EM#EVELB~ @1856
  == ~%em_dlg_BMONTA%~ @1857
  == ~EM#EVELB~ @1858
  == ~%em_dlg_BMONTA%~ @1859
EXIT

%em_vb_c_BMONTA%

%em_vb_o_BKAGAI%
// ===== Kagain =====
// --- Kagain 1 (Kagain opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("EM#EVELY")
IsValidForPartyDialogue("EM#EVELY")
See("EM#EVELY")
Global("EM#VKagain","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~%em_dlg_BKAGAI%~ em_vb_kagain1
  @1868 DO ~IncrementGlobal("EM#VKagain","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~EM#EVELB~ @1869
  == ~%em_dlg_BKAGAI%~ @1870
  == ~EM#EVELB~ @1871
  == ~%em_dlg_BKAGAI%~ @1872
  == ~EM#EVELB~ @1873
  == ~%em_dlg_BKAGAI%~ @1874
EXIT

%em_vb_c_BKAGAI%

%em_vb_o_BTIAX%
// ===== Tiax =====
// --- Tiax 1 (Evelyn opens) ---
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
InParty("TIAX")
IsValidForPartyDialogue("TIAX")
See("TIAX")
Global("EM#VTiax","GLOBAL",0)
RealGlobalTimerExpired("EM#BTimer","GLOBAL")~ THEN ~EM#EVELB~ em_vb_tiax1
  @1884 DO ~IncrementGlobal("EM#VTiax","GLOBAL",1) RealSetGlobalTimer("EM#BTimer","GLOBAL",%em_banter_delay%)~
  == ~%em_dlg_BTIAX%~ @1885
  == ~EM#EVELB~ @1886
  == ~%em_dlg_BTIAX%~ @1887
  == ~EM#EVELB~ @1888
  == ~%em_dlg_BTIAX%~ @1889
EXIT

%em_vb_c_BTIAX%
