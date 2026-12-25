10 REM Agon Invaders for the Agon Light 2, run with bbcbasic24, by Lee Perry
20 DEBUG%=0
30 PROFILE%=0
40 REM Set DEBUG% to 1 for the frame rate, or PROFILE% to 1 for profile.txt
50 PROCrun
60 END
70 DEF PROCrun
80   PROCal
90   PROCvar
100   PROCrd
110   PROCeng
120   PROCscr
130   PROCef
140   PROCstat:PROCsnb
150   IF PROFILE%=1 THEN PROCpl ELSE PROCmn
160   PROCqit
170 ENDPROC
180 DEF PROCal
190   REM Start the DIMs on a new 64K segment so the layout's always the same
200   REM A block ending in the last 256 bytes of a segment gives "DIM space"
210   LOCAL n%
220   DIM a0% 3
230   n%=(65536-((a0%+4) AND 65535)) AND 65535
240   IF n%>0 THEN DIM a1% n%-1
250 ENDPROC
260 DEF PROCgm
270   REPEAT
280     CALL frame
290     IF (?ev% AND 48)<>0 OR ?ev2%<>0 THEN PROCev
300     PROCsnf:IF DEBUG%=1 THEN PROCdbg
310     *FX 19
320   UNTIL (?km% AND 8)<>0 OR ?gs%=4
330 ENDPROC
340 DEF PROCpl
350   REM Like PROCgm, but timed for the profile
360   PROCpi
370   REPEAT
380     PROCpfr
390   UNTIL (?km% AND 8)<>0
400   PROCpw
410 ENDPROC
420 DEF PROCpi
430   LOCAL i%
440   DIM PT%(3),HC%(5),PN$(3)
450   PN$(0)="engine":PN$(1)="events":PN$(2)="debug":PN$(3)="wait"
460   FOR i%=0 TO 3
470     PT%(i%)=0
480   NEXT
490   FOR i%=0 TO 5
500     HC%(i%)=0
510   NEXT
520   FR%=0:FT%=0:TL%=TIME:PS%=TIME
530 ENDPROC
540 DEF PROCpfr
550   FS%=TIME:TL%=FS%
560   CALL frame
570   PROCmk(0)
580   IF (?ev% AND 48)<>0 OR ?ev2%<>0 THEN PROCev
590   PROCmk(1)
600   PROCsnf:IF DEBUG%=1 THEN PROCdbg
610   PROCmk(2)
620   *FX 19
630   PROCmk(3)
640   PROCfr
650 ENDPROC
660 DEF PROCmk(k%)
670   REM Add time to part k%
680   LOCAL t%
690   t%=TIME
700   PT%(k%)=PT%(k%)+t%-TL%
710   TL%=t%
720 ENDPROC
730 DEF PROCfr
740   REM Time the frame and count them by length, 5 means 5 cs or more
750   LOCAL d%
760   d%=TIME-FS%
770   FR%=FR%+1:FT%=FT%+d%
780   IF d%>5 THEN d%=5
790   HC%(d%)=HC%(d%)+1
800 ENDPROC
810 DEF PROCpw
820   REM profile.txt: part, total cs, frames, microseconds a frame
830   LOCAL f%,i%,e%
840   f%=OPENOUT("profile.txt")
850   FOR i%=0 TO 3
860     PROCpln(f%,PN$(i%),PT%(i%))
870   NEXT
880   PROCpln(f%,"frame",FT%)
890   PRINT#f%,"other,"+STR$(FT%-FNpt)+","+STR$(FR%)+","+STR$(FNpu(FT%-FNpt)):BPUT#f%,10
900   FOR i%=0 TO 5
910     PRINT#f%,"frames of "+STR$(i%)+" cs,"+STR$(HC%(i%)):BPUT#f%,10
920   NEXT
930   PRINT#f%,"frames of 3 cs or more (over 20 ms),"+STR$(HC%(3)+HC%(4)+HC%(5))+","+STR$(INT((HC%(3)+HC%(4)+HC%(5))*1000/FR%)/10)+" percent":BPUT#f%,10
940   e%=TIME-PS%
950   IF e%<1 THEN e%=1
960   PRINT#f%,"frames per second,"+STR$(INT(FR%*1000/e%)/10):BPUT#f%,10
970   PRINT#f%,"DONE":BPUT#f%,10
980   CLOSE#f%
990 ENDPROC
1000 DEF PROCpln(f%,n$,t%)
1010   PRINT#f%,n$+","+STR$(t%)+","+STR$(FR%)+","+STR$(FNpu(t%)):BPUT#f%,10
1020 ENDPROC
1030 DEF FNpu(t%)
1040   IF FR%=0 THEN =0
1050 =INT(t%*1E4/FR%)
1060 DEF FNpt
1070   REM Sum of the parts
1080   LOCAL i%,t%
1090   t%=0
1100   FOR i%=0 TO 3
1110     t%=t%+PT%(i%)
1120   NEXT
1130 =t%
1140 DEF PROCvar
1150   REM Everything's in arcade pixels, X 0..223, Y 0..255 from the bottom
1160   REM FNsx and FNsy turn them into screen pixels
1170   LOCAL i%
1180   DIM NM$(80),WD%(130),HT%(130),DB%(80,43),PW%(15),GI%(1,255)
1190   DIM LMN%(2,1),LMX%(2,1),SI%(2,1)
1200   DIM PR%(15),PG%(15),PB%(15),PX$(15),RC%(4),BD%(3),BW%(3),BC%(3)
1210   PW%(0)=1
1220   FOR i%=1 TO 15
1230     PW%(i%)=PW%(i%-1)*2
1240   NEXT
1250   SCL%=2:XO%=96:AW%=224:AH%=248
1260   YCN%=32:YG%=16:YL%=8
1270   SW%=640:SH%=480:NA%=6:CH%=16:SY%=224
1280   SHX%=32:SHP%=45
1290   BL%=0:WH%=1:GN%=2:GL%=3:GD%=4:RD%=5:OG%=6:YE%=7:FU%=8:VI%=9:CY%=10:AM%=11:PK%=12:DG%=13:BU%=14:MB%=15
1300   RC%(0)=PK%:RC%(1)=AM%:RC%(2)=CY%:RC%(3)=VI%:RC%(4)=FU%
1310   BD%(0)=0:BW%(0)=4:BC%(0)=CY%
1320   BD%(1)=4:BW%(1)=2:BC%(1)=MB%
1330   BD%(2)=6:BW%(2)=2:BC%(2)=BU%
1340   BD%(3)=XO%-2:BW%(3)=2:BC%(3)=DG%
1350   PROCpal
1360   FOR i%=0 TO 15
1370     PX$(i%)=FNpx$(i%)
1380   NEXT
1390   BK$=PX$(BL%)
1400   FC%=0:FP%=0:T0%=TIME:PROCsnv
1410 ENDPROC
1420 DEF PROCscr
1430   MODE 0
1440   VDU 23,0,&C0,0
1450   VDU 23,1,0
1460   PROCset
1470   PROCdefs
1480 ENDPROC
1490 DEF PROCqit
1500   PROCsnq:MODE 1
1510   VDU 20
1520   VDU 4
1530 ENDPROC
1540 DEF FNsx(x%)
1550 =XO%+SCL%*x%
1560 DEF FNsy(y%,h%)
1570 =SCL%*(AH%-y%-h%)
1580 DEF FNbx(d%,w%,s%)
1590   REM Left edge of a strip d% pixels outside the play area (s% 0 left, 1 right)
1600   IF s%=0 THEN =XO%-d%-w%
1610 =XO%+SCL%*AW%+d%
1620 DEF FNex(x%,w%)
1630 =FNsx(x%+w%)-1
1640 DEF FNey(y%,h%)
1650 =FNsy(y%,h%)+SCL%*h%-1
1660 DEF FNpw(id%)
1670 =SCL%*WD%(id%)
1680 DEF FNph(id%)
1690 =SCL%*HT%(id%)
1700 DEF FNshx(s%)
1710 =SHX%+SHP%*s%
1720 DEF FNal$(r%,f%)
1730 =CHR$(65+r% DIV 2)+STR$(f%)
1740 DEF FNsc$(n%)
1750 =RIGHT$("0000"+STR$(n%),4)
1760 DEF FNfps(n%,t%)
1770 =INT(n%*100/t%)
1780 DEF PROCstat
1790   PROCbez
1800   PROCtxt(0,240," SCORE<1> HI-SCORE SCORE<2> ",0)
1810   PROCsco
1820   PROCbar(0,YG%,AW%,1,GN%)
1830   PROCshd
1840   PROCspr(IP%,?cx%,YCN%)
1850   PROCliv
1860 ENDPROC
1870 DEF PROCsco
1880   PROCtxt(24,SY%,FNsc$(!sc% AND &FFFFFF),0)
1890   PROCtxt(96,SY%,FNsc$(!hi% AND &FFFFFF),1)
1900 ENDPROC
1910 DEF PROCgo
1920   PROCtxt(72,192,"GAME OVER",0)
1930 ENDPROC
1940 DEF PROCfld
1950   REM New wave
1960   PROCbar(0,YG%+1,AW%,SY%-YG%-1,BL%)
1970   PROCbar(0,YG%,AW%,1,GN%)
1980   PROCshd
1990   PROCspr(IP%,?cx%,YCN%)
2000 ENDPROC
2010 DEF PROCbar(x%,y%,w%,h%,c%)
2020   PROCrct(FNsx(x%),FNsy(y%,h%),FNex(x%,w%),FNey(y%,h%),c%)
2030 ENDPROC
2040 DEF PROCrct(x1%,y1%,x2%,y2%,c%)
2050   GCOL 0,c%
2060   MOVE x1%,y1%
2070   PLOT 101,x2%,y2%
2080 ENDPROC
2090 DEF PROCbez
2100   REM Side panels
2110   PROCside(0)
2120   PROCside(1)
2130 ENDPROC
2140 DEF PROCside(s%)
2150   LOCAL i%
2160   PROCpnl(s%)
2170   FOR i%=0 TO 3
2180     PROCrct(FNbx(BD%(i%),BW%(i%),s%),0,FNbx(BD%(i%),BW%(i%),s%)+BW%(i%)-1,SH%-1,BC%(i%))
2190   NEXT
2200 ENDPROC
2210 DEF PROCpnl(s%)
2220   REM Side panel, dark blue fading to black
2230   LOCAL x1%,x2%,b%,y%
2240   x1%=FNbx(0,XO%,s%):x2%=x1%+XO%-1
2250   PROCrct(x1%,0,x2%,SH%-1,BU%)
2260   FOR b%=1 TO 7
2270     FOR y%=b%*64 TO FNmin(b%*64+63,SH%-1) STEP 8
2280       PROCrct(x1%,y%,x2%,y%+b%-1,BL%)
2290     NEXT
2300   NEXT
2310 ENDPROC
2320 DEF FNmin(a%,b%)
2330   IF a%<b% THEN =a%
2340 =b%
2350 DEF PROCshd
2360   LOCAL s%
2370   FOR s%=0 TO 3
2380     PROCspr(FNid("SD"),FNshx(s%),48)
2390   NEXT
2400 ENDPROC
2410 DEF PROCliv
2420   REM Ships left
2430   LOCAL i%
2440   PROCtxt(8,YL%,STR$(?lv%),0)
2450   FOR i%=0 TO 5
2460     IF i%<?lv%-1 THEN PROCspr(IP%,24+16*i%,YL%) ELSE PROCbar(24+16*i%,YL%,16,8,BL%)
2470   NEXT
2480 ENDPROC
2490 DEF PROCspr(id%,x%,y%)
2500   VDU 23,27,0,id%
2510   VDU 23,27,3,FNsx(x%);FNsy(y%,HT%(id%));
2520 ENDPROC
2530 DEF PROCtxt(x%,y%,t$,k%)
2540   LOCAL i%,c%
2550   FOR i%=1 TO LEN(t$)
2560     c%=ASC(MID$(t$,i%,1))
2570     PROCspr(GI%(k%,c%),x%+8*(i%-1),y%)
2580   NEXT
2590 ENDPROC
2600 DEF PROCdbg
2610   REM Show the frame rate
2620   FC%=FC%+1
2630   IF TIME-T0%>=100 THEN PROCfps(FNfps(FC%,TIME-T0%)):FC%=0:T0%=TIME
2640 ENDPROC
2650 DEF PROCfps(f%)
2660   IF FNnew(f%)=1 THEN FP%=f%:PROCtxt(168,YL%,"FPS "+RIGHT$("   "+STR$(f%),3),0)
2670 ENDPROC
2680 DEF FNnew(f%)
2690   IF f%<>FP% THEN =1
2700 =0
2710 DEF FNid(n$)
2720   LOCAL i%
2730   i%=0
2740   REPEAT
2750     i%=i%+1
2760   UNTIL i%>=NI% OR NM$(i%)=n$
2770   IF NM$(i%)<>n$ THEN =0
2780 =i%
2790 DEF PROCpal
2800   REM Colour number, red, green, blue
2810   PROCcol(0,0,0,0)
2820   PROCcol(1,255,255,255)
2830   PROCcol(2,0,255,0)
2840   PROCcol(3,170,255,85)
2850   PROCcol(4,0,170,0)
2860   PROCcol(5,255,0,0)
2870   PROCcol(6,255,85,0)
2880   PROCcol(7,255,255,0)
2890   PROCcol(8,255,85,255)
2900   PROCcol(9,170,85,255)
2910   PROCcol(10,0,255,255)
2920   PROCcol(11,255,170,0)
2930   PROCcol(12,255,85,170)
2940   PROCcol(13,85,85,85)
2950   PROCcol(14,0,0,85)
2960   PROCcol(15,85,85,170)
2970 ENDPROC
2980 DEF PROCcol(l%,r%,g%,b%)
2990   PR%(l%)=r%:PG%(l%)=g%:PB%(l%)=b%
3000 ENDPROC
3010 DEF FNpv$(l%)
3020 =CHR$(19)+CHR$(l%)+CHR$(255)+CHR$(PR%(l%))+CHR$(PG%(l%))+CHR$(PB%(l%))
3030 DEF PROCset
3040   LOCAL l%
3050   FOR l%=0 TO 15
3060     PRINT FNpv$(l%);
3070   NEXT
3080 ENDPROC
3090 DEF FNpx$(c%)
3100   REM One ROM pixel as RGBA, SCL% screen pixels wide
3110   LOCAL i%,s$
3120   FOR i%=1 TO SCL%
3130     s$=s$+CHR$(PR%(c%))+CHR$(PG%(c%))+CHR$(PB%(c%))+CHR$(255)
3140   NEXT
3150 =s$
3160 DEF FNrk(r%)
3170 =RC%(r%)
3180 DEF FNai(r%,f%)
3190 =AB%+2*r%+f%
3200 DEF FNcl(n$)
3210   IF n$="PL" OR n$="K1" OR n$="K2" THEN =GN%
3220   IF n$="SX" OR n$="AS" THEN =OG%
3230   IF n$="UFO" OR n$="UFOX" THEN =RD%
3240 =WH%
3250 DEF FNtr(n$)
3260   REM Shot explosions and alien shots are see-through
3270   IF n$="SX" OR n$="AS" THEN =1
3280   IF LEN(n$)=2 AND INSTR("RUV",LEFT$(n$,1))>0 THEN =1
3290 =0
3300 DEF PROCbk(t%)
3310   REM Unlit pixels are black, or see-through when t% is 1
3320   IF t%=1 THEN BK$=FNpx0$ ELSE BK$=PX$(BL%)
3330 ENDPROC
3340 DEF FNpx0$
3350   LOCAL i%,s$
3360   FOR i%=1 TO SCL%
3370     s$=s$+CHR$(0)+CHR$(0)+CHR$(0)+CHR$(0)
3380   NEXT
3390 =s$
3400 DEF FNrc(n$,r%,c%)
3410   IF n$="SD" THEN =FNsh(r%)
3420 =c%
3430 DEF FNsh(r%)
3440   REM Shield colours, lightest at the top
3450   IF r%>=11 THEN =GL%
3460   IF r%>=5 THEN =GN%
3470 =GD%
3480 DEF PROClit(n$,r%,c%)
3490   LIT$=PX$(FNrc(n$,r%,c%))
3500 ENDPROC
3510 DEF PROCrd
3520   LOCAL n$,w%,h%,b$
3530   RESTORE 18000
3540   NI%=0
3550   REPEAT
3560     READ n$,w%,h%,b$
3570     IF w%>0 THEN PROCreg(n$,w%,h%,b$)
3580   UNTIL w%=0
3590   PROCvr
3600 ENDPROC
3610 DEF FNqn$(i%)
3620   REM Alien shot shapes: R, U or V for the kind, then 0 to 3
3630 =MID$("RUV",1+i% DIV 4,1)+STR$(i% MOD 4)
3640 DEF PROCvr
3650   REM Coloured aliens, explosions, digits and shots
3660   LOCAL r%,f%,i%,id%
3670   AB%=NI%+1:AXB%=AB%+10:MK%=AB%+11:YB%=AB%+12:QM%=YB%+10:AM%=QM%+12
3680   XS%=FNid("SX"):XA%=FNid("AX"):SDI%=FNid("SD")
3690   FOR r%=0 TO 4
3700     FOR f%=0 TO 1
3710       PROCsz(FNid(FNal$(r%,f%)),FNai(r%,f%),CH%)
3720     NEXT
3730   NEXT
3740   PROCsz(XA%,AXB%,CH%)
3750   PROCsz(FNid("AS"),AM%,8)
3760   FOR i%=0 TO 11
3770     PROCsz(FNid(FNqn$(i%)),QM%+i%,8)
3780   NEXT
3790   PROCsz(XS%,MK%,HT%(XS%))
3800   FOR i%=0 TO 9
3810     id%=FNid(STR$(i%))
3820     PROCsz(id%,YB%+i%,HT%(id%))
3830     GI%(1,ASC("0")+i%)=YB%+i%
3840   NEXT
3850   FOR r%=0 TO 2
3860     FOR f%=0 TO 1
3870       PROCext(r%,f%)
3880     NEXT
3890   NEXT
3900 ENDPROC
3910 DEF PROCsz(src%,dst%,hp%)
3920   WD%(dst%)=WD%(src%):HT%(dst%)=hp%
3930 ENDPROC
3940 DEF PROCext(t%,f%)
3950   REM First and last lit columns of an alien
3960   LOCAL x%,id%
3970   id%=FNid(CHR$(65+t%)+STR$(f%))
3980   SI%(t%,f%)=id%
3990   LMN%(t%,f%)=15:LMX%(t%,f%)=0
4000   FOR x%=0 TO 15
4010     IF DB%(id%,x%)<>0 AND x%<LMN%(t%,f%) THEN LMN%(t%,f%)=x%
4020     IF DB%(id%,x%)<>0 THEN LMX%(t%,f%)=x%
4030   NEXT
4040 ENDPROC
4050 DEF FNhx(h$)
4060   REM Hex to byte by hand, as the built-in way crashes ADL 1.03
4070   LOCAL d$
4080   d$="0123456789ABCDEF"
4090 =16*(INSTR(d$,LEFT$(h$,1))-1)+INSTR(d$,RIGHT$(h$,1))-1
4100 DEF PROCreg(n$,w%,h%,b$)
4110   REM ADL 1.03 won't take ASC() inside a subscript, so use c%
4120   LOCAL k%,c%
4130   NI%=NI%+1
4140   NM$(NI%)=n$:WD%(NI%)=w%:HT%(NI%)=h%
4150   IF LEN(n$)=1 THEN c%=ASC(n$):GI%(0,c%)=NI%
4160   FOR k%=0 TO LEN(b$) DIV 2-1
4170     DB%(NI%,k%)=FNhx(MID$(b$,2*k%+1,2))
4180   NEXT
4190 ENDPROC
4200 DEF PROCdefs
4210   REM AX gets loaded below at cell size, so skip it here
4220   LOCAL i%,r%,f%
4230   FOR i%=NA%+1 TO NI%
4240     IF i%<>XA% THEN PROCup(i%,i%,FNcl(NM$(i%)),FNtr(NM$(i%)))
4250   NEXT
4260   FOR r%=0 TO 4
4270     FOR f%=0 TO 1
4280       PROCup(FNid(FNal$(r%,f%)),FNai(r%,f%),FNrk(r%),0)
4290     NEXT
4300   NEXT
4310   PROCup(XA%,AXB%,OG%,0)
4320   PROCup(FNid("AS"),AM%,BL%,1)
4330   FOR i%=0 TO 11
4340     PROCup(FNid(FNqn$(i%)),QM%+i%,BL%,1)
4350   NEXT
4360   PROCup(XS%,MK%,BL%,1)
4370   FOR i%=0 TO 9
4380     PROCup(FNid(STR$(i%)),YB%+i%,YE%,0)
4390   NEXT
4400 ENDPROC
4410 DEF FNrow$(id%,r%)
4420   REM One row of a shape (the shield has 2 bytes a column)
4430   LOCAL x%,k%,m%,bpc%,s$
4440   IF r%>=HT%(id%) THEN =STRING$(WD%(id%),BK$)
4450   bpc%=(HT%(id%)+7) DIV 8
4460   k%=r% DIV 8
4470   m%=PW%(r% MOD 8)
4480   FOR x%=0 TO WD%(id%)-1
4490     IF DB%(id%,x%*bpc%+k%) AND m% THEN s$=s$+LIT$ ELSE s$=s$+BK$
4500   NEXT
4510 =s$
4520 DEF PROCup(src%,dst%,c%,t%)
4530   REM Load bitmap. Black pixels wipe the old image unless t% is 1
4540   LOCAL r%
4550   PROCbk(t%)
4560   VDU 23,27,0,dst%
4570   VDU 23,27,1,FNpw(dst%);FNph(dst%);
4580   FOR r%=HT%(dst%)-1 TO 0 STEP -1
4590     PROClit(NM$(src%),r%,c%)
4600     PROCout(FNrow$(src%,r%))
4610   NEXT
4620 ENDPROC
4630 DEF PROCout(s$)
4640   LOCAL i%
4650   FOR i%=1 TO SCL%
4660     PRINT s$;
4670   NEXT
4680 ENDPROC
4690 DEF FNtb(k%)
4700   REM Firing columns for the plunger and squiggly shots, ROM table at 1D00
4710 =FNhx(MID$("0107010101040B01060301010B090208020B04070A",2*k%+1,2))
4720 DEF PROCev
4730   REM Engine events in ?ev%: 16 score, 32 new wave
4740   REM Also ?ev2%: 1 ships, 2 game over, 4 hi-score, 8 new game
4750   LOCAL e%,g%
4760   e%=?ev%:g%=?ev2%
4770   IF (e% AND 32)<>0 THEN PROCfld
4780   IF (e% AND 16)<>0 OR (g% AND 12)<>0 THEN PROCsco
4790   IF (g% AND 8)<>0 THEN PROCfld:PROCtxt(72,192,"         ",0)
4800   IF (g% AND 9)<>0 THEN PROCliv
4810   IF (g% AND 2)<>0 THEN PROCgo
4820   ?ev%=e% AND 15:?ev2%=0
4830 ENDPROC
4840 DEF PROCef
4850   REM Set up the engine and the first wave
4860   LOCAL i%,t%,f%,k%
4870   FOR i%=0 TO 139
4880     blk%?i%=0
4890   NEXT
4900   IP%=FNid("PL"):IS%=FNid("SH")
4910   blk%?0=16:?ca%=55:?idc%=IP%:?ids%=IS%:?idsx%=XS%:?idmk%=MK%:?idax%=AXB%:?ida%=AB%:?wv%=1:?om%=0
4920   FOR t%=0 TO 2
4930     FOR f%=0 TO 1
4940       lmn%?(2*t%+f%)=LMN%(t%,f%):lmx%?(2*t%+f%)=LMX%(t%,f%)
4950       FOR k%=0 TO 15
4960         shp%?(32*t%+16*f%+k%)=DB%(SI%(t%,f%),k%)
4970       NEXT
4980     NEXT
4990   NEXT
5000   FOR k%=0 TO 7
5010     msk%?k%=DB%(XS%,k%)
5020   NEXT
5030   FOR k%=0 TO 175
5040     sm0%?k%=DB%(SDI%,k% MOD 44)
5050   NEXT
5060   wt%?0=&60:wt%?1=&50:wt%?2=&48:wt%?3=&48:wt%?4=&48:wt%?5=&40:wt%?6=&40:wt%?7=&40
5070   PROCmv(tpl%,CHR$(23)+CHR$(27)+CHR$(0)+CHR$(0)+CHR$(23)+CHR$(27)+CHR$(3)+STRING$(4,CHR$(0)))
5080   PROCmv(tpl%+16,CHR$(18)+CHR$(0)+CHR$(0)+CHR$(25)+CHR$(4)+STRING$(4,CHR$(0))+CHR$(25)+CHR$(101)+STRING$(4,CHR$(0)))
5090   PROCmv(tpl%+32,CHR$(23)+CHR$(27)+CHR$(4)+CHR$(0)+CHR$(23)+CHR$(27)+CHR$(13)+STRING$(4,CHR$(0)))
5100   ?lv%=3:?afe%=1:qb%?22=6:qb%?7=0:qb%?15=1:qb%?23=2:?uc2%=6
5110   ?idq%=FNid("R0"):?idqm%=QM%:?idaw%=FNid("AS"):?idam%=AM%:?idb1%=FNid("K1"):?idu%=FNid("UFO")
5120   FOR k%=0 TO 11
5130     FOR t%=0 TO 2
5140       asp%?(3*k%+t%)=DB%(FNid(FNqn$(k%)),t%)
5150     NEXT
5160   NEXT
5170   FOR k%=0 TO 5
5180     ash%?k%=DB%(FNid("AS"),k%)
5190   NEXT
5200   FOR k%=0 TO 15
5210     pls%?k%=DB%(IP%,k%)
5220   NEXT
5230   FOR k%=0 TO 20
5240     tbl%?k%=FNtb(k%)
5250   NEXT
5260   PROCp3(mp%,0)
5270   CALL getmap
5280   CALL newwave
5290 ENDPROC
5300 DEF PROCmv(a%,s$)
5310   REM Fixed bytes of the VDU templates
5320   LOCAL k%,c%
5330   FOR k%=1 TO LEN(s$)
5340     c%=ASC(MID$(s$,k%,1))
5350     a%?(k%-1)=c%
5360   NEXT
5370 ENDPROC
5380 DEF PROCp3(a%,v%)
5390   REM Store a 24-bit address
5400   ?a%=v% AND 255
5410   a%?1=(v% DIV 256) AND 255
5420   a%?2=(v% DIV 65536) AND 255
5430 ENDPROC
5440 DEF PROCeng
5450   REM The engine. CALL frame does a whole frame. Bytes of blk%:
5460   REM 0 cx ship X, 1 mv moved, 2 bs shot state, 3 bx 4 by shot X and Y
5470   REM 5 bt explosion timer, 6 fb fire bounce, 7 sd shot drawn, 8 ev events
5480   REM 9 km keys, 10 om output (0 VDP, 1 out%), 11 mp key map, 14 ol length
5490   REM 17 rx 18 ry ref alien, 19 dr direction (1/255), 20 pd drop, 21 bp bump
5500   REM 22 ci cursor, 23 rf frame, 24 ca drawn, 25 nl aliens, 26 iv invaded
5510   REM 27 wv wave, 28 wc wait, 29 hx 30 hy last hit, 31 sc 34 hi (3 bytes)
5520   REM 37-42 bitmap ids, 43-62 work space, the rest are named in PROCenl
5530   REM ev bits: 1, 2 shot and alien explosion, 4, 8 wipe them
5540   REM al% alive (55, then a 1), af% frame last drawn (255 none)
5550   REM lmn% lmx% lit columns, shp% aliens, msk% blast, sm% shields (4x22x2)
5560   REM sm0% new shields, wt% start heights, tpl% VDU: 0 blit, 16 wipe, 32 move
5570   REM DE points at the output in every routine
5580   PROCenl
5590   FOR PASS%=0 TO 2 STEP 2
5600     P%=code%
5610     PROCea
5620     PROCeb
5630     PROCec
5640     PROCed
5650     PROCee
5660     PROCef1
5670     PROCef2:PROCeg:PROCeh:PROCei
5680   NEXT
5690 ENDPROC
5700 DEF PROCenl
5710   REM Names used by the assembler
5720   REM Code and data share one block. pad% stops it ending in the last 256
5730   REM bytes of a 64K segment ("DIM space"). Keep the 7700 the same as DIM mem%
5740   LOCAL d%
5750   DIM d% 3
5760   IF ((d%+4+7700) AND 65535)>=&FF00 THEN DIM pad% 512
5770   DIM mem% 7700
5780   code%=mem%:blk%=mem%+6400:out%=mem%+6540:al%=mem%+6730:af%=mem%+6790:lmn%=mem%+6850:lmx%=mem%+6860:shp%=mem%+6870
5790   msk%=mem%+6970:sm%=mem%+6980:sm0%=mem%+7160:wt%=mem%+7340:tpl%=mem%+7350:asp%=mem%+7400:ash%=mem%+7440:pls%=mem%+7450:tmk%=mem%+7600
5800   gm%=mem%+7470:tbl%=mem%+7500:scb%=mem%+7521:ufc%=mem%+7536:dgi%=mem%+7560:gcr%=mem%+7570:ufx%=mem%+7573:ucd1%=mem%+7574:ucd2%=mem%+7575:gcr2%=mem%+7576
5810   cx%=blk%:mv%=blk%+1:bs%=blk%+2:bx%=blk%+3:by%=blk%+4:bt%=blk%+5:fb%=blk%+6:sd%=blk%+7:ev%=blk%+8:km%=blk%+9
5820   om%=blk%+10:mp%=blk%+11:ol%=blk%+14:rx%=blk%+17:ry%=blk%+18:dr%=blk%+19:pd%=blk%+20:bp%=blk%+21:ci%=blk%+22
5830   rf%=blk%+23:ca%=blk%+24:nl%=blk%+25:iv%=blk%+26:wv%=blk%+27:wc%=blk%+28:hx%=blk%+29:hy%=blk%+30:sc%=blk%+31:hi%=blk%+34
5840   idc%=blk%+37:ids%=blk%+38:idsx%=blk%+39:idmk%=blk%+40:idax%=blk%+41:ida%=blk%+42
5850   wx%=blk%+43:wy%=blk%+44:th%=blk%+45:ti%=blk%+46:tx%=blk%+47:ty%=blk%+48:tr%=blk%+49:tc%=blk%+50:ts%=blk%+51
5860   tn%=blk%+52:tm%=blk%+53:tj%=blk%+54:tf%=blk%+55:tax%=blk%+56:tay%=blk%+57:tlx%=blk%+58:tly%=blk%+59:tsb%=blk%+60
5870   tdx%=blk%+61:tdy%=blk%+62:prx%=blk%+63:pry%=blk%+64:trx%=blk%+65:try%=blk%+66
5880   lv%=blk%+67:xt%=blk%+68:gs%=blk%+69:gt%=blk%+70:sl%=blk%+71:fq%=blk%+72:dc%=blk%+73:dt%=blk%+74:df%=blk%+75:afe%=blk%+76
5890   qr%=blk%+77:ev2%=blk%+78:qb%=blk%+80:idq%=blk%+104:idqm%=blk%+105:idaw%=blk%+106:idam%=blk%+107:idb1%=blk%+108:ues%=blk%+109:us%=blk%+131:usx%=blk%+132:uud%=blk%+133:ut%=blk%+134:uc%=blk%+135:uc2%=blk%+136:up%=blk%+137:ush%=blk%+138:un%=blk%+139
5900   tqi%=blk%+110:tqj%=blk%+111:tqr%=blk%+112:tb0%=blk%+113:tb1%=blk%+114:tb2%=blk%+115:tqm%=blk%+116:tpr%=blk%+117
5910   tqk%=blk%+118:tqn%=blk%+119:trt%=blk%+120:tcc2%=blk%+121:tcr2%=blk%+122:tqc%=blk%+123:tqh%=blk%+124:tcn%=blk%+125:idu%=blk%+129:tcc%=blk%+127:tcr%=blk%+128
5920 ENDPROC
5930 DEF PROCea
5940   REM Shared helpers
5950   [OPT PASS%
5960   .idx
5970   PUSH BC:LD BC,0:LD C,A:ADD HL,BC
5980   POP BC:RET
5990   .divrc
6000   LD B,0
6010   .dv1
6020   CP 11:JR C,dv2:SUB 11:INC B
6030   JR dv1
6040   .dv2
6050   LD C,A:RET
6060   .bmask
6070   LD B,A:LD A,1:INC B
6080   .bm1
6090   DEC B:RET Z
6100   ADD A,A:JR bm1
6110   .scrx
6120   LD HL,0:LD L,A:ADD HL,HL:PUSH BC
6130   LD BC,96:ADD HL,BC:POP BC:RET
6140   .scry
6150   LD HL,248:OR A:SBC HL,BC:LD BC,0
6160   LD C,A:OR A:SBC HL,BC:ADD HL,HL
6170   RET
6180   .scrxy
6190   LD A,C:LD (ty%),A:LD A,B:CALL scrx
6200   PUSH HL:LD BC,0:LD A,(th%):LD C,A
6210   LD A,(ty%):CALL scry:PUSH HL:POP BC
6220   POP HL:RET
6230   .eblit
6240   LD (tpl%+3),A:LD A,L:LD (tpl%+7),A:LD A,H
6250   LD (tpl%+8),A:LD A,C:LD (tpl%+9),A:LD A,B
6260   LD (tpl%+10),A:LD HL,tpl%:LD BC,11:LDIR
6270   RET
6280   .blitxy
6290   LD (ti%),A:CALL scrxy:LD A,(ti%):JR eblit
6300   .bl4
6310   PUSH AF:LD A,4:LD (th%),A:POP AF
6320   JR blitxy
6330   .bl8
6340   PUSH AF:LD A,8:LD (th%),A:POP AF
6350   JR blitxy
6360   .bl16
6370   PUSH AF:LD A,16:LD (th%),A:POP AF
6380   JR blitxy
6390   .ewipe
6400   LD A,L:LD (tpl%+21),A:LD A,H:LD (tpl%+22),A
6410   LD A,C:LD (tpl%+23),A:LD A,B:LD (tpl%+24),A
6420   PUSH BC:LD BC,0:LD A,(wx%):LD C,A
6430   ADD HL,BC:POP BC:LD A,L:LD (tpl%+27),A
6440   LD A,H:LD (tpl%+28),A:LD HL,0:LD A,(wy%)
6450   LD L,A:ADD HL,BC:LD A,L:LD (tpl%+29),A
6460   LD A,H:LD (tpl%+30),A:LD HL,tpl%+16:LD BC,15
6470   LDIR:RET
6480   .wipexy
6490   CALL scrxy:JR ewipe
6500   .send
6510   LD HL,out%:EX DE,HL:OR A:SBC HL,DE
6520   LD (ol%),HL:PUSH HL:POP BC:LD A,B
6530   OR C:RET Z
6540   LD A,(om%):OR A:RET NZ
6550   LD HL,out%:RST.LIS &18:RET
6560   .getmap
6570   LD A,&1E:RST.LIS &08:LD (mp%),IX:RET
6580   ]
6590 ENDPROC
6600 DEF PROCeb
6610   REM Keys, cannon and fire
6620   [OPT PASS%
6630   .keys
6640   LD IX,(mp%):LD C,0:LD A,(IX+3):AND 2
6650   JR NZ,kl:LD A,(IX+12):AND 2:JR Z,kr0
6660   .kl
6670   SET 0,C
6680   .kr0
6690   LD A,(IX+15):AND 2:JR NZ,kr:LD A,(IX+8)
6700   AND 4:JR Z,kf0
6710   .kr
6720   SET 1,C
6730   .kf0
6740   LD A,(IX+12):AND 4:JR Z,kq0:SET 2,C
6750   .kq0
6760   LD A,(IX+2):AND 1:JR Z,kdone:SET 3,C
6770   .kdone
6780   LD A,C:LD (km%),A:RET
6790   .cannon
6800   XOR A:LD (mv%),A:LD A,(km%):AND 3
6810   CP 1:JR Z,mleft:CP 2:RET NZ
6820   LD A,(cx%):CP 185:RET NC
6830   INC A:JR mset
6840   .mleft
6850   LD A,(cx%):CP 17:RET C
6860   DEC A
6870   .mset
6880   LD (cx%),A:LD A,1:LD (mv%),A:RET
6890   .fire
6900   LD A,(bs%):OR A:RET NZ
6910   LD A,(km%):AND 4:JR NZ,fpress:LD (fb%),A
6920   RET
6930   .fpress
6940   LD A,(fb%):OR A:RET NZ
6950   LD A,1:LD (bs%),A:LD (fb%),A:LD A,(cx%)
6960   ADD A,8:LD (bx%),A:LD A,40:LD (by%),A
6970   RET
6980   ]
6990 ENDPROC
7000 DEF PROCec
7010   REM Player shot, hits and shields
7020   [OPT PASS%
7030   .shot
7040   LD A,(bs%):CP 1:JR NZ,sh2:LD A,2
7050   LD (bs%),A:RET
7060   .sh2
7070   CP 2:JR Z,mvs:CP 3:JR Z,exp
7080   CP 5:JR Z,exp:RET
7090   .mvs
7100   LD A,(by%):ADD A,4:LD (by%),A:CP 216
7110   JR NC,shx:CALL col:OR A:RET Z
7120   CP 3:JP Z,ush:CP 2:JR NZ,hit:CALL shx:LD A,(tqh%)
7130   CALL iyk:LD A,(IY+0):CP 1:RET NZ
7140   LD A,2:LD (IY+0),A:RET
7150   .shx
7160   LD A,3:LD (bs%),A:LD A,16:LD (bt%),A
7170   LD A,(ev%):OR 1:LD (ev%),A:RET
7180   .exp
7190   LD A,(bt%):DEC A:LD (bt%),A:RET NZ
7200   LD A,(bs%):CP 3:JR NZ,exp5:LD A,(ev%)
7210   OR 4:LD (ev%),A:LD A,(bx%):SUB 3
7220   LD B,A:LD A,(by%):SUB 2:LD C,A
7230   CALL smk:XOR A:LD (bs%),A:CALL ucnt:RET
7240   .exp5
7250   LD A,(ev%):OR 8:LD (ev%),A:XOR A
7260   LD (bs%),A:CALL ucnt:RET
7270   .hit
7280   CALL setcur:LD A,(bx%):LD B,A:LD A,(by%)
7290   LD C,A:CALL cell:CP 255:JR Z,hit2
7300   LD (ti%),A:LD HL,al%:CALL idx:LD A,(HL)
7310   CP 1:JR NZ,hit2:LD A,(ti%):JR kill
7320   .hit2
7330   LD A,(bs%):CP 2:RET NZ
7340   JP shx
7350   .kill
7360   LD (ti%),A:LD HL,al%:CALL idx:LD (HL),0
7370   LD A,(nl%):DEC A:LD (nl%),A:LD A,(ti%)
7380   CALL divrc:LD A,B:LD (tr%),A:LD A,C
7390   LD (tc%),A:LD A,(tr%):SRL A:INC A
7400   CALL sadd
7500   .kl2
7510   LD A,(ti%):LD HL,ci%:CP (HL):JR C,kcur
7520   CALL setprev:JR kpos
7530   .kcur
7540   CALL setcur
7550   .kpos
7560   LD A,(tc%):ADD A,A:ADD A,A:ADD A,A
7570   ADD A,A:LD HL,trx%:ADD A,(HL):LD (hx%),A
7580   LD A,(tr%):ADD A,A:ADD A,A:ADD A,A
7590   ADD A,A:LD HL,try%:ADD A,(HL):LD (hy%),A
7600   LD B,A:LD A,(hx%):LD C,B:LD B,A
7610   CALL clc:LD A,5:LD (bs%),A:LD A,16
7620   LD (bt%),A:LD A,(ev%):OR 18:LD (ev%),A
7630   RET
7640   .cell
7650   LD A,C:ADD A,6:LD C,A:LD A,(try%)
7660   CP C:JP NC,cxno
7670   LD A,(trx%):CP 128:JR NC,cx1:CP B:JP NC,cxno
7680   .cx1
7690   LD A,C:LD HL,try%:SUB (HL):DEC A
7700   SRL A:SRL A:SRL A:SRL A
7710   CP 5:JP NC,cxno
7720   LD (tr%),A:LD A,B:LD HL,trx%:SUB (HL)
7730   DEC A:SRL A:SRL A:SRL A
7740   SRL A:CP 11:JP NC,cxno
7750   LD (tc%),A:LD A,(tr%):LD B,A:LD C,11
7760   MLT BC:LD A,C:LD HL,tc%:ADD A,(HL)
7770   RET
7780   .cxno
7790   LD A,255:RET
7800   .col
7810   CALL uscol:OR A:RET NZ:LD A,(bx%):LD B,A:LD A,(by%):LD C,A
7820   CALL shh:OR A:JR Z,col2:LD A,1
7830   RET
7840   .col2
7850   CALL qh:CP 255:JR Z,col2b:LD (tqh%),A
7860   LD A,2:RET
7870   .col2b
7880   CALL setcur:LD A,(bx%):LD B,A:LD A,(by%)
7890   LD C,A:CALL cell:CP 255:JR Z,col3
7900   LD HL,ci%:CP (HL):JR NC,col3:CALL alh
7910   OR A:RET NZ
7920   .col3
7930   CALL setprev:LD A,(bx%):LD B,A:LD A,(by%)
7940   LD C,A:CALL cell:CP 255:JR Z,col4
7950   LD HL,ci%:CP (HL):JR C,col4:JP alh
7960   .col4
7970   XOR A:RET
7980   .setcur
7990   LD A,(rx%):LD (trx%),A:LD A,(ry%):LD (try%),A
8000   RET
8010   .setprev
8020   LD A,(prx%):LD (trx%),A:LD A,(pry%):LD (try%),A
8030   RET
8040   .alh
8050   LD (ti%),A:LD HL,al%:CALL idx:LD A,(HL)
8060   OR A:JP Z,alh0
8070   LD A,(ti%):LD HL,af%:CALL idx:LD A,(HL)
8080   CP 255:JP Z,alh0
8090   LD (tf%),A:LD A,(ti%):CALL divrc:LD A,B
8100   LD (tr%),A:LD A,C:ADD A,A:ADD A,A
8110   ADD A,A:ADD A,A:LD HL,trx%:ADD A,(HL)
8120   LD (tax%),A:LD A,(tr%):ADD A,A:ADD A,A
8130   ADD A,A:ADD A,A:LD HL,try%:ADD A,(HL)
8140   LD (tay%),A:LD A,(bx%):LD HL,tax%:SUB (HL)
8150   JP C,alh0
8160   CP 16:JP NC,alh0
8170   LD (tlx%),A:LD A,(tr%):SRL A:ADD A,A
8180   LD HL,tf%:ADD A,(HL):ADD A,A:ADD A,A
8190   ADD A,A:ADD A,A:LD HL,shp%:CALL idx
8200   LD A,(tlx%):CALL idx:LD A,(HL):LD (tsb%),A
8210   LD A,(by%):LD HL,tay%:SUB (HL):LD (tly%),A
8220   LD A,4:LD (tn%),A
8230   .alh2
8240   LD A,(tly%):CP 8:JR NC,alh3:CALL bmask
8250   LD B,A:LD A,(tsb%):AND B:JP NZ,alh1
8260   .alh3
8270   LD A,(tly%):INC A:LD (tly%),A:LD A,(tn%)
8280   DEC A:LD (tn%),A:JR NZ,alh2
8290   .alh0
8300   XOR A:RET
8310   .alh1
8320   LD A,1:RET
8330   .shaddr
8340   LD A,B:SUB 32:JP C,sa0
8350   LD B,A:LD A,C:SUB 48:JP C,sa0
8360   CP 16:JP NC,sa0
8370   LD (tr%),A:LD A,B:LD L,0
8380   .sa1
8390   CP 45:JR C,sa2:SUB 45:INC L
8400   JR sa1
8410   .sa2
8420   LD (tc%),A:LD A,L:LD (ts%),A:CP 4
8430   JP NC,sa0
8440   LD A,(tc%):CP 22:JP NC,sa0
8450   LD HL,0:LD BC,22:LD A,(ts%):OR A
8460   JR Z,sa4
8470   .sa3
8480   ADD HL,BC:DEC A:JR NZ,sa3
8490   .sa4
8500   LD BC,0:LD A,(tc%):LD C,A:ADD HL,BC
8510   ADD HL,HL:LD BC,sm%:ADD HL,BC:LD A,(tr%)
8520   LD C,A:LD A,1:RET
8530   .sa0
8540   XOR A:RET
8550   .sl
8560   CALL shaddr:OR A:RET Z
8570   LD A,C:CP 8:JR C,sl1:INC HL
8580   SUB 8
8590   .sl1
8600   CALL bmask:LD B,A:LD A,(HL):AND B
8610   RET Z
8620   LD A,1:RET
8630   .shh
8640   LD A,C:ADD A,3:CP 48:JR C,shh0
8650   LD A,C:CP 64:JR NC,shh0:LD A,4
8660   LD (tn%),A
8670   .shl
8680   PUSH BC:CALL sl:POP BC:OR A
8690   JR NZ,shh1:INC C:LD A,(tn%):DEC A
8700   LD (tn%),A:JR NZ,shl
8710   .shh0
8720   XOR A:RET
8730   .shh1
8740   LD A,1:RET
8750   .pc
8760   CALL shaddr:OR A:RET Z
8770   LD A,C:CP 8:JR C,pc1:INC HL
8780   SUB 8
8790   .pc1
8800   CALL bmask:CPL:LD B,A:LD A,(HL)
8810   AND B:LD (HL),A:RET
8820   .smk
8830   LD HL,msk%:LD A,8
8840   .smkp
8850   LD (tmk%),HL:LD (tcn%),A:LD A,B:LD (tx%),A
8860   LD A,C:LD (ty%),A:XOR A:LD (ti%),A
8870   .smk1
8880   LD HL,(tmk%):LD A,(ti%):CALL idx:LD A,(HL)
8890   LD (tm%),A:XOR A:LD (tj%),A
8900   .smk2
8910   LD A,(tj%):CALL bmask:LD B,A:LD A,(tm%)
8920   AND B:JR Z,smk3:LD A,(tx%):LD B,A
8930   LD A,(ti%):ADD A,B:LD B,A:LD A,(ty%)
8940   LD C,A:LD A,(tj%):ADD A,C:LD C,A
8950   PUSH BC:CALL pc:POP BC:CALL pcg
8960   .smk3
8970   LD A,(tj%):INC A:LD (tj%),A:CP 8
8980   JR C,smk2:LD A,(ti%):INC A:LD (ti%),A
8990   LD HL,tcn%:CP (HL):JR C,smk1:RET
9000   .clc
9010   LD A,C:CP 64:RET NC
9020   CP 33:RET C
9030   LD A,B:LD (tx%),A:LD A,C:LD (ty%),A
9040   XOR A:LD (ti%),A
9050   .cc1
9060   XOR A:LD (tj%),A
9070   .cc2
9080   LD A,(tx%):LD B,A:LD A,(ti%):ADD A,B
9090   LD B,A:LD A,(ty%):LD C,A:LD A,(tj%)
9100   ADD A,C:LD C,A:CALL pc:LD A,(tj%)
9110   INC A:LD (tj%),A:CP 16:JR C,cc2
9120   LD A,(ti%):INC A:LD (ti%),A:CP 16
9130   JR C,cc1:RET
9140   .smr
9150   PUSH DE:LD DE,sm%:LD HL,sm0%:LD BC,176
9160   LDIR:POP DE:RET
9170   ]
9180 ENDPROC
9190 DEF PROCed
9200   REM Alien rack, drawing, invasion and waves
9210   [OPT PASS%
9220   .go
9230   LD A,(gs%):OR A:JR NZ,go0:LD A,(iv%)
9240   OR A:JR NZ,go0:LD A,(bs%):CP 5
9250   JR Z,go0:LD A,(nl%):OR A:JR Z,go0
9260   LD A,1:RET
9270   .go0
9280   XOR A:RET
9290   .nx
9300   LD HL,al%:CALL idx:LD C,A
9310   .nx1
9320   LD A,(HL):OR A:JR NZ,nx2:INC HL
9330   INC C:JR nx1
9340   .nx2
9350   LD A,C:RET
9360   .cur
9370   LD A,(ci%):CALL nx:LD (ca%),A:CP 55
9380   JR NZ,cur1:CALL mra:XOR A:CALL nx
9390   LD (ca%),A
9400   .cur1
9410   LD A,(ca%):CP 55:RET NC
9420   INC A:LD (ci%),A:RET
9430   .dlt
9440   LD A,(dr%):CP 1:JR Z,dl1:LD A,254
9450   RET
9460   .dl1
9470   LD A,(nl%):CP 1:JR NZ,dl2:LD A,3
9480   RET
9490   .dl2
9500   LD A,2:RET
9510   .mra
9520   LD A,(rx%):LD (prx%),A:LD A,(ry%):LD (pry%),A
9530   LD A,(ry%):LD HL,pd%:SUB (HL):LD (ry%),A
9540   XOR A:LD (pd%),A:LD A,(bp%):CP 1
9550   JR NZ,mra1:LD A,(dr%):NEG:LD (dr%),A
9560   XOR A:LD (bp%),A
9570   .mra1
9580   CALL dlt:LD HL,rx%:ADD A,(HL):LD (rx%),A
9590   LD A,(rf%):XOR 1:LD (rf%),A:RET
9600   .inv
9610   LD A,(ca%):CP 55:RET NC
9620   CALL divrc:LD A,B:ADD A,A:ADD A,A
9630   ADD A,A:ADD A,A:LD HL,ry%:ADD A,(HL)
9640   CP 40:RET NC
9650   LD A,1:LD (iv%),A:RET
9660   .rack
9670   CALL cur:CALL inv:LD A,(iv%):OR A
9680   RET NZ
9690   LD A,(ca%):CP 55:RET NC
9700   .dal
9710   LD A,(ca%):CALL divrc:LD A,B:LD (tr%),A
9720   LD A,C:ADD A,A:ADD A,A:ADD A,A
9730   ADD A,A:LD HL,rx%:ADD A,(HL):LD (tdx%),A
9740   LD A,(tr%):ADD A,A:ADD A,A:ADD A,A
9750   ADD A,A:LD HL,ry%:ADD A,(HL):LD (tdy%),A
9760   LD A,(tr%):ADD A,A:LD HL,rf%:ADD A,(HL)
9770   LD HL,ida%:ADD A,(HL):LD HL,tdx%:LD B,(HL)
9780   INC HL:LD C,(HL):CALL bl16:LD A,(ca%)
9790   LD HL,af%:CALL idx:LD A,(rf%):LD (HL),A
9800   CALL bmp:LD A,(tdx%):LD B,A:LD A,(tdy%)
9810   LD C,A:JP clc
9820   .bmp
9830   LD A,(tr%):SRL A:ADD A,A:LD HL,rf%
9840   ADD A,(HL):LD C,A:LD A,(dr%):CP 1
9850   JR NZ,bm2:LD HL,lmx%:LD A,C:CALL idx
9860   LD A,(HL):LD HL,tdx%:ADD A,(HL):CP 213
9870   RET C
9880   JR bumpset
9890   .bm2
9900   LD HL,lmn%:LD A,C:CALL idx:LD A,(HL)
9910   LD HL,tdx%:ADD A,(HL):CP 10:RET NC
9920   .bumpset
9930   LD A,1:LD (bp%),A:LD A,8:LD (pd%),A
9940   RET
9950   .win
9960   LD A,(nl%):OR A:RET NZ
9970   LD A,(bs%):OR A:RET NZ
9980   LD A,(wc%):INC A:LD (wc%),A:CP 48
9990   RET C
10000   LD A,(wv%):INC A:LD (wv%),A:CALL newwave
10010   XOR A:LD (sd%),A:LD A,(ev%):OR 32
10020   LD (ev%),A:RET
10030   .newwave
10040   LD HL,al%:LD B,55:LD A,1
10050   .nw1
10060   LD (HL),A:INC HL:DJNZ nw1:LD (HL),A
10070   LD HL,af%:LD B,55:LD A,255
10080   .nw2
10090   LD (HL),A:INC HL:DJNZ nw2:LD HL,gm%
10100   LD B,28:LD A,255
10110   .nw5
10120   LD (HL),A:INC HL:DJNZ nw5:LD A,55
10130   LD (nl%),A:LD A,24:LD (rx%),A:LD A,(wv%)
10140   CP 1:JR NZ,nw3:LD A,&78:JR nw4
10150   .nw3
10160   SUB 2:AND 7:LD HL,wt%:CALL idx
10170   LD A,(HL)
10180   .nw4
10190   LD (ry%),A:LD (pry%),A:LD A,24:LD (prx%),A
10200   LD A,1:LD (dr%),A:XOR A:LD (pd%),A
10210   LD (bp%),A:LD (ci%),A:LD (rf%),A:LD (wc%),A
10220   LD (iv%),A:JP smr
10230   ]
10240 ENDPROC
10250 DEF PROCee
10260   REM One frame, then send it to the VDP
10270   [OPT PASS%
10280   .frame
10290   LD DE,out%:LD A,(sd%):OR A:JR Z,nowipe
10300   LD A,4:LD (th%),A:LD A,1:LD (wx%),A
10310   LD A,7:LD (wy%),A:LD A,(bx%):LD B,A
10320   LD A,(by%):LD C,A:CALL wipexy:XOR A
10330   LD (sd%),A
10340   .nowipe
10350   CALL keys:LD A,(gs%):OR A:JR NZ,noin
10360   LD A,(sl%):OR A:JR NZ,noin:CALL cannon
10370   CALL fire:JR inok
10380   .noin
10390   XOR A:LD (mv%),A
10400   .inok
10410   LD A,(sl%):OR A:JR Z,fs1:DEC A
10420   LD (sl%),A
10430   .fs1
10440   LD A,(fq%):OR A:JR Z,fs2:DEC A
10450   LD (fq%),A
10460   .fs2
10470   CALL shot:CALL uct:CALL qts:CALL go:OR A
10480   CALL NZ,rack:CALL win:CALL pl:LD A,(ev%)
10490   AND 8:JR Z,ev1:LD A,16:LD (th%),A
10500   LD A,31:LD (wx%),A:LD (wy%),A:LD HL,hx%
10510   LD B,(HL):INC HL:LD C,(HL):CALL wipexy
10520   .ev1
10530   LD A,(ev%):AND 4:JR Z,ev2:LD A,(idmk%)
10540   CALL blexp
10550   .ev2
10560   LD A,(ev%):AND 1:JR Z,ev3:LD A,(idsx%)
10570   CALL blexp
10580   .ev3
10590   LD A,(ev%):AND 2:JR Z,ev4:LD A,(idax%)
10600   LD HL,hx%:LD B,(HL):INC HL:LD C,(HL)
10610   CALL bl16
10620   .ev4
10630   LD A,(ev%):AND &F0:LD (ev%),A:LD A,(mv%)
10640   OR A:JR Z,nocan:LD A,(cx%):LD B,A
10650   LD C,32:LD A,(idc%):CALL bl8
10660   .nocan
10670   LD A,(bs%):OR A:JR Z,noshot:CP 3
10680   JR NC,noshot:LD A,(bx%):LD B,A:LD A,(by%)
10690   LD C,A:LD A,(ids%):CALL bl4:LD A,1
10700   LD (sd%),A
10710   .noshot
10720   JP send
10730   .blexp
10740   PUSH AF:LD A,(bx%):SUB 3:LD B,A
10750   LD A,(by%):SUB 2:LD C,A:POP AF
10760   JP bl8
10770   ]
10780 ENDPROC
10790 DEF PROCef1
10800   REM Alien shot at IX: status, steps, image, X, Y, blast count, table pos, number
10810   [OPT PASS%
10820   .ixk
10830   LD IX,qb%:LD C,A:ADD A,A:ADD A,A
10840   ADD A,A:LD BC,0:LD C,A
10850   ADD IX,BC:RET
10860   .iyk
10870   LD IY,qb%:LD C,A:ADD A,A:ADD A,A
10880   ADD A,A:LD BC,0:LD C,A
10890   ADD IY,BC:RET
10900   .qimg
10910   LD A,(IX+7):LD C,A:ADD A,A:ADD A,A
10920   LD B,A:ADD A,A:ADD A,B:LD B,A
10930   LD A,(IX+2):ADD A,A:ADD A,(IX+2):ADD A,B
10940   LD HL,asp%:JP idx
10950   .qidw
10960   LD A,(IX+7):ADD A,A:ADD A,A:ADD A,(IX+2)
10970   LD HL,idq%:ADD A,(HL):RET
10980   .qidm
10990   LD A,(IX+7):ADD A,A:ADD A,A:ADD A,(IX+2)
11000   LD HL,idqm%:ADD A,(HL):RET
11010   .qdw
11020   CALL qidw:JR qdr
11030   .qwp
11040   CALL qidm
11050   .qdr
11060   LD B,(IX+3):LD C,(IX+4):JP bl8
11070   .rate
11080   LD HL,(sc%):LD BC,200:OR A:SBC HL,BC
11090   LD A,48:RET C
11100   LD HL,(sc%):LD BC,1000:OR A:SBC HL,BC
11110   LD A,16:RET C
11120   LD HL,(sc%):LD BC,2000:OR A:SBC HL,BC
11130   LD A,11:RET C
11140   LD HL,(sc%):LD BC,3000:OR A:SBC HL,BC
11150   LD A,8:RET C
11160   LD A,7:RET
11170   .fcc
11180   LD HL,rx%:LD B,A:LD A,(HL):CP 128:LD A,B:JR NC,fc1
11190   CP (HL):JR C,fc0:JR Z,fc0
11200   .fc1
11210   SUB (HL):DEC A:SRL A:SRL A
11220   SRL A:SRL A:CP 11:RET C
11230   LD A,10:RET
11240   .fc0
11250   XOR A:RET
11260   .qok
11270   LD A,(afe%):OR A:JR Z,qn:LD A,(fq%)
11280   OR A:JR NZ,qn:LD A,(gs%):OR A
11290   JR NZ,qn:LD A,(IX+7):CP 2:JR NZ,qg2:LD A,(us%):OR A:JR NZ,qn
11300   .qg2 LD A,(IX+7):CP 1:JR NZ,qo1:LD A,(nl%):CP 2:JR C,qn
11310   .qo1
11320   CALL rate:LD (trt%),A:XOR A:LD (tqj%),A
11330   .qo2
11340   LD A,(tqj%):CP (IX+7):JR Z,qo3:CALL iyk
11350   LD A,(IY+0):OR A:JR Z,qo3:LD A,(trt%)
11360   CP (IY+1):JR NC,qn
11370   .qo3
11380   LD A,(tqj%):INC A:LD (tqj%),A:CP 3
11390   JR C,qo2:LD A,1:RET
11400   .qn
11410   XOR A:RET
11420   .qts
11430   LD A,(gs%):CP 3:RET NC
11440   LD A,(qr%):PUSH AF:INC A:CP 3
11450   JR C,qt1:XOR A
11460   .qt1
11470   LD (qr%),A:POP AF:CALL ixk:LD A,(IX+0):PUSH AF:LD A,(qr%):OR A:CALL Z,ust:POP AF
11480   OR A:JP Z,qs
11490   CP 1:JP Z,qm
11500   CP 2:JP Z,qe
11510   CP 3:JP Z,qx
11520   RET
11530   .qs
11540   CALL qok:OR A:RET Z
11550   LD A,(IX+7):OR A:JR NZ,qs1:LD A,(cx%)
11560   ADD A,8:CALL fcc:JR qs3
11570   .qs1
11580   LD A,(IX+6):LD (tn%),A:LD HL,tbl%:CALL idx
11590   LD A,(HL):DEC A:LD (tcc2%),A:LD A,(tn%)
11600   INC A:LD (IX+6),A:LD B,A:LD A,(IX+7)
11610   CP 1:JR NZ,qs2:LD A,B:CP 16
11620   JR C,qs4:XOR A:LD (IX+6),A:JR qs4
11630   .qs2
11640   LD A,B:CP 21:JR C,qs4:LD A,6
11650   LD (IX+6),A
11660   .qs4
11670   LD A,(tcc2%)
11680   .qs3
11690   LD (tcc2%),A:XOR A:LD (tcr2%),A
11700   .qs5
11710   LD A,(tcr2%):LD B,A:LD C,11:MLT BC
11720   LD A,C:LD HL,tcc2%:ADD A,(HL):LD HL,al%
11730   CALL idx:LD A,(HL):OR A:JR NZ,qs6
11740   LD A,(tcr2%):INC A:LD (tcr2%),A:CP 5
11750   JR C,qs5:RET
11760   .qs6
11770   LD A,(tcc2%):ADD A,A:ADD A,A:ADD A,A
11780   ADD A,A:LD HL,rx%:ADD A,(HL):ADD A,7
11790   LD (IX+3),A:LD A,(tcr2%):ADD A,A:ADD A,A
11800   ADD A,A:ADD A,A:LD HL,ry%:ADD A,(HL)
11810   SUB 10:LD (IX+4),A:LD A,1:LD (IX+0),A
11820   XOR A:LD (IX+1),A:LD (IX+2),A:JP qdw
11830   .qm
11840   CALL qwp:LD A,(IX+2):INC A:AND 3
11850   LD (IX+2),A:INC (IX+1):LD A,(nl%):CP 9
11860   LD A,4:JR NC,qm1:LD A,5
11870   .qm1
11880   LD C,A:LD A,(IX+4):SUB C:LD (IX+4),A
11890   CP 21:JR C,qm2:XOR A:LD (tqm%),A
11900   CALL qc:LD (tqc%),A:JR qm3
11910   .qm2
11920   LD A,1:LD (tqc%),A
11930   .qm3
11940   CALL qdw:LD A,(tqc%):OR A:RET Z
11950   LD A,2:LD (IX+0),A:LD A,(tqc%):AND 2
11960   JR Z,qm4:LD A,(bs%):CP 1:JR Z,qm5
11970   CP 2:JR NZ,qm4
11980   .qm5
11990   PUSH IX:CALL shx:POP IX
12000   .qm4
12010   LD A,(IX+4):CP 30:RET C
12020   CP 39:RET NC
12030   JP phit
12040   .qe
12050   CALL qwp:LD A,1:LD (tqm%),A:CALL qc
12060   LD A,(IX+3):SUB 2:LD B,A:LD A,(IX+4)
12070   SUB 2:LD C,A:LD A,(idaw%):CALL bl8
12080   LD A,3:LD (IX+0),A:LD (IX+5),A:RET
12090   .qx
12100   DEC (IX+5):RET NZ
12110   LD A,(IX+3):SUB 2:LD B,A:LD A,(IX+4)
12120   SUB 2:LD C,A:PUSH BC:LD A,(idam%)
12130   CALL bl8:POP BC:LD HL,ash%:LD A,6
12140   CALL smkp:XOR A:LD (IX+0),A:RET
12150   .qc
12160   CALL qimg:LD A,(HL):LD (tb0%),A:INC HL
12170   LD A,(HL):LD (tb1%),A:INC HL:LD A,(HL)
12180   LD (tb2%),A:XOR A:LD (tqr%),A:LD (tqi%),A
12190   .qc1
12200   LD HL,tb0%:LD A,(tqi%):CALL idx:LD A,(HL)
12210   LD (tm%),A:XOR A:LD (tqj%),A
12220   .qc2
12230   LD A,(tqj%):CALL bmask:LD B,A:LD A,(tm%)
12240   AND B:JR Z,qc3:LD A,(IX+3):LD HL,tqi%
12250   ADD A,(HL):LD B,A:LD A,(IX+4):LD HL,tqj%
12260   ADD A,(HL):LD C,A:LD A,(tqm%):OR A
12270   JR NZ,qc4:CALL qp:LD HL,tqr%:OR (HL)
12280   LD (HL),A:JR qc3
12290   .qc4
12300   CALL pc
12310   .qc3
12320   LD A,(tqj%):INC A:LD (tqj%),A:CP 8
12330   JR C,qc2:LD A,(tqi%):INC A:LD (tqi%),A
12340   CP 3:JR C,qc1:LD A,(tqr%):RET
12350   .qp
12360   XOR A:LD (tpr%),A:PUSH BC:CALL sl
12370   POP BC:OR A:JR Z,qp1:LD A,1
12380   LD (tpr%),A
12390   .qp1
12400   LD A,(gs%):OR A:JR NZ,qp2:PUSH BC
12410   CALL cn:POP BC:OR A:JR Z,qp2
12420   LD A,1:LD (tpr%),A
12430   .qp2
12440   LD A,(bs%):CP 1:JR Z,qp3:CP 2
12450   JR NZ,qp4
12460   .qp3
12470   LD A,(bx%):CP B:JR NZ,qp4:LD A,C
12480   LD HL,by%:SUB (HL):JR C,qp4:CP 4
12490   JR NC,qp4:LD A,(tpr%):OR 2:LD (tpr%),A
12500   .qp4
12510   XOR A:LD (tqk%),A
12520   .qp5
12530   LD A,(tqk%):CP (IX+7):JR Z,qp6:PUSH IX
12540   CALL iyk:POP IX:PUSH BC:CALL ql
12550   POP BC:OR A:JR Z,qp6:LD A,(tpr%)
12560   OR 4:LD (tpr%),A
12570   .qp6
12580   LD A,(tqk%):INC A:LD (tqk%),A:CP 3
12590   JR C,qp5:LD A,(tpr%):RET
12600   .cn
12610   LD A,B:LD HL,cx%:SUB (HL):JR C,cn0
12620   CP 16:JR NC,cn0:LD (tcc%),A:LD A,C
12630   SUB 32:JR C,cn0:CP 8:JR NC,cn0
12640   LD (tcr%),A:LD HL,pls%:LD A,(tcc%):CALL idx
12650   LD A,(tcr%):CALL bmask:LD B,A
12660   LD A,(HL):AND B:RET Z
12670   LD A,1:RET
12680   .cn0
12690   XOR A:RET
12700   .ql
12710   LD A,(IY+0):CP 1:JR Z,ql1:CP 2
12720   JR NZ,ql0
12730   .ql1
12740   LD A,B:SUB (IY+3):JR C,ql0:CP 3
12750   JR NC,ql0:LD (tcc%),A:LD A,C:SUB (IY+4)
12760   JR C,ql0:CP 8:JR NC,ql0:LD (tcr%),A
12770   PUSH IX:PUSH IY:POP IX:CALL qimg
12780   POP IX:LD A,(tcc%):CALL idx
12790   LD A,(tcr%):CALL bmask:LD B,A
12800   LD A,(HL):AND B
12810   RET Z
12820   LD A,1:RET
12830   .ql0
12840   XOR A:RET
12850   .qh
12860   XOR A:LD (tqk%),A
12870   .qh1
12880   LD A,(tqk%):CALL iyk:LD A,4:LD (tqn%),A
12890   LD A,(bx%):LD B,A:LD A,(by%):LD C,A
12900   .qh2
12910   PUSH BC:CALL ql:POP BC:OR A
12920   JR NZ,qh3:INC C:LD A,(tqn%):DEC A
12930   LD (tqn%),A:JR NZ,qh2:LD A,(tqk%):INC A
12940   LD (tqk%),A:CP 3:JR C,qh1:LD A,255
12950   RET
12960   .qh3
12970   LD A,(tqk%):RET
12980   ]
12990 ENDPROC
13000 DEF PROCef2
13010   REM Player hit, game over, new game and ground
13020   [OPT PASS%
13030   .phit
13040   LD A,(gs%):OR A:RET NZ
13050   LD A,1:LD (gs%),A:LD A,12:LD (dc%),A
13060   LD A,5:LD (dt%),A:XOR A:LD (df%),A
13070   LD (mv%),A:LD A,(cx%):LD B,A:LD C,32
13080   LD A,(idb1%):JP bl8
13090   .pl
13100   LD A,(gs%):OR A:JR NZ,pl1:LD A,(iv%)
13110   OR A:RET Z
13120   XOR A:LD (lv%),A:LD A,(ev2%):OR 1
13130   LD (ev2%),A:JP go2
13140   .pl1
13150   CP 1:JP Z,dy:CP 3:JP Z,pl3
13160   RET
13190   .pl3
13200   LD A,(gt%):DEC A:LD (gt%),A:RET NZ
13210   LD A,4:LD (gs%),A:RET
13220   .dy
13230   LD A,(dt%):DEC A:LD (dt%),A:RET NZ
13240   LD A,5:LD (dt%),A:LD A,(dc%):DEC A
13250   LD (dc%),A:LD A,(df%):XOR 1:LD (df%),A
13260   LD A,(dc%):OR A:JP Z,dd:LD A,(idb1%)
13270   LD HL,df%:ADD A,(HL):LD HL,cx%:LD B,(HL)
13280   LD C,32:JP bl8
13290   .dd
13300   LD A,8:LD (th%),A:LD A,31:LD (wx%),A
13310   LD A,15:LD (wy%),A:LD A,(cx%):LD B,A
13320   LD C,32:CALL wipexy:LD A,(lv%):DEC A
13330   LD (lv%),A:LD A,(ev2%):OR 1:LD (ev2%),A
13340   LD A,(lv%):OR A:JP Z,go2:LD A,(iv%)
13350   OR A:JP NZ,go2:LD A,16:LD (cx%),A
13360   LD A,1:LD (mv%),A:LD A,128:LD (sl%),A
13370   LD A,176:LD (fq%),A:XOR A:LD (gs%),A
13380   RET
13390   .go2
13400   LD A,3:LD (gs%),A:LD A,120:LD (gt%),A
13410   LD A,(ev2%):OR 6:LD (ev2%),A:LD HL,(sc%)
13420   LD BC,(hi%):OR A:SBC HL,BC:RET C
13430   RET Z
13440   LD HL,(sc%):LD (hi%),HL:RET
13450   .newgame
13460   LD HL,0:LD (sc%),HL:LD A,3:LD (lv%),A
13470   XOR A:LD (xt%),A:LD (gs%),A:LD (gt%),A
13480   LD (sl%),A:LD (fq%),A:LD (mv%),A:LD (bs%),A
13490   LD (bt%),A:LD (sd%),A:LD (qr%),A:LD A,1
13500   LD (wv%),A:LD (fb%),A:LD A,16:LD (cx%),A
13510   LD IX,qb%:XOR A:LD (IX+0),A:LD (IX+8),A
13520   LD (IX+16),A:LD (IX+14),A:LD A,6:LD (IX+22),A:LD (uc2%),A:XOR A:LD (ues%),A:LD (us%),A:LD (usx%),A
13530   LD (uud%),A:LD (ut%),A:LD (uc%),A:LD (up%),A:LD (ush%),A:LD (un%),A:CALL newwave:LD A,(ev2%):OR 8:LD (ev2%),A
13540   RET
13550   .pcg
13560   LD A,C:CP 16:RET NZ
13570   LD A,B:CP 224:RET NC
13580   SRL A:SRL A:SRL A:LD HL,gm%
13590   CALL idx:LD A,B:AND 7:CALL bmask
13600   CPL:LD C,A:LD A,(HL):AND C
13610   LD (HL),A:RET
13620   ]
13630 ENDPROC
13640 DEF PROCeg
13650 REM The saucer only starts on the squiggly shot's turn
13660   [OPT PASS%
13670   .uct
13680   LD HL,0:LD A,(uc%):LD L,A:LD A,(uc2%):LD H,A
13690   LD A,H:OR L:RET Z
13700   LD A,(ry%):CP 120:RET NC
13710   DEC HL
13720   LD A,L:LD (uc%),A:LD A,H:LD (uc2%),A
13730   LD A,H:OR L:RET NZ
13740   LD A,1:LD (up%),A:RET
13750   .usp
13760   LD A,(us%):OR A:RET NZ
13770   LD A,(up%):OR A:RET Z
13780   LD A,(IX+0):OR A:RET NZ
13790   LD A,(nl%):CP 8:RET C
13800   XOR A:LD (up%),A:LD (uc%),A:LD A,6:LD (uc2%),A
13810   LD A,1:LD (us%),A:LD A,(ush%):AND 1:JR Z,usp1
13820   LD A,9:LD (usx%),A:LD B,A:LD A,2:JR usp2
13830   .usp1
13840   LD A,192:LD (usx%),A:LD B,A:LD A,254
13850   .usp2
13860   LD (uud%),A:LD A,(idu%):LD C,208:JP bl8
13870   .ucnt
13880   LD A,(ush%):INC A:LD (ush%),A
13890   LD A,(un%):INC A:CP 15:JR C,ucn1:XOR A
13900   .ucn1
13910   LD (un%),A:RET
13920   ]
13930 ENDPROC
13940 DEF PROCeh
13950   REM Saucer state: 0 none, 1 moving, 2 exploding
13960   [OPT PASS%
13970   .ust
13980   LD A,(us%)
13990   OR A:JR Z,ust0
14000   CP 1:JR Z,ust1:CP 2:JP Z,uea
14010   RET
14020   .ust0
14030   CALL usp:RET
14040   .ust1
14050   CALL uxy:RET
14060   .uxy
14070   LD A,8:LD (th%),A
14080   LD A,47:LD (wx%),A
14090   LD A,15:LD (wy%),A
14100   LD A,(usx%):LD B,A
14110   LD C,208
14120   CALL wipexy
14130   LD A,(usx%):LD HL,uud%:ADD A,(HL):LD (usx%),A
14140   CP 8:JR C,uxg
14150   CP 193:JR NC,uxg
14160   LD A,(usx%):LD B,A
14170   LD C,208
14180   LD A,(idu%):JP bl8
14190   .uxg
14200   XOR A:LD (us%),A
14210   RET
14220   ]
14230 ENDPROC
14240 DEF PROCei
14250   REM Saucer tables, hits, explosion and score
14260   LOCAL k%
14270   REM Saucer scores / 10 (15 of them), then the red and white GCOL bytes
14280   scb%?0=10:scb%?1=5:scb%?2=5:scb%?3=10:scb%?4=15:scb%?5=10:scb%?6=10
14290   scb%?7=5:scb%?8=30:scb%?9=10:scb%?10=10:scb%?11=10:scb%?12=5
14300   scb%?13=15:scb%?14=10
14310   FOR k%=0 TO 23
14320     ufc%?k%=DB%(FNid("UFO"),k%)
14330   NEXT
14340   FOR k%=0 TO 9
14350     dgi%?k%=GI%(0,48+k%)
14360   NEXT
14370   gcr%?0=18:gcr%?1=0:gcr%?2=RD%:gcr2%?0=18:gcr2%?1=0:gcr2%?2=WH%
14380   ufx%?0=FNid("UFOX")
14390   [OPT PASS%
14400   .uscol
14410     LD A,(us%):CP 1:JR NZ,usm0
14420     LD A,(by%):CP 206:JR C,usm0
14430     LD A,(usx%):LD B,A:LD A,(bx%):SUB B:CP 24:JR NC,usm0
14440     LD HL,ufc%:CALL idx
14450     LD A,(by%):SUB 208:LD (tly%),A:LD A,4:LD (tn%),A
14460   .uc1
14470     LD A,(tly%):CP 8:JR NC,uc3:CALL bmask
14480     LD B,A:LD A,(HL):AND B:JP NZ,ushit
14490   .uc3
14500     LD A,(tly%):INC A:LD (tly%),A:LD A,(tn%):DEC A:LD (tn%),A:JR NZ,uc1
14510     XOR A:RET
14520   .usm0
14530     XOR A:RET
14540   .ushit
14550     LD A,3:RET
14560   .ush
14570     LD A,2:LD (us%),A:LD A,32:LD (ut%),A
14590     XOR A:LD (bs%),A:CALL ucnt
14600     LD A,(un%):LD HL,scb%:CALL idx:LD A,(HL):LD (ues%),A:LD B,0
14610   .ush1
14620     CP 10:JR C,ush2:SUB 10:INC B:JR ush1
14630   .ush2
14640     LD (ucd1%),A:LD A,B:LD (ucd2%),A:RET
14650   .uea
14660     LD A,(ut%):SUB 1:LD (ut%),A
14670     CP 31:JR NZ,ue31
14680     LD HL,gcr%:LD BC,3:LDIR
14690     LD A,(usx%):LD B,A:LD C,208:LD A,(ufx%):CALL bl8
14700   .ue31
14710     LD A,(ut%):CP 24:JP NZ,ue24
14720     LD A,(ues%):CALL sadd
14730     LD A,(ev%):OR 16:LD (ev%),A
14810     LD HL,gcr2%:LD BC,3:LDIR
14820     LD A,(usx%):LD B,A:LD C,208:LD HL,dgi%:LD A,(ucd2%):CALL idx:LD A,(HL):CALL bl8
14830     LD A,(usx%):ADD A,8:LD B,A:LD C,208:LD HL,dgi%:LD A,(ucd1%):CALL idx:LD A,(HL):CALL bl8
14840     LD A,(usx%):ADD A,16:LD B,A:LD C,208:LD HL,dgi%:XOR A:CALL idx:LD A,(HL):CALL bl8
14850   .ue24
14860     LD A,(ut%):OR A:JR Z,ue0:RET
14870   .ue0
14880     LD A,8:LD (th%),A:LD A,47:LD (wx%),A:LD A,15:LD (wy%),A
14890     LD A,(usx%):LD B,A:LD C,208:CALL wipexy
14900     XOR A:LD (us%),A:LD (ues%),A:RET
14910   .sadd LD BC,0:LD C,A:LD B,10:MLT BC
14920     LD HL,(sc%):ADD HL,BC:LD (sc%),HL:LD BC,(hi%):OR A
14930     SBC HL,BC:JR C,sad1:JR Z,sad1:LD HL,(sc%):LD (hi%),HL
14940   .sad1 LD HL,(sc%):LD BC,1500:OR A:SBC HL,BC
14950     JR C,sad2:LD A,(xt%):OR A:JR NZ,sad2
14960     INC A:LD (xt%),A:LD A,(lv%):INC A
14970     LD (lv%),A:LD A,(ev2%):OR 1:LD (ev2%),A
14980   .sad2 RET
14990   ]
15000 ENDPROC
15010 DEF PROCmn
15020   REM Title screen, then a game, until Q
15030   REPEAT
15040     PROCts:IF DR%=1 THEN IF (?km% AND 8)=0 THEN PROCdm ELSE DR%=0
15050     IF DR%=2 THEN DR%=0 ELSE PROCmx:IF (?km% AND 8)=0 THEN PROCnw:PROCgm:IF SNA%<>0 THEN PROCsna(0)
15060   UNTIL (?km% AND 8)<>0
15070 ENDPROC
15080 DEF PROCts
15090   REM Space starts a game once you've let go of it, Q quits
15100   LOCAL w%
15110   IF MP%=0 THEN PROCmi ELSE PROCmu
15120   PROCtt:PROCpk:w%=1
15130   REPEAT
15140     CALL keys:IF (?SNB% AND 32)<>SNP% THEN PROCsnm
15150     IF (?km% AND 4)=0 THEN w%=0
15160     PROCmu:PROCta:IF DEBUG%=1 THEN PROCdbg
15170     *FX 19
15180   UNTIL (w%=0 AND (?km% AND 4)<>0) OR (?km% AND 8)<>0 OR DR%=1
15190 ENDPROC
15200 DEF PROCnw
15210   REM The new game's events redraw the play area, score and ships
15220   CALL newgame
15230   PROCev:PROCsni
15240 ENDPROC
15250 DEF PROCtt
15260   REM Start the title from the top
15270   PROCbar(0,YG%+1,AW%,SY%-YG%-1,BL%)
15280   SS%=0
15290   IF TS%(2)=0 THEN TS%(2)=FNid("UFO"):TS%(3)=FNai(4,0):TS%(4)=FNai(2,0):TS%(5)=FNai(0,0)
15300   TP%=0:TC%=0:TI%=0:TK%=1
15310   TN%=0:TF%(3)=0:TF%(4)=0:TF%(5)=0:GA%=0
15320 ENDPROC
15330 DEF PROCdm
15340   REM Demo mode. It skips empty columns and ones under a shield
15350   LOCAL f%,d%,r%,s%,h%,l%,k%,v%,w%,x%,t%,g%,a%:DK%=mem%+7620:r%=!mp% AND &FFFFFF:s%=!sc% AND &FFFFFF:h%=!hi% AND &FFFFFF:l%=?lv%:v%=SNV%(7):w%=SNV%(8)
15360   PROCp3(mp%,DK%):FOR k%=0 TO 15:DK%?k%=0:NEXT:SNV%(7)=v%*DV% DIV 100:SNV%(8)=w%*DV% DIV 100:DC%=VAL(MID$("06348",DN%+1,1)):DD%=1+2*(DC%>3):DN%=(DN%+1) MOD 5:DF%=0:PROCnw:PROCtxt(176,YL%,"DEMO",0)
15370   REPEAT
15380     IF (f% AND 3)=0 THEN a%=al%?DC%+al%?(DC%+11)+al%?(DC%+22)+al%?(DC%+33)+al%?(DC%+44):t%=?rx%+16*DC%:t%=t%+(t%<17)*(t%-17)+(t%>185)*(t%-185):a%=a%*-((t%+19) MOD 45>21 AND (t%+23) MOD 45>21):IF a%=0 THEN PROCdt
15390     IF (f% AND 3)=0 THEN t%=?rx%+16*DC%:t%=t%+(t%<17)*(t%-17)+(t%>185)*(t%-185):x%=?cx%:g%=-(?bs%=0 AND a%<>0 AND ABS(x%-t%)<=2 AND DF%=0):DF%=g%:DK%?8=-4*(x%<t%-2):DK%?12=-2*(x%>t%+2)+4*g%:IF g%=1 THEN PROCdt
15400     CALL frame:f%=f%+1:d%=d% OR ?gs%<>0:IF (?ev% AND 48)<>0 OR ?ev2%<>0 THEN PROCev
15410     PROCsnf:PROCmu:IF DEBUG%=1 THEN PROCdbg
15420     *FX 19
15430   UNTIL f%>=DT% OR (d%<>0 AND ?gs%<>1) OR (?(r%+12) AND 4)<>0 OR (?(r%+2) AND 1)<>0
15440   PROCde(r%,s%,h%,l%,v%,w%):ENDPROC
15450 DEF PROCtf
15460   REM Flap the title aliens once their line has started
15470   LOCAL k%:FOR k%=3 TO 5:IF TI%>=k% THEN TF%(k%)=1-TF%(k%):IF k%<>GA% THEN PROCspr(FNai(2*(5-k%),TF%(k%)),TQ%(k%),TY%(k%))
15480   NEXT
15490 ENDPROC
15500 DEF PROCsnv
15510   REM Sound volume 0-127, pitch in Hz, length in frames (0 plays until stopped)
15520   LOCAL i%
15530   DIM SNS%(6),SNV%(8),SNQ%(6),SNL%(6),SNT%(3),SNH%(15),SNE%(15),MQ%(1,255),ML%(1,255),MZ%(1),MI%(1)
15540   SNN%=0:SNA%=0:SNM%=0:SNB%=0:SNX%=1000000000:SNP%=0:SNK%=0:SNF%=0:SNC%=52
15550   SNT%(0)=160:SNT%(1)=150:SNT%(2)=140:SNT%(3)=130
15560   SNV%(0)=70:SNL%(0)=4:SNV%(1)=45:SNQ%(1)=520
15570   SNV%(2)=55:SNQ%(2)=1500:SNL%(2)=12:SNV%(3)=70:SNL%(3)=16
15580   SNV%(4)=90:SNL%(4)=60:SNV%(5)=60:SNQ%(5)=1100:SNL%(5)=100
15590   SNV%(6)=60:SNQ%(6)=330:SNL%(6)=255:SNV%(7)=50:SNV%(8)=60
15600   REM March speed by aliens left, from the arcade ROM at 1A11 and 1A21
15610   FOR i%=0 TO 15
15620     SNH%(i%)=FNhx(MID$("322B241C16110D0A0807060504030201",2*i%+1,2))
15630     SNE%(i%)=FNhx(MID$("342E27221C181513100E0D0C0B090705",2*i%+1,2))
15640   NEXT:PROCml:PROCtv
15650 ENDPROC
15660 DEF PROCsnu
15670   REM Turn on channels 3 to 8, then give each channel a wave and ADSR
15680   LOCAL c%
15690   FOR c%=3 TO 8:PROCaw(FNsnh$(c%,8)):NEXT
15720   PROCsnl(0,1,2,60,100,20)
15730   PROCsnl(1,3,20,0,127,40):PROCaw(FNsny$(1,20,1,40,6,-40,6))
15740   PROCsnl(2,0,0,0,127,30):PROCaw(FNsny$(2,40,0,-90,12,0,0))
15750   PROCsnl(3,4,0,150,0,20):PROCsnl(4,4,0,700,0,40)
15760   PROCsnl(5,1,0,0,127,30):PROCaw(FNsny$(5,100,0,-22,32,0,0))
15770   PROCsnl(6,0,0,1500,0,60):PROCaw(FNsny$(6,80,0,120,3,180,3)):PROCsnl(7,0,2,40,90,25):PROCsnl(8,1,2,0,127,25)
15780 ENDPROC
15790 DEF PROCsnl(c%,w%,a%,d%,s%,r%)
15800   PROCaw(FNsnh$(c%,4)+CHR$(w%)):PROCaw(FNsnr$(c%,a%,d%,s%,r%))
15810 ENDPROC
15820 DEF FNsnh$(c%,m%)
15830 =CHR$(23)+CHR$(0)+CHR$(133)+CHR$(c%)+CHR$(m%)
15840 DEF FNsnw$(n%)
15850 =CHR$(n% AND 255)+CHR$((n% AND 65535) DIV 256)
15860 DEF FNsnn$(c%,v%,f%,d%)
15870 =FNsnh$(c%,0)+CHR$(v%)+FNsnw$(f%)+FNsnw$(d%)
15880 DEF FNsnz$(c%)
15890 =FNsnh$(c%,2)+CHR$(0)
15900 DEF FNsnr$(c%,a%,d%,s%,r%)
15910 =FNsnh$(c%,6)+CHR$(1)+FNsnw$(a%)+FNsnw$(d%)+CHR$(s%)+FNsnw$(r%)
15920 DEF FNsny$(c%,st%,ct%,a1%,n1%,a2%,n2%)
15930   LOCAL s$,p%
15940   p%=1:IF n2%>0 THEN p%=2
15950   s$=FNsnh$(c%,7)+CHR$(1)+CHR$(p%)+CHR$(ct%)+FNsnw$(st%)+FNsnw$(a1%)+FNsnw$(n1%)
15960   IF n2%>0 THEN s$=s$+FNsnw$(a2%)+FNsnw$(n2%)
15970 =s$
15980 DEF PROCaw(a$)
16030   PRINT a$;
16040 ENDPROC
16050 DEF PROCas(a$)
16060   IF SNM%=0 THEN PROCaw(a$)
16070 ENDPROC
16080 DEF FNsnk
16090 =?bs%+8*?gs%+64*(blk%?131)+256*?lv%+65536*?wv%
16100 DEF FNsnd(n%)
16120   LOCAL i%
16130   i%=0
16140   REPEAT
16150     i%=i%+1
16160   UNTIL i%>15 OR n%>=SNH%(i%-1)
16170 =SNE%(i%-1)
16180 DEF PROCsnp(c%,f%)
16200   PROCas(FNsnn$(c%,SNV%(c%),f%,65535)):SNA%=1
16210   IF SNL%(c%)>0 THEN SNS%(c%)=SNF%+SNL%(c%):IF SNS%(c%)<SNX% THEN SNX%=SNS%(c%)
16220 ENDPROC
16230 DEF PROCsnf
16250   LOCAL k%
16260   IF (?SNB% AND 32)<>SNP% THEN PROCsnm
16270   SNF%=SNF%+1:k%=?bs%+8*?gs%+64*(blk%?131)+256*?lv%+65536*?wv%:IF SNF%>=SNX% THEN PROCsnx
16280   IF ?gs%=0 THEN IF ?nl%>0 THEN IF k% DIV 65536=SNK% DIV 65536 THEN SNC%=SNC%-1:IF SNC%<=0 THEN PROCsnp(0,SNT%(SNN%)):SNN%=(SNN%+1) AND 3:SNC%=FNsnd(?nl%)
16290   IF k%<>SNK% THEN PROCsne(k%):SNK%=k%
16310 ENDPROC
16320 DEF PROCdt
16330   DC%=DC%+DD%:IF DC%<0 OR DC%>10 THEN DD%=-DD%:DC%=DC%+2*DD%
16340 ENDPROC
16350 DEF PROCsne(k%)
16360   REM Start and stop sounds as the engine state k% changes from SNK%
16370   LOCAL b%,g%,u%,l%,w%,ob%,og%,ou%,oc%,ow%
16380   b%=k% AND 7:g%=(k% DIV 8) AND 7:u%=(k% DIV 64) AND 3:l%=(k% DIV 256) AND 255:w%=k% DIV 65536
16390   ob%=SNK% AND 7:og%=(SNK% DIV 8) AND 7:ou%=(SNK% DIV 64) AND 3:oc%=(SNK% DIV 256) AND 255:ow%=SNK% DIV 65536:IF u%=0 AND ou%=2 THEN PROCas(FNsnz$(5)):SNS%(5)=0
16400   IF (b%=1 OR b%=2) AND ob%=0 AND g%<3 THEN PROCsnp(2,SNQ%(2))
16410   IF b%=5 AND ob%<>5 AND g%<3 THEN PROCsnp(3,SNQ%(3))
16420   IF g%=1 AND og%=0 THEN PROCsnp(4,SNQ%(4))
16430   IF og%=1 AND g%=0 THEN PROCas(FNsnz$(4)+FNsnz$(6)):SNS%(4)=0:SNS%(6)=0
16440   IF u%<>1 AND ou%=1 THEN PROCas(FNsnz$(1))
16450   IF u%=1 AND ou%=0 AND g%<3 THEN PROCsnp(1,SNQ%(1))
16460   IF u%=2 AND ou%=1 AND g%<3 THEN PROCsnp(5,SNQ%(5))
16470   IF l%>oc% AND g%<3 THEN PROCsnp(6,SNQ%(6))
16480   IF w%<>ow% THEN SNC%=FNsnd(?nl%):SNN%=0
16490   IF g%=3 AND og%<>3 THEN PROCsna(0)
16500 ENDPROC
16510 DEF PROCsnx
16520   LOCAL c%
16530   SNX%=1000000000
16540   FOR c%=0 TO 6
16550     IF SNS%(c%)>0 AND SNS%(c%)<=SNF% THEN PROCas(FNsnz$(c%)):SNS%(c%)=0
16560     IF SNS%(c%)>0 AND SNS%(c%)<SNX% THEN SNX%=SNS%(c%)
16570   NEXT
16580 ENDPROC
16590 DEF PROCsna(r%)
16610   LOCAL c%,s$
16620   FOR c%=0 TO 6:s$=s$+FNsnz$(c%):SNS%(c%)=0:NEXT
16650   SNX%=1000000000:SNA%=0
16660   IF r%=1 THEN PROCaw(s$) ELSE PROCas(s$)
16670 ENDPROC
16680 DEF PROCsnm
16720   SNP%=?SNB% AND 32:IF SNP%<>0 THEN PROCsnt
16730 ENDPROC
16740 DEF PROCsnt
16750   SNM%=1-SNM%:IF SNM%=1 THEN PROCsna(1):IF MP%=1 THEN PROCaw(FNsnz$(7)+FNsnz$(8))
16760   IF SNM%=0 THEN IF blk%?131=1 THEN IF ?gs%<3 THEN PROCsnp(1,SNQ%(1))
16770 ENDPROC
16780 DEF PROCsni
16800   LOCAL c%
16810   FOR c%=0 TO 6:SNS%(c%)=0:NEXT
16840   SNX%=1000000000:SNA%=0:SNN%=0:SNC%=FNsnd(?nl%):SNK%=FNsnk
16850 ENDPROC
16860 DEF PROCsnb
16880   ON ERROR PROCsnh
16890   SNB%=(!mp% AND &FFFFFF)+12:PROCsnu:PROCsni
16900 ENDPROC
16910 DEF PROCsnh
16930   ON ERROR OFF
16940   PROCsna(1):PROCsnq:PROCsnr
16950 ENDPROC
16960 DEF PROCsnr
16970   REPORT:PRINT " at line ";ERL
16980   END
16990 ENDPROC
17000 DEF PROCsnq
17010   REM Reset the sound channels on the way out
17020   LOCAL c%,s$
17030   FOR c%=0 TO 8:s$=s$+FNsnh$(c%,10):NEXT
17060   FOR c%=3 TO 8:s$=s$+FNsnh$(c%,9):NEXT
17090   PROCaw(s$):ON ERROR OFF
17100 ENDPROC
17110 DEF PROCtv
17120   DIM TT$(11),TX%(5),TY%(5),TS%(5),TQ%(5),TF%(5)
17130   HN$="AGON INVADERS":TT$(1)="*SCORE ADVANCE TABLE*":TT$(2)="= ? MYSTERY":TT$(3)="= 30 POINTS":TT$(4)="= 20 POINTS":TT$(5)="= 10 POINTS"
17140   TT$(6)="Z OR LEFT     MOVE LEFT":TT$(7)="X OR RIGHT    MOVE RIGHT":TT$(8)="SPACE         FIRE":TT$(9)="M             MUTE":TT$(10)="Q             QUIT":TT$(11)="PRESS SPACE TO PLAY"
17150   TX%(0)=60:TX%(1)=28:TX%(2)=80:TX%(3)=80:TX%(4)=80:TX%(5)=80:TQ%(2)=52:TQ%(3)=56:TQ%(4)=56:TQ%(5)=56
17160   TY%(0)=200:TY%(1)=176:TY%(2)=152:TY%(3)=136:TY%(4)=120:TY%(5)=104
17170   HLD%=600:TP%=5:TC%=0:TR%=32:TN%=0:DT%=1800:DV%=40:DR%=0:DN%=0:LOCAL i%,x%:FOR i%=1 TO 9:x%=RND:NEXT:PL%=RND(12)-1:CK%=RND(4)+1:REM the first few RND values hardly vary, so skip them
17180 ENDPROC
17190 DEF PROCte
17200   REM Print the keys 5 letters at a time so the tune keeps up
17210   IF KL%<=11 THEN PROCtxt(16-20*(KL%=11)+8*KC%,156-12*KL%,MID$(TT$(KL%),KC%+1,5),0):KC%=KC%+5:IF KC%>=LEN(TT$(KL%)) THEN KL%=KL%+1:KC%=0
17220 ENDPROC
17230 DEF PROCss
17240   IF SS%=0 THEN PROCtxt(24,SY%,FNsc$(!sc% AND &FFFFFF),0):SS%=1 ELSE IF SS%=1 THEN PROCtxt(96,SY%,FNsc$(!hi% AND &FFFFFF),1):SS%=2
17250 ENDPROC
17260 DEF PROCta
17270   REM TP%: 0 type, 1 key list, 2 walk in, 3 letter drops, 4 walk off, 5 hold
17280   TC%=TC%+1:TN%=TN%+1:IF TN%>=TR% THEN TN%=0:PROCtf
17290   IF TP%=0 THEN IF TC%>=4 THEN TC%=0:PROCtl
17300   IF TP%=1 THEN PROCte:IF TC%>=30 THEN TP%=2:TC%=0:AX%=SO%-2:AF%=0:GA%=CK%:PROCbar(TQ%(CK%),TY%(CK%),16+SO%,8,BL%)
17310   IF TP%=2 THEN PROCtw
17320   IF TP%=3 THEN IF TC%>=4 THEN TC%=0:PROCtd
17330   IF TP%=4 THEN IF TC%>=2 THEN TC%=0:PROCto
17340   IF TP%=5 THEN IF TC%>=HLD% THEN IF (?((!mp% AND &FFFFFF)+12) AND 4)=0 THEN DR%=1
17350 ENDPROC
17360 DEF PROCtl
17370   REM Type the next letter
17380   LOCAL c$:IF SS%<2 THEN PROCss
17390   REPEAT
17400     IF TK%>LEN(TT$(TI%)) THEN TI%=TI%+1:TK%=1:IF TI%<=5 THEN IF TS%(TI%)<>0 THEN PROCspr(TS%(TI%),TQ%(TI%),TY%(TI%))
17410     c$=" ":IF TI%<=5 THEN c$=MID$(TT$(TI%),TK%,1):TK%=TK%+1
17420   UNTIL c$<>" " OR TI%>5
17430   IF TI%>5 THEN TP%=1:TC%=0:KL%=6:KC%=0 ELSE PROCtxt(TX%(TI%)+8*(TK%-2),TY%(TI%),c$,0)
17440 ENDPROC
17450 DEF PROCtw
17460   REM The alien pushes the letter in, taking turns to move
17470   IF TC%<2 AND AX%>=SO% THEN PROCbar(AX%+16,208,2,8,BL%):PROCtxt(AX%+18,208,GC$,0):IF AX%>=GW% THEN TP%=3:TC%=0:EY%=208
17480   IF TC%>=2 THEN TC%=0:PROCbar(AX%-SO%-2*(AX%<SO%),208,2,16,BL%):AX%=AX%+2:PROCspr(TS%(CK%)-(1-AF%)*(CK%>2),AX%-SO%,208):AF%=1-AF%
17490 ENDPROC
17500 DEF PROCpk:PL%=(PL%+FNrn(11)) MOD 12:GK%=PL%-(PL%>3):GC$=MID$(HN$,GK%+1,1):GX%=TX%(0)+8*GK%:GW%=GX%-18:TT$(0)=LEFT$(HN$,GK%)+" "+MID$(HN$,GK%+2):CK%=2+(CK%-2+FNrn(3)) MOD 4:SO%=-8*(CK%=2):ENDPROC
17510 DEF FNrn(n%) =RND(n%)
17520 DEF PROCtd
17530   REM Drop the letter into the gap
17540   PROCbar(GX%,EY%,8,8,BL%)
17550   EY%=EY%-3:IF EY%<200 THEN EY%=200
17560   PROCtxt(GX%,EY%,GC$,0)
17570   IF EY%=200 THEN TP%=4:TC%=0
17580 ENDPROC
17590 DEF PROCto
17600   REM Walk off to the right, then back into the list
17610   PROCbar(AX%-SO%,208,16+SO%,16,BL%)
17620   AX%=AX%+2:AF%=1-AF%
17630   IF AX%+16<=AW% THEN PROCspr(TS%(CK%)-AF%*(CK%>2),AX%-SO%,208) ELSE TP%=5:TC%=0:GA%=0:PROCspr(TS%(CK%)-TF%(CK%)*(CK%>2),TQ%(CK%),TY%(CK%))
17640 ENDPROC
17650 DEF PROCml
17660   REM Tune data is at the end: pitch in Hz (0 is a rest), length in frames
17670   LOCAL v%,i%
17680   RESTORE 18730
17690   READ MZ%(0),MZ%(1)
17700   FOR v%=0 TO 1
17710     FOR i%=0 TO MZ%(v%)-1:READ MQ%(v%,i%),ML%(v%,i%):NEXT
17720   NEXT
17730   MP%=0
17740 ENDPROC
17750 DEF PROCmi
17760   MI%(0)=0:MI%(1)=0:MA%=1:MC%=1:MP%=1:MT%=&3FFFFFFF
17770 ENDPROC
17780 DEF FNmt =TIME DIV 2
17790 DEF PROCmu
17800   IF MP%=0 THEN ENDPROC
17810   LOCAL d%:d%=FNmt-MT%:MT%=MT%+d%:IF d%<0 OR d%>60 THEN d%=1
17820   MA%=MA%-d%:IF MA%<=0 THEN PROCmq(0)
17830   MC%=MC%-d%:IF MC%<=0 THEN PROCmq(1)
17840 ENDPROC
17850 DEF PROCmq(v%)
17860   REM MA% and MC% count down to each voice's next note. Late ones are skipped or cut
17870   LOCAL i%,r%:IF v%=0 THEN r%=MA% ELSE r%=MC%
17880   REPEAT:i%=MI%(v%):r%=r%+ML%(v%,i%):MI%(v%)=(i%+1) MOD MZ%(v%):UNTIL r%>0
17890   IF v%=0 THEN MA%=r% ELSE MC%=r%
17900   IF r%>1 AND MQ%(v%,i%)>0 THEN PROCas(FNsnn$(7+v%,SNV%(7+v%),MQ%(v%,i%),16*r%-24))
17910 ENDPROC
17920 DEF PROCmx
17930   REM Stop the tune
17940   IF MP%=1 THEN PROCas(FNsnz$(7)+FNsnz$(8)):MP%=0
17950 ENDPROC
17960 DEF PROCde(r%,s%,h%,l%,v%,w%)
17970   PROCp3(mp%,r%):PROCp3(sc%,s%):PROCp3(hi%,h%):SNV%(7)=v%:SNV%(8)=w%:?lv%=l%:?gs%=4:PROCliv:PROCbar(176,YL%,32,8,BL%):IF SNA%<>0 THEN PROCsna(0)
17980   DR%=2:IF (?(r%+2) AND 1)<>0 THEN ?km%=?km% OR 8:DR%=0 ELSE IF (?(r%+12) AND 4)<>0 THEN DR%=0
17990 ENDPROC
18000 DATA "A0",16,8,"000039797A6EECFAFAEC6E7A79390000"
18010 DATA "A1",16,8,"0000387A7F6DECFAFAEC6D7F7A380000"
18020 DATA "B0",16,8,"000000781DBE6C3C3C3C6CBE1D780000"
18030 DATA "B1",16,8,"0000000E18BE6D3D3C3D6DBE180E0000"
18040 DATA "C0",16,8,"00000000193A6DFAFA6D3A1900000000"
18050 DATA "C1",16,8,"000000001A3D68FCFC683D1A00000000"
18060 DATA "PL",16,8,"00000F1F1F1F1F7FFF7F1F1F1F1F0F00"
18070 DATA "SH",1,4,"0F"
18080 DATA "SD",22,16,"FF0FFF1FFF3FFF7FFFFFFCFFF8FFF0FFF0FFF0FFF0FFF0FFF0FFF0FFF8FFFCFFFFFFFFFFFF7FFF3FFF1FFF0F"
18090 DATA "A",8,8,"001F2444241F0000"
18100 DATA "B",8,8,"007F494949360000"
18110 DATA "C",8,8,"003E414141220000"
18120 DATA "D",8,8,"007F4141413E0000"
18130 DATA "E",8,8,"007F494949410000"
18140 DATA "F",8,8,"007F484848400000"
18150 DATA "G",8,8,"003E414145470000"
18160 DATA "H",8,8,"007F0808087F0000"
18170 DATA "I",8,8,"0000417F41000000"
18180 DATA "J",8,8,"00020101017E0000"
18190 DATA "K",8,8,"007F081422410000"
18200 DATA "L",8,8,"007F010101010000"
18210 DATA "M",8,8,"007F2018207F0000"
18220 DATA "N",8,8,"007F1008047F0000"
18230 DATA "O",8,8,"003E4141413E0000"
18240 DATA "P",8,8,"007F484848300000"
18250 DATA "Q",8,8,"003E4145423D0000"
18260 DATA "R",8,8,"007F484C4A310000"
18270 DATA "S",8,8,"0032494949260000"
18280 DATA "T",8,8,"0040407F40400000"
18290 DATA "U",8,8,"007E0101017E0000"
18300 DATA "V",8,8,"007C0201027C0000"
18310 DATA "W",8,8,"007F020C027F0000"
18320 DATA "X",8,8,"0063140814630000"
18330 DATA "Y",8,8,"0060100F10600000"
18340 DATA "Z",8,8,"0043454951610000"
18350 DATA "0",8,8,"003E4549513E0000"
18360 DATA "1",8,8,"0000217F01000000"
18370 DATA "2",8,8,"0023454949310000"
18380 DATA "3",8,8,"0042414959660000"
18390 DATA "4",8,8,"000C14247F040000"
18400 DATA "5",8,8,"00725151514E0000"
18410 DATA "6",8,8,"001E294949460000"
18420 DATA "7",8,8,"0040474850600000"
18430 DATA "8",8,8,"0036494949360000"
18440 DATA "9",8,8,"003149494A3C0000"
18450 DATA "<",8,8,"0008142241000000"
18460 DATA ">",8,8,"0000412214080000"
18470 DATA " ",8,8,"0000000000000000"
18480 DATA "=",8,8,"0014141414140000"
18490 DATA "*",8,8,"0022147F14220000"
18500 DATA "-",8,8,"0008080808080000"
18510 DATA "SX",8,8,"993C7E3DBC3E7C99"
18520 DATA "R0",3,8,"00FE00"
18530 DATA "R1",3,8,"24FE12"
18540 DATA "R2",3,8,"00FE00"
18550 DATA "R3",3,8,"48FE90"
18560 DATA "U0",3,8,"04FC04"
18570 DATA "U1",3,8,"10FC10"
18580 DATA "U2",3,8,"20FC20"
18590 DATA "U3",3,8,"80FC80"
18600 DATA "V0",3,8,"44AA10"
18610 DATA "V1",3,8,"885422"
18620 DATA "V2",3,8,"10AA44"
18630 DATA "V3",3,8,"225488"
18640 DATA "AS",6,8,"4A15BE3F5E25"
18650 DATA "K1",16,8,"000401130307B30F2F032F4904030001"
18660 DATA "K2",16,8,"400805A30A035B0F27270B4B40841148"
18670 DATA "AX",16,8,"00084922148142004281142249080000"
18680 DATA "UFO",24,8,"00000000040C1E373E7C747E7E747C3E371E0C0400000000"
18690 DATA "UFOX",24,8,"002200A54008983DB63C361D104862B61D98084290080000"
18700 DATA "?",8,8,"0020404D50200000"
18710 DATA "",0,0,""
18730 DATA 156,123,587,12,698,12,880,12,698,12,587,12,659,6,698,6,880,24,466,12
18740 DATA 587,12,698,12,587,12,466,12,523,6,587,6,698,24,698,12,880,12,1047,12
18750 DATA 880,12,698,12,784,6,880,6,1047,24,659,12,880,12,1109,12,880,12,659,12
18760 DATA 698,6,659,6,440,24,1175,12,880,12,698,12,880,12,1175,24,1047,6,932,6
18770 DATA 880,12,932,12,698,12,587,12,698,12,932,24,880,6,784,6,698,12,784,12
18780 DATA 932,12,1175,12,932,12,880,12,1109,12,1319,12,1109,12,1175,24,880,24,698,24
18790 DATA 587,24,880,6,1047,6,1397,6,1047,6,880,6,1047,6,1397,6,1047,6,880,6
18800 DATA 1047,6,1397,6,1047,6,880,6,1047,6,1397,6,1047,6,784,6,1047,6,1319,6
18810 DATA 1047,6,784,6,1047,6,1319,6,1047,6,784,6,1047,6,1319,6,1047,6,784,6
18820 DATA 1047,6,1319,6,1047,6,880,6,1175,6,1397,6,1175,6,880,6,1175,6,1397,6
18830 DATA 1175,6,880,6,1175,6,1397,6,1175,6,880,6,1175,6,1397,6,1175,6,880,6
18840 DATA 1109,6,1319,6,1109,6,880,6,1109,6,1319,6,1109,6,880,6,1109,6,1319,6
18850 DATA 1109,6,1319,24,932,12,1175,12,1397,12,1175,12,932,12,1175,12,1397,12,1865,12
18860 DATA 880,12,1047,12,1397,12,1047,12,880,12,1047,12,1397,12,1760,12,784,6,932,6
18870 DATA 1175,6,1568,6,1397,6,1175,6,932,6,784,6,880,6,1109,6,1319,6,1760,6
18880 DATA 1568,6,1319,6,1109,6,880,6,1175,48,880,24,587,24,147,12,220,12,147,12
18890 DATA 220,12,147,12,220,12,147,12,220,12,117,12,175,12,117,12,175,12,117,12
18900 DATA 175,12,117,12,175,12,175,12,262,12,175,12,262,12,175,12,262,12,175,12
18910 DATA 262,12,110,12,165,12,110,12,165,12,110,12,165,12,110,12,165,12,147,12
18920 DATA 220,12,147,12,220,12,147,12,220,12,147,12,220,12,117,12,175,12,117,12
18930 DATA 175,12,117,12,175,12,117,12,175,12,98,12,147,12,98,12,147,12,110,12
18940 DATA 165,12,110,12,165,12,147,12,220,12,147,12,220,12,147,12,220,12,147,12
18950 DATA 220,12,175,12,262,12,175,12,262,12,175,12,262,12,175,12,262,12,131,12
18960 DATA 196,12,131,12,196,12,131,12,196,12,131,12,196,12,147,12,220,12,147,12
18970 DATA 220,12,147,12,220,12,147,12,220,12,110,12,165,12,110,12,165,12,110,12
18980 DATA 165,12,110,12,165,12,117,12,175,12,117,12,175,12,117,12,175,12,117,12
18990 DATA 175,12,175,12,262,12,175,12,262,12,175,12,262,12,175,12,262,12,98,12
19000 DATA 147,12,98,12,147,12,110,12,165,12,110,12,165,12,147,48,110,24,147,24
