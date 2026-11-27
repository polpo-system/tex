(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

(* Edward Muller 20.02.1999 *)
(*
	changes to TeX code in red.
	debug code in green.
	comments, labels & gotos in blue.
	oops! in pink
*)

MODULE TeXMCU;

IMPORT TG := TeXGlobals, IO := TeXIO, TE := TeXError, TR := TeXRest;


(* -------------------------------------------------------------------------- *)


VAR
(* From TeXGlobals *)
	streqstr : PROCEDURE (s, t : TG.strnumber) : BOOLEAN;
	xnoverd : PROCEDURE (x : TG.scaled; n, d : LONGINT) : TG.scaled;
	xovern : PROCEDURE (x : TG.scaled; n : LONGINT) : TG.scaled;
	printscaled : PROCEDURE (s : TG.scaled);
	print : PROCEDURE (s : LONGINT);
	printnl : PROCEDURE (s : TG.strnumber);
	println : PROCEDURE;
	printesc : PROCEDURE (s : TG.strnumber);
	toint : PROCEDURE (x : LONGINT) : LONGINT;
	flushlist : PROCEDURE (p : TG.halfword);
	printcmdchr : PROCEDURE (cmd : TG.quarterword; chrcode : TG.halfword);
	printint : PROCEDURE (n : LONGINT);
	printmode : PROCEDURE (m : LONGINT);
	deleteglueref : PROCEDURE (p : TG.halfword);
	multandadd* : PROCEDURE (n : LONGINT; x, y, maxanswer : TG.scaled) : TG.scaled;
	deletetokenref : PROCEDURE (p : TG.halfword);
	freenode : PROCEDURE (p : TG.halfword; s : TG.halfword);
	half : PROCEDURE (x : LONGINT) : LONGINT;
	printchar : PROCEDURE (s : TG.ASCIIcode);
	printsize : PROCEDURE (s : LONGINT);
	showbox : PROCEDURE (p : TG.halfword);
	enddiagnostic : PROCEDURE (blankline : BOOLEAN);
	badness : PROCEDURE (t, s : TG.scaled) : TG.halfword;
	begindiagnostic : PROCEDURE;
	CheckINITEX : PROCEDURE (procname : ARRAY OF CHAR);
	Debug : PROCEDURE (str : ARRAY OF CHAR);
	DebugPrintValue : PROCEDURE (str : ARRAY OF CHAR; int : LONGINT);

(* From TeXError *)
	makestring : PROCEDURE () : TG.strnumber;
	overflow : PROCEDURE (s : TG.strnumber; n : LONGINT);
	getavail : PROCEDURE () : TG.halfword;
	openlogfile : PROCEDURE;
	backinput : PROCEDURE;
	error : PROCEDURE;
	inserror : PROCEDURE;
	gettoken : PROCEDURE;
	pauseforinstructions : PROCEDURE;
	begintokenlist : PROCEDURE (p : TG.halfword; t : TG.quarterword);
	flushnodelist : PROCEDURE (p : TG.halfword);
	confusion : PROCEDURE (s : TG.strnumber);
	eqdestroy : PROCEDURE (w : TG.memoryword);
	interror : PROCEDURE (n : LONGINT);
	pushnest : PROCEDURE;
	newsavelevel : PROCEDURE (c : TG.groupcode);

(* From TeXIO *)
	scankeyword : PROCEDURE (s : TG.strnumber) : BOOLEAN;
	scandimen : PROCEDURE (mu, inf, shortcut : BOOLEAN);
	getxtoken : PROCEDURE;
	scanleftbrace : PROCEDURE;
	scanoptionalequals : PROCEDURE;
	scanfilename : PROCEDURE;
	eqdefine : PROCEDURE (p : TG.halfword; t : TG.quarterword; e : TG.halfword);
	scanint : PROCEDURE;
	readfontinfo : PROCEDURE (u : TG.halfword; nom, aire : TG.strnumber; s : TG.scaled) : TG.internalfontnumber;
	scancharnum : PROCEDURE;
	scantoks : PROCEDURE (macrodef, xpand : BOOLEAN) : TG.halfword;
	scaneightbitint : PROCEDURE;
	newrule : PROCEDURE () : TG.halfword;
	scansomethinginternal : PROCEDURE (level : TG.smallnumber; negative : BOOLEAN);
	muerror : PROCEDURE;
	newspec : PROCEDURE (p : TG.halfword) : TG.halfword;
	geqworddefine : PROCEDURE (p : TG.halfword; w : LONGINT);
	eqworddefine : PROCEDURE (p : TG.halfword; w : LONGINT);
	getnode : PROCEDURE (s : LONGINT) : TG.halfword;
	newglue : PROCEDURE (q : TG.halfword) : TG.halfword;
	newskipparam : PROCEDURE (n : TG.smallnumber) : TG.halfword;
	newpenalty : PROCEDURE (m : LONGINT) : TG.halfword;
	shipout : PROCEDURE (p : TG.halfword);

(* From TeXRest *)
	vpackage : PROCEDURE (p : TG.halfword; h : TG.scaled; m : TG.smallnumber; l : TG.scaled) : TG.halfword;
	newnullbox : PROCEDURE () : TG.halfword;
	hpack : PROCEDURE (p : TG.halfword; w : TG.scaled; m : TG.smallnumber) : TG.halfword;
	newkern : PROCEDURE (w : TG.scaled) : TG.halfword;
	charwarning : PROCEDURE (f : TG.internalfontnumber; c : TG.eightbits);
	newcharacter : PROCEDURE (f : TG.internalfontnumber; c : TG.eightbits) : TG.halfword;


(* --------------------------- FORWARD DECLARATIONS ------------------------ *)


PROCEDURE ^mlisttohlist*;
PROCEDURE ^vertbreak(p : TG.halfword; h, d : TG.scaled) : TG.halfword;


(* -------------------------------------------------------------------------- *)


PROCEDURE getrtoken*;
(* LABEL : 20 *)
VAR goto : SHORTINT;
BEGIN
	Debug("TMCU.getrtoken");
(* 20 :  *)
	LOOP
		goto := -1;
		REPEAT
			gettoken;
		UNTIL TG.curtok # 2592;
		IF (TG.curcs = 0) OR (TG.curcs > 10014) THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1178);
			TG.helpptr := 5;
			TG.helpline[4] := 1179;
			TG.helpline[3] := 1180;
			TG.helpline[2] := 1181;
			TG.helpline[1] := 1182;
			TG.helpline[0] := 1183;
			IF TG.curcs = 0 THEN
				backinput
			END (* IF *);
			TG.curtok := 14109;
			inserror;
			goto := 20	(* GOTO 20 *)
		END (* IF *);
		IF goto # 20 THEN
			EXIT
		END (* IF *)
	END (* LOOP *)
END getrtoken;

PROCEDURE geqdefine*(p : TG.halfword; t : TG.quarterword; e : TG.halfword);
BEGIN
	Debug("TMCU.geqdefine");
	eqdestroy(TG.eqtb[p-1]);
	TG.eqtb[p-1].hh.b1 := 1;
	TG.eqtb[p-1].hh.b0 := t;
	TG.eqtb[p-1].hh.rh := e;
END geqdefine;

PROCEDURE newfont*(a : TG.smallnumber);
(* LABEL : 50 *)
VAR
	u : TG.halfword;
	s : TG.scaled;
	f : TG.internalfontnumber;
	t : TG.strnumber;
	oldsetting : LONGINT;
	flushablestring : TG.strnumber;
BEGIN
	Debug("TMCU.newfont");
	IF TG.jobname = 0 THEN
		openlogfile
	END (* IF *);
	getrtoken;
	u := TG.curcs;
	IF u >= 514 THEN
		t := TG.hash[u-514].rh
	ELSE
		IF u >= 257 THEN
			IF u = 513 THEN
				t := 1213
			ELSE
				t := u-257
			END (* IF *)
		ELSE
			oldsetting := TG.selector;
			TG.selector := 21;
			print(1213);
			print(u-1);
			TG.selector := oldsetting;
			IF TG.poolptr+1 > TG.poolsize THEN
				overflow(257, TG.poolsize-TG.initpoolptr)
			END (* IF *);
			t := makestring();
		END (* IF *)
	END (* IF *);
	IF (a >= 4) THEN
		geqdefine(u, 87, 0)
	ELSE
		eqdefine(u, 87, 0)
	END (* IF *);
	scanoptionalequals;
	scanfilename;
	TG.nameinprogress := TRUE;
	IF scankeyword(1214) THEN
		scandimen(FALSE, FALSE, FALSE);
		s := TG.curval;
		IF (s <= 0) OR (s >= 134217728) THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1216);
			printscaled(s);
			print(1217);
			TG.helpptr := 2;
			TG.helpline[1] := 1218;
			TG.helpline[0] := 1219;
			error;
			s := 10*65536;
		END (* IF *);
	ELSE
		IF scankeyword(1215) THEN
			scanint;
			s := -TG.curval;
			IF (TG.curval <= 0) OR (TG.curval > 32768) THEN
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(549);
				TG.helpptr := 1;
				TG.helpline[0] := 550;
				interror(TG.curval);
				s := -1000;
			END (* IF *);
		ELSE
			s := -1000
		END (* IF *)
	END (* IF *);
	TG.nameinprogress := FALSE;
	flushablestring := TG.strptr-1;
	LOOP
		FOR f := 1 TO TG.fontptr DO
			IF streqstr(TG.fontname[f], TG.curname) & streqstr(TG.fontarea[f], TG.curarea) THEN
				IF TG.curname = flushablestring THEN
					DEC(TG.strptr);
					TG.poolptr := TG.strstart[TG.strptr];
					TG.curname := TG.fontname[f];
				END (* IF *);
				IF s > 0 THEN
					IF s = TG.fontsize[f] THEN
						EXIT	(* GOTO 50 *)
					END (* IF *);
				ELSE
					IF TG.fontsize[f] = xnoverd(TG.fontdsize[f], -s, 1000) THEN
						EXIT	(* GOTO 50 *)
					END (* IF *)
				END (* IF *);
			END (* IF *)
		END (* FOR *);
		f := readfontinfo(u, TG.curname, TG.curarea, s);
		EXIT
	END; (* LOOP *)

(* 50 :  *)
	TG.eqtb[u-1].hh.rh := f;
	TG.eqtb[10024+f-1] := TG.eqtb[u-1];
	TG.hash[10024+f-514].rh := t;
END newfont;

PROCEDURE newinteraction*;
BEGIN
	Debug("TMCU.newinteraction");
	println;
	TG.interaction := TG.curchr;
	IF TG.interaction = 0 THEN
		TG.selector := 16
	ELSE
		TG.selector := 17
	END (* IF *);
	IF TG.logopened THEN
		TG.selector := TG.selector+2
	END (* IF *);
END newinteraction;

PROCEDURE newhyphexceptions*;
(* LABEL : 21, 10, 40, 45 *)
VAR
	n : LONGINT;
	j : LONGINT;
	h : TG.hyphpointer;
	k : TG.strnumber;
	p : TG.halfword;
	q : TG.halfword;
	s, t : TG.strnumber;
	u, v : TG.poolpointer;
	goto : SHORTINT;
BEGIN
	Debug("TMCU.newhyphexceptions");
	scanleftbrace;
	IF TG.eqtb[12713-1].int <= 0 THEN
		TG.curlang := 0
	ELSE
		IF TG.eqtb[12713-1].int > 255 THEN
			TG.curlang := 0
		ELSE
			TG.curlang := TG.eqtb[12713-1].int
		END (* IF *)
	END (* IF *);
	n := 0;
	p := 0;
	WHILE TRUE DO
		getxtoken;
(* 21 :  *)
		LOOP
		LOOP
		CASE TG.curcmd OF
				11, 12, 68 : 	IF TG.curchr = 45 THEN
											IF n < 63 THEN
												q := getavail();
												TG.mem[q].hh.rh := p;
												TG.mem[q].hh.lh := n;
												p := q;
											END (* IF *);
										ELSE
											IF TG.eqtb[11639+TG.curchr-1].hh.rh = 0 THEN
												IF TG.interaction = 3 THEN
												END (* IF *);
												printnl(262);
												print(939);
												TG.helpptr := 2;
												TG.helpline[1] := 940;
												TG.helpline[0] := 941;
												error;
											ELSE
												IF n < 63 THEN
													INC(n);
													TG.hc[n] := TG.eqtb[11639+TG.curchr-1].hh.rh;
												END (* IF *)
											END (* IF *);
										END (* IF *)
			| 16 : 	scancharnum;
						TG.curchr := TG.curval;
						TG.curcmd := 68;
						goto := 21;	EXIT	(* GOTO 21 *)
			| 10, 2 : 	IF n > 1 THEN
								INC(n);
								TG.hc[n] := TG.curlang;
								IF TG.poolptr+n > TG.poolsize THEN
									overflow(257, TG.poolsize-TG.initpoolptr)
								END (* IF *);
								h := 0;
								FOR j := 1 TO n DO
									h := (h+h+TG.hc[j]) MOD 607;
									TG.strpool[TG.poolptr] := TG.hc[j];
									INC(TG.poolptr);
								END (* FOR *);
								s := makestring();
								IF TG.hyphcount = 607 THEN
									overflow(942, 607)
								END (* IF *);
								INC(TG.hyphcount);
								WHILE TG.hyphword[h] # 0 DO
									k := TG.hyphword[h];
									LOOP
										IF (TG.strstart[k+1]-TG.strstart[k]) < (TG.strstart[s+1]-TG.strstart[s]) THEN
											goto := 40;	EXIT	(* GOTO 40 *)
										END (* IF *);
										IF (TG.strstart[k+1]-TG.strstart[k]) > (TG.strstart[s+1]-TG.strstart[s]) THEN
											goto := 45;	EXIT	(* GOTO 45 *)
										END (* IF *);
										u := TG.strstart[k];
										v := TG.strstart[s];
										REPEAT
											IF TG.strpool[u] < TG.strpool[v] THEN
												goto := 40;	EXIT	(* GOTO 40 *)
											END (* IF *);
											IF TG.strpool[u] > TG.strpool[v] THEN
												goto := 45;	EXIT	(* GOTO 45 *)
											END (* IF *);
											INC(u);
											INC(v);
										UNTIL u = TG.strstart[k+1];
										goto := 40;	EXIT
									END; (* LOOP *)

(* 40 :  *)
									IF goto = 40 THEN
										q := TG.hyphlist[h];
										TG.hyphlist[h] := p;
										p := q;
										t := TG.hyphword[h];
										TG.hyphword[h] := s;
										s := t
									END; (* IF *)
(* 45 :  *)
									IF h > 0 THEN
										DEC(h)
									ELSE
										h := 607
									END (* IF *);
								END (* WHILE *);
								TG.hyphword[h] := s;
								TG.hyphlist[h] := p;
							END (* IF *);
							IF TG.curcmd = 2 THEN
								RETURN	(* GOTO 10 *)
							END (* IF *);
							n := 0;
							p := 0
		ELSE
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(677);
			printesc(935);
			print(936);
			TG.helpptr := 2;
			TG.helpline[1] := 937;
			TG.helpline[0] := 938;
			error;
		END (* CASE *);
		goto := -1;	EXIT
		END; (* LOOP *)
		IF goto # 21 THEN
			EXIT
		END (* IF *)
		END (* LOOP *)
	END (* WHILE *)
(* 10 :  *)
END newhyphexceptions;

PROCEDURE newtrieop(d, n : TG.smallnumber; v : TG.trieopcode) : TG.trieopcode;
(* LABEL : 10 *)
VAR
	h : LONGINT;
	u : TG.trieopcode;
	l : LONGINT;
BEGIN
	Debug("TMCU.newtrieop");
	CheckINITEX("newtrieop");
	h := ABS(toint(n)+313*toint(d)+361*toint(v)+1009*toint(TG.curlang)) MOD (TG.trieopsize-TG.negtrieopsize)+TG.negtrieopsize;
	WHILE TRUE DO
		l := TG.trieophash[h+751];
		IF l = 0 THEN
			IF TG.trieopptr = TG.trieopsize THEN
				overflow(943, TG.trieopsize)
			END (* IF *);
			u := TG.trieused[TG.curlang];
			IF u = TG.maxtrieop THEN
				overflow(944, TG.maxtrieop-TG.mintrieop)
			END (* IF *);
			INC(TG.trieopptr);
			INC(u);
			TG.trieused[TG.curlang] := u;
			IF u > TG.maxopused THEN
				TG.maxopused := u
			END (* IF *);
			TG.hyfdistance[TG.trieopptr-1] := d;
			TG.hyfnum[TG.trieopptr-1] := n;
			TG.hyfnext[TG.trieopptr-1] := v;
			TG.trieoplang[TG.trieopptr-1] := TG.curlang;
			TG.trieophash[h+751] := TG.trieopptr;
			TG.trieopval[TG.trieopptr-1] := u;
			RETURN u	(* GOTO 10 *)
		END (* IF *);
		IF (TG.hyfdistance[l-1] = d) & (TG.hyfnum[l-1] = n) & (TG.hyfnext[l-1] = v) & (TG.trieoplang[l-1] = TG.curlang) THEN
			RETURN TG.trieopval[l-1]	(* GOTO 10 *)
		END (* IF *);
		IF h > -TG.trieopsize THEN
			DEC(h)
		ELSE
			h := TG.trieopsize
		END (* IF *);
	END (* WHILE *)
(* 10 :  *)
END newtrieop;

PROCEDURE newpatterns*;
(* LABEL : 30, 31 *)
VAR
	k, l : LONGINT;
	digitsensed : BOOLEAN;
	v : TG.trieopcode;
	p, q : TG.triepointer;
	firstchild : BOOLEAN;
	c : TG.ASCIIcode;
BEGIN
	Debug("TMCU.newpatterns");
	CheckINITEX("newpatterns");
	IF TG.trienotready THEN
		IF TG.eqtb[12713-1].int <= 0 THEN
			TG.curlang := 0
		ELSE
			IF TG.eqtb[12713-1].int > 255 THEN
				TG.curlang := 0
			ELSE
				TG.curlang := TG.eqtb[12713-1].int
			END (* IF *)
		END (* IF *);
		scanleftbrace;
		k := 0;
		TG.hyf[0] := 0;
		digitsensed := FALSE;
		LOOP
		WHILE TRUE DO
			getxtoken;
			CASE TG.curcmd OF
					11, 12 : 	IF digitsensed OR (TG.curchr < 48) OR (TG.curchr > 57) THEN
					IF TG.curchr = 46 THEN
						TG.curchr := 0
					ELSE
						TG.curchr := TG.eqtb[11639+TG.curchr-1].hh.rh;
						IF TG.curchr = 0 THEN
							IF TG.interaction = 3 THEN

							END (* IF *);
							printnl(262);
							print(951);
							TG.helpptr := 1;
							TG.helpline[0] := 950;
							error;
						END (* IF *);
					END (* IF *);
					IF k < 63 THEN
						INC(k);
						TG.hc[k] := TG.curchr;
						TG.hyf[k] := 0;
						digitsensed := FALSE;
					END (* IF *);
				ELSE
					IF k < 63 THEN
						TG.hyf[k] := TG.curchr-48;
						digitsensed := TRUE;
					END (* IF *)
				END (* IF *)
				| 10, 2 : 	IF k > 0 THEN
									IF TG.hc[1] = 0 THEN
										TG.hyf[0] := 0
									END (* IF *);
									IF TG.hc[k] = 0 THEN
										TG.hyf[k] := 0
									END (* IF *);
									l := k;
									v := TG.mintrieop;
									LOOP
										WHILE TRUE DO
											IF TG.hyf[l] # 0 THEN
												v := newtrieop(k-l, TG.hyf[l], v)
											END (* IF *);
											IF l > 0 THEN
												DEC(l)
											ELSE
												EXIT	(* GOTO 31 *)
											END (* IF *);
										END (* WHILE *);
									END; (* LOOP *)
(* 31 :  *)
									q := 0;
									TG.hc[0] := TG.curlang;
									WHILE l <= k DO
										c := TG.hc[l];
										INC(l);
										p := TG.triel[q];
										firstchild := TRUE;
										WHILE (p > 0) & (c > TG.triec[p]) DO
											q := p;
											p := TG.trier[q];
											firstchild := FALSE;
										END (* WHILE *);
										IF (p = 0) OR (c < TG.triec[p]) THEN
											IF TG.trieptr = TG.triesize THEN
												overflow(945, TG.triesize)
											END (* IF *);
											INC(TG.trieptr);
											TG.trier[TG.trieptr] := p;
											p := TG.trieptr;
											TG.triel[p] := 0;
											IF firstchild THEN
												TG.triel[q] := p
											ELSE
												TG.trier[q] := p
											END (* IF *);
											TG.triec[p] := c;
											TG.trieo[p] := TG.mintrieop;
										END (* IF *);
										q := p;
									END (* WHILE *);
									IF TG.trieo[q] # TG.mintrieop THEN
										IF TG.interaction = 3 THEN
										END (* IF *);
										printnl(262);
										print(952);
										TG.helpptr := 1;
										TG.helpline[0] := 950;
										error;
									END (* IF *);
									TG.trieo[q] := v;
								END (* IF *);
								IF TG.curcmd = 2 THEN
									EXIT	(* GOTO 30 *)
								END (* IF *);
								k := 0;
								TG.hyf[0] := 0;
								digitsensed := FALSE;
			ELSE
				IF TG.interaction = 3 THEN
				END (* IF *);
				printnl(262);
				print(949);
				printesc(947);
				TG.helpptr := 1;
				TG.helpline[0] := 950;
				error;
			END (* CASE *)
		END (* WHILE *)
		END; (* LOOP *)
(* 30 :  *)
	ELSE
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(946);
		printesc(947);
		TG.helpptr := 1;
		TG.helpline[0] := 948;
		error;
		TG.mem[TG.memtop-12].hh.rh := scantoks(FALSE, FALSE);
		flushlist(TG.defref);
	END (* IF *);
END newpatterns;

PROCEDURE youcant*;
BEGIN
	Debug("TMCU.youcant");
	IF TG.interaction = 3 THEN

	END (* IF *);
	printnl(262);
	print(682);
	printcmdchr(TG.curcmd, TG.curchr);
	print(1014);
	printmode(TG.curlist.modefield);
END youcant;

PROCEDURE reportillegalcase*;
BEGIN
	Debug("TMCU.reportillegalcase");
	youcant;
	TG.helpptr := 4;
	TG.helpline[3] := 1015;
	TG.helpline[2] := 1016;
	TG.helpline[1] := 1017;
	TG.helpline[0] := 1018;
	error;
END reportillegalcase;

PROCEDURE alteraux*;
VAR
	c : TG.halfword;
BEGIN
	Debug("TMCU.alteraux");
	IF TG.curchr # ABS(TG.curlist.modefield) THEN
		reportillegalcase
	ELSE
		c := TG.curchr;
		scanoptionalequals;
		IF c = 1 THEN
			scandimen(FALSE, FALSE, FALSE);
			TG.curlist.auxfield.int := TG.curval;
		ELSE
			scanint;
			IF (TG.curval <= 0) OR (TG.curval > 32767) THEN
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(1207);
				TG.helpptr := 1;
				TG.helpline[0] := 1208;
				interror(TG.curval);
			ELSE
				TG.curlist.auxfield.hh.lh := TG.curval
			END (* IF *);
		END (* IF *);
	END (* IF *);
END alteraux;

PROCEDURE alterprevgraf*;
VAR
	p : LONGINT;
BEGIN
	Debug("TMCU.alterprevgraf");
	TG.nest[TG.nestptr] := TG.curlist;
	p := TG.nestptr;
	WHILE ABS(TG.nest[p].modefield) # 1 DO
		DEC(p)
	END (* WHILE *);
	scanoptionalequals;
	scanint;
	IF TG.curval < 0 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(949);
		printesc(529);
		TG.helpptr := 1;
		TG.helpline[0] := 1209;
		interror(TG.curval);
	ELSE
		TG.nest[p].pgfield := TG.curval;
		TG.curlist := TG.nest[TG.nestptr];
	END (* IF *);
END alterprevgraf;

PROCEDURE alterpagesofar*;
VAR
	c : LONGINT;
BEGIN
	Debug("TMCU.alterpagesofar");
	c := TG.curchr;
	scanoptionalequals;
	scandimen(FALSE, FALSE, FALSE);
	TG.pagesofar[c] := TG.curval;
END alterpagesofar;

PROCEDURE alterinteger*;
VAR
	c : LONGINT;
BEGIN
	Debug("TMCU.alterinteger");
	c := TG.curchr;
	scanoptionalequals;
	scanint;
	IF c = 0 THEN
		TG.deadcycles := TG.curval
	ELSE
		TG.insertpenalties := TG.curval
	END (* IF *);
END alterinteger;

PROCEDURE alterboxdimen*;
VAR
	c : TG.smallnumber;
	b : TG.eightbits;
BEGIN
	Debug("TMCU.alterboxdimen");
	c := TG.curchr;
	scaneightbitint;
	b := TG.curval;
	scanoptionalequals;
	scandimen(FALSE, FALSE, FALSE);
	IF TG.eqtb[11078+b-1].hh.rh # 0 THEN
		TG.mem[TG.eqtb[11078+b-1].hh.rh+c(*-1*)].int := TG.curval
	END (* IF *);
END alterboxdimen;

PROCEDURE scanrulespec*() : TG.halfword;
(* LABEL : 21 *)
VAR goto : SHORTINT;
VAR
	q : TG.halfword;
BEGIN
	Debug("TMCU.scanrulespec");
	q := newrule();
	IF TG.curcmd = 35 THEN
		TG.mem[q+1].int := 26214
	ELSE
		TG.mem[q+3].int := 26214;
		TG.mem[q+2].int := 0;
	END (* IF *);
(* 21 :  *)
	LOOP
		LOOP
			goto := -1;
			IF scankeyword(729) THEN
				scandimen(FALSE, FALSE, FALSE);
				TG.mem[q+1].int := TG.curval;
				goto := 21;	EXIT	(* GOTO 21 *)
			END (* IF *);
			IF scankeyword(730) THEN
				scandimen(FALSE, FALSE, FALSE);
				TG.mem[q+3].int := TG.curval;
				goto := 21;	EXIT	(* GOTO 21 *)
			END (* IF *);
			IF scankeyword(731) THEN
				scandimen(FALSE, FALSE, FALSE);
				TG.mem[q+2].int := TG.curval;
				goto := 21;	EXIT	(* GOTO 21 *)
			END (* IF *);
			EXIT;
		END; (* LOOP *)
		IF goto # 21 THEN
			EXIT
		END (* IF *)
	END; (* LOOP *)
	RETURN q
END scanrulespec;

PROCEDURE trapzeroglue*;
BEGIN
	Debug("TMCU.trapzeroglue");
	IF (TG.mem[TG.curval+1].int = 0) & (TG.mem[TG.curval+2].int = 0) & (TG.mem[TG.curval+3].int = 0) THEN
		INC(TG.mem[0].hh.rh);
		deleteglueref(TG.curval);
		TG.curval := 0;
	END (* IF *);
END trapzeroglue;

PROCEDURE scanglue*(level : TG.smallnumber);
(* LABEL : 10 *)
VAR
	negative : BOOLEAN;
	q : TG.halfword;
	mu : BOOLEAN;
BEGIN
	Debug("TMCU.scanglue");
	mu := (level = 3);
	negative := FALSE;
	REPEAT
		REPEAT
			getxtoken;
		UNTIL TG.curcmd # 10;
		IF TG.curtok = 3117 THEN
			negative := ~negative;
			TG.curtok := 3115;
		END (* IF *);
	UNTIL TG.curtok # 3115;
	IF (TG.curcmd >= 68) & (TG.curcmd <= 89) THEN
		scansomethinginternal(level, negative);
		IF TG.curvallevel >= 2 THEN
			IF TG.curvallevel # level THEN
				muerror
			END (* IF *);
			RETURN	(* GOTO 10 *)
		END (* IF *);
		IF TG.curvallevel = 0 THEN
			scandimen(mu, FALSE, TRUE)
		ELSE
			IF level = 3 THEN
				muerror
			END (* IF *)
		END (* IF *);
	ELSE
		backinput;
		scandimen(mu, FALSE, FALSE);
		IF negative THEN
			TG.curval := -TG.curval
		END (* IF *);
	END (* IF *);
	q := newspec(0);
	TG.mem[q+1].int := TG.curval;
	IF scankeyword(727) THEN
		scandimen(mu, TRUE, FALSE);
		TG.mem[q+2].int := TG.curval;
		TG.mem[q].hh.b0 := TG.curorder;
	END (* IF *);
	IF scankeyword(728) THEN
		scandimen(mu, TRUE, FALSE);
		TG.mem[q+3].int := TG.curval;
		TG.mem[q].hh.b1 := TG.curorder;
	END (* IF *);
	TG.curval := q;
(* 10 :  *)
END scanglue;

PROCEDURE doregistercommand*(a : TG.smallnumber);
(* LABEL : 40, 10 *)
VAR
	l, q, r, s : TG.halfword;
	p : LONGINT;
BEGIN
	Debug("TMCU.doregistercommand");
	q := TG.curcmd;
	LOOP
		IF q # 89 THEN
			getxtoken;
			IF (TG.curcmd >= 73) & (TG.curcmd <= 76) THEN
				l := TG.curchr;
				p := TG.curcmd-73;
				EXIT	(* GOTO 40 *)
			END (* IF *);
			IF TG.curcmd # 89 THEN
				IF TG.interaction = 3 THEN
				END (* IF *);
				printnl(262);
				print(682);
				printcmdchr(TG.curcmd, TG.curchr);
				print(683);
				printcmdchr(q, 0);
				TG.helpptr := 1;
				TG.helpline[0] := 1204;
				error;
				RETURN	(* GOTO 10 *)
			END (* IF *);
		END (* IF *);
		p := TG.curchr;
		scaneightbitint;
		CASE p OF
				0 : 	l := TG.curval+12718
			| 1 : 	l := TG.curval+13251
			| 2 : 	l := TG.curval+10300
			| 3 : 	l := TG.curval+10556
		END (* CASE *);
		EXIT
	END; (* LOOP *)

(* 40 :  *)
	IF q = 89 THEN
		scanoptionalequals
	ELSE
		IF scankeyword(1200) THEN
		END (* IF *)
	END (* IF *);
	TG.aritherror := FALSE;
	IF q < 91 THEN
		IF p < 2 THEN
			IF p = 0 THEN
				scanint
			ELSE
				scandimen(FALSE, FALSE, FALSE)
			END (* IF *);
			IF q = 90 THEN
				TG.curval := TG.curval+TG.eqtb[l-1].int
			END (* IF *);
		ELSE
			scanglue(p);
			IF q = 90 THEN
				q := newspec(TG.curval);
				r := TG.eqtb[l-1].hh.rh;
				deleteglueref(TG.curval);
				TG.mem[q+1].int := TG.mem[q+1].int+TG.mem[r+1].int;
				IF TG.mem[q+2].int = 0 THEN
					TG.mem[q].hh.b0 := 0
				END (* IF *);
				IF TG.mem[q].hh.b0 = TG.mem[r].hh.b0 THEN
					TG.mem[q+2].int := TG.mem[q+2].int+TG.mem[r+2].int
				ELSE
					IF (TG.mem[q].hh.b0 < TG.mem[r].hh.b0) & (TG.mem[r+2].int # 0) THEN
						TG.mem[q+2].int := TG.mem[r+2].int;
						TG.mem[q].hh.b0 := TG.mem[r].hh.b0;
					END (* IF *)
				END (* IF *);
				IF TG.mem[q+3].int = 0 THEN
					TG.mem[q].hh.b1 := 0
				END (* IF *);
				IF TG.mem[q].hh.b1 = TG.mem[r].hh.b1 THEN
					TG.mem[q+3].int := TG.mem[q+3].int+TG.mem[r+3].int
				ELSE
					IF (TG.mem[q].hh.b1 < TG.mem[r].hh.b1) & (TG.mem[r+3].int # 0) THEN
						TG.mem[q+3].int := TG.mem[r+3].int;
						TG.mem[q].hh.b1 := TG.mem[r].hh.b1;
					END (* IF *)
				END (* IF *);
				TG.curval := q;
			END (* IF *);
		END (* IF *)
	ELSE
		scanint;
		IF p < 2 THEN
			IF q = 91 THEN
				IF p = 0 THEN
					TG.curval := multandadd(TG.eqtb[l-1].int, TG.curval, 0, 2147483647)
				ELSE
					TG.curval := multandadd(TG.eqtb[l-1].int, TG.curval, 0, 1073741823)
				END (* IF *)
			ELSE
				TG.curval := xovern(TG.eqtb[l-1].int, TG.curval)
			END (* IF *)
		ELSE
			s := TG.eqtb[l-1].hh.rh;
			r := newspec(s);
			IF q = 91 THEN
				TG.mem[r+1].int := multandadd(TG.mem[s+1].int, TG.curval, 0, 1073741823);
				TG.mem[r+2].int := multandadd(TG.mem[s+2].int, TG.curval, 0, 1073741823);
				TG.mem[r+3].int := multandadd(TG.mem[s+3].int, TG.curval, 0, 1073741823);
			ELSE
				TG.mem[r+1].int := xovern(TG.mem[s+1].int, TG.curval);
				TG.mem[r+2].int := xovern(TG.mem[s+2].int, TG.curval);
				TG.mem[r+3].int := xovern(TG.mem[s+3].int, TG.curval);
			END (* IF *);
			TG.curval := r;
		END (* IF *);
	END (* IF *);
	IF TG.aritherror THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(1201);
		TG.helpptr := 2;
		TG.helpline[1] := 1202;
		TG.helpline[0] := 1203;
		error;
		RETURN	(* GOTO 10 *)
	END (* IF *);
	IF p < 2 THEN
		IF (a >= 4) THEN
			geqworddefine(l, TG.curval)
		ELSE
			eqworddefine(l, TG.curval)
		END (* IF *)
	ELSE
		trapzeroglue;
		IF (a >= 4) THEN
			geqdefine(l, 117, TG.curval)
		ELSE
			eqdefine(l, 117, TG.curval)
		END (* IF *);
	END (* IF *)
(* 10 :  *)
END doregistercommand;

PROCEDURE scanspec*(c : TG.groupcode; threecodes : BOOLEAN);
(* LABEL : 40 *)
VAR
	s : LONGINT;
	speccode : LONGINT;
BEGIN
	Debug("TMCU.scanspec");
	IF threecodes THEN
		s := TG.savestack[TG.saveptr+0].int
	END (* IF *);
	LOOP
		IF scankeyword(836) THEN
			speccode := 0
		ELSE
			IF scankeyword(837) THEN
				speccode := 1
			ELSE
				speccode := 1;
				TG.curval := 0;
				EXIT	(* GOTO 40 *)
			END (* IF *)
		END (* IF *);
		scandimen(FALSE, FALSE, FALSE);
		EXIT
	END; (* LOOP *)

(* 40 :  *)
	IF threecodes THEN
		TG.savestack[TG.saveptr+0].int := s;
		INC(TG.saveptr);
	END (* IF *);
	TG.savestack[TG.saveptr+0].int := speccode;
	TG.savestack[TG.saveptr+1].int := TG.curval;
	TG.saveptr := TG.saveptr+2;
	newsavelevel(c);
	scanleftbrace;
END scanspec;

PROCEDURE prunepagetop(p : TG.halfword) : TG.halfword;
VAR
	prevp : TG.halfword;
	q : TG.halfword;
BEGIN
	Debug("TMCU.prunepagetop");
	prevp := TG.memtop-3;
	TG.mem[TG.memtop-3].hh.rh := p;
	WHILE p # 0 DO
		CASE TG.mem[p].hh.b0 OF
			0, 1, 2 : 			q := newskipparam(10);
			TG.mem[prevp].hh.rh := q;
			TG.mem[q].hh.rh := p;
			IF TG.mem[TG.tempptr+1].int > TG.mem[p+3].int THEN
				TG.mem[TG.tempptr+1].int := TG.mem[TG.tempptr+1].int-TG.mem[p+3].int
			ELSE
				TG.mem[TG.tempptr+1].int := 0
			END (* IF *);
			p := 0;
			| 			8, 4, 3 : 			prevp := p;
			p := TG.mem[prevp].hh.rh;
			| 			10, 11, 12 : 			q := p;
			p := TG.mem[q].hh.rh;
			TG.mem[q].hh.rh := 0;
			TG.mem[prevp].hh.rh := p;
			flushnodelist(q);
		ELSE
			confusion(953)
		END (* CASE *)
	END (* WHILE *);
	RETURN TG.mem[TG.memtop-3].hh.rh;
END prunepagetop;

PROCEDURE vsplit*(n : TG.eightbits; h : TG.scaled) : TG.halfword;
(* LABEL : 10, 30 *)
VAR
	v : TG.halfword;
	p : TG.halfword;
	q : TG.halfword;
BEGIN
	Debug("TMCU.vsplit");
	v := TG.eqtb[11078+n-1].hh.rh;
	IF TG.curmark[3] # 0 THEN
		deletetokenref(TG.curmark[3]);
		TG.curmark[3] := 0;
		deletetokenref(TG.curmark[4]);
		TG.curmark[4] := 0;
	END (* IF *);
	IF v = 0 THEN
		RETURN 0	(* GOTO 10 *)
	END (* IF *);
	IF TG.mem[v].hh.b0 # 1 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(335);
		printesc(959);
		print(960);
		printesc(961);
		TG.helpptr := 2;
		TG.helpline[1] := 962;
		TG.helpline[0] := 963;
		error;
		RETURN 0	(* GOTO 10 *)
	END (* IF *);
	q := vertbreak(TG.mem[v+5].hh.rh, h, TG.eqtb[13236-1].int);
	p := TG.mem[v+5].hh.rh;
	LOOP
		IF p = q THEN
			TG.mem[v+5].hh.rh := 0
		ELSE
			WHILE TRUE DO
				IF TG.mem[p].hh.b0 = 4 THEN
					IF TG.curmark[3] = 0 THEN
						TG.curmark[3] := TG.mem[p+1].int;
						TG.curmark[4] := TG.curmark[3];
						TG.mem[TG.curmark[3]].hh.lh := TG.mem[TG.curmark[3]].hh.lh+2;
					ELSE
						deletetokenref(TG.curmark[4]);
						TG.curmark[4] := TG.mem[p+1].int;
						INC(TG.mem[TG.curmark[4]].hh.lh);
					END (* IF *)
				END (* IF *);
				IF TG.mem[p].hh.rh = q THEN
					TG.mem[p].hh.rh := 0;
					EXIT	(* GOTO 30 *)
				END (* IF *);
				p := TG.mem[p].hh.rh;
			END (* WHILE *)
		END (* IF *);
		EXIT
	END; (* LOOP *)

(* 30 :  *)
	q := prunepagetop(q);
	p := TG.mem[v+5].hh.rh;
	freenode(v, 7);
	IF q = 0 THEN
		TG.eqtb[11078+n-1].hh.rh := 0
	ELSE
		TG.eqtb[11078+n-1].hh.rh := vpackage(q, 0, 1, 1073741823)
	END (* IF *);
	RETURN vpackage(p, h, 0, TG.eqtb[13236-1].int)
(* 10 :  *)
END vsplit;

PROCEDURE copynodelist*(p : TG.halfword) : TG.halfword;
VAR
	h : TG.halfword;
	q : TG.halfword;
	r : TG.halfword;
	words : LONGINT;
BEGIN
	Debug("TMCU.copynodelist");
	h := getavail();
	q := h;
	WHILE p # 0 DO
		words := 1;
		IF (p >= TG.himemmin) THEN
			r := getavail()
		ELSE
			CASE TG.mem[p].hh.b0 OF
				0, 1, 13 : 				r := getnode(7);
				TG.mem[r+6] := TG.mem[p+6];
				TG.mem[r+5] := TG.mem[p+5];
				TG.mem[r+5].hh.rh := copynodelist(TG.mem[p+5].hh.rh);
				words := 5;
				| 				2 : 				r := getnode(4);
				words := 4;
				| 				3 : 				r := getnode(5);
				TG.mem[r+4] := TG.mem[p+4];
				INC(TG.mem[TG.mem[p+4].hh.rh].hh.rh);
				TG.mem[r+4].hh.lh := copynodelist(TG.mem[p+4].hh.lh);
				words := 4;
				| 				8 : 				CASE TG.mem[p].hh.b1 OF
					0 : 					r := getnode(3);
					words := 3;
					| 					1, 3 : 					r := getnode(2);
					INC(TG.mem[TG.mem[p+1].hh.rh].hh.lh);
					words := 2;
					| 					2, 4 : 					r := getnode(2);
					words := 2;
				ELSE
					confusion(1288)
				END (* CASE *)
				| 				10 : 				r := getnode(2);
				INC(TG.mem[TG.mem[p+1].hh.lh].hh.rh);
				TG.mem[r+1].hh.lh := TG.mem[p+1].hh.lh;
				TG.mem[r+1].hh.rh := copynodelist(TG.mem[p+1].hh.rh);
				| 				11, 9, 12 : 				r := getnode(2);
				words := 2;
				| 				6 : 				r := getnode(2);
				TG.mem[r+1] := TG.mem[p+1];
				TG.mem[r+1].hh.rh := copynodelist(TG.mem[p+1].hh.rh);
				| 				7 : 				r := getnode(2);
				TG.mem[r+1].hh.lh := copynodelist(TG.mem[p+1].hh.lh);
				TG.mem[r+1].hh.rh := copynodelist(TG.mem[p+1].hh.rh);
				| 				4 : 				r := getnode(2);
				INC(TG.mem[TG.mem[p+1].int].hh.lh);
				words := 2;
				| 				5 : 				r := getnode(2);
				TG.mem[r+1].int := copynodelist(TG.mem[p+1].int);
			ELSE
				confusion(351)
			END (* CASE *)
		END (* IF *);
		WHILE words > 0 DO
			DEC(words);
			TG.mem[r+words] := TG.mem[p+words];
		END (* WHILE *);
		TG.mem[q].hh.rh := r;
		q := r;
		p := TG.mem[p].hh.rh;
	END (* WHILE *);
	TG.mem[q].hh.rh := 0;
	q := TG.mem[h].hh.rh;
	TG.mem[h].hh.rh := TG.avail;
	TG.avail := h;
	RETURN q;
END copynodelist;

PROCEDURE newchoice*() : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMCU.newchoice");
	p := getnode(3);
	TG.mem[p].hh.b0 := 15;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].hh.lh := 0;
	TG.mem[p+1].hh.rh := 0;
	TG.mem[p+2].hh.lh := 0;
	TG.mem[p+2].hh.rh := 0;
	RETURN p;
END newchoice;

PROCEDURE newnoad*() : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMCU.newnoad");
	p := getnode(4);
	TG.mem[p].hh.b0 := 16;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].hh := TG.emptyfield;
	TG.mem[p+3].hh := TG.emptyfield;
	TG.mem[p+2].hh := TG.emptyfield;
	RETURN p;
END newnoad;

PROCEDURE cleanbox(p : TG.halfword; s : TG.smallnumber) : TG.halfword;
(* LABEL : 40 *)
VAR
	q : TG.halfword;
	savestyle : TG.smallnumber;
	x : TG.halfword;
	r : TG.halfword;
BEGIN
	Debug("TMCU.cleanbox");
	LOOP
		CASE TG.mem[p].hh.rh OF
				1 : 	TG.curmlist := newnoad();
						TG.mem[TG.curmlist+1] := TG.mem[p];
			| 2 : 	q := TG.mem[p].hh.lh;
						EXIT	(* GOTO 40 *)
			| 3 : 	TG.curmlist := TG.mem[p].hh.lh
		ELSE
			q := newnullbox();
			EXIT	(* GOTO 40 *)
		END (* CASE *);
		savestyle := TG.curstyle;
		TG.curstyle := s;
		TG.mlistpenalties := FALSE;
		mlisttohlist;
		q := TG.mem[TG.memtop-3].hh.rh;
		TG.curstyle := savestyle;
		IF TG.curstyle < 4 THEN
			TG.cursize := 0
		ELSE
			TG.cursize := 16*((TG.curstyle-2) DIV 2)
		END (* IF *);
		TG.curmu := xovern(TG.fontinfo[6+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int, 18);
		EXIT
	END; (* LOOP *)

(* 40 :  *)
	IF (q >= TG.himemmin) OR (q = 0) THEN
		(*TG.termwritestring("cleanbox:  hpack");	TG.termwriteln;*)
		x := hpack(q, 0, 1)
	ELSE
		IF (TG.mem[q].hh.rh = 0) & (TG.mem[q].hh.b0 <= 1) & (TG.mem[q+4].int = 0) THEN
			x := q
		ELSE
			(*TG.termwritestring("cleanbox:  hpack 2");	TG.termwriteln;*)
			x := hpack(q, 0, 1)
		END (* IF *)
	END (* IF *);
	q := TG.mem[x+5].hh.rh;
	IF (q >= TG.himemmin) THEN
		r := TG.mem[q].hh.rh;
		IF r # 0 THEN
			IF TG.mem[r].hh.rh = 0 THEN
				IF ~(r >= TG.himemmin) THEN
					IF TG.mem[r].hh.b0 = 11 THEN
						freenode(r, 2);
						TG.mem[q].hh.rh := 0;
					END (* IF *)
				END (* IF *)
			END (* IF *)
		END (* IF *);
	END (* IF *);
	RETURN x;
END cleanbox;

PROCEDURE rebox(b : TG.halfword; w : TG.scaled) : TG.halfword;
VAR
	p : TG.halfword;
	f : TG.internalfontnumber;
	v : TG.scaled;
	tmp : LONGINT;
BEGIN
	Debug("TMCU.rebox");
	IF (TG.mem[b+1].int # w) & (TG.mem[b+5].hh.rh # 0) THEN
		IF TG.mem[b].hh.b0 = 1 THEN
			(*TG.termwritestring("rebox:  hpack");	TG.termwriteln;*)
			b := hpack(b, 0, 1)
		END (* IF *);
		p := TG.mem[b+5].hh.rh;
		IF ((p >= TG.himemmin)) & (TG.mem[p].hh.rh = 0) THEN
			f := TG.mem[p].hh.b0;
			tmp := TG.charbase[f]+TG.mem[p].hh.b1;
			v := TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
			IF v # TG.mem[b+1].int THEN
				TG.mem[p].hh.rh := newkern(TG.mem[b+1].int-v)
			END (* IF *);
		END (* IF *);
		freenode(b, 7);
		b := newglue(12);
		TG.mem[b].hh.rh := p;
		WHILE TG.mem[p].hh.rh # 0 DO
			p := TG.mem[p].hh.rh
		END (* WHILE *);
		TG.mem[p].hh.rh := newglue(12);
		(*TG.termwritestring("rebox:  hpack 2");	TG.termwriteln;*)
		RETURN hpack(b, w, 0);
	ELSE
		TG.mem[b+1].int := w;
		RETURN b;
	END (* IF *);
END rebox;

PROCEDURE fractionrule(t : TG.scaled) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMCU.fractionrule");
	p := newrule();
	TG.mem[p+3].int := t;
	TG.mem[p+2].int := 0;
	RETURN p;
END fractionrule;

PROCEDURE heightplusdepth(f : TG.internalfontnumber; c : TG.quarterword) : TG.scaled;
VAR
	q : TG.fourquarters;
	hd : TG.eightbits;
BEGIN
	Debug("TMCU.heightplusdepth");
	q := TG.fontinfo[TG.charbase[f]+c].qqqq;
	hd := q.b1;
	RETURN TG.fontinfo[TG.heightbase[f]+(hd) DIV 16].int+TG.fontinfo[TG.depthbase[f]+(hd) MOD 16].int;
END heightplusdepth;

PROCEDURE charbox(f : TG.internalfontnumber; c : TG.quarterword) : TG.halfword;
VAR
	q : TG.fourquarters;
	hd : TG.eightbits;
	b, p : TG.halfword;
BEGIN
	Debug("TMCU.charbox");
	q := TG.fontinfo[TG.charbase[f]+c].qqqq;
	hd := q.b1;
	b := newnullbox();
	TG.mem[b+1].int := TG.fontinfo[TG.widthbase[f]+q.b0].int+TG.fontinfo[TG.italicbase[f]+(q.b2) DIV 4].int;
	TG.mem[b+3].int := TG.fontinfo[TG.heightbase[f]+(hd) DIV 16].int;
	TG.mem[b+2].int := TG.fontinfo[TG.depthbase[f]+(hd) MOD 16].int;
	p := getavail();
	TG.mem[p].hh.b1 := c;
	TG.mem[p].hh.b0 := f;
	TG.mem[b+5].hh.rh := p;
	RETURN b;
END charbox;

PROCEDURE stackintobox(b : TG.halfword; f : TG.internalfontnumber; c : TG.quarterword);
VAR
	p : TG.halfword;
BEGIN
	Debug("TMCU.stackintobox");
	p := charbox(f, c);
	TG.mem[p].hh.rh := TG.mem[b+5].hh.rh;
	TG.mem[b+5].hh.rh := p;
	TG.mem[b+3].int := TG.mem[p+3].int;
END stackintobox;

PROCEDURE vardelimiter(d : TG.halfword; s : TG.smallnumber; v : TG.scaled) : TG.halfword;
(* LABEL : 40, 22 *)
VAR
	b : TG.halfword;
	f, g : TG.internalfontnumber;
	c, x, y : TG.quarterword;
	m, n : LONGINT;
	u : TG.scaled;
	w : TG.scaled;
	q : TG.fourquarters;
	hd : TG.eightbits;
	r : TG.fourquarters;
	z : TG.smallnumber;
	largeattempt : BOOLEAN;
	goto : SHORTINT;
BEGIN
	Debug("TMCU.vardelimiter");
	f := 0;
	w := 0;
	largeattempt := FALSE;
	z := TG.mem[d].qqqq.b0;
	x := TG.mem[d].qqqq.b1;
	LOOP
		WHILE TRUE DO
			IF (z # 0) OR (x # 0) THEN
				z := z+s+16;
				REPEAT
					z := z-16;
					g := TG.eqtb[11335+z-1].hh.rh;
					IF g # 0 THEN
						y := x;
						IF (y >= TG.fontbc[g]) & (y <= TG.fontec[g]) THEN
(* 22 :  *)
							LOOP
								goto := -1;
								q := TG.fontinfo[TG.charbase[g]+y].qqqq;
								IF (q.b0 > 0) THEN
									IF ((q.b2) MOD 4) = 3 THEN
										f := g;
										c := y;
										goto := 40;	EXIT	(* GOTO 40 *)
									END (* IF *);
									hd := q.b1;
									u := TG.fontinfo[TG.heightbase[g]+(hd) DIV 16].int+TG.fontinfo[TG.depthbase[g]+(hd) MOD 16].int;
									IF u > w THEN
										f := g;
										c := y;
										w := u;
										IF u >= v THEN
											goto := 40;	EXIT	(* GOTO 40 *)
										END (* IF *);
									END (* IF *);
									IF ((q.b2) MOD 4) = 2 THEN
										y := q.b3;
										goto := 22	(* GOTO 22 *)
									END (* IF *)
								END; (* IF *)
								IF goto # 22 THEN
									EXIT
								END (* IF *)
							END; (* LOOP *)
							IF goto = 40 THEN
								EXIT
							END (* IF *)
						END (* IF *);
					END (* IF *);
				UNTIL z < 16;
			END (* IF *);
			IF largeattempt THEN
				EXIT	(* GOTO 40 *)
			END (* IF *);
			largeattempt := TRUE;
			z := TG.mem[d].qqqq.b2;
			x := TG.mem[d].qqqq.b3;
		END (* WHILE *)
	END; (* LOOP *)

(* 40 :  *)
	IF f # 0 THEN
		IF ((q.b2) MOD 4) = 3 THEN
			b := newnullbox();
			TG.mem[b].hh.b0 := 1;
			r := TG.fontinfo[TG.extenbase[f]+q.b3].qqqq;
			c := r.b3;
			u := heightplusdepth(f, c);
			w := 0;
			q := TG.fontinfo[TG.charbase[f]+c].qqqq;
			TG.mem[b+1].int := TG.fontinfo[TG.widthbase[f]+q.b0].int+TG.fontinfo[TG.italicbase[f]+(q.b2) DIV 4].int;
			c := r.b2;
			IF c # 0 THEN
				w := w+heightplusdepth(f, c)
			END (* IF *);
			c := r.b1;
			IF c # 0 THEN
				w := w+heightplusdepth(f, c)
			END (* IF *);
			c := r.b0;
			IF c # 0 THEN
				w := w+heightplusdepth(f, c)
			END (* IF *);
			n := 0;
			IF u > 0 THEN
				WHILE w < v DO
					w := w+u;
					INC(n);
					IF r.b1 # 0 THEN
						w := w+u
					END (* IF *);
				END (* WHILE *)
			END (* IF *);
			c := r.b2;
			IF c # 0 THEN
				stackintobox(b, f, c)
			END (* IF *);
			c := r.b3;
			FOR m := 1 TO n DO
				stackintobox(b, f, c)
			END (* FOR *);
			c := r.b1;
			IF c # 0 THEN
				stackintobox(b, f, c);
				c := r.b3;
				FOR m := 1 TO n DO
					stackintobox(b, f, c)
				END (* FOR *);
			END (* IF *);
			c := r.b0;
			IF c # 0 THEN
				stackintobox(b, f, c)
			END (* IF *);
			TG.mem[b+2].int := w-TG.mem[b+3].int;
		ELSE
			b := charbox(f, c)
		END (* IF *)
	ELSE
		b := newnullbox();
		TG.mem[b+1].int := TG.eqtb[13241-1].int;
	END (* IF *);
	TG.mem[b+4].int := half(TG.mem[b+3].int-TG.mem[b+2].int)-TG.fontinfo[22+TG.parambase[TG.eqtb[11337+s-1].hh.rh(*-1*)](*-1*)].int;
	RETURN b;
END vardelimiter;

PROCEDURE makefraction(q : TG.halfword);
VAR
	p, v, x, y, z : TG.halfword;
	delta, delta1, delta2, shiftup, shiftdown, clr : TG.scaled;
BEGIN
	Debug("TMCU.makefraction");
	IF TG.mem[q+1].int = 1073741824 THEN
		TG.mem[q+1].int := TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
	END (* IF *);
	x := cleanbox(q+2, TG.curstyle+2-2*(TG.curstyle DIV 6));
	z := cleanbox(q+3, 2*(TG.curstyle DIV 2)+3-2*(TG.curstyle DIV 6));
	IF TG.mem[x+1].int < TG.mem[z+1].int THEN
		x := rebox(x, TG.mem[z+1].int)
	ELSE
		z := rebox(z, TG.mem[x+1].int)
	END (* IF *);
	IF TG.curstyle < 2 THEN
		shiftup := TG.fontinfo[8+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int;
		shiftdown := TG.fontinfo[11+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int;
	ELSE
		shiftdown := TG.fontinfo[12+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int;
		IF TG.mem[q+1].int # 0 THEN
			shiftup := TG.fontinfo[9+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
		ELSE
			shiftup := TG.fontinfo[10+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
		END (* IF *);
	END (* IF *);
	IF TG.mem[q+1].int = 0 THEN
		IF TG.curstyle < 2 THEN
			clr := 7*TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
		ELSE
			clr := 3*TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
		END (* IF *);
		delta := half(clr-((shiftup-TG.mem[x+2].int)-(TG.mem[z+3].int-shiftdown)));
		IF delta > 0 THEN
			shiftup := shiftup+delta;
			shiftdown := shiftdown+delta;
		END (* IF *);
	ELSE
		IF TG.curstyle < 2 THEN
			clr := 3*TG.mem[q+1].int
		ELSE
			clr := TG.mem[q+1].int
		END (* IF *);
		delta := half(TG.mem[q+1].int);
		delta1 := clr-((shiftup-TG.mem[x+2].int)-(TG.fontinfo[22+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int+delta));
		delta2 := clr-((TG.fontinfo[22+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int-delta)-(TG.mem[z+3].int-shiftdown));
		IF delta1 > 0 THEN
			shiftup := shiftup+delta1
		END (* IF *);
		IF delta2 > 0 THEN
			shiftdown := shiftdown+delta2
		END (* IF *);
	END (* IF *);
	v := newnullbox();
	TG.mem[v].hh.b0 := 1;
	TG.mem[v+3].int := shiftup+TG.mem[x+3].int;
	TG.mem[v+2].int := TG.mem[z+2].int+shiftdown;
	TG.mem[v+1].int := TG.mem[x+1].int;
	IF TG.mem[q+1].int = 0 THEN
		p := newkern((shiftup-TG.mem[x+2].int)-(TG.mem[z+3].int-shiftdown));
		TG.mem[p].hh.rh := z;
	ELSE
		y := fractionrule(TG.mem[q+1].int);
		p := newkern((TG.fontinfo[22+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int-delta)-(TG.mem[z+3].int-shiftdown));
		TG.mem[y].hh.rh := p;
		TG.mem[p].hh.rh := z;
		p := newkern((shiftup-TG.mem[x+2].int)-(TG.fontinfo[22+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int+delta));
		TG.mem[p].hh.rh := y;
	END (* IF *);
	TG.mem[x].hh.rh := p;
	TG.mem[v+5].hh.rh := x;
	IF TG.curstyle < 2 THEN
		delta := TG.fontinfo[20+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
	ELSE
		delta := TG.fontinfo[21+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
	END (* IF *);
	x := vardelimiter(q+4, TG.cursize, delta);
	TG.mem[x].hh.rh := v;
	z := vardelimiter(q+5, TG.cursize, delta);
	TG.mem[v].hh.rh := z;
	TG.mem[q+1].int := hpack(x, 0, 1);
END makefraction;

PROCEDURE fetch(a : TG.halfword);
BEGIN
	Debug("TMCU.fetch");
	TG.curc := TG.mem[a].hh.b1;
	TG.curf := TG.eqtb[11335+TG.mem[a].hh.b0+TG.cursize-1].hh.rh;
	IF TG.curf = 0 THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(335);
		printsize(TG.cursize);
		printchar(32);
		printint(TG.mem[a].hh.b0);
		print(878);
		print(TG.curc);
		printchar(41);
		TG.helpptr := 4;
		TG.helpline[3] := 879;
		TG.helpline[2] := 880;
		TG.helpline[1] := 881;
		TG.helpline[0] := 882;
		error;
		TG.curi := TG.nullcharacter;
		TG.mem[a].hh.rh := 0;
	ELSE
		IF (TG.curc >= TG.fontbc[TG.curf]) & (TG.curc <= TG.fontec[TG.curf]) THEN
			TG.curi := TG.fontinfo[TG.charbase[TG.curf]+TG.curc].qqqq
		ELSE
			TG.curi := TG.nullcharacter
		END (* IF *);
		IF ~((TG.curi.b0 > 0)) THEN
			charwarning(TG.curf, TG.curc);
			TG.mem[a].hh.rh := 0;
		END (* IF *);
	END (* IF *);
END fetch;

PROCEDURE makeop(q : TG.halfword) : TG.scaled;
VAR
	delta : TG.scaled;
	p, v, x, y, z : TG.halfword;
	c : TG.quarterword;
	i : TG.fourquarters;
	shiftup, shiftdown : TG.scaled;
BEGIN
	Debug("TMCU.makeop");
	IF (TG.mem[q].hh.b1 = 0) & (TG.curstyle < 2) THEN
		TG.mem[q].hh.b1 := 1
	END (* IF *);
	IF TG.mem[q+1].hh.rh = 1 THEN
		fetch(q+1);
		IF (TG.curstyle < 2) & (((TG.curi.b2) MOD 4) = 2) THEN
			c := TG.curi.b3;
			i := TG.fontinfo[TG.charbase[TG.curf]+c].qqqq;
			IF (i.b0 > 0) THEN
				TG.curc := c;
				TG.curi := i;
				TG.mem[q+1].hh.b1 := c;
			END (* IF *);
		END (* IF *);
		delta := TG.fontinfo[TG.italicbase[TG.curf]+(TG.curi.b2) DIV 4].int;
		x := cleanbox(q+1, TG.curstyle);
		IF (TG.mem[q+3].hh.rh # 0) & (TG.mem[q].hh.b1 # 1) THEN
			TG.mem[x+1].int := TG.mem[x+1].int-delta
		END (* IF *);
		TG.mem[x+4].int := half(TG.mem[x+3].int-TG.mem[x+2].int)-TG.fontinfo[22+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int;
		TG.mem[q+1].hh.rh := 2;
		TG.mem[q+1].hh.lh := x;
	ELSE
		delta := 0
	END (* IF *);
	IF TG.mem[q].hh.b1 = 1 THEN
		x := cleanbox(q+2, 2*(TG.curstyle DIV 4)+4+(TG.curstyle MOD 2));
		y := cleanbox(q+1, TG.curstyle);
		z := cleanbox(q+3, 2*(TG.curstyle DIV 4)+5);
		v := newnullbox();
		TG.mem[v].hh.b0 := 1;
		TG.mem[v+1].int := TG.mem[y+1].int;
		IF TG.mem[x+1].int > TG.mem[v+1].int THEN
			TG.mem[v+1].int := TG.mem[x+1].int
		END (* IF *);
		IF TG.mem[z+1].int > TG.mem[v+1].int THEN
			TG.mem[v+1].int := TG.mem[z+1].int
		END (* IF *);
		x := rebox(x, TG.mem[v+1].int);
		y := rebox(y, TG.mem[v+1].int);
		z := rebox(z, TG.mem[v+1].int);
		TG.mem[x+4].int := half(delta);
		TG.mem[z+4].int := -TG.mem[x+4].int;
		TG.mem[v+3].int := TG.mem[y+3].int;
		TG.mem[v+2].int := TG.mem[y+2].int;
		IF TG.mem[q+2].hh.rh = 0 THEN
			freenode(x, 7);
			TG.mem[v+5].hh.rh := y;
		ELSE
			shiftup := TG.fontinfo[11+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int-TG.mem[x+2].int;
			IF shiftup < TG.fontinfo[9+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int THEN
				shiftup := TG.fontinfo[9+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
			END (* IF *);
			p := newkern(shiftup);
			TG.mem[p].hh.rh := y;
			TG.mem[x].hh.rh := p;
			p := newkern(TG.fontinfo[13+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int);
			TG.mem[p].hh.rh := x;
			TG.mem[v+5].hh.rh := p;
			TG.mem[v+3].int := TG.mem[v+3].int+TG.fontinfo[13+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int+
											TG.mem[x+3].int+TG.mem[x+2].int+shiftup;
		END (* IF *);
		IF TG.mem[q+3].hh.rh = 0 THEN
			freenode(z, 7)
		ELSE
			shiftdown := TG.fontinfo[12+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int-TG.mem[z+3].int;
			IF shiftdown < TG.fontinfo[10+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int THEN
				shiftdown := TG.fontinfo[10+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
			END (* IF *);
			p := newkern(shiftdown);
			TG.mem[y].hh.rh := p;
			TG.mem[p].hh.rh := z;
			p := newkern(TG.fontinfo[13+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int);
			TG.mem[z].hh.rh := p;
			TG.mem[v+2].int := TG.mem[v+2].int+TG.fontinfo[13+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int+
											TG.mem[z+3].int+TG.mem[z+2].int+shiftdown;
		END (* IF *);
		TG.mem[q+1].int := v;
	END (* IF *);
	RETURN delta;
END makeop;

PROCEDURE makeord(q : TG.halfword);
(* LABEL : 20, 10 *)
VAR
	a : LONGINT;
	p, r : TG.halfword;
	goto : SHORTINT;
BEGIN
	Debug("TMCU.makeord");
(* 20 :  *)
LOOP
LOOP
	IF TG.mem[q+3].hh.rh = 0 THEN
		IF TG.mem[q+2].hh.rh = 0 THEN
			IF TG.mem[q+1].hh.rh = 1 THEN
				p := TG.mem[q].hh.rh;
				IF p # 0 THEN
					IF (TG.mem[p].hh.b0 >= 16) & (TG.mem[p].hh.b0 <= 22) THEN
						IF TG.mem[p+1].hh.rh = 1 THEN
							IF TG.mem[p+1].hh.b0 = TG.mem[q+1].hh.b0 THEN
								TG.mem[q+1].hh.rh := 4;
								fetch(q+1);
								IF ((TG.curi.b2) MOD 4) = 1 THEN
									a := TG.ligkernbase[TG.curf]+TG.curi.b3;
									TG.curc := TG.mem[p+1].hh.b1;
									TG.curi := TG.fontinfo[a].qqqq;
									IF TG.curi.b0 > 128 THEN
										a := TG.ligkernbase[TG.curf]+256*TG.curi.b2+TG.curi.b3+32768-256*(128);
										TG.curi := TG.fontinfo[a].qqqq;
									END (* IF *);
									WHILE TRUE DO
										IF TG.curi.b1 = TG.curc THEN
											IF TG.curi.b0 <= 128 THEN
												IF TG.curi.b2 >= 128 THEN
													p := newkern(TG.fontinfo[TG.kernbase[TG.curf]+256*TG.curi.b2+TG.curi.b3].int);
													TG.mem[p].hh.rh := TG.mem[q].hh.rh;
													TG.mem[q].hh.rh := p;
													RETURN	(* GOTO 10 *)
												ELSE
													IF TG.interrupt # 0 THEN
														pauseforinstructions
													END (* IF *);
													CASE TG.curi.b2 OF
															1, 5 : 	TG.mem[q+1].hh.b1 := TG.curi.b3
														| 2, 6 : 	TG.mem[p+1].hh.b1 := TG.curi.b3
														| 3, 7, 11 : 	r := newnoad();
														TG.mem[r+1].hh.b1 := TG.curi.b3;
														TG.mem[r+1].hh.b0 := TG.mem[q+1].hh.b0;
														TG.mem[q].hh.rh := r;
														TG.mem[r].hh.rh := p;
														IF TG.curi.b2 < 11 THEN
															TG.mem[r+1].hh.rh := 1
														ELSE
															TG.mem[r+1].hh.rh := 4
														END (* IF *);
													ELSE
														TG.mem[q].hh.rh := TG.mem[p].hh.rh;
														TG.mem[q+1].hh.b1 := TG.curi.b3;
														TG.mem[q+3] := TG.mem[p+3];
														TG.mem[q+2] := TG.mem[p+2];
														freenode(p, 4);
													END (* CASE *);
													IF TG.curi.b2 > 3 THEN
														RETURN	(* GOTO 10 *)
													END (* IF *);
													TG.mem[q+1].hh.rh := 1;
													goto := 20;	EXIT	(* GOTO 20 *)
												END (* IF *)
											END (* IF *)
										END (* IF *);
										IF TG.curi.b0 >= 128 THEN
											RETURN	(* GOTO 10 *)
										END (* IF *);
										a := a+TG.curi.b0+1;
										TG.curi := TG.fontinfo[a].qqqq;
									END (* WHILE *);
								END (* IF *);
							END (* IF *)
						END (* IF *)
					END (* IF *)
				END (* IF *)
			END (* IF *)
		END (* IF *)
	END; (* IF *)
	goto := -1;	EXIT
END; (* LOOP *)
IF goto # 20 THEN
	EXIT
END (* IF *)
END (* LOOP *)
(* 10 :  *)
END makeord;

PROCEDURE overbar(b : TG.halfword; k, t : TG.scaled) : TG.halfword;
VAR
	p, q : TG.halfword;
BEGIN
	Debug("TMCU.overbar");
	p := newkern(k);
	TG.mem[p].hh.rh := b;
	q := fractionrule(t);
	TG.mem[q].hh.rh := p;
	p := newkern(t);
	TG.mem[p].hh.rh := q;
	RETURN vpackage(p, 0, 1, 1073741823);
END overbar;

PROCEDURE makeradical(q : TG.halfword);
VAR
	x, y : TG.halfword;
	delta, clr : TG.scaled;
	tmp: LONGINT;
BEGIN
	Debug("TMCU.makeradical");
	x := cleanbox(q+1, 2*(TG.curstyle DIV 2)+1);
	IF TG.curstyle < 2 THEN
		clr := TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int+
				(ABS(TG.fontinfo[5+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int) DIV 4)
	ELSE
		clr := TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int;
		clr := clr+(ABS(clr) DIV 4);
	END (* IF *);
	y := vardelimiter(q+4, TG.cursize, TG.mem[x+3].int+TG.mem[x+2].int+clr+
			TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int);
	tmp := TG.mem[x+3].int+TG.mem[x+2].int+clr;
	delta := TG.mem[y+2].int-tmp   (*(TG.mem[x+3].int+TG.mem[x+2].int+clr)*);
	IF delta > 0 THEN
		clr := clr+half(delta)
	END (* IF *);
	TG.mem[y+4].int := -(TG.mem[x+3].int+clr);
	TG.mem[y].hh.rh := overbar(x, clr, TG.mem[y+3].int);
	(*TG.termwritestring("makeradical:  hpack");	TG.termwriteln;*)
	TG.mem[q+1].hh.lh := hpack(y, 0, 1);
	TG.mem[q+1].hh.rh := 2;
END makeradical;

PROCEDURE makeover(q : TG.halfword);
BEGIN
	Debug("TMCU.makeover");
	TG.mem[q+1].hh.lh := overbar(cleanbox(q+1, 2*(TG.curstyle DIV 2)+1), 3*
										TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int, 
										TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int);
	TG.mem[q+1].hh.rh := 2;
END makeover;

PROCEDURE makeunder(q : TG.halfword);
VAR
	p, x, y : TG.halfword;
	delta : TG.scaled;
BEGIN
	Debug("TMCU.makeunder");
	x := cleanbox(q+1, TG.curstyle);
	p := newkern(3*TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int);
	TG.mem[x].hh.rh := p;
	TG.mem[p].hh.rh := fractionrule(TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int);
	y := vpackage(x, 0, 1, 1073741823);
	delta := TG.mem[y+3].int+TG.mem[y+2].int+TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int;
	TG.mem[y+3].int := TG.mem[x+3].int;
	TG.mem[y+2].int := delta-TG.mem[y+3].int;
	TG.mem[q+1].hh.lh := y;
	TG.mem[q+1].hh.rh := 2;
END makeunder;

PROCEDURE makemathaccent(q : TG.halfword);
(* LABEL : 30, 31 *)
VAR
	p, x, y : TG.halfword;
	a : LONGINT;
	c : TG.quarterword;
	f : TG.internalfontnumber;
	i : TG.fourquarters;
	s : TG.scaled;
	h : TG.scaled;
	delta : TG.scaled;
	w : TG.scaled;
BEGIN
	Debug("TMCU.makemathaccent");
	fetch(q+4);
	IF (TG.curi.b0 > 0) THEN
		i := TG.curi;
		c := TG.curc;
		f := TG.curf;
		s := 0;
		LOOP
			IF TG.mem[q+1].hh.rh = 1 THEN
				fetch(q+1);
				IF ((TG.curi.b2) MOD 4) = 1 THEN
					a := TG.ligkernbase[TG.curf]+TG.curi.b3;
					TG.curi := TG.fontinfo[a].qqqq;
					IF TG.curi.b0 > 128 THEN
						a := TG.ligkernbase[TG.curf]+256*TG.curi.b2+TG.curi.b3+32768-256*(128);
						TG.curi := TG.fontinfo[a].qqqq;
					END (* IF *);
					WHILE TRUE DO
						IF TG.curi.b1 = TG.skewchar[TG.curf] THEN
							IF TG.curi.b2 >= 128 THEN
								IF TG.curi.b0 <= 128 THEN
									s := TG.fontinfo[TG.kernbase[TG.curf]+256*TG.curi.b2+TG.curi.b3].int
								END (* IF *)
							END (* IF *);
							EXIT	(* GOTO 31 *)
						END (* IF *);
						IF TG.curi.b0 >= 128 THEN
							EXIT	(* GOTO 31 *)
						END (* IF *);
						a := a+TG.curi.b0+1;
						TG.curi := TG.fontinfo[a].qqqq;
					END (* WHILE *);
				END (* IF *);
			END (* IF *);
			EXIT
		END; (* LOOP *)

(* 31 :  *)
		x := cleanbox(q+1, 2*(TG.curstyle DIV 2)+1);
		w := TG.mem[x+1].int;
		h := TG.mem[x+3].int;
		LOOP
			WHILE TRUE DO
				IF ((i.b2) MOD 4) # 2 THEN
					EXIT	(* GOTO 30 *)
				END (* IF *);
				y := i.b3;
				i := TG.fontinfo[TG.charbase[f]+y].qqqq;
				IF ~(i.b0 > 0) THEN
					EXIT	(* GOTO 30 *)
				END (* IF *);
				IF TG.fontinfo[TG.widthbase[f]+i.b0].int > w THEN
					EXIT	(* GOTO 30 *)
				END (* IF *);
				c := y;
			END (* WHILE *)
		END; (* LOOP *)

(* 30 :  *)
		IF h < TG.fontinfo[5+TG.parambase[f]].int THEN
			delta := h
		ELSE
			delta := TG.fontinfo[5+TG.parambase[f]].int
		END (* IF *);
		IF (TG.mem[q+2].hh.rh # 0) OR (TG.mem[q+3].hh.rh # 0) THEN
			IF TG.mem[q+1].hh.rh = 1 THEN
				flushnodelist(x);
				x := newnoad();
				TG.mem[x+1] := TG.mem[q+1];
				TG.mem[x+2] := TG.mem[q+2];
				TG.mem[x+3] := TG.mem[q+3];
				TG.mem[q+2].hh := TG.emptyfield;
				TG.mem[q+3].hh := TG.emptyfield;
				TG.mem[q+1].hh.rh := 3;
				TG.mem[q+1].hh.lh := x;
				x := cleanbox(q+1, TG.curstyle);
				delta := delta+TG.mem[x+3].int-h;
				h := TG.mem[x+3].int;
			END (* IF *)
		END (* IF *);
		y := charbox(f, c);
		TG.mem[y+4].int := s+half(w-TG.mem[y+1].int);
		TG.mem[y+1].int := 0;
		p := newkern(-delta);
		TG.mem[p].hh.rh := x;
		TG.mem[y].hh.rh := p;
		y := vpackage(y, 0, 1, 1073741823);
		TG.mem[y+1].int := TG.mem[x+1].int;
		IF TG.mem[y+3].int < h THEN
			p := newkern(h-TG.mem[y+3].int);
			TG.mem[p].hh.rh := TG.mem[y+5].hh.rh;
			TG.mem[y+5].hh.rh := p;
			TG.mem[y+3].int := h;
		END (* IF *);
		TG.mem[q+1].hh.lh := y;
		TG.mem[q+1].hh.rh := 2;
	END (* IF *);
END makemathaccent;

PROCEDURE makevcenter(q : TG.halfword);
VAR
	v : TG.halfword;
	delta : TG.scaled;
BEGIN
	Debug("TMCU.makevcenter");
	v := TG.mem[q+1].hh.lh;
	IF TG.mem[v].hh.b0 # 1 THEN
		confusion(536)
	END (* IF *);
	delta := TG.mem[v+3].int+TG.mem[v+2].int;
	TG.mem[v+3].int := TG.fontinfo[22+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int+half(delta);
	TG.mem[v+2].int := delta-TG.mem[v+3].int;
END makevcenter;

PROCEDURE mathglue(g : TG.halfword; m : TG.scaled) : TG.halfword;
VAR
	p : TG.halfword;
	n : LONGINT;
	f : TG.scaled;
BEGIN
	Debug("TMCU.mathglue");
	n := xovern(m, 65536);
	f := TG.texremainder;
	IF f < 0 THEN
		DEC(n);
		f := f+65536;
	END (* IF *);
	p := getnode(4);
	TG.mem[p+1].int := multandadd(n, TG.mem[g+1].int, xnoverd(TG.mem[g+1].int, f, 65536), 1073741823);
	TG.mem[p].hh.b0 := TG.mem[g].hh.b0;
	IF TG.mem[p].hh.b0 = 0 THEN
		TG.mem[p+2].int := multandadd(n, TG.mem[g+2].int, xnoverd(TG.mem[g+2].int, f, 65536), 1073741823)
	ELSE
		TG.mem[p+2].int := TG.mem[g+2].int
	END (* IF *);
	TG.mem[p].hh.b1 := TG.mem[g].hh.b1;
	IF TG.mem[p].hh.b1 = 0 THEN
		TG.mem[p+3].int := multandadd(n, TG.mem[g+3].int, xnoverd(TG.mem[g+3].int, f, 65536), 1073741823)
	ELSE
		TG.mem[p+3].int := TG.mem[g+3].int
	END (* IF *);
	RETURN p;
END mathglue;

PROCEDURE mathkern(p : TG.halfword; m : TG.scaled);
VAR
	n : LONGINT;
	f : TG.scaled;
BEGIN
	Debug("TMCU.mathkern");
	IF TG.mem[p].hh.b1 = 99 THEN
		n := xovern(m, 65536);
		f := TG.texremainder;
		IF f < 0 THEN
			DEC(n);
			f := f+65536;
		END (* IF *);
		TG.mem[p+1].int := multandadd(n, TG.mem[p+1].int, xnoverd(TG.mem[p+1].int, f, 65536), 1073741823);
		TG.mem[p].hh.b1 := 1;
	END (* IF *);
END mathkern;

PROCEDURE makescripts(q : TG.halfword; delta : TG.scaled);
VAR
	p, x, y, z : TG.halfword;
	shiftup, shiftdown, clr : TG.scaled;
	t : TG.smallnumber;
BEGIN
	Debug("TMCU.makescripts");
	p := TG.mem[q+1].int;
	IF (p >= TG.himemmin) THEN
		shiftup := 0;
		shiftdown := 0;
	ELSE
		(*TG.termwritestring("makescripts:  hpack");	TG.termwriteln;*)
		z := hpack(p, 0, 1);
		IF TG.curstyle < 4 THEN
			t := 16
		ELSE
			t := 32
		END (* IF *);
		shiftup := TG.mem[z+3].int-TG.fontinfo[18+TG.parambase[TG.eqtb[11337+t-1].hh.rh(*-1*)](*-1*)].int;
		shiftdown := TG.mem[z+2].int+TG.fontinfo[19+TG.parambase[TG.eqtb[11337+t-1].hh.rh(*-1*)](*-1*)].int;
		freenode(z, 7);
	END (* IF *);
	IF TG.mem[q+2].hh.rh = 0 THEN
		x := cleanbox(q+3, 2*(TG.curstyle DIV 4)+5);
		TG.mem[x+1].int := TG.mem[x+1].int+TG.eqtb[13242-1].int;
		IF shiftdown < TG.fontinfo[16+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int THEN
			shiftdown := TG.fontinfo[16+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
		END (* IF *);
		clr := TG.mem[x+3].int-(ABS(TG.fontinfo[5+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int*4) DIV 5);
		IF shiftdown < clr THEN
			shiftdown := clr
		END (* IF *);
		TG.mem[x+4].int := shiftdown;
	ELSE
		x := cleanbox(q+2, 2*(TG.curstyle DIV 4)+4+(TG.curstyle MOD 2));
		TG.mem[x+1].int := TG.mem[x+1].int+TG.eqtb[13242-1].int;
		IF ODD(TG.curstyle) THEN
			clr := TG.fontinfo[15+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
		ELSE
			IF TG.curstyle < 2 THEN
				clr := TG.fontinfo[13+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
			ELSE
				clr := TG.fontinfo[14+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
			END (* IF *)
		END (* IF *);
		IF shiftup < clr THEN
			shiftup := clr
		END (* IF *);
		clr := TG.mem[x+2].int+(ABS(TG.fontinfo[5+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int) DIV 4);
		IF shiftup < clr THEN
			shiftup := clr
		END (* IF *);
		IF TG.mem[q+3].hh.rh = 0 THEN
			TG.mem[x+4].int := -shiftup
		ELSE
			y := cleanbox(q+3, 2*(TG.curstyle DIV 4)+5);
			TG.mem[y+1].int := TG.mem[y+1].int+TG.eqtb[13242-1].int;
			IF shiftdown < TG.fontinfo[17+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int THEN
				shiftdown := TG.fontinfo[17+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int
			END (* IF *);
			clr := 4*TG.fontinfo[8+TG.parambase[TG.eqtb[11338+TG.cursize-1].hh.rh(*-1*)](*-1*)].int-((shiftup-TG.mem[x+2].int)-(TG.mem[y+3].int-shiftdown));
			IF clr > 0 THEN
				shiftdown := shiftdown+clr;
				clr := (ABS(TG.fontinfo[5+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int*4) DIV 5)-(shiftup-TG.mem[x+2].int);
				IF clr > 0 THEN
					shiftup := shiftup+clr;
					shiftdown := shiftdown-clr;
				END (* IF *);
			END (* IF *);
			TG.mem[x+4].int := delta;
			p := newkern((shiftup-TG.mem[x+2].int)-(TG.mem[y+3].int-shiftdown));
			TG.mem[x].hh.rh := p;
			TG.mem[p].hh.rh := y;
			x := vpackage(x, 0, 1, 1073741823);
			TG.mem[x+4].int := shiftdown;
		END (* IF *);
	END (* IF *);
	IF TG.mem[q+1].int = 0 THEN
		TG.mem[q+1].int := x
	ELSE
		p := TG.mem[q+1].int;
		WHILE TG.mem[p].hh.rh # 0 DO
			p := TG.mem[p].hh.rh
		END (* WHILE *);
		TG.mem[p].hh.rh := x;
	END (* IF *);
END makescripts;

PROCEDURE makeleftright(q : TG.halfword; style : TG.smallnumber; maxd, maxh : TG.scaled) : TG.smallnumber;
VAR
	delta, delta1, delta2 : TG.scaled;
BEGIN
	Debug("TMCU.makeleftright");
	IF style < 4 THEN
		TG.cursize := 0
	ELSE
		TG.cursize := 16*((style-2) DIV 2)
	END (* IF *);
	delta2 := maxd+TG.fontinfo[22+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int;
	delta1 := maxh+maxd-delta2;
	IF delta2 > delta1 THEN
		delta1 := delta2
	END (* IF *);
	delta := (delta1 DIV 500)*TG.eqtb[12681-1].int;
	delta2 := delta1+delta1-TG.eqtb[13240-1].int;
	IF delta < delta2 THEN
		delta := delta2
	END (* IF *);
	TG.mem[q+1].int := vardelimiter(q+1, TG.cursize, delta);
	RETURN TG.mem[q].hh.b0-(10);
END makeleftright;

PROCEDURE mlisttohlist*;
(* LABEL : 21, 82, 80, 81, 83, 30 *)
VAR
	mlist : TG.halfword;
	penalties : BOOLEAN;
	style : TG.smallnumber;
	savestyle : TG.smallnumber;
	q : TG.halfword;
	r : TG.halfword;
	rtype : TG.smallnumber;
	t : TG.smallnumber;
	p, x, y, z : TG.halfword;
	pen : LONGINT;
	s : TG.smallnumber;
	maxh, maxd : TG.scaled;
	delta : TG.scaled;
	goto : SHORTINT;
BEGIN
	Debug("TMCU.mlisttohlist");
	mlist := TG.curmlist;
	penalties := TG.mlistpenalties;
	style := TG.curstyle;
	q := mlist;
	r := 0;
	rtype := 17;
	maxh := 0;
	maxd := 0;
	IF TG.curstyle < 4 THEN
		TG.cursize := 0
	ELSE
		TG.cursize := 16*((TG.curstyle-2) DIV 2)
	END (* IF *);
	TG.curmu := xovern(TG.fontinfo[6+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int, 18);
	WHILE q # 0 DO
(* 21 :  *)
		LOOP
		LOOP
		delta := 0;
		CASE TG.mem[q].hh.b0 OF
				18 : 	CASE rtype OF
								17..20, 22, 30 : 	TG.mem[q].hh.b0 := 16;
															goto := 21;	EXIT	(* GOTO 21 *)
							ELSE
							END (* CASE *)
			| 19, 21, 22, 31 : 	IF rtype = 18 THEN
												TG.mem[r].hh.b0 := 16
											END (* IF *);
											IF TG.mem[q].hh.b0 = 31 THEN
												goto := 80;	EXIT	(* GOTO 80 *)
											END (* IF *);
			| 30 : 	goto := 80;	EXIT	(* GOTO 80 *)
			| 25 : 	makefraction(q);
						goto := 82;	EXIT	(* GOTO 82 *)
			| 17 : 	delta := makeop(q);
						IF TG.mem[q].hh.b1 = 1 THEN
							goto := 82;	EXIT	(* GOTO 82 *)
						END (* IF *);
			| 16 : 	makeord(q)
			| 20, 23 : 
			| 24 : 	makeradical(q)
			| 27 : 	makeover(q)
			| 26 : 	makeunder(q)
			| 28 : 	makemathaccent(q)
			| 29 : 	makevcenter(q)
			| 14 : 	TG.curstyle := TG.mem[q].hh.b1;
						IF TG.curstyle < 4 THEN
							TG.cursize := 0
						ELSE
							TG.cursize := 16*((TG.curstyle-2) DIV 2)
						END (* IF *);
						TG.curmu := xovern(TG.fontinfo[6+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int, 18);
						goto := 81;	EXIT	(* GOTO 81 *)
			| 15 : 	CASE TG.curstyle DIV 2 OF
								0 : 	p := TG.mem[q+1].hh.lh;
										TG.mem[q+1].hh.lh := 0;
							| 1 : 	p := TG.mem[q+1].hh.rh;
										TG.mem[q+1].hh.rh := 0;
							| 2 : 	p := TG.mem[q+2].hh.lh;
										TG.mem[q+2].hh.lh := 0;
							| 3 : 	p := TG.mem[q+2].hh.rh;
										TG.mem[q+2].hh.rh := 0;
						END (* CASE *);
						flushnodelist(TG.mem[q+1].hh.lh);
						flushnodelist(TG.mem[q+1].hh.rh);
						flushnodelist(TG.mem[q+2].hh.lh);
						flushnodelist(TG.mem[q+2].hh.rh);
						TG.mem[q].hh.b0 := 14;
						TG.mem[q].hh.b1 := TG.curstyle;
						TG.mem[q+1].int := 0;
						TG.mem[q+2].int := 0;
						IF p # 0 THEN
							z := TG.mem[q].hh.rh;
							TG.mem[q].hh.rh := p;
							WHILE TG.mem[p].hh.rh # 0 DO
								p := TG.mem[p].hh.rh
							END (* WHILE *);
							TG.mem[p].hh.rh := z;
						END (* IF *);
						goto := 81;	EXIT	(* GOTO 81 *)
			| 3, 4, 5, 8, 12, 7 : 	goto := 81;	EXIT	(* GOTO 81 *)
			| 2 : 	IF TG.mem[q+3].int > maxh THEN
							maxh := TG.mem[q+3].int
						END (* IF *);
						IF TG.mem[q+2].int > maxd THEN
							maxd := TG.mem[q+2].int
						END (* IF *);
						goto := 81;	EXIT	(* GOTO 81 *)
			| 10 : 	IF TG.mem[q].hh.b1 = 99 THEN
							x := TG.mem[q+1].hh.lh;
							y := mathglue(x, TG.curmu);
							deleteglueref(x);
							TG.mem[q+1].hh.lh := y;
							TG.mem[q].hh.b1 := 0;
						ELSE
							IF (TG.cursize # 0) & (TG.mem[q].hh.b1 = 98) THEN
								p := TG.mem[q].hh.rh;
								IF p # 0 THEN
									IF (TG.mem[p].hh.b0 = 10) OR (TG.mem[p].hh.b0 = 11) THEN
										TG.mem[q].hh.rh := TG.mem[p].hh.rh;
										TG.mem[p].hh.rh := 0;
										flushnodelist(p);
									END (* IF *)
								END (* IF *);
							END (* IF *)
						END (* IF *);
						goto := 81;	EXIT	(* GOTO 81 *)
			| 11 : 	mathkern(q, TG.curmu);
						goto := 81;	EXIT	(* GOTO 81 *)
		ELSE
			confusion(883)
		END (* CASE *);
		CASE TG.mem[q+1].hh.rh OF
				1, 4 : 	fetch(q+1);
							IF (TG.curi.b0 > 0) THEN
								delta := TG.fontinfo[TG.italicbase[TG.curf]+(TG.curi.b2) DIV 4].int;
								p := newcharacter(TG.curf, TG.curc);
								IF (TG.mem[q+1].hh.rh = 4) & (TG.fontinfo[2+TG.parambase[TG.curf]].int # 0) THEN
									delta := 0
								END (* IF *);
								IF (TG.mem[q+3].hh.rh = 0) & (delta # 0) THEN
									TG.mem[p].hh.rh := newkern(delta);
									delta := 0;
								END (* IF *);
							ELSE
								p := 0
							END (* IF *);
			| 0 : 	p := 0
			| 2 : 	p := TG.mem[q+1].hh.lh
			| 3 : 	TG.curmlist := TG.mem[q+1].hh.lh;
						savestyle := TG.curstyle;
						TG.mlistpenalties := FALSE;
						mlisttohlist;
						TG.curstyle := savestyle;
						IF TG.curstyle < 4 THEN
							TG.cursize := 0
						ELSE
							TG.cursize := 16*((TG.curstyle-2) DIV 2)
						END (* IF *);
						TG.curmu := xovern(TG.fontinfo[6+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int, 18);
						(*TG.termwritestring("mlisttohlist:  hpack");	TG.termwriteln;*)
						p := hpack(TG.mem[TG.memtop-3].hh.rh, 0, 1)
		ELSE
			confusion(884)
		END (* CASE *);
		TG.mem[q+1].int := p;
		IF (TG.mem[q+3].hh.rh = 0) & (TG.mem[q+2].hh.rh = 0) THEN
			goto := 82;	EXIT	(* GOTO 82 *)
		END (* IF *);
		makescripts(q, delta);
		goto := 82;	EXIT
		END; (* LOOP *)

(* 82 :  *)
		IF goto = 82 THEN
			(*TG.termwritestring("mlisttohlist:  hpack 2");	TG.termwriteln;*)
			z := hpack(TG.mem[q+1].int, 0, 1);
			IF TG.mem[z+3].int > maxh THEN
				maxh := TG.mem[z+3].int
			END (* IF *);
			IF TG.mem[z+2].int > maxd THEN
				maxd := TG.mem[z+2].int
			END (* IF *);
			freenode(z, 7);
			goto := 80
		END; (* IF *)

(* 80 :  *)
		IF goto = 80 THEN
			r := q;
			rtype := TG.mem[r].hh.b0;
			goto := 81
		END; (* IF *)

(* 81 :  *)
		IF goto = 81 THEN
			q := TG.mem[q].hh.rh
		END; (* IF *)
		IF goto # 21 THEN
			EXIT
		END (* IF *)
		END (* LOOP *)
	END (* WHILE *);
	IF rtype = 18 THEN
		TG.mem[r].hh.b0 := 16
	END (* IF *);
	p := TG.memtop-3;
	TG.mem[p].hh.rh := 0;
	q := mlist;
	rtype := 0;
	TG.curstyle := style;
	IF TG.curstyle < 4 THEN
		TG.cursize := 0
	ELSE
		TG.cursize := 16*((TG.curstyle-2) DIV 2)
	END (* IF *);
	TG.curmu := xovern(TG.fontinfo[6+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int, 18);
	WHILE q # 0 DO
		LOOP
		t := 16;
		s := 4;
		pen := 10000;
		CASE TG.mem[q].hh.b0 OF
				17, 20..23 : 	t := TG.mem[q].hh.b0
			| 18 : 	t := 18;
						pen := TG.eqtb[12672-1].int;
			| 19 : 	t := 19;
						pen := TG.eqtb[12673-1].int;
			| 16, 29, 27, 26 : 
			| 24 : 	s := 5
			| 28 : 	s := 5
			| 25 : 	t := 23;
						s := 6;
			| 30, 31 : 	t := makeleftright(q, style, maxd, maxh)
			| 14 : 	TG.curstyle := TG.mem[q].hh.b1;
						s := 3;
						IF TG.curstyle < 4 THEN
							TG.cursize := 0
						ELSE
							TG.cursize := 16*((TG.curstyle-2) DIV 2)
						END (* IF *);
						TG.curmu := xovern(TG.fontinfo[6+TG.parambase[TG.eqtb[11337+TG.cursize-1].hh.rh(*-1*)](*-1*)].int, 18);
						goto := 83;	EXIT	(* GOTO 83 *)
			| 8, 12, 2, 7, 5, 3, 4, 10, 11 : 	TG.mem[p].hh.rh := q;
															p := q;
															q := TG.mem[q].hh.rh;
															TG.mem[p].hh.rh := 0;
															goto := 30;	EXIT	(* GOTO 30 *)
		ELSE
			confusion(885)
		END (* CASE *);
		IF rtype > 0 THEN
			CASE TG.strpool[rtype*8+t+TG.magicoffset] OF
					48 : 	x := 0
				| 49 : 	IF TG.curstyle < 4 THEN
								x := 15
							ELSE
								x := 0
							END (* IF *)
				| 50 : 	x := 15
				| 51 : 	IF TG.curstyle < 4 THEN
								x := 16
							ELSE
								x := 0
							END (* IF *)
				| 52 : 	IF TG.curstyle < 4 THEN
								x := 17
							ELSE
								x := 0
							END (* IF *)
			ELSE
				confusion(887)
			END (* CASE *);
			IF x # 0 THEN
				y := mathglue(TG.eqtb[10282+x-1].hh.rh, TG.curmu);
				z := newglue(y);
				TG.mem[y].hh.rh := 0;
				TG.mem[p].hh.rh := z;
				p := z;
				TG.mem[z].hh.b1 := x+1;
			END (* IF *);
		END (* IF *);
		IF TG.mem[q+1].int # 0 THEN
			TG.mem[p].hh.rh := TG.mem[q+1].int;
			REPEAT
				p := TG.mem[p].hh.rh;
			UNTIL TG.mem[p].hh.rh = 0;
		END (* IF *);
		IF penalties THEN
			IF TG.mem[q].hh.rh # 0 THEN
				IF pen < 10000 THEN
					rtype := TG.mem[TG.mem[q].hh.rh].hh.b0;
					IF rtype # 12 THEN
						IF rtype # 19 THEN
							z := newpenalty(pen);
							TG.mem[p].hh.rh := z;
							p := z;
						END (* IF *)
					END (* IF *);
				END (* IF *)
			END (* IF *)
		END (* IF *);
		rtype := t;
		goto := 83;	EXIT
		END; (* LOOP *)

(* 83 :  *)
		IF goto = 83 THEN
			r := q;
			q := TG.mem[q].hh.rh;
			freenode(r, s)
		END (* IF *)

(* 30 :  *)
	END (* WHILE *);
END mlisttohlist;

PROCEDURE freezepagespecs(s : TG.smallnumber);
BEGIN
	Debug("TMCU.freezepagespecs");
	TG.pagecontents := s;
	TG.pagesofar[0] := TG.eqtb[13234-1].int;
	TG.pagemaxdepth := TG.eqtb[13235-1].int;
	TG.pagesofar[7] := 0;
	TG.pagesofar[1] := 0;
	TG.pagesofar[2] := 0;
	TG.pagesofar[3] := 0;
	TG.pagesofar[4] := 0;
	TG.pagesofar[5] := 0;
	TG.pagesofar[6] := 0;
	TG.leastpagecost := 1073741823;
END freezepagespecs;

PROCEDURE boxerror*(n : TG.eightbits);
BEGIN
	Debug("TMCU.boxerror");
	error;
	begindiagnostic;
	printnl(830);
	showbox(TG.eqtb[11078+n-1].hh.rh);
	enddiagnostic(TRUE);
	flushnodelist(TG.eqtb[11078+n-1].hh.rh);
	TG.eqtb[11078+n-1].hh.rh := 0;
END boxerror;

PROCEDURE ensurevbox(n : TG.eightbits);
VAR
	p : TG.halfword;
BEGIN
	Debug("TMCU.ensurevbox");
	p := TG.eqtb[11078+n-1].hh.rh;
	IF p # 0 THEN
		IF TG.mem[p].hh.b0 = 0 THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(983);
			TG.helpptr := 3;
			TG.helpline[2] := 984;
			TG.helpline[1] := 985;
			TG.helpline[0] := 986;
			boxerror(n);
		END (* IF *)
	END (* IF *);
END ensurevbox;

PROCEDURE vertbreak(p : TG.halfword; h, d : TG.scaled) : TG.halfword;
(* LABEL : 30, 45, 90 *)
VAR
	prevp : TG.halfword;
	q, r : TG.halfword;
	pi : LONGINT;
	b : LONGINT;
	leastcost : LONGINT;
	bestplace : TG.halfword;
	prevdp : TG.scaled;
	t : TG.smallnumber;
	goto : SHORTINT;
BEGIN
	Debug("TMCU.vertbreak");
	prevp := p;
	leastcost := 1073741823;
	TG.activewidth[1-1] := 0;
	TG.activewidth[2-1] := 0;
	TG.activewidth[3-1] := 0;
	TG.activewidth[4-1] := 0;
	TG.activewidth[5-1] := 0;
	TG.activewidth[6-1] := 0;
	prevdp := 0;
	WHILE TRUE DO
		LOOP
		IF p = 0 THEN
			pi := -10000
		ELSE
			CASE TG.mem[p].hh.b0 OF
					0, 1, 2 : 	TG.activewidth[1-1] := TG.activewidth[1-1]+prevdp+TG.mem[p+3].int;
									prevdp := TG.mem[p+2].int;
									goto := 45;	EXIT	(* GOTO 45 *)
				| 8 : 	goto := 45;	EXIT	(* GOTO 45 *)
				| 10 : 	IF (TG.mem[prevp].hh.b0 < 9) THEN
								pi := 0
							ELSE
								goto := 90;	EXIT	(* GOTO 90 *)
							END (* IF *)
				| 11 : 	IF TG.mem[p].hh.rh = 0 THEN
								t := 12
							ELSE
								t := TG.mem[TG.mem[p].hh.rh].hh.b0
							END (* IF *);
							IF t = 10 THEN
								pi := 0
							ELSE
								goto := 90;	EXIT	(* GOTO 90 *)
							END (* IF *)
				| 12 : 	pi := TG.mem[p+1].int
				| 4, 3 : 	goto := 45;	EXIT	(* GOTO 45 *)
			ELSE
				confusion(954)
			END (* CASE *)
		END (* IF *);
		IF pi < 10000 THEN
			IF TG.activewidth[1-1] < h THEN
				IF (TG.activewidth[3-1] # 0) OR (TG.activewidth[4-1] # 0) OR (TG.activewidth[5-1] # 0) THEN
					b := 0
				ELSE
					b := badness(h-TG.activewidth[1-1], TG.activewidth[2-1])
				END (* IF *)
			ELSE
				IF TG.activewidth[1-1]-h > TG.activewidth[6-1] THEN
					b := 1073741823
				ELSE
					b := badness(TG.activewidth[1-1]-h, TG.activewidth[6-1])
				END (* IF *)
			END (* IF *);
			IF b < 1073741823 THEN
				IF pi <= -10000 THEN
					b := pi
				ELSE
					IF b < 10000 THEN
						b := b+pi
					ELSE
						b := 100000
					END (* IF *)
				END (* IF *)
			END (* IF *);
			IF b <= leastcost THEN
				bestplace := p;
				leastcost := b;
				TG.bestheightplusdepth := TG.activewidth[1-1]+prevdp;
			END (* IF *);
			IF (b = 1073741823) OR (pi <= -10000) THEN
				RETURN bestplace	(* GOTO 30 *)
			END (* IF *);
		END (* IF *);
		IF (TG.mem[p].hh.b0 < 10) OR (TG.mem[p].hh.b0 > 11) THEN
			goto := 45;	EXIT	(* GOTO 45 *)
		END (* IF *);
		goto := 90;	EXIT
		END; (* LOOP *)

(* 90 :  *)
		IF goto = 90 THEN
			IF TG.mem[p].hh.b0 = 11 THEN
				q := p
			ELSE
				q := TG.mem[p+1].hh.lh;
				TG.activewidth[2+TG.mem[q].hh.b0-1] := TG.activewidth[2+TG.mem[q].hh.b0-1]+TG.mem[q+2].int;
				TG.activewidth[6-1] := TG.activewidth[6-1]+TG.mem[q+3].int;
				IF (TG.mem[q].hh.b1 # 0) & (TG.mem[q+3].int # 0) THEN
					IF TG.interaction = 3 THEN
					END (* IF *);
					printnl(262);
					print(955);
					TG.helpptr := 4;
					TG.helpline[3] := 956;
					TG.helpline[2] := 957;
					TG.helpline[1] := 958;
					TG.helpline[0] := 916;
					error;
					r := newspec(q);
					TG.mem[r].hh.b1 := 0;
					deleteglueref(q);
					TG.mem[p+1].hh.lh := r;
					q := r;
				END (* IF *);
			END (* IF *);
			TG.activewidth[1-1] := TG.activewidth[1-1]+prevdp+TG.mem[q+1].int;
			prevdp := 0
		END; (* IF *)

(* 45 :  *)
		IF prevdp > d THEN
			TG.activewidth[1-1] := TG.activewidth[1-1]+prevdp-d;
			prevdp := d;
		END (* IF *);
		prevp := p;
		p := TG.mem[prevp].hh.rh;
	END (* WHILE *);

(* 30 :  *)
	RETURN bestplace
END vertbreak;

PROCEDURE normalparagraph*;
BEGIN
	Debug("TMCU.normalparagraph");
	IF TG.eqtb[12682-1].int # 0 THEN
		eqworddefine(12682, 0)
	END (* IF *);
	IF TG.eqtb[13247-1].int # 0 THEN
		eqworddefine(13247, 0)
	END (* IF *);
	IF TG.eqtb[12704-1].int # 1 THEN
		eqworddefine(12704, 1)
	END (* IF *);
	IF TG.eqtb[10812-1].hh.rh # 0 THEN
		eqdefine(10812, 118, 0)
	END (* IF *);
END normalparagraph;

PROCEDURE fireup(c : TG.halfword);
(* LABEL : 10 *)
VAR
	p, q, r, s : TG.halfword;
	prevp : TG.halfword;
	n : LONGINT;
	wait : BOOLEAN;
	savevbadness : LONGINT;
	savevfuzz : TG.scaled;
	savesplittopskip : TG.halfword;
BEGIN
	Debug("TMCU.fireup");
	IF TG.mem[TG.bestpagebreak].hh.b0 = 12 THEN
		geqworddefine(12702, TG.mem[TG.bestpagebreak+1].int);
		TG.mem[TG.bestpagebreak+1].int := 10000;
	ELSE
		geqworddefine(12702, 10000)
	END (* IF *);
	IF TG.curmark[2] # 0 THEN
		IF TG.curmark[0] # 0 THEN
			deletetokenref(TG.curmark[0])
		END (* IF *);
		TG.curmark[0] := TG.curmark[2];
		INC(TG.mem[TG.curmark[0]].hh.lh);
		deletetokenref(TG.curmark[1]);
		TG.curmark[1] := 0;
	END (* IF *);
	IF c = TG.bestpagebreak THEN
		TG.bestpagebreak := 0
	END (* IF *);
	IF TG.eqtb[11333-1].hh.rh # 0 THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(335);
		printesc(406);
		print(997);
		TG.helpptr := 2;
		TG.helpline[1] := 998;
		TG.helpline[0] := 986;
		boxerror(255);
	END (* IF *);
	TG.insertpenalties := 0;
	savesplittopskip := TG.eqtb[10292-1].hh.rh;
	IF TG.eqtb[12716-1].int <= 0 THEN
		r := TG.mem[TG.memtop].hh.rh;
		WHILE r # TG.memtop DO
			IF TG.mem[r+2].hh.lh # 0 THEN
				n := TG.mem[r].hh.b1;
				ensurevbox(n);
				IF TG.eqtb[11078+n-1].hh.rh = 0 THEN
					TG.eqtb[11078+n-1].hh.rh := newnullbox()
				END (* IF *);
				p := TG.eqtb[11078+n-1].hh.rh+5;
				WHILE TG.mem[p].hh.rh # 0 DO
					p := TG.mem[p].hh.rh
				END (* WHILE *);
				TG.mem[r+2].hh.rh := p;
			END (* IF *);
			r := TG.mem[r].hh.rh;
		END (* WHILE *);
	END (* IF *);
	q := TG.memtop-4;
	TG.mem[q].hh.rh := 0;
	prevp := TG.memtop-2;
	p := TG.mem[prevp].hh.rh;
	WHILE p # TG.bestpagebreak DO
		IF TG.mem[p].hh.b0 = 3 THEN
			IF TG.eqtb[12716-1].int <= 0 THEN
				r := TG.mem[TG.memtop].hh.rh;
				WHILE TG.mem[r].hh.b1 # TG.mem[p].hh.b1 DO
					r := TG.mem[r].hh.rh
				END (* WHILE *);
				IF TG.mem[r+2].hh.lh = 0 THEN
					wait := TRUE
				ELSE
					wait := FALSE;
					s := TG.mem[r+2].hh.rh;
					TG.mem[s].hh.rh := TG.mem[p+4].hh.lh;
					IF TG.mem[r+2].hh.lh = p THEN
						IF TG.mem[r].hh.b0 = 1 THEN
							IF (TG.mem[r+1].hh.lh = p) & (TG.mem[r+1].hh.rh # 0) THEN
								WHILE TG.mem[s].hh.rh # TG.mem[r+1].hh.rh DO
									s := TG.mem[s].hh.rh
								END (* WHILE *);
								TG.mem[s].hh.rh := 0;
								TG.eqtb[10292-1].hh.rh := TG.mem[p+4].hh.rh;
								TG.mem[p+4].hh.lh := prunepagetop(TG.mem[r+1].hh.rh);
								IF TG.mem[p+4].hh.lh # 0 THEN
									TG.tempptr := vpackage(TG.mem[p+4].hh.lh, 0, 1, 1073741823);
									DebugPrintValue("fireup:  tempptr(1)=", TG.tempptr);
									TG.mem[p+3].int := TG.mem[TG.tempptr+3].int+TG.mem[TG.tempptr+2].int;
									freenode(TG.tempptr, 7);
									wait := TRUE;
								END (* IF *);
							END (* IF *)
						END (* IF *);
						TG.mem[r+2].hh.lh := 0;
						n := TG.mem[r].hh.b1;
						TG.tempptr := TG.mem[TG.eqtb[11078+n-1].hh.rh+5(*-1*)].hh.rh;
						DebugPrintValue("fireup:  tempptr(2)=", TG.tempptr);
						freenode(TG.eqtb[11078+n-1].hh.rh, 7);
						TG.eqtb[11078+n-1].hh.rh := vpackage(TG.tempptr, 0, 1, 1073741823);
					ELSE
						WHILE TG.mem[s].hh.rh # 0 DO
							s := TG.mem[s].hh.rh
						END (* WHILE *);
						TG.mem[r+2].hh.rh := s;
					END (* IF *);
				END (* IF *);
				TG.mem[prevp].hh.rh := TG.mem[p].hh.rh;
				TG.mem[p].hh.rh := 0;
				IF wait THEN
					TG.mem[q].hh.rh := p;
					q := p;
					INC(TG.insertpenalties);
				ELSE
					deleteglueref(TG.mem[p+4].hh.rh);
					freenode(p, 5);
				END (* IF *);
				p := prevp;
			END (* IF *);
		ELSE
			IF TG.mem[p].hh.b0 = 4 THEN
				IF TG.curmark[1] = 0 THEN
					TG.curmark[1] := TG.mem[p+1].int;
					INC(TG.mem[TG.curmark[1]].hh.lh);
				END (* IF *);
				IF TG.curmark[2] # 0 THEN
					deletetokenref(TG.curmark[2])
				END (* IF *);
				TG.curmark[2] := TG.mem[p+1].int;
				INC(TG.mem[TG.curmark[2]].hh.lh);
			END (* IF *)
		END (* IF *);
		prevp := p;
		p := TG.mem[prevp].hh.rh;
	END (* WHILE *);
	TG.eqtb[10292-1].hh.rh := savesplittopskip;
	IF p # 0 THEN
		IF TG.mem[TG.memtop-1].hh.rh = 0 THEN
			IF TG.nestptr = 0 THEN
				TG.curlist.tailfield := TG.pagetail
			ELSE
				TG.nest[0].tailfield := TG.pagetail
			END (* IF *)
		END (* IF *);
		TG.mem[TG.pagetail].hh.rh := TG.mem[TG.memtop-1].hh.rh;
		TG.mem[TG.memtop-1].hh.rh := p;
		TG.mem[prevp].hh.rh := 0;
	END (* IF *);
	savevbadness := TG.eqtb[12690-1].int;
	TG.eqtb[12690-1].int := 10000;
	savevfuzz := TG.eqtb[13239-1].int;
	TG.eqtb[13239-1].int := 1073741823;
	TG.eqtb[11333-1].hh.rh := vpackage(TG.mem[TG.memtop-2].hh.rh, TG.bestsize, 0, TG.pagemaxdepth);
	TG.eqtb[12690-1].int := savevbadness;
	TG.eqtb[13239-1].int := savevfuzz;
	IF TG.lastglue # 262143 THEN
		deleteglueref(TG.lastglue)
	END (* IF *);
	TG.pagecontents := 0;
	TG.pagetail := TG.memtop-2;
	TG.mem[TG.memtop-2].hh.rh := 0;
	TG.lastglue := 262143;
	TG.lastpenalty := 0;
	TG.lastkern := 0;
	TG.pagesofar[7] := 0;
	TG.pagemaxdepth := 0;
	IF q # TG.memtop-4 THEN
		TG.mem[TG.memtop-2].hh.rh := TG.mem[TG.memtop-4].hh.rh;
		TG.pagetail := q;
	END (* IF *);
	r := TG.mem[TG.memtop].hh.rh;
	WHILE r # TG.memtop DO
		q := TG.mem[r].hh.rh;
		freenode(r, 4);
		r := q;
	END (* WHILE *);
	TG.mem[TG.memtop].hh.rh := TG.memtop;
	IF (TG.curmark[0] # 0) & (TG.curmark[1] = 0) THEN
		TG.curmark[1] := TG.curmark[0];
		INC(TG.mem[TG.curmark[0]].hh.lh);
	END (* IF *);
	IF TG.eqtb[10813-1].hh.rh # 0 THEN
		IF TG.deadcycles >= TG.eqtb[12703-1].int THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(999);
			printint(TG.deadcycles);
			print(1000);
			TG.helpptr := 3;
			TG.helpline[2] := 1001;
			TG.helpline[1] := 1002;
			TG.helpline[0] := 1003;
			error;
		ELSE
			TG.outputactive := TRUE;
			INC(TG.deadcycles);
			pushnest;
			TG.curlist.modefield := -1;
			TG.curlist.auxfield.int := -65536000;
			TG.curlist.mlfield := -TG.line;
			begintokenlist(TG.eqtb[10813-1].hh.rh, 6);
			newsavelevel(8);
			normalparagraph;
			scanleftbrace;
			RETURN	(* GOTO 10 *)
		END (* IF *)
	END (* IF *);
	IF TG.mem[TG.memtop-2].hh.rh # 0 THEN
		IF TG.mem[TG.memtop-1].hh.rh = 0 THEN
			IF TG.nestptr = 0 THEN
				TG.curlist.tailfield := TG.pagetail
			ELSE
				TG.nest[0].tailfield := TG.pagetail
			END (* IF *)
		ELSE
			TG.mem[TG.pagetail].hh.rh := TG.mem[TG.memtop-1].hh.rh
		END (* IF *);
		TG.mem[TG.memtop-1].hh.rh := TG.mem[TG.memtop-2].hh.rh;
		TG.mem[TG.memtop-2].hh.rh := 0;
		TG.pagetail := TG.memtop-2;
	END (* IF *);
	shipout(TG.eqtb[11333-1].hh.rh);
	TG.eqtb[11333-1].hh.rh := 0;
(* 10 :  *)
END fireup;

PROCEDURE buildpage*;
(* LABEL : 10, 30, 31, 22, 80, 90 *)
VAR
	p : TG.halfword;
	q, r : TG.halfword;
	b, c : LONGINT;
	pi : LONGINT;
	n : LONGINT;
	delta, h, w : TG.scaled;
	goto : SHORTINT;
BEGIN
	Debug("TMCU.buildpage");
	IF (TG.mem[TG.memtop-1].hh.rh = 0) OR TG.outputactive THEN
		RETURN	(* GOTO 10 *)
	END (* IF *);
	REPEAT
(* 22 :  *)
		LOOP
		LOOP
		p := TG.mem[TG.memtop-1].hh.rh;
		IF TG.lastglue # 262143 THEN
			deleteglueref(TG.lastglue)
		END (* IF *);
		TG.lastpenalty := 0;
		TG.lastkern := 0;
		IF TG.mem[p].hh.b0 = 10 THEN
			TG.lastglue := TG.mem[p+1].hh.lh;
			INC(TG.mem[TG.lastglue].hh.rh);
		ELSE
			TG.lastglue := 262143;
			IF TG.mem[p].hh.b0 = 12 THEN
				TG.lastpenalty := TG.mem[p+1].int
			ELSE
				IF TG.mem[p].hh.b0 = 11 THEN
					TG.lastkern := TG.mem[p+1].int
				END (* IF *)
			END (* IF *);
		END (* IF *);
		CASE TG.mem[p].hh.b0 OF
				0, 1, 2 : 	IF TG.pagecontents < 2 THEN
									IF TG.pagecontents = 0 THEN
										freezepagespecs(2)
									ELSE
										TG.pagecontents := 2
									END (* IF *);
									q := newskipparam(9);
									IF TG.mem[TG.tempptr+1].int > TG.mem[p+3].int THEN
										TG.mem[TG.tempptr+1].int := TG.mem[TG.tempptr+1].int-TG.mem[p+3].int
									ELSE
										TG.mem[TG.tempptr+1].int := 0
									END (* IF *);
									TG.mem[q].hh.rh := p;
									TG.mem[TG.memtop-1].hh.rh := q;
									goto := 22;	EXIT	(* GOTO 22 *)
								ELSE
									TG.pagesofar[1] := TG.pagesofar[1]+TG.pagesofar[7]+TG.mem[p+3].int;
									TG.pagesofar[7] := TG.mem[p+2].int;
									goto := 80;	EXIT	(* GOTO 80 *)
								END (* IF *)
			| 8 : 	goto := 80;	EXIT	(* GOTO 80 *)
			| 10 : 	IF TG.pagecontents < 2 THEN
							goto := 31;	EXIT	(* GOTO 31 *)
						ELSE
							IF (TG.mem[TG.pagetail].hh.b0 < 9) THEN
								pi := 0
							ELSE
								goto := 90;	EXIT	(* GOTO 90 *)
							END (* IF *)
						END (* IF *)
			| 11 : 	IF TG.pagecontents < 2 THEN
							goto := 31;	EXIT	(* GOTO 31 *)
						ELSE
							IF TG.mem[p].hh.rh = 0 THEN
								RETURN	(* GOTO 10 *)
							ELSE
								IF TG.mem[TG.mem[p].hh.rh].hh.b0 = 10 THEN
									pi := 0
								ELSE
									goto := 90;	EXIT	(* GOTO 90 *)
								END (* IF *)
							END (* IF *)
						END (* IF *)
			| 12 : 	IF TG.pagecontents < 2 THEN
							goto := 31;	EXIT	(* GOTO 31 *)
						ELSE
							pi := TG.mem[p+1].int
						END (* IF *)
			| 4 : 	goto := 80;	EXIT	(* GOTO 80 *)
			| 3 : 	IF TG.pagecontents = 0 THEN
							freezepagespecs(1)
						END (* IF *);
						n := TG.mem[p].hh.b1;
						r := TG.memtop;
						WHILE n >= TG.mem[TG.mem[r].hh.rh].hh.b1 DO
							r := TG.mem[r].hh.rh
						END (* WHILE *);
						n := n;
						IF TG.mem[r].hh.b1 # n THEN
							q := getnode(4);
							TG.mem[q].hh.rh := TG.mem[r].hh.rh;
							TG.mem[r].hh.rh := q;
							r := q;
							TG.mem[r].hh.b1 := n;
							TG.mem[r].hh.b0 := 0;
							ensurevbox(n);
							IF TG.eqtb[11078+n-1].hh.rh = 0 THEN
								TG.mem[r+3].int := 0
							ELSE
								TG.mem[r+3].int := TG.mem[TG.eqtb[11078+n-1].hh.rh+3(*-1*)].int+TG.mem[TG.eqtb[11078+n-1].hh.rh+2(*-1*)].int
							END (* IF *);
							TG.mem[r+2].hh.lh := 0;
							q := TG.eqtb[10300+n-1].hh.rh;
							IF TG.eqtb[12718+n-1].int = 1000 THEN
								h := TG.mem[r+3].int
							ELSE
								h := xovern(TG.mem[r+3].int, 1000)*TG.eqtb[12718+n-1].int
							END (* IF *);
							TG.pagesofar[0] := TG.pagesofar[0]-h-TG.mem[q+1].int;
							TG.pagesofar[2+TG.mem[q].hh.b0] := TG.pagesofar[2+TG.mem[q].hh.b0]+TG.mem[q+2].int;
							TG.pagesofar[6] := TG.pagesofar[6]+TG.mem[q+3].int;
							IF (TG.mem[q].hh.b1 # 0) & (TG.mem[q+3].int # 0) THEN
								IF TG.interaction = 3 THEN
								END (* IF *);
								printnl(262);
								print(992);
								printesc(392);
								printint(n);
								TG.helpptr := 3;
								TG.helpline[2] := 993;
								TG.helpline[1] := 994;
								TG.helpline[0] := 916;
								error;
							END (* IF *);
						END (* IF *);
						IF TG.mem[r].hh.b0 = 1 THEN
							TG.insertpenalties := TG.insertpenalties+TG.mem[p+1].int
						ELSE
							TG.mem[r+2].hh.rh := p;
							delta := TG.pagesofar[0]-TG.pagesofar[1]-TG.pagesofar[7]+TG.pagesofar[6];
							IF TG.eqtb[12718+n-1].int = 1000 THEN
								h := TG.mem[p+3].int
							ELSE
								h := xovern(TG.mem[p+3].int, 1000)*TG.eqtb[12718+n-1].int
							END (* IF *);
							IF ((h <= 0) OR (h <= delta)) & (TG.mem[p+3].int+TG.mem[r+3].int <= TG.eqtb[13251+n-1].int) THEN
								TG.pagesofar[0] := TG.pagesofar[0]-h;
								TG.mem[r+3].int := TG.mem[r+3].int+TG.mem[p+3].int;
							ELSE
								IF TG.eqtb[12718+n-1].int <= 0 THEN
									w := 1073741823
								ELSE
									w := TG.pagesofar[0]-TG.pagesofar[1]-TG.pagesofar[7];
									IF TG.eqtb[12718+n-1].int # 1000 THEN
										w := xovern(w, TG.eqtb[12718+n-1].int)*1000
									END (* IF *);
								END (* IF *);
								IF w > TG.eqtb[13251+n-1].int-TG.mem[r+3].int THEN
									w := TG.eqtb[13251+n-1].int-TG.mem[r+3].int
								END (* IF *);
								q := vertbreak(TG.mem[p+4].hh.lh, w, TG.mem[p+2].int);
								TG.mem[r+3].int := TG.mem[r+3].int+TG.bestheightplusdepth;
								IF TG.eqtb[12718+n-1].int # 1000 THEN
									TG.bestheightplusdepth := xovern(TG.bestheightplusdepth, 1000)*TG.eqtb[12718+n-1].int
								END (* IF *);
								TG.pagesofar[0] := TG.pagesofar[0]-TG.bestheightplusdepth;
								TG.mem[r].hh.b0 := 1;
								TG.mem[r+1].hh.rh := q;
								TG.mem[r+1].hh.lh := p;
								IF q = 0 THEN
									TG.insertpenalties := TG.insertpenalties-10000
								ELSE
									IF TG.mem[q].hh.b0 = 12 THEN
										TG.insertpenalties := TG.insertpenalties+TG.mem[q+1].int
									END (* IF *)
								END (* IF *);
							END (* IF *);
						END (* IF *);
						goto := 80;	EXIT	(* GOTO 80 *)
		ELSE
			confusion(987)
		END (* CASE *);
		IF pi < 10000 THEN
			IF TG.pagesofar[1] < TG.pagesofar[0] THEN
				IF (TG.pagesofar[3] # 0) OR (TG.pagesofar[4] # 0) OR (TG.pagesofar[5] # 0) THEN
					b := 0
				ELSE
					b := badness(TG.pagesofar[0]-TG.pagesofar[1], TG.pagesofar[2])
				END (* IF *)
			ELSE
				IF TG.pagesofar[1]-TG.pagesofar[0] > TG.pagesofar[6] THEN
					b := 1073741823
				ELSE
					b := badness(TG.pagesofar[1]-TG.pagesofar[0], TG.pagesofar[6])
				END (* IF *)
			END (* IF *);
			IF b < 1073741823 THEN
				IF pi <= -10000 THEN
					c := pi
				ELSE
					IF b < 10000 THEN
						c := b+pi+TG.insertpenalties
					ELSE
						c := 100000
					END (* IF *)
				END (* IF *)
			ELSE
				c := b
			END (* IF *);
			IF TG.insertpenalties >= 10000 THEN
				c := 1073741823
			END (* IF *);
			IF c <= TG.leastpagecost THEN
				TG.bestpagebreak := p;
				TG.bestsize := TG.pagesofar[0];
				TG.leastpagecost := c;
				r := TG.mem[TG.memtop].hh.rh;
				WHILE r # TG.memtop DO
					TG.mem[r+2].hh.lh := TG.mem[r+2].hh.rh;
					r := TG.mem[r].hh.rh;
				END (* WHILE *);
			END (* IF *);
			IF (c = 1073741823) OR (pi <= -10000) THEN
				fireup(p);
				IF TG.outputactive THEN
					RETURN	(* GOTO 10 *)
				END (* IF *);
				goto := 30;	EXIT	(* GOTO 30 *)
			END (* IF *);
		END (* IF *);
		IF (TG.mem[p].hh.b0 < 10) OR (TG.mem[p].hh.b0 > 11) THEN
			goto := 80;	EXIT	(* GOTO 80 *)
		END (* IF *);
		goto := 90;	EXIT
		END; (* LOOP *)

(* 90 :  *)
		IF goto = 90 THEN
			IF TG.mem[p].hh.b0 = 11 THEN
				q := p
			ELSE
				q := TG.mem[p+1].hh.lh;
				TG.pagesofar[2+TG.mem[q].hh.b0] := TG.pagesofar[2+TG.mem[q].hh.b0]+TG.mem[q+2].int;
				TG.pagesofar[6] := TG.pagesofar[6]+TG.mem[q+3].int;
				IF (TG.mem[q].hh.b1 # 0) & (TG.mem[q+3].int # 0) THEN
					IF TG.interaction = 3 THEN
					END (* IF *);
					printnl(262);
					print(988);
					TG.helpptr := 4;
					TG.helpline[3] := 989;
					TG.helpline[2] := 957;
					TG.helpline[1] := 958;
					TG.helpline[0] := 916;
					error;
					r := newspec(q);
					TG.mem[r].hh.b1 := 0;
					deleteglueref(q);
					TG.mem[p+1].hh.lh := r;
					q := r;
				END (* IF *);
			END (* IF *);
			TG.pagesofar[1] := TG.pagesofar[1]+TG.pagesofar[7]+TG.mem[q+1].int;
			TG.pagesofar[7] := 0;
			goto := 80
		END; (* IF *)

(* 80 :  *)
		IF goto = 80 THEN
			IF TG.pagesofar[7] > TG.pagemaxdepth THEN
				TG.pagesofar[1] := TG.pagesofar[1]+TG.pagesofar[7]-TG.pagemaxdepth;
				TG.pagesofar[7] := TG.pagemaxdepth;
			END (* IF *);
			TG.mem[TG.pagetail].hh.rh := p;
			TG.pagetail := p;
			TG.mem[TG.memtop-1].hh.rh := TG.mem[p].hh.rh;
			TG.mem[p].hh.rh := 0;
			goto  := 30	(* GOTO 30 *)
		END; (* IF *)

(* 31 :  *)
		IF goto = 31 THEN
			TG.mem[TG.memtop-1].hh.rh := TG.mem[p].hh.rh;
			TG.mem[p].hh.rh := 0;
			flushnodelist(p);
			goto := 30
		END; (* IF *)

(* 30 :  *)
		IF goto # 22 THEN
			EXIT
		END (* IF *)
		END (* LOOP *)
	UNTIL TG.mem[TG.memtop-1].hh.rh = 0;
	IF TG.nestptr = 0 THEN
		TG.curlist.tailfield := TG.memtop-1
	ELSE
		TG.nest[0].tailfield := TG.memtop-1
	END (* IF *);
(* 10 :  *)
END buildpage;

PROCEDURE flushmath*;
BEGIN
	Debug("TMCU.flushmath");
	flushnodelist(TG.mem[TG.curlist.headfield].hh.rh);
	flushnodelist(TG.curlist.auxfield.int);
	TG.mem[TG.curlist.headfield].hh.rh := 0;
	TG.curlist.tailfield := TG.curlist.headfield;
	TG.curlist.auxfield.int := 0;
END flushmath;

BEGIN (* TeXMCU *)
(* From TeXGlobals *)
	streqstr := TG.streqstr;
	xnoverd  := TG.xnoverd;
	xovern := TG.xovern;
	printscaled := TG.printscaled;
	print := TG.print;
	printnl := TG.printnl;
	println := TG.println;
	printesc := TG.printesc;
	toint := TG.toint;
	flushlist := TG.flushlist;
	printcmdchr := TG.printcmdchr ;
	printint := TG.printint;
	printmode := TG.printmode;
	deleteglueref := TG.deleteglueref;
	multandadd := TG.multandadd ;
	deletetokenref := TG.deletetokenref;
	freenode := TG.freenode;
	half := TG.half;
	printchar := TG.printchar;
	printsize := TG.printsize;
	showbox := TG.showbox;
	enddiagnostic := TG.enddiagnostic;
	badness := TG.badness;
	begindiagnostic := TG.begindiagnostic;
	CheckINITEX := TG.CheckINITEX;
	Debug := TG.Debug;
	DebugPrintValue := TG.DebugPrintValue;

(* From TeXError *)
	makestring := TE.makestring;
	overflow := TE.overflow;
	getavail := TE.getavail;
	openlogfile := TE.openlogfile;
	backinput := TE.backinput;
	error := TE.error;
	inserror := TE.inserror;
	gettoken := TE.gettoken;
	pauseforinstructions := TE.pauseforinstructions;
	begintokenlist := TE.begintokenlist;
	flushnodelist := TE.flushnodelist;
	confusion := TE.confusion;
	eqdestroy := TE.eqdestroy;
	interror := TE.interror;
	pushnest := TE.pushnest;
	newsavelevel := TE.newsavelevel;
	getnode := TE.getnode;

(* From TeXIO *)
	scankeyword := IO.scankeyword;
	scandimen := IO.scandimen;
	getxtoken := IO.getxtoken;
	scanleftbrace := IO.scanleftbrace;
	scanoptionalequals := IO.scanoptionalequals;
	scanfilename := IO.scanfilename;
	eqdefine := IO.eqdefine;
	scanint := IO.scanint;
	readfontinfo := IO.readfontinfo;
	scancharnum := IO.scancharnum;
	scantoks := IO.scantoks;
	scaneightbitint := IO.scaneightbitint;
	newrule := IO.newrule;
	scansomethinginternal := IO.scansomethinginternal;
	muerror := IO.muerror ;
	newspec := IO.newspec;
	geqworddefine := IO.geqworddefine;
	eqworddefine := IO.eqworddefine;
	newskipparam := IO.newskipparam;
	newglue := IO.newglue;
	shipout := IO.shipout;
	newpenalty := IO.newpenalty;

(* From TeXRest *)
	vpackage := TR.vpackage;
	newnullbox := TR.newnullbox;
	hpack := TR.hpack;
	newkern := TR.newkern;
	charwarning := TR.charwarning;
	newcharacter := TR.newcharacter;
END TeXMCU.
