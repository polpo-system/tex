(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

(* Edward Muller 20.02.1999 *)
(*
	changes to TeX code in red.
	debug code in green.
	comments, labels & gotos in blue.
	oops! in pink
*)

MODULE TeXIO;

IMPORT TG := TeXGlobals, TE := TeXError, Files;


(* --------------------------------------------------------------------------- *)


VAR
(* From TeXGlobals *)
	triefix : PROCEDURE (p : TG.triepointer);
	printnl : PROCEDURE (s : TG.strnumber);
	print : PROCEDURE (s : LONGINT);
	printchar : PROCEDURE (s : TG.ASCIIcode);
	jumpout : PROCEDURE;
	printint : PROCEDURE (n : LONGINT);
	begindiagnostic : PROCEDURE;
	enddiagnostic : PROCEDURE (blankline : BOOLEAN);
	showbox : PROCEDURE (p : TG.halfword);
	aclose : PROCEDURE (VAR f : TG.alphafile);
	packfilename : PROCEDURE (n, a, e : TG.strnumber);
	writeln : PROCEDURE (VAR r : Files.Rider);
	aopenin : PROCEDURE (VAR f : TG.alphafile; VAR r : TG.alphafilerider) : BOOLEAN;
	eof : PROCEDURE (r : Files.Rider) : BOOLEAN;
	eoln : PROCEDURE (r : Files.Rider) : BOOLEAN;
	toint : PROCEDURE (x : LONGINT) : LONGINT;
	sprintcs : PROCEDURE (p : TG.halfword);
	printfilename : PROCEDURE (n, a, e : LONGINT);
	printesc : PROCEDURE (s : TG.strnumber);
	println : PROCEDURE;
	printscaled : PROCEDURE (s : TG.scaled);
	printcmdchr : PROCEDURE (cmd : TG.quarterword; chrcode : TG.halfword);
	xnoverd : PROCEDURE (x : TG.scaled; n, d : LONGINT) : TG.scaled;
	bclose : PROCEDURE (VAR f : TG.bytefile);
	slowprint : PROCEDURE (s : LONGINT);
	deleteglueref : PROCEDURE (p : TG.halfword);
	wopenout : PROCEDURE (VAR f : TG.wordfile; VAR r : TG.wordfilerider) : BOOLEAN;
	flushlist : PROCEDURE (p : TG.halfword);
	multandadd* : PROCEDURE (n : LONGINT; x, y, maxanswer : TG.scaled) : TG.scaled;
	rounddecimals : PROCEDURE (k : TG.smallnumber) : TG.scaled;
	wclose : PROCEDURE (VAR f : TG.wordfile);
	compresstrie : PROCEDURE (p : TG.triepointer) : TG.triepointer;
	dviswap : PROCEDURE;
	freenode : PROCEDURE (p : TG.halfword; s : TG.halfword);
	tokenshow : PROCEDURE (p : TG.halfword);
	aopenout : PROCEDURE (VAR f : TG.alphafile; VAR r : TG.alphafilerider) : BOOLEAN;
	deletetokenref : PROCEDURE (p : TG.halfword);
	dvifour : PROCEDURE (x : LONGINT);
	showtokenlist : PROCEDURE (p, q : LONGINT; l : LONGINT);
	dvifontdef : PROCEDURE (f : TG.internalfontnumber);
	printspec : PROCEDURE (p : LONGINT; s : TG.strnumber);
	round : PROCEDURE (num : TG.glueratio) : LONGINT;
	dvipop : PROCEDURE (l : LONGINT);
	printtwo : PROCEDURE (n : LONGINT);
	runaway : PROCEDURE;
	bopenout : PROCEDURE (VAR f : TG.bytefile; VAR r : TG.bytefilerider) : BOOLEAN;
	printromanint : PROCEDURE (n : LONGINT);
	printmeaning : PROCEDURE;
	printcs : PROCEDURE (p : LONGINT);
	showcurcmdchr : PROCEDURE;
	readln : PROCEDURE (VAR r : Files.Rider);
	read : PROCEDURE (VAR r : Files.Rider;	ch : CHAR);
	getc : PROCEDURE (VAR r : Files.Rider) : LONGINT;
	extensionirrelevantp : PROCEDURE (name, extention : ARRAY OF CHAR) : BOOLEAN;
	dumphh : PROCEDURE (h : TG.twohalves);
	dumpint : PROCEDURE (x : LONGINT);
	dumpthings : PROCEDURE (x, y : LONGINT);
	inputln : PROCEDURE (VAR r : Files.Rider;	b : BOOLEAN) : BOOLEAN;
	CheckINITEX : PROCEDURE (procname : ARRAY OF CHAR);
	Debug : PROCEDURE (str : ARRAY OF CHAR);
	DebugPrintValue : PROCEDURE (str : ARRAY OF CHAR; int : LONGINT);

(* From TeXError *)
	normalizeselector : PROCEDURE;
	error : PROCEDURE;
	backinput : PROCEDURE;
	overflow : PROCEDURE (s : TG.strnumber; n : LONGINT);
	getavail : PROCEDURE () : TG.halfword;
	makestring : PROCEDURE () : TG.strnumber;
	beginname : PROCEDURE;
	morename : PROCEDURE (c : TG.ASCIIcode) : BOOLEAN;
	endname : PROCEDURE;
	makenamestring : PROCEDURE () : TG.strnumber;
	packjobname : PROCEDURE (s : TG.strnumber);
	gettoken : PROCEDURE;
	promptfilename : PROCEDURE (s, e : TG.strnumber);
	begintokenlist : PROCEDURE (p : TG.halfword; t : TG.quarterword);
	getnext : PROCEDURE;
	beginfilereading : PROCEDURE;
	endfilereading : PROCEDURE;
	amakenamestring : PROCEDURE (VAR f : TG.alphafile) : TG.strnumber;
	openlogfile : PROCEDURE;
	firmuptheline : PROCEDURE;
	endtokenlist : PROCEDURE;
	inserror : PROCEDURE;
	idlookup : PROCEDURE (j, l : LONGINT) : TG.halfword;
	terminput : PROCEDURE;
	fatalerror : PROCEDURE (s : TG.strnumber);
	firstfit : PROCEDURE(p : TG.triepointer);
	confusion : PROCEDURE (s : TG.strnumber);
	flushnodelist : PROCEDURE (p : TG.halfword);
	eqdestroy : PROCEDURE (w : TG.memoryword);
	interror : PROCEDURE (n : LONGINT);
	getnode : PROCEDURE (s : LONGINT) : TG.halfword;
	wmakenamestring : PROCEDURE (VAR f : TG.wordfile) : TG.strnumber;
	sortavail : PROCEDURE;


(* ------------------------- FORWARD DECLARATIONS --------------------------- *)


PROCEDURE ^scanfourbitint*;
PROCEDURE ^scancharnum*;
PROCEDURE ^scaneightbitint*;
PROCEDURE ^expand*;
PROCEDURE ^getxtoken*;
PROCEDURE ^xtoken*;
PROCEDURE ^vlistout;
PROCEDURE ^preparemag*;
PROCEDURE ^findfontdimen*(writing : BOOLEAN);


(* --------------------------------------------------------------------------- *)


PROCEDURE newpenalty*(m : LONGINT) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("IO.newpenalty");
	p := getnode(2);
	TG.mem[p].hh.b0 := 12;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].int := m;
	RETURN p;
END newpenalty;

PROCEDURE newparamglue*(n : TG.smallnumber) : TG.halfword;
VAR
	p : TG.halfword;
	q : TG.halfword;
BEGIN
	Debug("IO.newparamglue");
	p := getnode(2);
	TG.mem[p].hh.b0 := 10;
	TG.mem[p].hh.b1 := n+1;
	TG.mem[p+1].hh.rh := 0;
	q := TG.eqtb[10282+n-1].hh.rh;
	TG.mem[p+1].hh.lh := q;
	INC(TG.mem[q].hh.rh);
	RETURN p;
END newparamglue;

PROCEDURE newglue*(q : TG.halfword) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("IO.newglue");
	p := getnode(2);
	TG.mem[p].hh.b0 := 10;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].hh.rh := 0;
	TG.mem[p+1].hh.lh := q;
	INC(TG.mem[q].hh.rh);
	RETURN p;
END newglue;

PROCEDURE newspec*(p : TG.halfword) : TG.halfword;
VAR
	q : TG.halfword;
BEGIN
	Debug("IO.newspec");
	q := getnode(4);
	TG.mem[q] := TG.mem[p];
	TG.mem[q].hh.rh := 0;
	TG.mem[q+1].int := TG.mem[p+1].int;
	TG.mem[q+2].int := TG.mem[p+2].int;
	TG.mem[q+3].int := TG.mem[p+3].int;
	RETURN q;
END newspec;

PROCEDURE newskipparam*(n : TG.smallnumber) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("IO.newskipparam");
	TG.tempptr := newspec(TG.eqtb[10282+n-1].hh.rh);
	DebugPrintValue("newskipparam:  tempptr=", TG.tempptr);
	p := newglue(TG.tempptr);
	TG.mem[TG.tempptr].hh.rh := 0;
	TG.mem[p].hh.b1 := n+1;
	RETURN p;
END newskipparam;

PROCEDURE appendtovlist*(b : TG.halfword);
VAR
	d : TG.scaled;
	p : TG.halfword;
BEGIN
	Debug("IO.appendtovlist");
	IF TG.curlist.auxfield.int > -65536000 THEN
		d := TG.mem[TG.eqtb[10283-1].hh.rh+1(*-1*)].int-TG.curlist.auxfield.int-TG.mem[b+3].int;
		DebugPrintValue("appendtovlist:  d=", d);
		DebugPrintValue("appendtovlist:  eqtb[13232-1].int=", TG.eqtb[13232-1].int);
		IF d < TG.eqtb[13232-1].int THEN
			p := newparamglue(0)
		ELSE
			p := newskipparam(1);
			TG.mem[TG.tempptr+1].int := d;
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		TG.curlist.tailfield := p;
	END (* IF *);
	TG.mem[TG.curlist.tailfield].hh.rh := b;
	TG.curlist.tailfield := b;
	TG.curlist.auxfield.int := TG.mem[b+2].int;
END appendtovlist;

PROCEDURE newrule*() : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("IO.newrule");
	p := getnode(4);
	TG.mem[p].hh.b0 := 2;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].int := -1073741824;
	TG.mem[p+2].int := -1073741824;
	TG.mem[p+3].int := -1073741824;
	RETURN p;
END newrule;

PROCEDURE newdisc*() : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("IO.newdisc");
	p := getnode(2);
	TG.mem[p].hh.b0 := 7;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].hh.lh := 0;
	TG.mem[p+1].hh.rh := 0;
	RETURN p;
END newdisc;

PROCEDURE newmath*(w : TG.scaled; s : TG.smallnumber) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("IO.newmath");
	p := getnode(2);
	TG.mem[p].hh.b0 := 9;
	TG.mem[p].hh.b1 := s;
	TG.mem[p+1].int := w;
	RETURN p;
END newmath;

PROCEDURE scanoptionalequals*;
BEGIN
	Debug("IO.scanoptionalequals");
	REPEAT
		getxtoken;
	UNTIL TG.curcmd # 10;
	IF TG.curtok # 3133 THEN
		backinput
	END (* IF *);
END scanoptionalequals;

PROCEDURE bmakenamestring(VAR f : TG.bytefile) : TG.strnumber;
BEGIN
	Debug("IO.bmakenamestring");
	RETURN makenamestring();
END bmakenamestring;

PROCEDURE scanfilename*;
(* LABEL : 30 *)
BEGIN
	Debug("IO.scanfilename");
	TG.nameinprogress := TRUE;
	beginname;
	REPEAT
		getxtoken;
	UNTIL TG.curcmd # 10;
	LOOP
		WHILE TRUE DO
			IF (TG.curcmd > 12) OR (TG.curchr > 255) THEN
				backinput;
				EXIT	(* GOTO 30 *)
			END (* IF *);
			IF ~morename(TG.curchr) THEN
				EXIT	(* GOTO 30 *)
			END (* IF *);
			getxtoken;
		END (* WHILE *);
	END; (* LOOP *)
(* 30 :  *)
	endname;
	TG.nameinprogress := FALSE;
END scanfilename;

PROCEDURE openorclosein*;
VAR
	c : LONGINT;
	n : LONGINT;
BEGIN
	Debug("IO.openorclosein");
	c := TG.curchr;
	scanfourbitint;
	n := TG.curval;
	IF TG.readopen[n] # 2 THEN
		aclose(TG.readfile[n]);
		TG.readopen[n] := 2;
	END (* IF *);
	IF c # 0 THEN
		scanoptionalequals;
		scanfilename;
		packfilename(TG.curname, TG.curarea, TG.curext);
		IF (TG.curext # 335) & aopenin(TG.readfile[n], TG.readfilerider[n] (*TEXINPUTPATH*)) THEN
			TG.readopen[n] := 1
		ELSE
			IF (TG.curext # 785) & (TG.namelength+5 < TG.PATHMAX) & (~extensionirrelevantp(TG.nameoffile, "tex")) THEN
				TG.nameoffile[TG.namelength+1-1] := ".";	(*46;*)
				TG.nameoffile[TG.namelength+2-1] := "t";	(*116;*)
				TG.nameoffile[TG.namelength+3-1] := "e";	(*101;*)
				TG.nameoffile[TG.namelength+4-1] := "x";	(*120;*)
				TG.nameoffile[TG.namelength+5-1] := 0X;	
				TG.namelength := TG.namelength+4;
				IF aopenin(TG.readfile[n], TG.readfilerider[n] (*TEXINPUTPATH*)) THEN
					TG.readopen[n] := 1
				ELSE
					TG.namelength := TG.namelength-4;
					(*TG.nameoffile[TG.namelength+1-1] := 32;*)
					IF (TG.curext = 335) & aopenin(TG.readfile[n], TG.readfilerider[n] (*TEXINPUTPATH*)) THEN
						TG.readopen[n] := 1
					ELSE
						IF TG.maketextex & aopenin(TG.readfile[n], TG.readfilerider[n] (*TEXINPUTPATH*)) THEN
							TG.readopen[n] := 1
						END (* IF *)
					END (* IF *);
				END (* IF *);
			END (* IF *)
		END (* IF *);
	END (* IF *);
END openorclosein;

PROCEDURE readfontinfo*(u : TG.halfword; nom, aire : TG.strnumber; s : TG.scaled) : TG.internalfontnumber;
(* LABEL : 30, 11, 45 *)
VAR
	k : TG.fontindex;
	fileopened : BOOLEAN;
	lf, lh, bc, ec, nw, nh, nd, ni, nl, nk, ne, np : TG.halfword;
	f : TG.internalfontnumber;
	g : TG.internalfontnumber;
	a, b, c, d : TG.eightbits;
	qw : TG.fourquarters;
	sw : TG.scaled;
	bchlabel : LONGINT;
	bchar : LONGINT;
	z : TG.scaled;
	alpha : LONGINT;
	beta : LONGINT;
	goto : SHORTINT;
BEGIN
	Debug("IO.readfontinfo");
LOOP
	g := 0;
	fileopened := FALSE;
	packfilename(nom, aire, 805);
	IF ~TG.bopenin(TG.tfmfile, TG.tfmfilerider) THEN
		IF TG.maketextfm THEN
			IF ~TG.bopenin(TG.tfmfile, TG.tfmfilerider) THEN
				EXIT	(* GOTO 11 *)
			END (* IF *);
		ELSE
			EXIT	(* GOTO 11 *)
		END (* IF *);
	END (* IF *);
	fileopened := TRUE;
	TG.tfmtemp := getc(TG.tfmfilerider);
	lf := TG.tfmtemp;
	IF lf > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	lf := lf*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	lh := TG.tfmtemp;
	IF lh > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	lh := lh*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	bc := TG.tfmtemp;
	IF bc > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	bc := bc*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	ec := TG.tfmtemp;
	IF ec > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	ec := ec*256+TG.tfmtemp;
	IF (bc > ec+1) OR (ec > 255) THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	IF bc > 255 THEN
		bc := 1;
		ec := 0;
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	nw := TG.tfmtemp;
	IF nw > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	nw := nw*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	nh := TG.tfmtemp;
	IF nh > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	nh := nh*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	nd := TG.tfmtemp;
	IF nd > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	nd := nd*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	ni := TG.tfmtemp;
	IF ni > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	ni := ni*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	nl := TG.tfmtemp;
	IF nl > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	nl := nl*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	nk := TG.tfmtemp;
	IF nk > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	nk := nk*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	ne := TG.tfmtemp;
	IF ne > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	ne := ne*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	np := TG.tfmtemp;
	IF np > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	np := np*256+TG.tfmtemp;
	IF lf # 6+lh+(ec-bc+1)+nw+nh+nd+ni+nl+nk+ne+np THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	lf := lf-6-lh;
	IF np < 7 THEN
		lf := lf+7-np
	END (* IF *);
	IF (TG.fontptr = TG.fontmax) OR (TG.fmemptr+lf > TG.fontmemsize) THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(796);
		sprintcs(u);
		printchar(61);
		printfilename(nom, aire, 335);
		IF s >= 0 THEN
			print(738);
			printscaled(s);
			print(394);
		ELSE
			IF s # -1000 THEN
				print(797);
				printint(-s);
			END (* IF *)
		END (* IF *);
		print(806);
		TG.helpptr := 4;
		TG.helpline[3] := 807;
		TG.helpline[2] := 808;
		TG.helpline[1] := 809;
		TG.helpline[0] := 810;
		error;
		(* GOTO 30 *)
		IF fileopened THEN
			bclose(TG.tfmfile)
		END (* IF *);
		RETURN g
	END (* IF *);
	f := TG.fontptr+1;
	TG.charbase[f] := TG.fmemptr-bc;
	TG.widthbase[f] := TG.charbase[f]+ec+1;
	TG.heightbase[f] := TG.widthbase[f]+nw;
	TG.depthbase[f] := TG.heightbase[f]+nh;
	TG.italicbase[f] := TG.depthbase[f]+nd;
	TG.ligkernbase[f] := TG.italicbase[f]+ni;
	TG.kernbase[f] := TG.ligkernbase[f]+nl-256*(128);
	TG.extenbase[f] := TG.kernbase[f]+256*(128)+nk;
	TG.parambase[f] := TG.extenbase[f]+ne;
	IF lh < 2 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	a := TG.tfmtemp;
	qw.b0 := a;
	TG.tfmtemp := getc(TG.tfmfilerider);
	b := TG.tfmtemp;
	qw.b1 := b;
	TG.tfmtemp := getc(TG.tfmfilerider);
	c := TG.tfmtemp;
	qw.b2 := c;
	TG.tfmtemp := getc(TG.tfmfilerider);
	d := TG.tfmtemp;
	qw.b3 := d;
	TG.fontcheck[f] := qw;
	TG.tfmtemp := getc(TG.tfmfilerider);
	z := TG.tfmtemp;
	IF z > 127 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	TG.tfmtemp := getc(TG.tfmfilerider);
	z := z*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	z := z*256+TG.tfmtemp;
	TG.tfmtemp := getc(TG.tfmfilerider);
	z := (z*16)+(TG.tfmtemp DIV 16);
	IF z < 65536 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	WHILE lh > 2 DO
		TG.tfmtemp := getc(TG.tfmfilerider);
		TG.tfmtemp := getc(TG.tfmfilerider);
		TG.tfmtemp := getc(TG.tfmfilerider);
		TG.tfmtemp := getc(TG.tfmfilerider);
		DEC(lh);
	END (* WHILE *);
	TG.fontdsize[f] := z;
	IF s # -1000 THEN
		IF s >= 0 THEN
			z := s
		ELSE
			z := xnoverd(z, -s, 1000)
		END (* IF *)
	END (* IF *);
	TG.fontsize[f] := z;
	FOR k := TG.fmemptr TO TG.widthbase[f]-1 DO
		TG.tfmtemp := getc(TG.tfmfilerider);
		a := TG.tfmtemp;
		qw.b0 := a;
		TG.tfmtemp := getc(TG.tfmfilerider);
		b := TG.tfmtemp;
		qw.b1 := b;
		TG.tfmtemp := getc(TG.tfmfilerider);
		c := TG.tfmtemp;
		qw.b2 := c;
		TG.tfmtemp := getc(TG.tfmfilerider);
		d := TG.tfmtemp;
		qw.b3 := d;
		TG.fontinfo[k].qqqq := qw;
		IF (a >= nw) OR (b DIV 16 >= nh) OR (b MOD 16 >= nd) OR (c DIV 4 >= ni) THEN
			EXIT	(* GOTO 11 *)
		END (* IF *);
		CASE c MOD 4 OF
				1 : 	IF d >= nl THEN
							EXIT	(* GOTO 11 *)
						END (* IF *)
			| 3 : 	IF d >= ne THEN
							EXIT	(* GOTO 11 *)
						END (* IF *)
			| 2 : 	IF (d < bc) OR (d > ec) THEN
							EXIT	(* GOTO 11 *)
						END (* IF *);
						LOOP
							WHILE d < k+bc-TG.fmemptr DO
								qw := TG.fontinfo[TG.charbase[f]+d].qqqq;
								IF ((qw.b2) MOD 4) # 2 THEN
									goto := 45;	EXIT	(* GOTO 45 *)
								END (* IF *);
								d := qw.b3;
							END (* WHILE *);
							IF d = k+bc-TG.fmemptr THEN
								goto := 11;	EXIT	(* GOTO 11 *)
							END (* IF *);
							goto := 45;	EXIT
						END; (* LOOP *)
						IF goto = 11 THEN
							EXIT
						END (* IF *)
(* 45 :  *)
		ELSE
		END (* CASE *);
	END (* FOR *);
	alpha := 16;
	WHILE z >= 8388608 DO
		z := z DIV 2;
		alpha := alpha+alpha;
	END (* WHILE *);
	beta := 256 DIV alpha;
	alpha := alpha*z;
	FOR k := TG.widthbase[f] TO TG.ligkernbase[f]-1 DO
		TG.tfmtemp := getc(TG.tfmfilerider);
		a := TG.tfmtemp;
		TG.tfmtemp := getc(TG.tfmfilerider);
		b := TG.tfmtemp;
		TG.tfmtemp := getc(TG.tfmfilerider);
		c := TG.tfmtemp;
		TG.tfmtemp := getc(TG.tfmfilerider);
		d := TG.tfmtemp;
		sw := (((((d*z) DIV 256)+(c*z)) DIV 256)+(b*z)) DIV beta;
		IF a = 0 THEN
			TG.fontinfo[k].int := sw
		ELSE
			IF a = 255 THEN
				TG.fontinfo[k].int := sw-alpha
			ELSE
				EXIT	(* GOTO 11 *)
			END (* IF *)
		END (* IF *);
	END (* FOR *);
	IF TG.fontinfo[TG.widthbase[f]].int # 0 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	IF TG.fontinfo[TG.heightbase[f]].int # 0 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	IF TG.fontinfo[TG.depthbase[f]].int # 0 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	IF TG.fontinfo[TG.italicbase[f]].int # 0 THEN
		EXIT	(* GOTO 11 *)
	END (* IF *);
	bchlabel := 32767;
	bchar := 256;
	IF nl > 0 THEN
		FOR k := TG.ligkernbase[f] TO TG.kernbase[f]+256*(128)-1 DO
			TG.tfmtemp := getc(TG.tfmfilerider);
			a := TG.tfmtemp;
			qw.b0 := a;
			TG.tfmtemp := getc(TG.tfmfilerider);
			b := TG.tfmtemp;
			qw.b1 := b;
			TG.tfmtemp := getc(TG.tfmfilerider);
			c := TG.tfmtemp;
			qw.b2 := c;
			TG.tfmtemp := getc(TG.tfmfilerider);
			d := TG.tfmtemp;
			qw.b3 := d;
			TG.fontinfo[k].qqqq := qw;
			IF a > 128 THEN
				IF 256*c+d >= nl THEN
					EXIT	(* GOTO 11 *)
				END (* IF *);
				IF a = 255 THEN
					IF k = TG.ligkernbase[f] THEN
						bchar := b
					END (* IF *)
				END (* IF *);
			ELSE
				IF b # bchar THEN
					IF (b < bc) OR (b > ec) THEN
						EXIT	(* GOTO 11 *)
					END (* IF *);
					qw := TG.fontinfo[TG.charbase[f]+b].qqqq;
					IF ~(qw.b0 > 0) THEN
						EXIT	(* GOTO 11 *)
					END (* IF *);
				END (* IF *);
				IF c < 128 THEN
					IF (d < bc) OR (d > ec) THEN
						EXIT	(* GOTO 11 *)
					END (* IF *);
					qw := TG.fontinfo[TG.charbase[f]+d].qqqq;
					IF ~(qw.b0 > 0) THEN
						EXIT	(* GOTO 11 *)
					END (* IF *);
				ELSE
					IF 256*(c-128)+d >= nk THEN
						EXIT	(* GOTO 11 *)
					END (* IF *)
				END (* IF *);
				IF a < 128 THEN
					IF k-TG.ligkernbase[f]+a+1 >= nl THEN
						EXIT	(* GOTO 11 *)
					END (* IF *)
				END (* IF *);
			END (* IF *);
		END (* FOR *);
		IF a = 255 THEN
			bchlabel := 256*c+d
		END (* IF *);
	END (* IF *);
	FOR k := TG.kernbase[f]+256*(128) TO TG.extenbase[f]-1 DO
		TG.tfmtemp := getc(TG.tfmfilerider);
		a := TG.tfmtemp;
		TG.tfmtemp := getc(TG.tfmfilerider);
		b := TG.tfmtemp;
		TG.tfmtemp := getc(TG.tfmfilerider);
		c := TG.tfmtemp;
		TG.tfmtemp := getc(TG.tfmfilerider);
		d := TG.tfmtemp;
		sw := (((((d*z) DIV 256)+(c*z)) DIV 256)+(b*z)) DIV beta;
		IF a = 0 THEN
			TG.fontinfo[k].int := sw
		ELSE
			IF a = 255 THEN
				TG.fontinfo[k].int := sw-alpha
			ELSE
				EXIT	(* GOTO 11 *)
			END (* IF *)
		END (* IF *);
	END (* FOR *);
	FOR k := TG.extenbase[f] TO TG.parambase[f]-1 DO
		TG.tfmtemp := getc(TG.tfmfilerider);
		a := TG.tfmtemp;
		qw.b0 := a;
		TG.tfmtemp := getc(TG.tfmfilerider);
		b := TG.tfmtemp;
		qw.b1 := b;
		TG.tfmtemp := getc(TG.tfmfilerider);
		c := TG.tfmtemp;
		qw.b2 := c;
		TG.tfmtemp := getc(TG.tfmfilerider);
		d := TG.tfmtemp;
		qw.b3 := d;
		TG.fontinfo[k].qqqq := qw;
		IF a # 0 THEN
			IF (a < bc) OR (a > ec) THEN
				EXIT	(* GOTO 11 *)
			END (* IF *);
			qw := TG.fontinfo[TG.charbase[f]+a].qqqq;
			IF ~(qw.b0 > 0) THEN
				EXIT	(* GOTO 11 *)
			END (* IF *);
		END (* IF *);
		IF b # 0 THEN
			IF (b < bc) OR (b > ec) THEN
				EXIT	(* GOTO 11 *)
			END (* IF *);
			qw := TG.fontinfo[TG.charbase[f]+b].qqqq;
			IF ~(qw.b0 > 0) THEN
				EXIT	(* GOTO 11 *)
			END (* IF *);
		END (* IF *);
		IF c # 0 THEN
			IF (c < bc) OR (c > ec) THEN
				EXIT	(* GOTO 11 *)
			END (* IF *);
			qw := TG.fontinfo[TG.charbase[f]+c].qqqq;
			IF ~(qw.b0 > 0) THEN
				EXIT	(* GOTO 11 *)
			END (* IF *);
		END (* IF *);
		IF (d < bc) OR (d > ec) THEN
			EXIT	(* GOTO 11 *)
		END (* IF *);
		qw := TG.fontinfo[TG.charbase[f]+d].qqqq;
		IF ~(qw.b0 > 0) THEN
			EXIT	(* GOTO 11 *)
		END (* IF *);
	END (* FOR *);
	FOR k := 1 TO np DO
		IF k = 1 THEN
			TG.tfmtemp := getc(TG.tfmfilerider);
			sw := TG.tfmtemp;
			IF sw > 127 THEN
				sw := sw-256
			END (* IF *);
			TG.tfmtemp := getc(TG.tfmfilerider);
			sw := sw*256+TG.tfmtemp;
			TG.tfmtemp := getc(TG.tfmfilerider);
			sw := sw*256+TG.tfmtemp;
			TG.tfmtemp := getc(TG.tfmfilerider);
			TG.fontinfo[TG.parambase[f]].int := (sw*16)+(TG.tfmtemp DIV 16);
		ELSE
			TG.tfmtemp := getc(TG.tfmfilerider);
			a := TG.tfmtemp;
			TG.tfmtemp := getc(TG.tfmfilerider);
			b := TG.tfmtemp;
			TG.tfmtemp := getc(TG.tfmfilerider);
			c := TG.tfmtemp;
			TG.tfmtemp := getc(TG.tfmfilerider);
			d := TG.tfmtemp;
			sw := (((((d*z) DIV 256)+(c*z)) DIV 256)+(b*z)) DIV beta;
			IF a = 0 THEN
				TG.fontinfo[TG.parambase[f]+k-1].int := sw
			ELSE
				IF a = 255 THEN
					TG.fontinfo[TG.parambase[f]+k-1].int := sw-alpha
				ELSE
					EXIT	(* GOTO 11 *)
				END (* IF *)
			END (* IF *);
		END (* IF *)
	END (* FOR *);
	IF eof(TG.tfmfilerider) THEN	(*IF feof(TG.tfmfile) THEN*)
		EXIT	(* GOTO 11 *)
	END (* IF *);
	FOR k := np+1 TO 7 DO
		TG.fontinfo[TG.parambase[f]+k-1].int := 0
	END (* FOR *);
	IF np >= 7 THEN
		TG.fontparams[f] := np
	ELSE
		TG.fontparams[f] := 7
	END (* IF *);
	TG.hyphenchar[f] := TG.eqtb[12709-1].int;
	TG.skewchar[f] := TG.eqtb[12710-1].int;
	IF bchlabel < nl THEN
		TG.bcharlabel[f] := bchlabel+TG.ligkernbase[f]
	ELSE
		TG.bcharlabel[f] := 0
	END (* IF *);
	TG.fontbchar[f] := bchar;
	TG.fontfalsebchar[f] := bchar;
	IF bchar <= ec THEN
		IF bchar >= bc THEN
			qw := TG.fontinfo[TG.charbase[f]+bchar].qqqq;
			IF (qw.b0 > 0) THEN
				TG.fontfalsebchar[f] := 256
			END (* IF *);
		END (* IF *)
	END (* IF *);
	TG.fontname[f] := nom;
	TG.fontarea[f] := aire;
	TG.fontbc[f] := bc;
	TG.fontec[f] := ec;
	TG.fontglue[f] := 0;
	TG.charbase[f] := TG.charbase[f];
	TG.widthbase[f] := TG.widthbase[f];
	TG.ligkernbase[f] := TG.ligkernbase[f];
	TG.kernbase[f] := TG.kernbase[f];
	TG.extenbase[f] := TG.extenbase[f];
	DEC(TG.parambase[f]);
	TG.fmemptr := TG.fmemptr+lf;
	TG.fontptr := f;
	g := f;
	(* GOTO 30 *)
	IF fileopened THEN
		bclose(TG.tfmfile)
	END (* IF *);
	RETURN g
END; (* LOOP *)

(* 11 :  *)
	IF TG.interaction = 3 THEN
	END (* IF *);
	printnl(262);
	print(796);
	sprintcs(u);
	printchar(61);
	printfilename(nom, aire, 335);
	IF s >= 0 THEN
		print(738);
		printscaled(s);
		print(394);
	ELSE
		IF s # -1000 THEN
			print(797);
			printint(-s);
		END (* IF *)
	END (* IF *);
	IF fileopened THEN
		print(798)
	ELSE
		print(799)
	END (* IF *);
	TG.helpptr := 5;
	TG.helpline[4] := 800;
	TG.helpline[3] := 801;
	TG.helpline[2] := 802;
	TG.helpline[1] := 803;
	TG.helpline[0] := 804;
	error;

(* 30 :  *)
	IF fileopened THEN
		bclose(TG.tfmfile)
	END (* IF *);
	RETURN g;
END readfontinfo;

PROCEDURE backerror*;
BEGIN
	Debug("IO.backerror");
	TG.OKtointerrupt := FALSE;
	backinput;
	TG.OKtointerrupt := TRUE;
	error;
END backerror;

PROCEDURE scanfontident*;
VAR
	f : TG.internalfontnumber;
	m : TG.halfword;
BEGIN
	Debug("IO.scanfontident");
	REPEAT
		getxtoken;
	UNTIL TG.curcmd # 10;
	IF TG.curcmd = 88 THEN
		f := TG.eqtb[11334-1].hh.rh
	ELSE
		IF TG.curcmd = 87 THEN
			f := TG.curchr
		ELSE
			IF TG.curcmd = 86 THEN
				m := TG.curchr;
				scanfourbitint;
				f := TG.eqtb[m+TG.curval-1].hh.rh;
			ELSE
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(811);
				TG.helpptr := 2;
				TG.helpline[1] := 812;
				TG.helpline[0] := 813;
				backerror;
				f := 0;
			END (* IF *)
		END (* IF *)
	END (* IF *);
	TG.curval := f;
END scanfontident;

PROCEDURE muerror*;
BEGIN
	Debug("IO.muerror");
	IF TG.interaction = 3 THEN

	END (* IF *);
	printnl(262);
	print(659);
	TG.helpptr := 1;
	TG.helpline[0] := 660;
	error;
END muerror;

PROCEDURE scansomethinginternal*(level : TG.smallnumber; negative : BOOLEAN);
VAR
	m : TG.halfword;
	p : LONGINT;
BEGIN
	Debug("IO.scansomethinginternal");
	m := TG.curchr;
	CASE TG.curcmd OF
			85 : 	scancharnum;
						IF m = 12407 THEN
							TG.curval := TG.eqtb[12407+TG.curval-1].hh.rh;
							TG.curvallevel := 0;
						ELSE
							IF m < 12407 THEN
								TG.curval := TG.eqtb[m+TG.curval-1].hh.rh;
								TG.curvallevel := 0;
							ELSE
								TG.curval := TG.eqtb[m+TG.curval-1].int;
								TG.curvallevel := 0;
							END (* IF *)
						END (* IF *);
		| 71, 72, 86, 87, 88 : 	IF level # 5 THEN
												IF TG.interaction = 3 THEN
												END (* IF *);
												printnl(262);
												print(661);
												TG.helpptr := 3;
												TG.helpline[2] := 662;
												TG.helpline[1] := 663;
												TG.helpline[0] := 664;
												backerror;
												TG.curval := 0;
												TG.curvallevel := 1;
											ELSE
												IF TG.curcmd <= 72 THEN
													IF TG.curcmd < 72 THEN
														scaneightbitint;
														m := 10822+TG.curval;
													END (* IF *);
													TG.curval := TG.eqtb[m-1].hh.rh;
													TG.curvallevel := 5;
												ELSE
													backinput;
													scanfontident;
													TG.curval := 10024+TG.curval;
													TG.curvallevel := 4;
												END (* IF *)
											END (* IF *)
		| 73 : 	TG.curval := TG.eqtb[m-1].int;
					TG.curvallevel := 0;
		| 74 : 	TG.curval := TG.eqtb[m-1].int;
					TG.curvallevel := 1;
		| 75 : 	TG.curval := TG.eqtb[m-1].hh.rh;
					TG.curvallevel := 2;
		| 76 : 	TG.curval := TG.eqtb[m-1].hh.rh;
					TG.curvallevel := 3;
		| 79 : 	IF ABS(TG.curlist.modefield) # m THEN
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(677);
						printcmdchr(79, m);
						TG.helpptr := 4;
						TG.helpline[3] := 678;
						TG.helpline[2] := 679;
						TG.helpline[1] := 680;
						TG.helpline[0] := 681;
						error;
						IF level # 5 THEN
							TG.curval := 0;
							TG.curvallevel := 1;
						ELSE
							TG.curval := 0;
							TG.curvallevel := 0;
						END (* IF *);
					ELSE
						IF m = 1 THEN
							TG.curval := TG.curlist.auxfield.int;
							TG.curvallevel := 1;
						ELSE
							TG.curval := TG.curlist.auxfield.hh.lh;
							TG.curvallevel := 0;
						END (* IF *)
					END (* IF *)
		| 80 : 	IF TG.curlist.modefield = 0 THEN
						TG.curval := 0;
						TG.curvallevel := 0;
					ELSE
						TG.nest[TG.nestptr] := TG.curlist;
						p := TG.nestptr;
						WHILE ABS(TG.nest[p].modefield) # 1 DO
							DEC(p)
						END (* WHILE *);
						TG.curval := TG.nest[p].pgfield;
						TG.curvallevel := 0;
					END (* IF *)
		| 82 : 	IF m = 0 THEN
						TG.curval := TG.deadcycles
					ELSE
						TG.curval := TG.insertpenalties
					END (* IF *);
					TG.curvallevel := 0;
		| 81 : 	IF (TG.pagecontents = 0) & (~TG.outputactive) THEN
						IF m = 0 THEN
							TG.curval := 1073741823
						ELSE
							TG.curval := 0
						END (* IF *)
					ELSE
						TG.curval := TG.pagesofar[m]
					END (* IF *);
					TG.curvallevel := 1;
		| 84 : 	IF TG.eqtb[10812-1].hh.rh = 0 THEN
						TG.curval := 0
					ELSE
						TG.curval := TG.mem[TG.eqtb[10812-1].hh.rh(*-1*)].hh.lh
					END (* IF *);
					TG.curvallevel := 0;
		| 83 : 	scaneightbitint;
					IF TG.eqtb[11078+TG.curval-1].hh.rh = 0 THEN
						TG.curval := 0
					ELSE
						TG.curval := TG.mem[TG.eqtb[11078+TG.curval-1].hh.rh+m(*-1*)].int
					END (* IF *);
					TG.curvallevel := 1;
		| 68, 69 : 	TG.curval := TG.curchr;
							TG.curvallevel := 0;
		| 77 : 	findfontdimen(FALSE);
					TG.fontinfo[TG.fmemptr].int := 0;
					TG.curval := TG.fontinfo[TG.curval].int;
					TG.curvallevel := 1;
		| 78 : 	scanfontident;
					IF m = 0 THEN
						TG.curval := TG.hyphenchar[TG.curval];
						TG.curvallevel := 0;
					ELSE
						TG.curval := TG.skewchar[TG.curval];
						TG.curvallevel := 0;
					END (* IF *);
		| 89 : 	scaneightbitint;
					CASE m OF
							0 : 	TG.curval := TG.eqtb[12718+TG.curval-1].int
						| 1 : 	TG.curval := TG.eqtb[13251+TG.curval-1].int
						| 2 : 	TG.curval := TG.eqtb[10300+TG.curval-1].hh.rh
						| 3 : 	TG.curval := TG.eqtb[10556+TG.curval-1].hh.rh
					END (* CASE *);
					TG.curvallevel := m;
		| 70 : 	IF TG.curchr > 2 THEN
						IF TG.curchr = 3 THEN
							TG.curval := TG.line
						ELSE
							TG.curval := TG.lastbadness
						END (* IF *);
						TG.curvallevel := 0;
					ELSE
						IF TG.curchr = 2 THEN
							TG.curval := 0
						ELSE
							TG.curval := 0
						END (* IF *);
						TG.curvallevel := TG.curchr;
						IF ~(TG.curlist.tailfield >= TG.himemmin) & (TG.curlist.modefield # 0) THEN
							CASE TG.curchr OF
									0 : 	IF TG.mem[TG.curlist.tailfield].hh.b0 = 12 THEN
												TG.curval := TG.mem[TG.curlist.tailfield+1].int
											END (* IF *)
								| 1 : 	IF TG.mem[TG.curlist.tailfield].hh.b0 = 11 THEN
												TG.curval := TG.mem[TG.curlist.tailfield+1].int
											END (* IF *)
								| 2 : 	IF TG.mem[TG.curlist.tailfield].hh.b0 = 10 THEN
												TG.curval := TG.mem[TG.curlist.tailfield+1].hh.lh;
												IF TG.mem[TG.curlist.tailfield].hh.b1 = 99 THEN
													TG.curvallevel := 3
												END (* IF *);
											END (* IF *)
							END (* CASE *)
						ELSE
							IF (TG.curlist.modefield = 1) & (TG.curlist.tailfield = TG.curlist.headfield) THEN
								CASE TG.curchr OF
										0 : 	TG.curval := TG.lastpenalty
									| 1 : 	TG.curval := TG.lastkern
									| 2 : 	IF TG.lastglue # 262143 THEN
													TG.curval := TG.lastglue
												END (* IF *)
								END (* CASE *)
							END (* IF *)
						END (* IF *);
					END (* IF *)
	ELSE
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(682);
		printcmdchr(TG.curcmd, TG.curchr);
		print(683);
		printesc(534);
		TG.helpptr := 1;
		TG.helpline[0] := 681;
		error;
		IF level # 5 THEN
			TG.curval := 0;
			TG.curvallevel := 1;
		ELSE
			TG.curval := 0;
			TG.curvallevel := 0;
		END (* IF *);
	END (* CASE *);
	WHILE TG.curvallevel > level DO
		IF TG.curvallevel = 2 THEN
			TG.curval := TG.mem[TG.curval+1].int
		ELSE
			IF TG.curvallevel = 3 THEN
				muerror
			END (* IF *)
		END (* IF *);
		DEC(TG.curvallevel);
	END (* WHILE *);
	IF negative THEN
		IF TG.curvallevel >= 2 THEN
			TG.curval := newspec(TG.curval);
			TG.mem[TG.curval+1].int := -TG.mem[TG.curval+1].int;
			TG.mem[TG.curval+2].int := -TG.mem[TG.curval+2].int;
			TG.mem[TG.curval+3].int := -TG.mem[TG.curval+3].int;
		ELSE
			TG.curval := -TG.curval
		END (* IF *)
	ELSE
		IF (TG.curvallevel >= 2) & (TG.curvallevel <= 3) THEN
			INC(TG.mem[TG.curval].hh.rh)
		END (* IF *)
	END (* IF *);
END scansomethinginternal;

PROCEDURE scanint*;
(* LABEL : 30 *)
VAR
	negative : BOOLEAN;
	m : LONGINT;
	d : TG.smallnumber;
	vacuous : BOOLEAN;
	OKsofar : BOOLEAN;
BEGIN
	Debug("IO.scanint");
	TG.radix := 0;
	OKsofar := TRUE;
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
	IF TG.curtok = 3168 THEN
		gettoken;
		IF TG.curtok < 4095 THEN
			TG.curval := TG.curchr;
			IF TG.curcmd <= 2 THEN
				IF TG.curcmd = 2 THEN
					INC(TG.alignstate)
				ELSE
					DEC(TG.alignstate)
				END (* IF *)
			END (* IF *);
		ELSE
			IF TG.curtok < 4352 THEN
				TG.curval := TG.curtok-4096
			ELSE
				TG.curval := TG.curtok-4352
			END (* IF *)
		END (* IF *);
		IF TG.curval > 255 THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(695);
			TG.helpptr := 2;
			TG.helpline[1] := 696;
			TG.helpline[0] := 697;
			TG.curval := 48;
			backerror;
		ELSE
			getxtoken;
			IF TG.curcmd # 10 THEN
				backinput
			END (* IF *);
		END (* IF *);
	ELSE
		IF (TG.curcmd >= 68) & (TG.curcmd <= 89) THEN
			scansomethinginternal(0, FALSE)
		ELSE
			TG.radix := 10;
			m := 214748364;
			IF TG.curtok = 3111 THEN
				TG.radix := 8;
				m := 268435456;
				getxtoken;
			ELSE
				IF TG.curtok = 3106 THEN
					TG.radix := 16;
					m := 134217728;
					getxtoken;
				END (* IF *)
			END (* IF *);
			vacuous := TRUE;
			TG.curval := 0;
			LOOP
				WHILE TRUE DO
					IF (TG.curtok < 3120+TG.radix) & (TG.curtok >= 3120) & (TG.curtok <= 3129) THEN
						d := TG.curtok-3120
					ELSE
						IF TG.radix = 16 THEN
							IF (TG.curtok <= 2886) & (TG.curtok >= 2881) THEN
								d := TG.curtok-2871
							ELSE
								IF (TG.curtok <= 3142) & (TG.curtok >= 3137) THEN
									d := TG.curtok-3127
								ELSE
									EXIT	(* GOTO 30 *)
								END (* IF *)
							END (* IF *)
						ELSE
							EXIT	(* GOTO 30 *)
						END (* IF *)
					END (* IF *);
					vacuous := FALSE;
					IF (TG.curval >= m) & ((TG.curval > m) OR (d > 7) OR (TG.radix # 10)) THEN
						IF OKsofar THEN
							IF TG.interaction = 3 THEN
							END (* IF *);
							printnl(262);
							print(698);
							TG.helpptr := 2;
							TG.helpline[1] := 699;
							TG.helpline[0] := 700;
							error;
							TG.curval := 2147483647;
							OKsofar := FALSE;
						END (* IF *);
					ELSE
						TG.curval := TG.curval*TG.radix+d
					END (* IF *);
					getxtoken;
				END (* WHILE *)
			END; (* LOOP *)

(* 30 :  *)
			IF vacuous THEN
				IF TG.interaction = 3 THEN
				END (* IF *);
				printnl(262);
				print(661);
				TG.helpptr := 3;
				TG.helpline[2] := 662;
				TG.helpline[1] := 663;
				TG.helpline[0] := 664;
				backerror;
			ELSE
				IF TG.curcmd # 10 THEN
					backinput
				END (* IF *)
			END (* IF *);
		END (* IF *)
	END (* IF *);
	IF negative THEN
		TG.curval := -TG.curval
	END (* IF *);
END scanint;

PROCEDURE findfontdimen*(writing : BOOLEAN);
VAR
	f : TG.internalfontnumber;
	n : LONGINT;
BEGIN
	Debug("IO.findfontdimen");
	scanint;
	n := TG.curval;
	scanfontident;
	f := TG.curval;
	IF n <= 0 THEN
		TG.curval := TG.fmemptr
	ELSE
		IF writing & (n <= 4) & (n >= 2) & (TG.fontglue[f] # 0) THEN
			deleteglueref(TG.fontglue[f]);
			TG.fontglue[f] := 0;
		END (* IF *);
		IF n > TG.fontparams[f] THEN
			IF f < TG.fontptr THEN
				TG.curval := TG.fmemptr
			ELSE
				REPEAT
					IF TG.fmemptr = TG.fontmemsize THEN
						overflow(818, TG.fontmemsize)
					END (* IF *);
					TG.fontinfo[TG.fmemptr].int := 0;
					INC(TG.fmemptr);
					INC(TG.fontparams[f]);
				UNTIL n = TG.fontparams[f];
				TG.curval := TG.fmemptr-1;
			END (* IF *)
		ELSE
			TG.curval := n+TG.parambase[f]
		END (* IF *);
	END (* IF *);
	IF TG.curval = TG.fmemptr THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(796);
		printesc(TG.hash[10024+f-514].rh);
		print(814);
		printint(TG.fontparams[f]);
		print(815);
		TG.helpptr := 2;
		TG.helpline[1] := 816;
		TG.helpline[0] := 817;
		error;
	END (* IF *);
END findfontdimen;

PROCEDURE triepack(p : TG.triepointer);
VAR
	q : TG.triepointer;
BEGIN
	Debug("IO.triepack");
	CheckINITEX("triepack");
	REPEAT
		q := TG.triel[p];
		IF (q > 0) & (TG.triehash[q] = 0) THEN
			firstfit(q);
			triepack(q);
		END (* IF *);
		p := TG.trier[p];
	UNTIL p = 0;
END triepack;

PROCEDURE inittrie*;
VAR
	p : TG.triepointer;
	j, k, t : LONGINT;
	r, s : TG.triepointer;
BEGIN
	Debug("IO.inittrie");
	CheckINITEX("inittrie");
	TG.opstart[0] := -TG.mintrieop;
	FOR j := 1 TO 255 DO
		TG.opstart[j] := TG.opstart[j-1]+TG.trieused[j-1]
	END (* FOR *);
	FOR j := 1 TO TG.trieopptr DO
		TG.trieophash[j+751] := TG.opstart[TG.trieoplang[j-1](*-1*)]+TG.trieopval[j-1]
	END (* FOR *);
	FOR j := 1 TO TG.trieopptr DO
		WHILE TG.trieophash[j+751] > j DO
			k := TG.trieophash[j+751];
			t := TG.hyfdistance[k-1];
			TG.hyfdistance[k-1] := TG.hyfdistance[j-1];
			TG.hyfdistance[j-1] := t;
			t := TG.hyfnum[k-1];
			TG.hyfnum[k-1] := TG.hyfnum[j-1];
			TG.hyfnum[j-1] := t;
			t := TG.hyfnext[k-1];
			TG.hyfnext[k-1] := TG.hyfnext[j-1];
			TG.hyfnext[j-1] := t;
			TG.trieophash[j+751] := TG.trieophash[k+751];
			TG.trieophash[k+751] := k;
		END (* WHILE *)
	END (* FOR *);
	FOR p := 0 TO TG.triesize DO
		TG.triehash[p] := 0
	END (* FOR *);
	TG.triel[0] := compresstrie(TG.triel[0]);
	FOR p := 0 TO TG.trieptr DO
		TG.triehash[p] := 0
	END (* FOR *);
	FOR p := 0 TO 255 DO
		TG.triemin[p] := p+1
	END (* FOR *);
	TG.trietrl[0] := 1;
	TG.triemax := 0;
	IF TG.triel[0] # 0 THEN
		firstfit(TG.triel[0]);
		triepack(TG.triel[0]);
	END (* IF *);
	IF TG.triel[0] = 0 THEN
		FOR r := 0 TO 256 DO
			TG.trietrl[r] := 0;
			TG.trietro[r] := TG.mintrieop;
			TG.trietrc[r] := 0;
		END (* FOR *);
		TG.triemax := 256;
	ELSE
		triefix(TG.triel[0]);
		r := 0;
		REPEAT
			s := TG.trietrl[r];
			TG.trietrl[r] := 0;
			TG.trietro[r] := TG.mintrieop;
			TG.trietrc[r] := 0;
			r := s;
		UNTIL r > TG.triemax;
	END (* IF *);
	TG.trietrc[0] := 63;
	TG.trienotready := FALSE;
END inittrie;

PROCEDURE storefmtfile*;
(* LABEL : 41, 42, 31, 32 *)
VAR
	j, k, l : LONGINT;
	p, q : TG.halfword;
	x : LONGINT;
	goto : SHORTINT;
BEGIN
	Debug("IO.storefmtfile");
	CheckINITEX("storefmtfile");
	IF TG.saveptr # 0 THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(1252);
		TG.helpptr := 1;
		TG.helpline[0] := 1253;
		IF TG.interaction = 3 THEN
			TG.interaction := 2
		END (* IF *);
		IF TG.logopened THEN
			error
		END (* IF *);
		TG.history := 3;
		jumpout;	
	END (* IF *);
	TG.selector := 21;
	print(1266);
	print(TG.jobname);
	printchar(32);
	printint(TG.eqtb[12686-1].int MOD 100);
	printchar(46);
	printint(TG.eqtb[12685-1].int);
	printchar(46);
	printint(TG.eqtb[12684-1].int);
	printchar(41);
	IF TG.interaction = 0 THEN
		TG.selector := 18
	ELSE
		TG.selector := 19
	END (* IF *);
	IF TG.poolptr+1 > TG.poolsize THEN
		overflow(257, TG.poolsize-TG.initpoolptr)
	END (* IF *);
	TG.formatident := makestring();
	packjobname(780);
	WHILE ~wopenout(TG.fmtfile, TG.fmtfilerider) DO
		promptfilename(1267, 780)
	END (* WHILE *);
	printnl(1268);
	slowprint(wmakenamestring(TG.fmtfile));
	DEC(TG.strptr);
	TG.poolptr := TG.strstart[TG.strptr];
	printnl(335);
	slowprint(TG.formatident);
	(*dumpint(367403084);*)
	(*dumpint(0);*)
	(*dumpint(TG.memtop);*)
	(*dumpint(13506);*)
	(*dumpint(7919);*)
	(*dumpint(607);*)
	(*dumpint(TG.poolptr);*)
	(*dumpint(TG.strptr);*)
	(*dumpthings(TG.strstart[0], TG.strptr+1);*)
	(*dumpthings(TG.strpool[0], TG.poolptr);*)
	println;
	printint(TG.strptr);
	print(1254);
	printint(TG.poolptr);
	sortavail;
	TG.varused := 0;
	(*dumpint(TG.lomemmax);*)
	(*dumpint(TG.rover);*)
	p := 0;
	q := TG.rover;
	x := 0;
	REPEAT
		(*dumpthings(TG.mem[p], q+2-p);*)
		x := x+q+2-p;
		TG.varused := TG.varused+q-p;
		p := q+TG.mem[q].hh.lh;
		q := TG.mem[q+1].hh.rh;
	UNTIL q = TG.rover;
	TG.varused := TG.varused+TG.lomemmax-p;
	TG.dynused := TG.memend+1-TG.himemmin;
	(*dumpthings(TG.mem[p], TG.lomemmax+1-p);*)
	x := x+TG.lomemmax+1-p;
	(*dumpint(TG.himemmin);*)
	(*dumpint(TG.avail);*)
	(*dumpthings(TG.mem[TG.himemmin], TG.memend+1-TG.himemmin);*)
	x := x+TG.memend+1-TG.himemmin;
	p := TG.avail;
	WHILE p # 0 DO
		DEC(TG.dynused);
		p := TG.mem[p].hh.rh;
	END (* WHILE *);
	(*dumpint(TG.varused);*)
	(*dumpint(TG.dynused);*)
	println;
	printint(x);
	print(1255);
	printint(TG.varused);
	printchar(38);
	printint(TG.dynused);
	k := 1;
	REPEAT
		LOOP
			j := k;
			LOOP
				WHILE j < 12662 DO
					IF (TG.eqtb[j-1].hh.rh = TG.eqtb[j+1-1].hh.rh) & (TG.eqtb[j-1].hh.b0 = TG.eqtb[j+1-1].hh.b0) & (TG.eqtb[j-1].hh.b1 = TG.eqtb[j+1-1].hh.b1) THEN
						goto := 41;	EXIT	(* GOTO 41 *)
					END (* IF *);
					INC(j);
				END (* WHILE *);
				l := 12663;
				goto := 31;	EXIT	(* GOTO 31 *)
			END; (* LOOP *)
			IF goto = 31 THEN
				EXIT
			END; (* IF *)
	
(* 41 :  *)
			INC(j);
			l := j;
			WHILE j < 12662 DO
				IF (TG.eqtb[j-1].hh.rh # TG.eqtb[j+1-1].hh.rh) OR (TG.eqtb[j-1].hh.b0 # TG.eqtb[j+1-1].hh.b0) OR (TG.eqtb[j-1].hh.b1 # TG.eqtb[j+1-1].hh.b1) THEN
					EXIT	(* GOTO 31 *)
				END (* IF *);
				INC(j);
			END (* WHILE *);
			EXIT
		END; (* LOOP *)

(* 31 :  *)
		(*dumpint(l-k);*)
		(*dumpthings(TG.eqtb[k-1], l-k);*)
		k := j+1;
		(*dumpint(k-l);*)
	UNTIL k = 12663;

	REPEAT
		LOOP
			j := k;
			LOOP
				WHILE j < 13506 DO
					IF TG.eqtb[j-1].int = TG.eqtb[j+1-1].int THEN
						goto := 42;	EXIT	(* GOTO 42 *)
					END (* IF *);
					INC(j);
				END (* WHILE *);
				l := 13507;
				goto := 32;	EXIT	(* GOTO 32 *)
			END; (* LOOP *)
			IF goto = 32 THEN
				EXIT
			END; (* IF *)
	
(* 42 :  *)
			INC(j);
			l := j;
			WHILE j < 13506 DO
				IF TG.eqtb[j-1].int # TG.eqtb[j+1-1].int THEN
					EXIT	(* GOTO 32 *)
				END (* IF *);
				INC(j);
			END (* WHILE *);
			EXIT
		END; (* LOOP *)

(* 32 :  *)
		(*dumpint(l-k);*)
		(*dumpthings(TG.eqtb[k-1], l-k);*)
		k := j+1;
		(*dumpint(k-l);*)
	UNTIL k > 13506;
	(*dumpint(TG.parloc);*)
	(*dumpint(TG.writeloc);*)
	(*dumpint(TG.hashused);*)
	TG.cscount := 10013-TG.hashused;
	FOR p := 514 TO TG.hashused DO
		IF TG.hash[p-514].rh # 0 THEN
			(*dumpint(p);*)
			(*dumphh(TG.hash[p-514]);*)
			INC(TG.cscount);
		END (* IF *)
	END (* FOR *);
	(*dumpthings(TG.hash[TG.hashused+1-514], 10280-TG.hashused);*)
	(*dumpint(TG.cscount);*)
	println;
	printint(TG.cscount);
	print(1256);
	(*dumpint(TG.fmemptr);*)
	(*dumpthings(TG.fontinfo[0], TG.fmemptr);*)
	(*dumpint(TG.fontptr);*)
	(*dumpthings(TG.fontcheck[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontsize[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontdsize[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontparams[0], TG.fontptr+1);*)
	(*dumpthings(TG.hyphenchar[0], TG.fontptr+1);*)
	(*dumpthings(TG.skewchar[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontname[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontarea[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontbc[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontec[0], TG.fontptr+1);*)
	(*dumpthings(TG.charbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.widthbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.heightbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.depthbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.italicbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.ligkernbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.kernbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.extenbase[0], TG.fontptr+1);*)
	(*dumpthings(TG.parambase[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontglue[0], TG.fontptr+1);*)
	(*dumpthings(TG.bcharlabel[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontbchar[0], TG.fontptr+1);*)
	(*dumpthings(TG.fontfalsebchar[0], TG.fontptr+1);*)
	FOR k := 0 TO TG.fontptr DO
		printnl(1259);
		printesc(TG.hash[10024+k-514].rh);
		printchar(61);
		printfilename(TG.fontname[k], TG.fontarea[k], 335);
		IF TG.fontsize[k] # TG.fontdsize[k] THEN
			print(738);
			printscaled(TG.fontsize[k]);
			print(394);
		END (* IF *);
	END (* FOR *);
	println;
	printint(TG.fmemptr-7);
	print(1257);
	printint(TG.fontptr-0);
	print(1258);
	IF TG.fontptr # 1 THEN
		printchar(115)
	END (* IF *);
	(*dumpint(TG.hyphcount);*)
	FOR k := 0 TO 607 DO
		IF TG.hyphword[k] # 0 THEN
			(*dumpint(k);*)
			(*dumpint(TG.hyphword[k]);*)
			(*dumpint(TG.hyphlist[k]);*)
		END (* IF *)
	END (* FOR *);
	println;
	printint(TG.hyphcount);
	print(1260);
	IF TG.hyphcount # 1 THEN
		printchar(115)
	END (* IF *);
	IF TG.trienotready THEN
		inittrie
	END (* IF *);
	(*dumpint(TG.triemax);*)
	(*dumpthings(TG.trietrl[0], TG.triemax+1);*)
	(*dumpthings(TG.trietro[0], TG.triemax+1);*)
	(*dumpthings(TG.trietrc[0], TG.triemax+1);*)
	(*dumpint(TG.trieopptr);*)
	(*dumpthings(TG.hyfdistance[1-1], TG.trieopptr);*)
	(*dumpthings(TG.hyfnum[1-1], TG.trieopptr);*)
	(*dumpthings(TG.hyfnext[1-1], TG.trieopptr);*)
	printnl(1261);
	printint(TG.triemax);
	print(1262);
	printint(TG.trieopptr);
	print(1263);
	IF TG.trieopptr # 1 THEN
		printchar(115)
	END (* IF *);
	print(1264);
	printint(TG.trieopsize);
	FOR k := 255 TO 0 BY -1  DO
		IF TG.trieused[k] > 0 THEN
			printnl(794);
			printint(TG.trieused[k]);
			print(1265);
			printint(k);
			(*dumpint(k);*)
			(*dumpint(TG.trieused[k]);*)
		END (* IF *)
	END (* FOR *);
	(*dumpint(TG.interaction);*)
	(*dumpint(TG.formatident);*)
	(*dumpint(69069);*)
	TG.eqtb[12694-1].int := 0;
	wclose(TG.fmtfile);
END storefmtfile;

PROCEDURE passtext;
(* LABEL : 30 *)
VAR
	l : LONGINT;
	savescannerstatus : TG.smallnumber;
BEGIN
	Debug("IO.passtext");
	savescannerstatus := TG.scannerstatus;
	TG.scannerstatus := 1;
	l := 0;
	TG.skipline := TG.line;
	LOOP
		WHILE TRUE DO
			getnext;
			IF TG.curcmd = 106 THEN
				IF l = 0 THEN
					EXIT	(* GOTO 30 *)
				END (* IF *);
				IF TG.curchr = 2 THEN
					DEC(l)
				END (* IF *);
			ELSE
				IF TG.curcmd = 105 THEN
					INC(l)
				END (* IF *)
			END (* IF *);
		END (* WHILE *)
	END; (* LOOP *)
(* 30 :  *)
	TG.scannerstatus := savescannerstatus;
END passtext;

PROCEDURE changeiflimit(l : TG.smallnumber; p : TG.halfword);
(* LABEL : 10 *)
VAR
	q : TG.halfword;
BEGIN
	Debug("IO.changeiflimit");
	IF p = TG.condptr THEN
		TG.iflimit := l
	ELSE
		q := TG.condptr;
		WHILE TRUE DO
			IF q = 0 THEN
				confusion(753)
			END (* IF *);
			IF TG.mem[q].hh.rh = p THEN
				TG.mem[q].hh.b0 := l;
				RETURN	(* GOTO 10 *)
			END (* IF *);
			q := TG.mem[q].hh.rh;
		END (* WHILE *);
	END (* IF *);
(* 10 :  *)
END changeiflimit;

PROCEDURE scankeyword*(s : TG.strnumber) : BOOLEAN;
(* LABEL : 10 *)
VAR
	p : TG.halfword;
	q : TG.halfword;
	k : TG.poolpointer;
BEGIN
	Debug("IO.scankeyword");
	p := TG.memtop-13;
	TG.mem[p].hh.rh := 0;
	k := TG.strstart[s];
	WHILE k < TG.strstart[s+1] DO
		getxtoken;
		IF (TG.curcs = 0) & ((TG.curchr = TG.strpool[k]) OR (TG.curchr = TG.strpool[k]-32)) THEN
			q := getavail();
			TG.mem[p].hh.rh := q;
			TG.mem[q].hh.lh := TG.curtok;
			p := q;
			INC(k);
		ELSE
			IF (TG.curcmd # 10) OR (p # TG.memtop-13) THEN
				backinput;
				IF p # TG.memtop-13 THEN
					begintokenlist(TG.mem[TG.memtop-13].hh.rh, 3)
				END (* IF *);
				RETURN FALSE	(* GOTO 10 *)
			END (* IF *)
		END (* IF *);
	END (* WHILE *);
	flushlist(TG.mem[TG.memtop-13].hh.rh);
	RETURN TRUE
(* 10 :  *)
END scankeyword;

PROCEDURE scandimen*(mu, inf, shortcut : BOOLEAN);
(* LABEL : 30, 31, 32, 40, 45, 88, 89 *)
VAR
	negative : BOOLEAN;
	f : LONGINT;
	num, denom : LONGINT;
	k, kk : TG.smallnumber;
	p, q : TG.halfword;
	v : TG.scaled;
	savecurval : LONGINT;
	goto : SHORTINT;

	PROCEDURE goto89;
	BEGIN (* goto89 *)
		IF TG.aritherror OR (ABS(TG.curval) >= 1073741824) THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(724);
			TG.helpptr := 2;
			TG.helpline[1] := 725;
			TG.helpline[0] := 726;
			error;
			TG.curval := 1073741823;
			TG.aritherror := FALSE;
		END (* IF *);
		IF negative THEN
			TG.curval := -TG.curval
		END (* IF *)
	END goto89;

	PROCEDURE goto30;
	BEGIN (* goto30 *)
		getxtoken;
		IF TG.curcmd # 10 THEN
			backinput
		END (* IF *);
		goto89
	END goto30;

	PROCEDURE goto88;
	BEGIN (* goto88 *)
		IF TG.curval >= 16384 THEN
			TG.aritherror := TRUE
		ELSE
			TG.curval := TG.curval*65536+f
		END (* IF *);
		goto30
	END goto88;

	PROCEDURE goto32;
	BEGIN (* goto32 *)
		goto88
	END goto32;

BEGIN
	Debug("IO.scandimen");
	f := 0;
	TG.aritherror := FALSE;
	TG.curorder := 0;
	negative := FALSE;
	IF ~shortcut THEN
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
			IF mu THEN
				scansomethinginternal(3, FALSE);
				IF TG.curvallevel >= 2 THEN
					v := TG.mem[TG.curval+1].int;
					deleteglueref(TG.curval);
					TG.curval := v;
				END (* IF *);
				IF TG.curvallevel = 3 THEN
					goto89;	RETURN	(* GOTO 89 *)
				END (* IF *);
				IF TG.curvallevel # 0 THEN
					muerror
				END (* IF *);
			ELSE
				scansomethinginternal(1, FALSE);
				IF TG.curvallevel = 1 THEN
					goto89;	RETURN	(* GOTO 89 *)
				END (* IF *);
			END (* IF *)
		ELSE
			backinput;
			IF TG.curtok = 3116 THEN
				TG.curtok := 3118
			END (* IF *);
			IF TG.curtok # 3118 THEN
				scanint
			ELSE
				TG.radix := 10;
				TG.curval := 0;
			END (* IF *);
			IF TG.curtok = 3116 THEN
				TG.curtok := 3118
			END (* IF *);
			IF (TG.radix = 10) & (TG.curtok = 3118) THEN
				k := 0;
				p := 0;
				gettoken;
				LOOP
					WHILE TRUE DO
						getxtoken;
						IF (TG.curtok > 3129) OR (TG.curtok < 3120) THEN
							EXIT	(* GOTO 31 *)
						END (* IF *);
						IF k < 17 THEN
							q := getavail();
							TG.mem[q].hh.rh := p;
							TG.mem[q].hh.lh := TG.curtok-3120;
							p := q;
							INC(k);
						END (* IF *);
					END (* WHILE *)
				END; (* LOOP *)
(* 31 :  *)
				FOR kk := k TO 1 BY -1  DO
					TG.dig[kk-1] := TG.mem[p].hh.lh;
					q := p;
					p := TG.mem[p].hh.rh;
					TG.mem[q].hh.rh := TG.avail;
					TG.avail := q;
				END (* FOR *);
				f := rounddecimals(k);
				IF TG.curcmd # 10 THEN
					backinput
				END (* IF *);
			END (* IF *);
		END (* IF *);
	END (* IF *);
	IF TG.curval < 0 THEN
		negative := ~negative;
		TG.curval := -TG.curval;
	END (* IF *);
	IF inf THEN
		IF scankeyword(309) THEN
			TG.curorder := 1;
			WHILE scankeyword(108) DO
				IF TG.curorder = 3 THEN
					IF TG.interaction = 3 THEN
					END (* IF *);
					printnl(262);
					print(702);
					print(703);
					TG.helpptr := 1;
					TG.helpline[0] := 704;
					error;
				ELSE
					INC(TG.curorder)
				END (* IF *);
			END (* WHILE *);
			goto88;	RETURN	(* GOTO 88 *)
		END (* IF *)
	END (* IF *);
	savecurval := TG.curval;
	REPEAT
		getxtoken;
	UNTIL TG.curcmd # 10;
	LOOP
		IF (TG.curcmd < 68) OR (TG.curcmd > 89) THEN
			backinput
		ELSE
			IF mu THEN
				scansomethinginternal(3, FALSE);
				IF TG.curvallevel >= 2 THEN
					v := TG.mem[TG.curval+1].int;
					deleteglueref(TG.curval);
					TG.curval := v;
				END (* IF *);
				IF TG.curvallevel # 3 THEN
					muerror
				END (* IF *);
			ELSE
				scansomethinginternal(1, FALSE)
			END (* IF *);
			v := TG.curval;
			goto := 40;	EXIT	(* GOTO 40 *)
		END (* IF *);
		IF mu THEN
			goto := 45;	EXIT	(* GOTO 45 *)
		END (* IF *);
		IF scankeyword(705) THEN
			v := (TG.fontinfo[6+TG.parambase[TG.eqtb[11334-1].hh.rh(*-1*)](*-1*)].int)
		ELSE
			IF scankeyword(706) THEN
				v := (TG.fontinfo[5+TG.parambase[TG.eqtb[11334-1].hh.rh(*-1*)](*-1*)].int)
			ELSE
				goto := 45;	EXIT	(* GOTO 45 *)
			END (* IF *)
		END (* IF *);
		getxtoken;
		IF TG.curcmd # 10 THEN
			backinput
		END (* IF *);
		goto := 40;	EXIT
	END; (* LOOP *)

(* 40 :  *)
	IF goto = 40 THEN
		TG.curval := multandadd(savecurval, v, xnoverd(v, f, 65536), 1073741823);
		goto89;	RETURN	(* GOTO 89 *)
	END; (* IF *)

(* 45 :  *)
	IF mu THEN
		IF scankeyword(334) THEN
			goto88;	RETURN	(* GOTO 88 *)
		ELSE
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(702);
			print(707);
			TG.helpptr := 4;
			TG.helpline[3] := 708;
			TG.helpline[2] := 709;
			TG.helpline[1] := 710;
			TG.helpline[0] := 711;
			error;
			goto88;	RETURN	(* GOTO 88 *)
		END (* IF *)
	END (* IF *);
	IF scankeyword(701) THEN
		preparemag;
		IF TG.eqtb[12680-1].int # 1000 THEN
			TG.curval := xnoverd(TG.curval, 1000, TG.eqtb[12680-1].int);
			f := (1000*f+65536*TG.texremainder) DIV TG.eqtb[12680-1].int;
			TG.curval := TG.curval+(f DIV 65536);
			f := f MOD 65536;
		END (* IF *);
	END (* IF *);
	IF scankeyword(394) THEN
		goto88;	RETURN	(* GOTO 88 *)
	END (* IF *);
	IF scankeyword(712) THEN
		num := 7227;
		denom := 100;
	ELSE
		IF scankeyword(713) THEN
			num := 12;
			denom := 1;
		ELSE
			IF scankeyword(714) THEN
				num := 7227;
				denom := 254;
			ELSE
				IF scankeyword(715) THEN
					num := 7227;
					denom := 2540;
				ELSE
					IF scankeyword(716) THEN
						num := 7227;
						denom := 7200;
					ELSE
						IF scankeyword(717) THEN
							num := 1238;
							denom := 1157;
						ELSE
							IF scankeyword(718) THEN
								num := 14856;
								denom := 1157;
							ELSE
								IF scankeyword(719) THEN
									goto30;	RETURN	(* GOTO 30 *)
								ELSE
									IF TG.interaction = 3 THEN
									END (* IF *);
									printnl(262);
									print(702);
									print(720);
									TG.helpptr := 6;
									TG.helpline[5] := 721;
									TG.helpline[4] := 722;
									TG.helpline[3] := 723;
									TG.helpline[2] := 709;
									TG.helpline[1] := 710;
									TG.helpline[0] := 711;
									error;
									goto32;	RETURN	(* GOTO 32 *)
								END (* IF *)
							END (* IF *)
						END (* IF *)
					END (* IF *)
				END (* IF *)
			END (* IF *)
		END (* IF *)
	END (* IF *);
	TG.curval := xnoverd(TG.curval, num, denom);
	f := (num*f+65536*TG.texremainder) DIV denom;
	TG.curval := TG.curval+(f DIV 65536);
	f := f MOD 65536;

(* 32 :  *)
(* 88 :  *)
	goto32

(* 30 :  *)

(* 89 :  *)
END scandimen;

PROCEDURE conditional;
(* LABEL : 10, 50 *)
VAR
	b : BOOLEAN;
	r : LONGINT;
	m, n : LONGINT;
	p, q : TG.halfword;
	savescannerstatus : TG.smallnumber;
	savecondptr : TG.halfword;
	thisif : TG.smallnumber;
BEGIN
	Debug("IO.conditional");
	p := getnode(2);
	TG.mem[p].hh.rh := TG.condptr;
	TG.mem[p].hh.b0 := TG.iflimit;
	TG.mem[p].hh.b1 := TG.curif;
	TG.mem[p+1].int := TG.ifline;
	TG.condptr := p;
	TG.curif := TG.curchr;
	TG.iflimit := 1;
	TG.ifline := TG.line;
	savecondptr := TG.condptr;
	thisif := TG.curchr;
LOOP
	CASE thisif OF
		0, 1 : 		getxtoken;
		IF TG.curcmd = 0 THEN
			IF TG.curchr = 257 THEN
				TG.curcmd := 13;
				TG.curchr := TG.curtok-4096;
			END (* IF *)
		END (* IF *);
		IF (TG.curcmd > 13) OR (TG.curchr > 255) THEN
			m := 0;
			n := 256;
		ELSE
			m := TG.curcmd;
			n := TG.curchr;
		END (* IF *);
		getxtoken;
		IF TG.curcmd = 0 THEN
			IF TG.curchr = 257 THEN
				TG.curcmd := 13;
				TG.curchr := TG.curtok-4096;
			END (* IF *)
		END (* IF *);
		IF (TG.curcmd > 13) OR (TG.curchr > 255) THEN
			TG.curcmd := 0;
			TG.curchr := 256;
		END (* IF *);
		IF thisif = 0 THEN
			b := (n = TG.curchr)
		ELSE
			b := (m = TG.curcmd)
		END (* IF *);
		| 		2, 3 : 		IF thisif = 2 THEN
			scanint
		ELSE
			scandimen(FALSE, FALSE, FALSE)
		END (* IF *);
		n := TG.curval;
		REPEAT
			getxtoken;
		UNTIL TG.curcmd # 10;
		IF (TG.curtok >= 3132) & (TG.curtok <= 3134) THEN
			r := TG.curtok-3072
		ELSE
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(777);
			printcmdchr(105, thisif);
			TG.helpptr := 1;
			TG.helpline[0] := 778;
			backerror;
			r := 61;
		END (* IF *);
		IF thisif = 2 THEN
			scanint
		ELSE
			scandimen(FALSE, FALSE, FALSE)
		END (* IF *);
		CASE r OF
			60 : 			b := (n < TG.curval)
			| 			61 : 			b := (n = TG.curval)
			| 			62 : 			b := (n > TG.curval)
		END (* CASE *);
		| 		4 : 		scanint;
		b := ODD(TG.curval);
		| 		5 : 		b := (ABS(TG.curlist.modefield) = 1)
		| 		6 : 		b := (ABS(TG.curlist.modefield) = 102)
		| 		7 : 		b := (ABS(TG.curlist.modefield) = 203)
		| 		8 : 		b := (TG.curlist.modefield < 0)
		| 		9, 10, 11 : 		scaneightbitint;
		p := TG.eqtb[11078+TG.curval-1].hh.rh;
		IF thisif = 9 THEN
			b := (p = 0)
		ELSE
			IF p = 0 THEN
				b := FALSE
			ELSE
				IF thisif = 10 THEN
					b := (TG.mem[p].hh.b0 = 0)
				ELSE
					b := (TG.mem[p].hh.b0 = 1)
				END (* IF *)
			END (* IF *)
		END (* IF *);
		| 		12 : 		savescannerstatus := TG.scannerstatus;
		TG.scannerstatus := 0;
		getnext;
		n := TG.curcs;
		p := TG.curcmd;
		q := TG.curchr;
		getnext;
		IF TG.curcmd # p THEN
			b := FALSE
		ELSE
			IF TG.curcmd < 111 THEN
				b := (TG.curchr = q)
			ELSE
				p := TG.mem[TG.curchr].hh.rh;
				q := TG.mem[TG.eqtb[n-1].hh.rh(*-1*)].hh.rh;
				IF p = q THEN
					b := TRUE
				ELSE
					WHILE (p # 0) & (q # 0) DO
						IF TG.mem[p].hh.lh # TG.mem[q].hh.lh THEN
							p := 0
						ELSE
							p := TG.mem[p].hh.rh;
							q := TG.mem[q].hh.rh;
						END (* IF *)
					END (* WHILE *);
					b := ((p = 0) & (q = 0));
				END (* IF *);
			END (* IF *)
		END (* IF *);
		TG.scannerstatus := savescannerstatus;
		| 		13 : 		scanfourbitint;
		b := (TG.readopen[TG.curval] = 2);
		| 		14 : 		b := TRUE
		| 		15 : 		b := FALSE
		| 16 : 	scanint;
					n := TG.curval;
					IF TG.eqtb[12699-1].int > 1 THEN
						begindiagnostic;
						print(779);
						printint(n);
						printchar(125);
						enddiagnostic(FALSE);
					END (* IF *);
					WHILE n # 0 DO
						passtext;
						IF TG.condptr = savecondptr THEN
							IF TG.curchr = 4 THEN
								DEC(n)
							ELSE
								EXIT	(* GOTO 50 *)
							END (* IF *)
						ELSE
							IF TG.curchr = 2 THEN
								p := TG.condptr;
								TG.ifline := TG.mem[p+1].int;
								TG.curif := TG.mem[p].hh.b1;
								TG.iflimit := TG.mem[p].hh.b0;
								TG.condptr := TG.mem[p].hh.rh;
								freenode(p, 2);
							END (* IF *)
						END (* IF *);
					END (* WHILE *);
					changeiflimit(4, savecondptr);
					RETURN	(* GOTO 10 *)
	END (* CASE *);
	IF TG.eqtb[12699-1].int > 1 THEN
		begindiagnostic;
		IF b THEN
			print(775)
		ELSE
			print(776)
		END (* IF *);
		enddiagnostic(FALSE);
	END (* IF *);
	IF b THEN
		changeiflimit(3, savecondptr);
		RETURN	(* GOTO 10 *)
	END (* IF *);
	WHILE TRUE DO
		passtext;
		IF TG.condptr = savecondptr THEN
			IF TG.curchr # 4 THEN
				EXIT	(* GOTO 50 *)
			END (* IF *);
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(773);
			printesc(771);
			TG.helpptr := 1;
			TG.helpline[0] := 774;
			error;
		ELSE
			IF TG.curchr = 2 THEN
				p := TG.condptr;
				TG.ifline := TG.mem[p+1].int;
				TG.curif := TG.mem[p].hh.b1;
				TG.iflimit := TG.mem[p].hh.b0;
				TG.condptr := TG.mem[p].hh.rh;
				freenode(p, 2);
			END (* IF *)
		END (* IF *);
	END (* WHILE *);
END; (* LOOP *)

(* 50 :  *)
	IF TG.curchr = 2 THEN
		p := TG.condptr;
		TG.ifline := TG.mem[p+1].int;
		TG.curif := TG.mem[p].hh.b1;
		TG.iflimit := TG.mem[p].hh.b0;
		TG.condptr := TG.mem[p].hh.rh;
		freenode(p, 2);
	ELSE
		TG.iflimit := 2
	END (* IF *);
(* 10 :  *)
END conditional;

PROCEDURE startinput*;
(* LABEL : 30 *)
BEGIN
	Debug("IO.startinput");
	scanfilename;
	packfilename(TG.curname, TG.curarea, TG.curext);
	LOOP
		WHILE TRUE DO
			beginfilereading;
			IF (TG.curext # 335) & aopenin(TG.inputfile[TG.curinput.indexfield-1], TG.inputfilerider[TG.curinput.indexfield-1] (*TEXINPUTPATH*)) THEN
				EXIT	(* GOTO 30 *)
			END (* IF *);
			IF (TG.curext # 785) & (TG.namelength+5 < TG.PATHMAX) & (~extensionirrelevantp(TG.nameoffile, "tex")) THEN
				TG.nameoffile[TG.namelength+1-1] := ".";	(*46;*)
				TG.nameoffile[TG.namelength+2-1] := "t";	(*116;*)
				TG.nameoffile[TG.namelength+3-1] := "e";	(*101;*)
				TG.nameoffile[TG.namelength+4-1] := "x";	(*120;*)
				TG.nameoffile[TG.namelength+5-1] := 0X;
				TG.namelength := TG.namelength+4;
				IF aopenin(TG.inputfile[TG.curinput.indexfield-1], TG.inputfilerider[TG.curinput.indexfield-1] (*TEXINPUTPATH*)) THEN
					EXIT	(* GOTO 30 *)
				END (* IF *);
				TG.namelength := TG.namelength-4;
				(*TG.nameoffile[TG.namelength+1-1] := 32;*)
			END (* IF *);
			IF (TG.curext = 335) & aopenin(TG.inputfile[TG.curinput.indexfield-1], TG.inputfilerider[TG.curinput.indexfield-1] (*TEXINPUTPATH*)) THEN
				EXIT	(* GOTO 30 *)
			END (* IF *);
			IF TG.maketextex & aopenin(TG.inputfile[TG.curinput.indexfield-1], TG.inputfilerider[TG.curinput.indexfield-1] (*TEXINPUTPATH*)) THEN
				EXIT	(* GOTO 30 *)
			END (* IF *);
			endfilereading;
			promptfilename(781, 785);
		END (* WHILE *)
	END; (* LOOP *)

(* 30 :  *)
	TG.curinput.namefield := amakenamestring(TG.inputfile[TG.curinput.indexfield-1]);
	IF TG.jobname = 0 THEN
		TG.jobname := TG.curname;
		openlogfile;
	END (* IF *);
	IF TG.termoffset+(TG.strstart[TG.curinput.namefield+1]-TG.strstart[TG.curinput.namefield]) > TG.maxprintline-2 THEN
		println
	ELSE
		IF (TG.termoffset > 0) OR (TG.fileoffset > 0) THEN
			printchar(32)
		END (* IF *)
	END (* IF *);
	printchar(40);
	INC(TG.openparens);
	slowprint(TG.curinput.namefield);
	TG.curinput.statefield := 33;
	TG.line := 1;
	IF inputln(TG.inputfilerider[TG.curinput.indexfield-1], FALSE) THEN
	END (* IF *);
	firmuptheline;
	IF (TG.eqtb[12711-1].int < 0) OR (TG.eqtb[12711-1].int > 255) THEN
		DEC(TG.curinput.limitfield)
	ELSE
		TG.buffer[TG.curinput.limitfield] := TG.eqtb[12711-1].int
	END (* IF *);
	TG.first := TG.curinput.limitfield+1;
	TG.curinput.locfield := TG.curinput.startfield;
END startinput;

PROCEDURE movement(w : TG.scaled; o : TG.eightbits);
(* LABEL : 10, 40, 45, 2, 1 *)
VAR
	mstate : TG.smallnumber;
	p, q : TG.halfword;
	k : LONGINT;

	PROCEDURE goto40;
	BEGIN (* goto40 *)
		TG.mem[q].hh.lh := TG.mem[p].hh.lh;
		IF TG.mem[q].hh.lh = 1 THEN
			TG.dvibuf[TG.dviptr] := o+4;
			INC(TG.dviptr);	DebugPrintValue("movement:  (1) dviptr=", TG.dviptr);
			IF TG.dviptr = TG.dvilimit THEN
				dviswap
			END (* IF *);
			WHILE TG.mem[q].hh.rh # p DO
				q := TG.mem[q].hh.rh;
				CASE TG.mem[q].hh.lh OF
						3 : 	TG.mem[q].hh.lh := 5
					| 4 : 	TG.mem[q].hh.lh := 6
				ELSE
				END (* CASE *);
			END (* WHILE *);
		ELSE
			TG.dvibuf[TG.dviptr] := o+9;
			INC(TG.dviptr);	DebugPrintValue("movement:  (2) dviptr=", TG.dviptr);
			IF TG.dviptr = TG.dvilimit THEN
				dviswap
			END (* IF *);
			WHILE TG.mem[q].hh.rh # p DO
				q := TG.mem[q].hh.rh;
				CASE TG.mem[q].hh.lh OF
						3 : 	TG.mem[q].hh.lh := 4
					|5 : 	TG.mem[q].hh.lh := 6
				ELSE
				END (* CASE *);
			END (* WHILE *);
		END (* IF *)
	END goto40;

	PROCEDURE goto1;
	BEGIN (* goto1 *)
		TG.dvibuf[TG.dviptr] := w MOD 256;
		INC(TG.dviptr);	DebugPrintValue("movement:  (3) dviptr=", TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
	END goto1;

	PROCEDURE goto2;
	BEGIN (* goto2 *)
		TG.dvibuf[TG.dviptr] := w DIV 256;
		INC(TG.dviptr);	DebugPrintValue("movement:  (4) dviptr=", TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		DebugPrintValue("movement:  goto=", 1);	goto1
	END goto2;

BEGIN
	Debug("IO.movement");
	DebugPrintValue("movement:  w=", w);
	q := getnode(3);
	TG.mem[q+1].int := w;
	TG.mem[q+2].int := TG.dvioffset+TG.dviptr;
	IF o = 157 THEN
		TG.mem[q].hh.rh := TG.downptr;
		TG.downptr := q;
	ELSE
		TG.mem[q].hh.rh := TG.rightptr;
		TG.rightptr := q;
	END (* IF *);
	p := TG.mem[q].hh.rh;
	mstate := 0;
	LOOP
		WHILE p # 0 DO
			IF TG.mem[p+1].int = w THEN
				DebugPrintValue("movement:  (1) p=", p);
				DebugPrintValue("movement:  (1) mem[p].hh.lh=", TG.mem[p].hh.lh);
				DebugPrintValue("movement:  mstate+mem[p].hh.lh=", mstate+TG.mem[p].hh.lh);
				CASE mstate+TG.mem[p].hh.lh OF
						3, 4, 15, 16 : 	IF TG.mem[p+2].int < TG.dvigone THEN
													DebugPrintValue("movement:  (1) goto=", 45);	EXIT	(* GOTO 45 *)
												ELSE
													k := TG.mem[p+2].int-TG.dvioffset;
													IF k < 0 THEN
														k := k+TG.dvibufsize
													END (* IF *);
													TG.dvibuf[k] := TG.dvibuf[k]+5;
													TG.mem[p].hh.lh := 1;
													DebugPrintValue("movement:  (1) goto=", 40);	goto40;	RETURN	(* GOTO 40 *)
												END (* IF *)
					| 5, 9, 11 : 	IF TG.mem[p+2].int < TG.dvigone THEN
											DebugPrintValue("movement:  (2) goto=", 45);	EXIT	(* GOTO 45 *)
										ELSE
											k := TG.mem[p+2].int-TG.dvioffset;
											IF k < 0 THEN
												k := k+TG.dvibufsize
											END (* IF *);
											TG.dvibuf[k] := TG.dvibuf[k]+10;
											TG.mem[p].hh.lh := 2;
											DebugPrintValue("movement:  (2) goto=", 40);	goto40;	RETURN	(* GOTO 40 *)
										END (* IF *)
					| 1, 2, 8, 13 : 	DebugPrintValue("movement:  (3) goto=", 40);	goto40;	RETURN	(* GOTO 40 *)
				ELSE
				END (* CASE *)
			ELSE
				DebugPrintValue("movement:  (2) p=", p);
				DebugPrintValue("movement:  (2) mem[p].hh.lh=", TG.mem[p].hh.lh);
				DebugPrintValue("movement:  (2) mstate+mem[p].hh.lh=", mstate+TG.mem[p].hh.lh);
				CASE mstate+TG.mem[p].hh.lh OF
						1 : 	mstate := 6
					| 2 : 	mstate := 12
					| 8, 13 : 	DebugPrintValue("movement:  (3) goto=", 45);	EXIT	(* GOTO 45 *)
				ELSE
				END (* CASE *)
			END (* IF *);
			p := TG.mem[p].hh.rh;
			DebugPrintValue("movement:  (end while) p=", p);
		END (* WHILE *);
		EXIT
	END; (* LOOP *)

(* 45 :  *)
	Debug("movement:  label 45");
	DebugPrintValue("movement:  (lab45) w=", w);
	TG.mem[q].hh.lh := 3;
	IF ABS(w) >= 8388608 THEN
		TG.dvibuf[TG.dviptr] := o+3;
		INC(TG.dviptr);	DebugPrintValue("movement:  (4) dviptr=", TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		dvifour(w);
		RETURN	(* GOTO 10 *)
	END (* IF *);
	IF ABS(w) >= 32768 THEN
		TG.dvibuf[TG.dviptr] := o+2;
		INC(TG.dviptr);	DebugPrintValue("movement:  (5) dviptr=", TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		IF w < 0 THEN
			w := w+16777216
		END (* IF *);
		TG.dvibuf[TG.dviptr] := w DIV 65536;
		INC(TG.dviptr);	DebugPrintValue("movement:  (6) dviptr=", TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		w := w MOD 65536;
		DebugPrintValue("movement:  goto=", 2);	goto2;	RETURN	(* GOTO 2 *)
	END (* IF *);
	IF ABS(w) >= 128 THEN
		TG.dvibuf[TG.dviptr] := o+1;
		INC(TG.dviptr);	DebugPrintValue("movement:  (7) dviptr=", TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		IF w < 0 THEN
			w := w+65536
		END (* IF *);
		DebugPrintValue("movement:  goto=", 2);	goto2;	RETURN	(* GOTO 2 *)
	END (* IF *);
	TG.dvibuf[TG.dviptr] := o;
	INC(TG.dviptr);	DebugPrintValue("movement:  (8) dviptr=", TG.dviptr);
	IF TG.dviptr = TG.dvilimit THEN
		dviswap
	END (* IF *);
	IF w < 0 THEN
		w := w+256
	END (* IF *);
	DebugPrintValue("movement:  (1) goto=", 1);	goto1;	RETURN	(* GOTO 1 *)

(* 2 :  *)
(* 1 :  *)
(* 40 :  *)
(* 10 :  *)
END movement;

PROCEDURE specialout(p : TG.halfword);
VAR
	oldsetting : LONGINT;
	k : TG.poolpointer;
BEGIN
	Debug("IO.specialout");
	IF TG.curh # TG.dvih THEN
		movement(TG.curh-TG.dvih, 143);
		TG.dvih := TG.curh;
	END (* IF *);
	IF TG.curv # TG.dviv THEN
		movement(TG.curv-TG.dviv, 157);
		TG.dviv := TG.curv;
	END (* IF *);
	oldsetting := TG.selector;
	TG.selector := 21;
	showtokenlist(TG.mem[TG.mem[p+1].hh.rh].hh.rh, 0, TG.poolsize-TG.poolptr);
	TG.selector := oldsetting;
	IF TG.poolptr+1 > TG.poolsize THEN
		overflow(257, TG.poolsize-TG.initpoolptr)
	END (* IF *);
	IF (TG.poolptr-TG.strstart[TG.strptr]) < 256 THEN
		TG.dvibuf[TG.dviptr] := 239;
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		TG.dvibuf[TG.dviptr] := (TG.poolptr-TG.strstart[TG.strptr]);
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
	ELSE
		TG.dvibuf[TG.dviptr] := 242;
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		dvifour((TG.poolptr-TG.strstart[TG.strptr]));
	END (* IF *);
	FOR k := TG.strstart[TG.strptr] TO TG.poolptr-1 DO
		TG.dvibuf[TG.dviptr] := TG.strpool[k];
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
	END (* FOR *);
	TG.poolptr := TG.strstart[TG.strptr];
END specialout;

PROCEDURE strtoks(b : TG.poolpointer) : TG.halfword;
VAR
	p : TG.halfword;
	q : TG.halfword;
	t : TG.halfword;
	k : TG.poolpointer;
BEGIN
	Debug("IO.strtoks");
	IF TG.poolptr+1 > TG.poolsize THEN
		overflow(257, TG.poolsize-TG.initpoolptr)
	END (* IF *);
	p := TG.memtop-3;
	TG.mem[p].hh.rh := 0;
	k := b;
	WHILE k < TG.poolptr DO
		t := TG.strpool[k];
		IF t = 32 THEN
			t := 2592
		ELSE
			t := 3072+t
		END (* IF *);
		q := TG.avail;
		IF q = 0 THEN
			q := getavail()
		ELSE
			TG.avail := TG.mem[q].hh.rh;
			TG.mem[q].hh.rh := 0;
		END (* IF *);
		TG.mem[p].hh.rh := q;
		TG.mem[q].hh.lh := t;
		p := q;
		INC(k);
	END (* WHILE *);
	TG.poolptr := b;
	RETURN p;
END strtoks;

PROCEDURE thetoks*() : TG.halfword;
VAR
	oldsetting : LONGINT;
	p, q, r : TG.halfword;
	b : TG.poolpointer;
BEGIN
	Debug("IO.thetoks");
	getxtoken;
	scansomethinginternal(5, FALSE);
	IF TG.curvallevel >= 4 THEN
		p := TG.memtop-3;
		TG.mem[p].hh.rh := 0;
		IF TG.curvallevel = 4 THEN
			q := getavail();
			TG.mem[p].hh.rh := q;
			TG.mem[q].hh.lh := 4095+TG.curval;
			p := q;
		ELSE
			IF TG.curval # 0 THEN
				r := TG.mem[TG.curval].hh.rh;
				WHILE r # 0 DO
					q := TG.avail;
					IF q = 0 THEN
						q := getavail()
					ELSE
						TG.avail := TG.mem[q].hh.rh;
						TG.mem[q].hh.rh := 0;
					END (* IF *);
					TG.mem[p].hh.rh := q;
					TG.mem[q].hh.lh := TG.mem[r].hh.lh;
					p := q;
					r := TG.mem[r].hh.rh;
				END (* WHILE *);
			END (* IF *)
		END (* IF *);
		RETURN p;
	ELSE
		oldsetting := TG.selector;
		TG.selector := 21;
		b := TG.poolptr;
		CASE TG.curvallevel OF
			0 : 			printint(TG.curval)
			| 			1 : 			printscaled(TG.curval);
			print(394);
			| 			2 : 			printspec(TG.curval, 394);
			deleteglueref(TG.curval);
			| 			3 : 			printspec(TG.curval, 334);
			deleteglueref(TG.curval);
		END (* CASE *);
		TG.selector := oldsetting;
		RETURN strtoks(b);
	END (* IF *);
END thetoks;

PROCEDURE scanleftbrace*;
BEGIN
	Debug("IO.scanleftbrace");
	REPEAT
		getxtoken;
	UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
	IF TG.curcmd # 1 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(654);
		TG.helpptr := 4;
		TG.helpline[3] := 655;
		TG.helpline[2] := 656;
		TG.helpline[1] := 657;
		TG.helpline[0] := 658;
		backerror;
		TG.curtok := 379;
		TG.curcmd := 1;
		TG.curchr := 123;
		INC(TG.alignstate);
	END (* IF *);
END scanleftbrace;

PROCEDURE scantoks*(macrodef, xpand : BOOLEAN) : TG.halfword;
(* LABEL : 40, 30, 31, 32 *)
VAR
	t : TG.halfword;
	s : TG.halfword;
	p : TG.halfword;
	q : TG.halfword;
	unbalance : TG.halfword;
	hashbrace : TG.halfword;
	goto : SHORTINT;

	PROCEDURE goto40;
	BEGIN (* goto40 *)
		TG.scannerstatus := 0;
		IF hashbrace # 0 THEN
			q := getavail();
			TG.mem[p].hh.rh := q;
			TG.mem[q].hh.lh := hashbrace;
			p := q;
		END (* IF *)
	END goto40;

BEGIN
	Debug("IO.scantoks");
	IF macrodef THEN
		TG.scannerstatus := 2
	ELSE
		TG.scannerstatus := 5
	END (* IF *);
	TG.warningindex := TG.curcs;
	TG.defref := getavail();
	TG.mem[TG.defref].hh.lh := 0;
	p := TG.defref;
	hashbrace := 0;
	t := 3120;
	IF macrodef THEN
		LOOP
		WHILE TRUE DO
			gettoken;
			IF TG.curtok < 768 THEN
				goto := 31;	EXIT	(* GOTO 31 *)
			END (* IF *);
			IF TG.curcmd = 6 THEN
				s := 3328+TG.curchr;
				gettoken;
				IF TG.curcmd = 1 THEN
					hashbrace := TG.curtok;
					q := getavail();
					TG.mem[p].hh.rh := q;
					TG.mem[q].hh.lh := TG.curtok;
					p := q;
					q := getavail();
					TG.mem[p].hh.rh := q;
					TG.mem[q].hh.lh := 3584;
					p := q;
					goto := 30;	EXIT	(* GOTO 30 *)
				END (* IF *);
				IF t = 3129 THEN
					IF TG.interaction = 3 THEN

					END (* IF *);
					printnl(262);
					print(741);
					TG.helpptr := 1;
					TG.helpline[0] := 742;
					error;
				ELSE
					INC(t);
					IF TG.curtok # t THEN
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(743);
						TG.helpptr := 2;
						TG.helpline[1] := 744;
						TG.helpline[0] := 745;
						backerror;
					END (* IF *);
					TG.curtok := s;
				END (* IF *);
			END (* IF *);
			q := getavail();
			TG.mem[p].hh.rh := q;
			TG.mem[q].hh.lh := TG.curtok;
			p := q;
		END (* WHILE *)
		END; (* LOOP *)
		
(* 31 :  *)
		IF goto = 31 THEN
			q := getavail();
			TG.mem[p].hh.rh := q;
			TG.mem[q].hh.lh := 3584;
			p := q;
			IF TG.curcmd = 2 THEN
				IF TG.interaction = 3 THEN
				END (* IF *);
				printnl(262);
				print(654);
				INC(TG.alignstate);
				TG.helpptr := 2;
				TG.helpline[1] := 739;
				TG.helpline[0] := 740;
				error;
				goto40;	RETURN p	(* GOTO 40 *)
			END (* IF *)
		END (* IF *)

(* 30 :  *)
	ELSE
		scanleftbrace
	END (* IF *);
	unbalance := 1;
	WHILE TRUE DO
		IF xpand THEN
			LOOP
				WHILE TRUE DO
					getnext;
					IF TG.curcmd <= 100 THEN
						EXIT	(* GOTO 32 *)
					END (* IF *);
					IF TG.curcmd # 109 THEN
						expand
					ELSE
						q := thetoks();
						IF TG.mem[TG.memtop-3].hh.rh # 0 THEN
							TG.mem[p].hh.rh := TG.mem[TG.memtop-3].hh.rh;
							p := q;
						END (* IF *)
					END (* IF *)
				END (* WHILE *)
			END; (* LOOP *)
(* 32 :  *)
			xtoken
		ELSE
			gettoken
		END (* IF *);
		IF TG.curtok < 768 THEN
			IF TG.curcmd < 2 THEN
				INC(unbalance)
			ELSE
				DEC(unbalance);
				IF unbalance = 0 THEN
					goto40;	RETURN p	(* GOTO 40 *)
				END (* IF *);
			END (* IF *)
		ELSE
			IF TG.curcmd = 6 THEN
				IF macrodef THEN
					s := TG.curtok;
					IF xpand THEN
						getxtoken
					ELSE
						gettoken
					END (* IF *);
					IF TG.curcmd # 6 THEN
						IF (TG.curtok <= 3120) OR (TG.curtok > t) THEN
							IF TG.interaction = 3 THEN
							END (* IF *);
							printnl(262);
							print(746);
							sprintcs(TG.warningindex);
							TG.helpptr := 3;
							TG.helpline[2] := 747;
							TG.helpline[1] := 748;
							TG.helpline[0] := 749;
							backerror;
							TG.curtok := s;
						ELSE
							TG.curtok := 1232+TG.curchr
						END (* IF *)
					END (* IF *);
				END (* IF *)
			END (* IF *)
		END (* IF *);
		q := getavail();
		TG.mem[p].hh.rh := q;
		TG.mem[q].hh.lh := TG.curtok;
		p := q;
	END (* WHILE *)
(* 40 :  *)
END scantoks;

PROCEDURE readtoks*(n : LONGINT; r : TG.halfword);
(* LABEL : 30 *)
VAR
	p : TG.halfword;
	q : TG.halfword;
	s : LONGINT;
	m : TG.smallnumber;
BEGIN
	Debug("IO.readtoks");
	TG.scannerstatus := 2;
	TG.warningindex := r;
	TG.defref := getavail();
	TG.mem[TG.defref].hh.lh := 0;
	p := TG.defref;
	q := getavail();
	TG.mem[p].hh.rh := q;
	TG.mem[q].hh.lh := 3584;
	p := q;
	IF (n < 0) OR (n > 15) THEN
		m := 16
	ELSE
		m := n
	END (* IF *);
	s := TG.alignstate;
	TG.alignstate := 1000000;
	REPEAT
		beginfilereading;
		TG.curinput.namefield := m+1;
		IF TG.readopen[m] = 2 THEN
			IF TG.interaction > 1 THEN
				IF n < 0 THEN
					print(335);
					terminput;
				ELSE
					println;
					sprintcs(r);
					print(61);
					terminput;
					n := -1;
				END (* IF *)
			ELSE
				fatalerror(750)
			END (* IF *)
		ELSE
			IF TG.readopen[m] = 1 THEN
				IF inputln(TG.readfilerider[m], FALSE) THEN
					TG.readopen[m] := 0
				ELSE
					aclose(TG.readfile[m]);
					TG.readopen[m] := 2;
				END (* IF *)
			ELSE
				IF ~inputln(TG.readfilerider[m], TRUE) THEN
					aclose(TG.readfile[m]);
					TG.readopen[m] := 2;
					IF TG.alignstate # 1000000 THEN
						runaway;
						IF TG.interaction = 3 THEN

						END (* IF *);
						printnl(262);
						print(751);
						printesc(531);
						TG.helpptr := 1;
						TG.helpline[0] := 752;
						TG.alignstate := 1000000;
						error;
					END (* IF *);
				END (* IF *);
			END (* IF *)
		END (* IF *);
		TG.curinput.limitfield := TG.last;
		IF (TG.eqtb[12711-1].int < 0) OR (TG.eqtb[12711-1].int > 255) THEN
			DEC(TG.curinput.limitfield)
		ELSE
			TG.buffer[TG.curinput.limitfield] := TG.eqtb[12711-1].int
		END (* IF *);
		TG.first := TG.curinput.limitfield+1;
		TG.curinput.locfield := TG.curinput.startfield;
		TG.curinput.statefield := 33;
		LOOP
			WHILE TRUE DO
				gettoken;
				IF TG.curtok = 0 THEN
					EXIT	(* GOTO 30 *)
				END (* IF *);
				IF TG.alignstate < 1000000 THEN
					REPEAT
						gettoken;
					UNTIL TG.curtok = 0;
					TG.alignstate := 1000000;
					EXIT	(* GOTO 30 *)
				END (* IF *);
				q := getavail();
				TG.mem[p].hh.rh := q;
				TG.mem[q].hh.lh := TG.curtok;
				p := q;
			END (* WHILE *)
		END; (* LOOP *)

(* 30 :  *)
		endfilereading;
	UNTIL TG.alignstate = 1000000;
	TG.curval := TG.defref;
	TG.scannerstatus := 0;
	TG.alignstate := s;
END readtoks;

PROCEDURE writeout(p : TG.halfword);
VAR
	oldsetting : LONGINT;
	oldmode : LONGINT;
	j : TG.smallnumber;
	q, r : TG.halfword;
BEGIN
	Debug("IO.writeout");
	q := getavail();
	TG.mem[q].hh.lh := 637;
	r := getavail();
	TG.mem[q].hh.rh := r;
	TG.mem[r].hh.lh := 14117;
	begintokenlist(q, 4);
	begintokenlist(TG.mem[p+1].hh.rh, 15);
	q := getavail();
	TG.mem[q].hh.lh := 379;
	begintokenlist(q, 4);
	oldmode := TG.curlist.modefield;
	TG.curlist.modefield := 0;
	TG.curcs := TG.writeloc;
	q := scantoks(FALSE, TRUE);
	gettoken;
	IF TG.curtok # 14117 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(1291);
		TG.helpptr := 2;
		TG.helpline[1] := 1292;
		TG.helpline[0] := 1006;
		error;
		REPEAT
			gettoken;
		UNTIL TG.curtok = 14117;
	END (* IF *);
	TG.curlist.modefield := oldmode;
	endtokenlist;
	oldsetting := TG.selector;
	j := TG.mem[p+1].hh.lh;
	IF TG.writeopen[j] THEN
		TG.selector := j
	ELSE
		IF (j = 17) & (TG.selector = 19) THEN
			TG.selector := 18
		END (* IF *);
		printnl(335);
	END (* IF *);
	tokenshow(TG.defref);
	println;
	flushlist(TG.defref);
	TG.selector := oldsetting;
END writeout;

PROCEDURE outwhat*(p : TG.halfword);
VAR
	j : TG.smallnumber;
BEGIN
	Debug("IO.outwhat");
	CASE TG.mem[p].hh.b1 OF
		0, 1, 2 : 		IF ~TG.doingleaders THEN
			j := TG.mem[p+1].hh.lh;
			IF TG.mem[p].hh.b1 = 1 THEN
				writeout(p)
			ELSE
				IF TG.writeopen[j] THEN
					aclose(TG.writefile[j])
				END (* IF *);
				IF TG.mem[p].hh.b1 = 2 THEN
					TG.writeopen[j] := FALSE
				ELSE
					IF j < 16 THEN
						TG.curname := TG.mem[p+1].hh.rh;
						TG.curarea := TG.mem[p+2].hh.lh;
						TG.curext := TG.mem[p+2].hh.rh;
						IF TG.curext = 335 THEN
							TG.curext := 785
						END (* IF *);
						packfilename(TG.curname, TG.curarea, TG.curext);
						WHILE ~aopenout(TG.writefile[j], TG.writefilerider[j]) DO
							promptfilename(1294, 785)
						END (* WHILE *);
						TG.writeopen[j] := TRUE;
					END (* IF *)
				END (* IF *);
			END (* IF *);
		END (* IF *)
		| 		3 : 		specialout(p)
		| 		4 : 
	ELSE
		confusion(1293)
	END (* CASE *);
END outwhat;

PROCEDURE eqsave(p : TG.halfword; l : TG.quarterword);
BEGIN
	Debug("IO.eqsave");
	IF TG.saveptr > TG.maxsavestack THEN
		TG.maxsavestack := TG.saveptr;
		IF TG.maxsavestack > TG.savesize-6 THEN
			overflow(538, TG.savesize)
		END (* IF *);
	END (* IF *);
	IF l = 0 THEN
		TG.savestack[TG.saveptr].hh.b0 := 1
	ELSE
		TG.savestack[TG.saveptr] := TG.eqtb[p-1];
		INC(TG.saveptr);
		TG.savestack[TG.saveptr].hh.b0 := 0;
	END (* IF *);
	TG.savestack[TG.saveptr].hh.b1 := l;
	TG.savestack[TG.saveptr].hh.rh := p;
	INC(TG.saveptr);
END eqsave;

PROCEDURE eqworddefine*(p : TG.halfword; w : LONGINT);
BEGIN
	Debug("IO.eqworddefine");
	IF TG.xeqlevel[p-12663] # TG.curlevel THEN
		eqsave(p, TG.xeqlevel[p-12663]);
		TG.xeqlevel[p-12663] := TG.curlevel;
	END (* IF *);
	TG.eqtb[p-1].int := w;
END eqworddefine;

PROCEDURE eqdefine*(p : TG.halfword; t : TG.quarterword; e : TG.halfword);
BEGIN
	Debug("IO.eqdefine");
	IF TG.eqtb[p-1].hh.b1 = TG.curlevel THEN
		eqdestroy(TG.eqtb[p-1])
	ELSE
		IF TG.curlevel > 1 THEN
			eqsave(p, TG.eqtb[p-1].hh.b1)
		END (* IF *)
	END (* IF *);
	TG.eqtb[p-1].hh.b1 := TG.curlevel;
	TG.eqtb[p-1].hh.b0 := t;
	TG.eqtb[p-1].hh.rh := e;
END eqdefine;

PROCEDURE geqworddefine*(p : TG.halfword; w : LONGINT);
BEGIN
	Debug("IO.geqworddefine");
	TG.eqtb[p-1].int := w;
	TG.xeqlevel[p-12663] := 1;
END geqworddefine;

PROCEDURE preparemag*;
BEGIN
	Debug("IO.preparemag");
	IF (TG.magset > 0) & (TG.eqtb[12680-1].int # TG.magset) THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(544);
		printint(TG.eqtb[12680-1].int);
		print(545);
		printnl(546);
		TG.helpptr := 2;
		TG.helpline[1] := 547;
		TG.helpline[0] := 548;
		interror(TG.magset);
		geqworddefine(12680, TG.magset);
	END (* IF *);
	IF (TG.eqtb[12680-1].int <= 0) OR (TG.eqtb[12680-1].int > 32768) THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(549);
		TG.helpptr := 1;
		TG.helpline[0] := 550;
		interror(TG.eqtb[12680-1].int);
		geqworddefine(12680, 1000);
	END (* IF *);
	TG.magset := TG.eqtb[12680-1].int;
END preparemag;

PROCEDURE prunemovements(l : LONGINT);
(* LABEL : 30, 10 *)
VAR
	p : TG.halfword;
BEGIN
	Debug("IO.prunemovements");
	LOOP
		WHILE TG.downptr # 0 DO
			IF TG.mem[TG.downptr+2].int < l THEN
				EXIT	(* GOTO 30 *)
			END (* IF *);
			p := TG.downptr;
			TG.downptr := TG.mem[p].hh.rh;
			freenode(p, 3);
		END (* WHILE *);
		EXIT
	END; (* LOOP *)

(* 30 :  *)
	WHILE TG.rightptr # 0 DO
		IF TG.mem[TG.rightptr+2].int < l THEN
			RETURN	(* GOTO 10 *)
		END (* IF *);
		p := TG.rightptr;
		TG.rightptr := TG.mem[p].hh.rh;
		freenode(p, 3);
	END (* WHILE *);
(* 10 :  *)
END prunemovements;

PROCEDURE hlistout;
(* LABEL : 21, 13, 14, 15 *)
VAR
	baseline : TG.scaled;
	leftedge : TG.scaled;
	saveh, savev : TG.scaled;
	thisbox : TG.halfword;
	gorder : TG.glueord;
	gsign : LONGINT;
	p : TG.halfword;
	saveloc : LONGINT;
	leaderbox : TG.halfword;
	leaderwd : TG.scaled;
	lx : TG.scaled;
	outerdoingleaders : BOOLEAN;
	edge : TG.scaled;
	gluetemp : TG.glueratio;
	goto : SHORTINT;
BEGIN
	Debug("IO.hlistout");
	thisbox := TG.tempptr;
	gorder := TG.mem[thisbox+5].hh.b1;
	gsign := TG.mem[thisbox+5].hh.b0;
	p := TG.mem[thisbox+5].hh.rh;
	INC(TG.curs);
	IF TG.curs > 0 THEN
		TG.dvibuf[TG.dviptr] := 141;
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
	END (* IF *);
	IF TG.curs > TG.maxpush THEN
		TG.maxpush := TG.curs
	END (* IF *);
	saveloc := TG.dvioffset+TG.dviptr;
	baseline := TG.curv;
	leftedge := TG.curh;
	WHILE p # 0 DO
(* 21 :  *)
		LOOP
		goto := -1;  (* polpo: the characters below set no goto: an old 21 (a ligature, or what the stack held) made the loop go on with p = 0 *)
		IF (p >= TG.himemmin) THEN
			IF TG.curh # TG.dvih THEN
				Debug("hlistout: (calling movement #1)");
				DebugPrintValue("hlistout:  curh=", TG.curh);
				DebugPrintValue("hlistout:  dvih=", TG.dvih);
				movement(TG.curh-TG.dvih, 143);
				TG.dvih := TG.curh;
			END (* IF *);
			IF TG.curv # TG.dviv THEN
				Debug("hlistout: (calling movement #2)");
				DebugPrintValue("hlistout:  curv=", TG.curv);
				DebugPrintValue("hlistout:  dviv=", TG.dviv);
				movement(TG.curv-TG.dviv, 157);
				TG.dviv := TG.curv;
			END (* IF *);
			REPEAT
				TG.f := TG.mem[p].hh.b0;
				TG.c := TG.mem[p].hh.b1;
				IF TG.f # TG.dvif THEN
					IF ~TG.fontused[TG.f] THEN
						dvifontdef(TG.f);
						TG.fontused[TG.f] := TRUE;
					END (* IF *);
					IF TG.f <= 64 THEN
						TG.dvibuf[TG.dviptr] := TG.f+170;
						INC(TG.dviptr);
						IF TG.dviptr = TG.dvilimit THEN
							dviswap
						END (* IF *);
					ELSE
						TG.dvibuf[TG.dviptr] := 235;
						INC(TG.dviptr);
						IF TG.dviptr = TG.dvilimit THEN
							dviswap
						END (* IF *);
						TG.dvibuf[TG.dviptr] := TG.f-1;
						INC(TG.dviptr);
						IF TG.dviptr = TG.dvilimit THEN
							dviswap
						END (* IF *);
					END (* IF *);
					TG.dvif := TG.f;
				END (* IF *);
				IF TG.c >= 128 THEN
					TG.dvibuf[TG.dviptr] := 128;
					INC(TG.dviptr);
					IF TG.dviptr = TG.dvilimit THEN
						dviswap
					END (* IF *);
				END (* IF *);
				TG.dvibuf[TG.dviptr] := TG.c;
				INC(TG.dviptr);
				IF TG.dviptr = TG.dvilimit THEN
					dviswap
				END (* IF *);
				TG.curh := TG.curh+TG.fontinfo[TG.widthbase[TG.f]+TG.fontinfo[TG.charbase[TG.f]+TG.c].qqqq.b0].int;
				p := TG.mem[p].hh.rh;
			UNTIL ~(p >= TG.himemmin);
			TG.dvih := TG.curh;
		ELSE
			LOOP
			CASE TG.mem[p].hh.b0 OF
					0, 1 : 	IF TG.mem[p+5].hh.rh = 0 THEN
									TG.curh := TG.curh+TG.mem[p+1].int
								ELSE
									saveh := TG.dvih;
									savev := TG.dviv;
									TG.curv := baseline+TG.mem[p+4].int;
									TG.tempptr := p;
									DebugPrintValue("hlistout:  tempptr(1)=", TG.tempptr);
									edge := TG.curh;
									IF TG.mem[p].hh.b0 = 1 THEN
										vlistout
									ELSE
										hlistout
									END (* IF *);
									TG.dvih := saveh;
									TG.dviv := savev;
									TG.curh := edge+TG.mem[p+1].int;
									TG.curv := baseline;
								END (* IF *)
				| 2 : 	TG.ruleht := TG.mem[p+3].int;
							TG.ruledp := TG.mem[p+2].int;
							TG.rulewd := TG.mem[p+1].int;
							goto := 14;	EXIT	(* GOTO 14 *)
				| 8 : 	outwhat(p)
				| 10 : 	TG.g := TG.mem[p+1].hh.lh;
								TG.rulewd := TG.mem[TG.g+1].int;
								IF gsign # 0 THEN
									IF gsign = 1 THEN
										IF TG.mem[TG.g].hh.b0 = gorder THEN
											gluetemp := TG.mem[thisbox+6].gr*TG.mem[TG.g+2].int;
											IF gluetemp > 1000000000.0 THEN
												gluetemp := 1000000000.0
											ELSE
												IF gluetemp < -1000000000.0 THEN
													gluetemp := -1000000000.0
												END (* IF *)
											END (* IF *);
											TG.rulewd := TG.rulewd+round(gluetemp);
										END (* IF *);
									ELSE
										IF TG.mem[TG.g].hh.b1 = gorder THEN
											gluetemp := TG.mem[thisbox+6].gr*TG.mem[TG.g+3].int;
											IF gluetemp > 1000000000.0 THEN
												gluetemp := 1000000000.0
											ELSE
												IF gluetemp < -1000000000.0 THEN
													gluetemp := -1000000000.0
												END (* IF *)
											END (* IF *);
											TG.rulewd := TG.rulewd-round(gluetemp);
										END (* IF *)
									END (* IF *);
								END (* IF *);
								IF TG.mem[p].hh.b1 >= 100 THEN
									leaderbox := TG.mem[p+1].hh.rh;
									IF TG.mem[leaderbox].hh.b0 = 2 THEN
										TG.ruleht := TG.mem[leaderbox+3].int;
										TG.ruledp := TG.mem[leaderbox+2].int;
										goto := 14;	EXIT	(* GOTO 14 *)
									END (* IF *);
									leaderwd := TG.mem[leaderbox+1].int;
									IF (leaderwd > 0) & (TG.rulewd > 0) THEN
										TG.rulewd := TG.rulewd+10;
										edge := TG.curh+TG.rulewd;
										lx := 0;
										IF TG.mem[p].hh.b1 = 100 THEN
											saveh := TG.curh;
											TG.curh := leftedge+leaderwd*((TG.curh-leftedge) DIV leaderwd);
											IF TG.curh < saveh THEN
												TG.curh := TG.curh+leaderwd
											END (* IF *);
										ELSE
											TG.lq := TG.rulewd DIV leaderwd;
											TG.lr := TG.rulewd MOD leaderwd;
											IF TG.mem[p].hh.b1 = 101 THEN
												TG.curh := TG.curh+(TG.lr DIV 2)
											ELSE
												lx := (2*TG.lr+TG.lq+1) DIV (2*TG.lq+2);
												TG.curh := TG.curh+((TG.lr-(TG.lq-1)*lx) DIV 2);
											END (* IF *);
										END (* IF *);
										WHILE TG.curh+leaderwd <= edge DO
											TG.curv := baseline+TG.mem[leaderbox+4].int;
											IF TG.curv # TG.dviv THEN
												Debug("hlistout:  (calling movement #3)");
												DebugPrintValue("hlistout:  curv=", TG.curv);
												DebugPrintValue("hlistout:  dviv=", TG.dviv);
												movement(TG.curv-TG.dviv, 157);
												TG.dviv := TG.curv;
											END (* IF *);
											savev := TG.dviv;
											IF TG.curh # TG.dvih THEN
												Debug("hlistout:  (calling movement #4)");
												DebugPrintValue("hlistout:  curh=", TG.curh);
												DebugPrintValue("hlistout:  dvih=", TG.dvih);
												movement(TG.curh-TG.dvih, 143);
												TG.dvih := TG.curh;
											END (* IF *);
											saveh := TG.dvih;
											TG.tempptr := leaderbox;
											DebugPrintValue("hlistout:  tempptr(2)=", TG.tempptr);
											outerdoingleaders := TG.doingleaders;
											TG.doingleaders := TRUE;
											IF TG.mem[leaderbox].hh.b0 = 1 THEN
												vlistout
											ELSE
												hlistout
											END (* IF *);
											TG.doingleaders := outerdoingleaders;
											TG.dviv := savev;
											TG.dvih := saveh;
											TG.curv := baseline;
											TG.curh := saveh+leaderwd+lx;
										END (* WHILE *);
										TG.curh := edge-10;
										goto := 15;	EXIT	(* GOTO 15 *)
									END (* IF *);
								END (* IF *);
								goto := 13;	EXIT	(* GOTO 13 *)
				| 11, 9 : 	TG.curh := TG.curh+TG.mem[p+1].int
				| 6 : 	TG.mem[TG.memtop-12] := TG.mem[p+1];
							TG.mem[TG.memtop-12].hh.rh := TG.mem[p].hh.rh;
							p := TG.memtop-12;
							goto := 21;	EXIT	(* GOTO 21 *)
			ELSE
			END (* CASE *);
			goto := 15;	EXIT	(* GOTO 15 *)
			END; (* LOOP *)

(* 14 :  *)
			IF goto = 14 THEN
				IF (TG.ruleht = -1073741824) THEN
					TG.ruleht := TG.mem[thisbox+3].int
				END (* IF *);
				IF (TG.ruledp = -1073741824) THEN
					TG.ruledp := TG.mem[thisbox+2].int
				END (* IF *);
				TG.ruleht := TG.ruleht+TG.ruledp;
				IF (TG.ruleht > 0) & (TG.rulewd > 0) THEN
					IF TG.curh # TG.dvih THEN
						Debug("hlistout:  (calling movement #5)");
						DebugPrintValue("hlistout:  curh=", TG.curh);
						DebugPrintValue("hlistout:  dvih=", TG.dvih);
						movement(TG.curh-TG.dvih, 143);
						TG.dvih := TG.curh;
					END (* IF *);
					TG.curv := baseline+TG.ruledp;
					IF TG.curv # TG.dviv THEN
						Debug("hlistout:  (calling movement #6)");
						DebugPrintValue("hlistout:  curv=", TG.curv);
						DebugPrintValue("hlistout:  dviv=", TG.dviv);
						movement(TG.curv-TG.dviv, 157);
						TG.dviv := TG.curv;
					END (* IF *);
					TG.dvibuf[TG.dviptr] := 132;
					INC(TG.dviptr);
					IF TG.dviptr = TG.dvilimit THEN
						dviswap
					END (* IF *);
					dvifour(TG.ruleht);
					dvifour(TG.rulewd);
					TG.curv := baseline;
					TG.dvih := TG.dvih+TG.rulewd;
				END (* IF *);
				goto := 13
			END; (* IF *)

(* 13 :  *)
			IF goto = 13 THEN
				TG.curh := TG.curh+TG.rulewd;
				goto := 15
			END; (* IF *)
(* 15 :  *)
			IF goto = 15 THEN
				p := TG.mem[p].hh.rh
			END; (* IF *)
		END (* IF *);
		IF goto # 21 THEN
			EXIT
		END (* IF *)
		END (* LOOP *)
	END (* WHILE *);
	prunemovements(saveloc);
	IF TG.curs > 0 THEN
		dvipop(saveloc)
	END (* IF *);
	DEC(TG.curs);
END hlistout;

PROCEDURE vlistout;
(* LABEL : 13, 14, 15 *)
VAR
	leftedge : TG.scaled;
	topedge : TG.scaled;
	saveh, savev : TG.scaled;
	thisbox : TG.halfword;
	gorder : TG.glueord;
	gsign : LONGINT;
	p : TG.halfword;
	saveloc : LONGINT;
	leaderbox : TG.halfword;
	leaderht : TG.scaled;
	lx : TG.scaled;
	outerdoingleaders : BOOLEAN;
	edge : TG.scaled;
	gluetemp : TG.glueratio;
	goto : SHORTINT;
BEGIN
	Debug("IO.vlistout");
	thisbox := TG.tempptr;
	gorder := TG.mem[thisbox+5].hh.b1;
	gsign := TG.mem[thisbox+5].hh.b0;
	p := TG.mem[thisbox+5].hh.rh;
	INC(TG.curs);
	IF TG.curs > 0 THEN
		TG.dvibuf[TG.dviptr] := 141;
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
	END (* IF *);
	IF TG.curs > TG.maxpush THEN
		TG.maxpush := TG.curs
	END (* IF *);
	saveloc := TG.dvioffset+TG.dviptr;
	leftedge := TG.curh;
	TG.curv := TG.curv-TG.mem[thisbox+3].int;
	topedge := TG.curv;
	WHILE p # 0 DO
		IF (p >= TG.himemmin) THEN
			confusion(822);	goto := 15
		ELSE
			LOOP
			CASE TG.mem[p].hh.b0 OF
				0, 1 : 				IF TG.mem[p+5].hh.rh = 0 THEN
					TG.curv := TG.curv+TG.mem[p+3].int+TG.mem[p+2].int
				ELSE
					TG.curv := TG.curv+TG.mem[p+3].int;
					IF TG.curv # TG.dviv THEN
						movement(TG.curv-TG.dviv, 157);
						TG.dviv := TG.curv;
					END (* IF *);
					saveh := TG.dvih;
					savev := TG.dviv;
					TG.curh := leftedge+TG.mem[p+4].int;
					TG.tempptr := p;
					DebugPrintValue("vlistout:  tempptr(1)=", TG.tempptr);
					IF TG.mem[p].hh.b0 = 1 THEN
						vlistout
					ELSE
						hlistout
					END (* IF *);
					TG.dvih := saveh;
					TG.dviv := savev;
					TG.curv := savev+TG.mem[p+2].int;
					TG.curh := leftedge;
				END (* IF *)
				| 2 : 	TG.ruleht := TG.mem[p+3].int;
							TG.ruledp := TG.mem[p+2].int;
							TG.rulewd := TG.mem[p+1].int;
							goto := 14;	EXIT	(* GOTO 14 *)
				| 8 : 	outwhat(p)
				| 10 : 	TG.g := TG.mem[p+1].hh.lh;
				TG.ruleht := TG.mem[TG.g+1].int;
				IF gsign # 0 THEN
					IF gsign = 1 THEN
						IF TG.mem[TG.g].hh.b0 = gorder THEN
							gluetemp := TG.mem[thisbox+6].gr*TG.mem[TG.g+2].int;
							IF gluetemp > 1000000000.0 THEN
								gluetemp := 1000000000.0
							ELSE
								IF gluetemp < -1000000000.0 THEN
									gluetemp := -1000000000.0
								END (* IF *)
							END (* IF *);
							TG.ruleht := TG.ruleht+round(gluetemp);
						END (* IF *);
					ELSE
						IF TG.mem[TG.g].hh.b1 = gorder THEN
							gluetemp := TG.mem[thisbox+6].gr*TG.mem[TG.g+3].int;
							IF gluetemp > 1000000000.0 THEN
								gluetemp := 1000000000.0
							ELSE
								IF gluetemp < -1000000000.0 THEN
									gluetemp := -1000000000.0
								END (* IF *)
							END (* IF *);
							TG.ruleht := TG.ruleht-round(gluetemp);
						END (* IF *)
					END (* IF *);
				END (* IF *);
				IF TG.mem[p].hh.b1 >= 100 THEN
					leaderbox := TG.mem[p+1].hh.rh;
					IF TG.mem[leaderbox].hh.b0 = 2 THEN
						TG.rulewd := TG.mem[leaderbox+1].int;
						TG.ruledp := 0;
						goto := 14;	EXIT	(* GOTO 14 *)
					END (* IF *);
					leaderht := TG.mem[leaderbox+3].int+TG.mem[leaderbox+2].int;
					IF (leaderht > 0) & (TG.ruleht > 0) THEN
						TG.ruleht := TG.ruleht+10;
						edge := TG.curv+TG.ruleht;
						lx := 0;
						IF TG.mem[p].hh.b1 = 100 THEN
							savev := TG.curv;
							TG.curv := topedge+leaderht*((TG.curv-topedge) DIV leaderht);
							IF TG.curv < savev THEN
								TG.curv := TG.curv+leaderht
							END (* IF *);
						ELSE
							TG.lq := TG.ruleht DIV leaderht;
							TG.lr := TG.ruleht MOD leaderht;
							IF TG.mem[p].hh.b1 = 101 THEN
								TG.curv := TG.curv+(TG.lr DIV 2)
							ELSE
								lx := (2*TG.lr+TG.lq+1) DIV (2*TG.lq+2);
								TG.curv := TG.curv+((TG.lr-(TG.lq-1)*lx) DIV 2);
							END (* IF *);
						END (* IF *);
						WHILE TG.curv+leaderht <= edge DO
							TG.curh := leftedge+TG.mem[leaderbox+4].int;
							IF TG.curh # TG.dvih THEN
								movement(TG.curh-TG.dvih, 143);
								TG.dvih := TG.curh;
							END (* IF *);
							saveh := TG.dvih;
							TG.curv := TG.curv+TG.mem[leaderbox+3].int;
							IF TG.curv # TG.dviv THEN
								movement(TG.curv-TG.dviv, 157);
								TG.dviv := TG.curv;
							END (* IF *);
							savev := TG.dviv;
							TG.tempptr := leaderbox;
							DebugPrintValue("vlistout:  tempptr(2)=", TG.tempptr);
							outerdoingleaders := TG.doingleaders;
							TG.doingleaders := TRUE;
							IF TG.mem[leaderbox].hh.b0 = 1 THEN
								vlistout
							ELSE
								hlistout
							END (* IF *);
							TG.doingleaders := outerdoingleaders;
							TG.dviv := savev;
							TG.dvih := saveh;
							TG.curh := leftedge;
							TG.curv := savev-TG.mem[leaderbox+3].int+leaderht+lx;
						END (* WHILE *);
						TG.curv := edge-10;
						goto := 15;	EXIT	(* GOTO 15 *)
					END (* IF *);
				END (* IF *);
				goto := 13;	EXIT	(* GOTO 13 *)
				| 11 : 	TG.curv := TG.curv+TG.mem[p+1].int
			ELSE
			END (* CASE *);
			goto := 15;	EXIT	(* GOTO 15 *)
			END; (* LOOP *)

(* 14 :  *)
			IF goto = 14 THEN
				IF (TG.rulewd = -1073741824) THEN
					TG.rulewd := TG.mem[thisbox+1].int
				END (* IF *);
				TG.ruleht := TG.ruleht+TG.ruledp;
				TG.curv := TG.curv+TG.ruleht;
				IF (TG.ruleht > 0) & (TG.rulewd > 0) THEN
					IF TG.curh # TG.dvih THEN
						movement(TG.curh-TG.dvih, 143);
						TG.dvih := TG.curh;
					END (* IF *);
					IF TG.curv # TG.dviv THEN
						movement(TG.curv-TG.dviv, 157);
						TG.dviv := TG.curv;
					END (* IF *);
					TG.dvibuf[TG.dviptr] := 137;
					INC(TG.dviptr);
					IF TG.dviptr = TG.dvilimit THEN
						dviswap
					END (* IF *);
					dvifour(TG.ruleht);
					dvifour(TG.rulewd);
				END (* IF *);
				goto := 15	(* GOTO 15 *)
			END; (* IF *)

(* 13 :  *)
			IF goto = 13 THEN
				TG.curv := TG.curv+TG.ruleht;
				goto := 15
			END (* IF *)
		END (* IF *);

(* 15 :  *)
		IF goto = 15 THEN
			p := TG.mem[p].hh.rh
		END (* IF *)
	END (* WHILE *);
	prunemovements(saveloc);
	IF TG.curs > 0 THEN
		dvipop(saveloc)
	END (* IF *);
	DEC(TG.curs);
END vlistout;

PROCEDURE shipout*(p : TG.halfword);
(* LABEL : 30 *)
VAR
	pageloc : LONGINT;
	j, k : LONGINT;
	s : TG.poolpointer;
	oldsetting : LONGINT;
BEGIN
	Debug("IO.shipout");
LOOP
	IF TG.eqtb[12697-1].int > 0 THEN
		printnl(335);
		println;
		print(823);
	END (* IF *);
	IF TG.termoffset > TG.maxprintline-9 THEN
		println
	ELSE
		IF (TG.termoffset > 0) OR (TG.fileoffset > 0) THEN
			printchar(32)
		END (* IF *)
	END (* IF *);
	printchar(91);
	j := 9;
	WHILE (TG.eqtb[12718+j-1].int = 0) & (j > 0) DO
		DEC(j)
	END (* WHILE *);
	FOR k := 0 TO j DO
		printint(TG.eqtb[12718+k-1].int);
		IF k < j THEN
			printchar(46)
		END (* IF *);
	END (* FOR *);
	IF TG.eqtb[12697-1].int > 0 THEN
		printchar(93);
		begindiagnostic;
		showbox(p);
		enddiagnostic(TRUE);
	END (* IF *);
	IF (TG.mem[p+3].int > 1073741823) OR (TG.mem[p+2].int > 1073741823) OR (TG.mem[p+3].int+TG.mem[p+2].int+TG.eqtb[13249-1].int > 1073741823) OR (TG.mem[p+1].int+TG.eqtb[13248-1].int > 1073741823) THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(827);
		TG.helpptr := 2;
		TG.helpline[1] := 828;
		TG.helpline[0] := 829;
		error;
		IF TG.eqtb[12697-1].int <= 0 THEN
			begindiagnostic;
			printnl(830);
			showbox(p);
			enddiagnostic(TRUE);
		END (* IF *);
		EXIT	(* GOTO 30 *)
	END (* IF *);
	IF TG.mem[p+3].int+TG.mem[p+2].int+TG.eqtb[13249-1].int > TG.maxv THEN
		TG.maxv := TG.mem[p+3].int+TG.mem[p+2].int+TG.eqtb[13249-1].int
	END (* IF *);
	IF TG.mem[p+1].int+TG.eqtb[13248-1].int > TG.maxh THEN
		TG.maxh := TG.mem[p+1].int+TG.eqtb[13248-1].int
	END (* IF *);
	TG.dvih := 0;
	TG.dviv := 0;
	TG.curh := TG.eqtb[13248-1].int;
	TG.dvif := 0;
	IF TG.outputfilename = 0 THEN
		IF TG.jobname = 0 THEN
			openlogfile
		END (* IF *);
		packjobname(788);
		WHILE ~bopenout(TG.dvifile, TG.dvifilerider) DO
			promptfilename(789, 788)
		END (* WHILE *);
		TG.outputfilename := bmakenamestring(TG.dvifile);
	END (* IF *);
	IF TG.totalpages = 0 THEN
		TG.dvibuf[TG.dviptr] := 247;
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		TG.dvibuf[TG.dviptr] := 2;
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		dvifour(25400000);
		dvifour(473628672);
		preparemag;
		dvifour(TG.eqtb[12680-1].int);
		oldsetting := TG.selector;
		TG.selector := 21;
		print(821);
		printint(TG.eqtb[12686-1].int);
		printchar(46);
		printtwo(TG.eqtb[12685-1].int);
		printchar(46);
		printtwo(TG.eqtb[12684-1].int);
		printchar(58);
		printtwo(TG.eqtb[12683-1].int DIV 60);
		printtwo(TG.eqtb[12683-1].int MOD 60);
		TG.selector := oldsetting;
		TG.dvibuf[TG.dviptr] := (TG.poolptr-TG.strstart[TG.strptr]);
		INC(TG.dviptr);
		IF TG.dviptr = TG.dvilimit THEN
			dviswap
		END (* IF *);
		FOR s := TG.strstart[TG.strptr] TO TG.poolptr-1 DO
			TG.dvibuf[TG.dviptr] := TG.strpool[s];
			INC(TG.dviptr);
			IF TG.dviptr = TG.dvilimit THEN
				dviswap
			END (* IF *);
		END (* FOR *);
		TG.poolptr := TG.strstart[TG.strptr];
	END (* IF *);
	pageloc := TG.dvioffset+TG.dviptr;
	TG.dvibuf[TG.dviptr] := 139;
	INC(TG.dviptr);
	IF TG.dviptr = TG.dvilimit THEN
		dviswap
	END (* IF *);
	FOR k := 0 TO 9 DO
		dvifour(TG.eqtb[12718+k-1].int)
	END (* FOR *);
	dvifour(TG.lastbop);
	TG.lastbop := pageloc;
	TG.curv := TG.mem[p+3].int+TG.eqtb[13249-1].int;
	TG.tempptr := p;
	DebugPrintValue("shipout:  tempptr=", TG.tempptr);
	IF TG.mem[p].hh.b0 = 1 THEN
		vlistout
	ELSE
		hlistout
	END (* IF *);
	TG.dvibuf[TG.dviptr] := 140;
	INC(TG.dviptr);
	IF TG.dviptr = TG.dvilimit THEN
		dviswap
	END (* IF *);
	INC(TG.totalpages);
	TG.curs := -1;
	EXIT
END; (* LOOP *)

(* 30 :  *)
	IF TG.eqtb[12697-1].int <= 0 THEN
		printchar(93)
	END (* IF *);
	TG.deadcycles := 0;
	flushnodelist(p);
END shipout;

PROCEDURE insertrelax;
BEGIN
	Debug("IO.insertrelax");
	TG.curtok := 4095+TG.curcs;
	backinput;
	TG.curtok := 14116;
	backinput;
	TG.curinput.indexfield := 4;
END insertrelax;

PROCEDURE convtoks;
VAR
	oldsetting : LONGINT;
	c : LONGINT;
	savescannerstatus : TG.smallnumber;
	b : TG.poolpointer;
BEGIN
	Debug("IO.convtoks");
	c := TG.curchr;
	CASE c OF
		0, 1 : 		scanint
		| 		2, 3 : 		savescannerstatus := TG.scannerstatus;
		TG.scannerstatus := 0;
		gettoken;
		TG.scannerstatus := savescannerstatus;
		| 		4 : 		scanfontident
		| 		5 : 		IF TG.jobname = 0 THEN
			openlogfile
		END (* IF *)
	END (* CASE *);
	oldsetting := TG.selector;
	TG.selector := 21;
	b := TG.poolptr;
	CASE c OF
		0 : 		printint(TG.curval)
		| 		1 : 		printromanint(TG.curval)
		| 		2 : 		IF TG.curcs # 0 THEN
			sprintcs(TG.curcs)
		ELSE
			printchar(TG.curchr)
		END (* IF *)
		| 		3 : 		printmeaning
		| 		4 : 		print(TG.fontname[TG.curval]);
		IF TG.fontsize[TG.curval] # TG.fontdsize[TG.curval] THEN
			print(738);
			printscaled(TG.fontsize[TG.curval]);
			print(394);
		END (* IF *);
		| 		5 : 		print(TG.jobname)
	END (* CASE *);
	TG.selector := oldsetting;
	TG.mem[TG.memtop-12].hh.rh := strtoks(b);
	begintokenlist(TG.mem[TG.memtop-3].hh.rh, 4);
END convtoks;

PROCEDURE insthetoks;
BEGIN
	Debug("IO.insthetoks");
	TG.mem[TG.memtop-12].hh.rh := thetoks();
	begintokenlist(TG.mem[TG.memtop-3].hh.rh, 4);
END insthetoks;

PROCEDURE macrocall;
(* LABEL : 10, 22, 30, 31, 40 *)
VAR
	r : TG.halfword;
	p : TG.halfword;
	q : TG.halfword;
	s : TG.halfword;
	t : TG.halfword;
	u, v : TG.halfword;
	rbraceptr : TG.halfword;
	n : TG.smallnumber;
	unbalance : TG.halfword;
	m : TG.halfword;
	refcount : TG.halfword;
	savescannerstatus : TG.smallnumber;
	savewarningindex : TG.halfword;
	matchchr : TG.ASCIIcode;
	goto : SHORTINT;
BEGIN
	Debug("IO.macrocall;");
	savescannerstatus := TG.scannerstatus;
	savewarningindex := TG.warningindex;
	TG.warningindex := TG.curcs;
	refcount := TG.curchr;
	r := TG.mem[refcount].hh.rh;
	n := 0;
	IF TG.eqtb[12693-1].int > 0 THEN
		begindiagnostic;
		println;
		printcs(TG.warningindex);
		tokenshow(refcount);
		enddiagnostic(FALSE);
	END (* IF *);
	IF TG.mem[r].hh.lh # 3584 THEN
		TG.scannerstatus := 3;
		unbalance := 0;
		TG.longstate := TG.eqtb[TG.curcs-1].hh.b0;
		IF TG.longstate >= 113 THEN
			TG.longstate := TG.longstate-2
		END (* IF *);
		REPEAT
			TG.mem[TG.memtop-3].hh.rh := 0;
			IF (TG.mem[r].hh.lh > 3583) OR (TG.mem[r].hh.lh < 3328) THEN
				s := 0
			ELSE
				matchchr := TG.mem[r].hh.lh-3328;
				s := TG.mem[r].hh.rh;
				r := s;
				p := TG.memtop-3;
				m := 0;
			END (* IF *);
(* 22 :  *)
			LOOP
			LOOP
			gettoken;
			IF TG.curtok = TG.mem[r].hh.lh THEN
				r := TG.mem[r].hh.rh;
				IF (TG.mem[r].hh.lh >= 3328) & (TG.mem[r].hh.lh <= 3584) THEN
					IF TG.curtok < 512 THEN
						DEC(TG.alignstate)
					END (* IF *);
					goto := 40;	EXIT	(* GOTO 40 *)
				ELSE
					goto := 22;	EXIT	(* GOTO 22 *)
				END (* IF *);
			END (* IF *);
			IF s # r THEN
				IF s = 0 THEN
					IF TG.interaction = 3 THEN
					END (* IF *);
					printnl(262);
					print(647);
					sprintcs(TG.warningindex);
					print(648);
					TG.helpptr := 4;
					TG.helpline[3] := 649;
					TG.helpline[2] := 650;
					TG.helpline[1] := 651;
					TG.helpline[0] := 652;
					error;
					(* GOTO 10 *)
					TG.scannerstatus := savescannerstatus;
					TG.warningindex := savewarningindex;
					RETURN
				ELSE
					t := s;
					REPEAT
						q := getavail();
						TG.mem[p].hh.rh := q;
						TG.mem[q].hh.lh := TG.mem[t].hh.lh;
						p := q;
						INC(m);
						u := TG.mem[t].hh.rh;
						v := s;
						LOOP
							WHILE TRUE DO
								IF u = r THEN
									IF TG.curtok # TG.mem[v].hh.lh THEN
										goto := 30;	EXIT	(* GOTO 30 *)
									ELSE
										r := TG.mem[v].hh.rh;
										goto := 22;	EXIT	(* GOTO 22 *)
									END (* IF *)
								END (* IF *);
								IF TG.mem[u].hh.lh # TG.mem[v].hh.lh THEN
									goto := 30;	EXIT	(* GOTO 30 *)
								END (* IF *);
								u := TG.mem[u].hh.rh;
								v := TG.mem[v].hh.rh;
							END (* WHILE *)
						END; (* LOOP *)
						IF goto = 22 THEN
							EXIT
						END; (* IF *)
(* 30 :  *)
						t := TG.mem[t].hh.rh;
					UNTIL t = r;
					r := s;
				END (* IF *)
			END (* IF *);
			IF TG.curtok = TG.partoken THEN
				IF TG.longstate # 112 THEN
					IF TG.longstate = 111 THEN
						runaway;
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(642);
						sprintcs(TG.warningindex);
						print(643);
						TG.helpptr := 3;
						TG.helpline[2] := 644;
						TG.helpline[1] := 645;
						TG.helpline[0] := 646;
						backerror;
					END (* IF *);
					TG.pstack[n] := TG.mem[TG.memtop-3].hh.rh;
					TG.alignstate := TG.alignstate-unbalance;
					FOR m := 0 TO n DO
						flushlist(TG.pstack[m])
					END (* FOR *);
					(* GOTO 10 *)
					TG.scannerstatus := savescannerstatus;
					TG.warningindex := savewarningindex;
					RETURN
				END (* IF *)
			END (* IF *);
			IF TG.curtok < 768 THEN
				IF TG.curtok < 512 THEN
					unbalance := 1;
					LOOP
					WHILE TRUE DO
						q := TG.avail;
						IF q = 0 THEN
							q := getavail()
						ELSE
							TG.avail := TG.mem[q].hh.rh;
							TG.mem[q].hh.rh := 0;
						END (* IF *);
						TG.mem[p].hh.rh := q;
						TG.mem[q].hh.lh := TG.curtok;
						p := q;
						gettoken;
						IF TG.curtok = TG.partoken THEN
							IF TG.longstate # 112 THEN
								IF TG.longstate = 111 THEN
									runaway;
									IF TG.interaction = 3 THEN
									END (* IF *);
									printnl(262);
									print(642);
									sprintcs(TG.warningindex);
									print(643);
									TG.helpptr := 3;
									TG.helpline[2] := 644;
									TG.helpline[1] := 645;
									TG.helpline[0] := 646;
									backerror;
								END (* IF *);
								TG.pstack[n] := TG.mem[TG.memtop-3].hh.rh;
								TG.alignstate := TG.alignstate-unbalance;
								FOR m := 0 TO n DO
									flushlist(TG.pstack[m])
								END (* FOR *);
								(* GOTO 10 *)
								TG.scannerstatus := savescannerstatus;
								TG.warningindex := savewarningindex;
								RETURN
							END (* IF *)
						END (* IF *);
						IF TG.curtok < 768 THEN
							IF TG.curtok < 512 THEN
								INC(unbalance)
							ELSE
								DEC(unbalance);
								IF unbalance = 0 THEN
									EXIT	(* GOTO 31 *)
								END (* IF *);
							END (* IF *)
						END (* IF *);
					END (* WHILE *)
					END; (* LOOP *)
(* 31 :  *)
					rbraceptr := p;
					q := getavail();
					TG.mem[p].hh.rh := q;
					TG.mem[q].hh.lh := TG.curtok;
					p := q;
				ELSE
					backinput;
					IF TG.interaction = 3 THEN
					END (* IF *);
					printnl(262);
					print(634);
					sprintcs(TG.warningindex);
					print(635);
					TG.helpptr := 6;
					TG.helpline[5] := 636;
					TG.helpline[4] := 637;
					TG.helpline[3] := 638;
					TG.helpline[2] := 639;
					TG.helpline[1] := 640;
					TG.helpline[0] := 641;
					INC(TG.alignstate);
					TG.longstate := 111;
					TG.curtok := TG.partoken;
					inserror;
				END (* IF *)
			ELSE
				IF TG.curtok = 2592 THEN
					IF TG.mem[r].hh.lh <= 3584 THEN
						IF TG.mem[r].hh.lh >= 3328 THEN
							goto := 22;	EXIT	(* GOTO 22 *)
						END (* IF *)
					END (* IF *)
				END (* IF *);
				q := getavail();
				TG.mem[p].hh.rh := q;
				TG.mem[q].hh.lh := TG.curtok;
				p := q;
			END (* IF *);
			INC(m);
			IF TG.mem[r].hh.lh > 3584 THEN
				goto := 22;	EXIT	(* GOTO 22 *)
			END (* IF *);
			IF TG.mem[r].hh.lh < 3328 THEN
				goto := 22;	EXIT	(* GOTO 22 *)
			END (* IF *);
			goto := 40;	EXIT
			END; (* LOOP *)
			IF goto # 22 THEN
				EXIT
			END (* IF *)
			END; (* LOOP *)

(* 40 :  *)
			IF s # 0 THEN
				IF (m = 1) & (TG.mem[p].hh.lh < 768) & (p # TG.memtop-3) THEN
					TG.mem[rbraceptr].hh.rh := 0;
					TG.mem[p].hh.rh := TG.avail;
					TG.avail := p;
					p := TG.mem[TG.memtop-3].hh.rh;
					TG.pstack[n] := TG.mem[p].hh.rh;
					TG.mem[p].hh.rh := TG.avail;
					TG.avail := p;
				ELSE
					TG.pstack[n] := TG.mem[TG.memtop-3].hh.rh
				END (* IF *);
				INC(n);
				IF TG.eqtb[12693-1].int > 0 THEN
					begindiagnostic;
					printnl(matchchr);
					printint(n);
					print(653);
					showtokenlist(TG.pstack[n-1], 0, 1000);
					enddiagnostic(FALSE);
				END (* IF *);
			END (* IF *);
		UNTIL TG.mem[r].hh.lh = 3584;
	END (* IF *);
	WHILE (TG.curinput.statefield = 0) & (TG.curinput.locfield = 0) DO
		endtokenlist
	END (* WHILE *);
	begintokenlist(refcount, 5);
	TG.curinput.namefield := TG.warningindex;
	TG.curinput.locfield := TG.mem[r].hh.rh;
	IF n > 0 THEN
		IF TG.paramptr+n > TG.maxparamstack THEN
			TG.maxparamstack := TG.paramptr+n;
			IF TG.maxparamstack > TG.paramsize THEN
				overflow(633, TG.paramsize)
			END (* IF *);
		END (* IF *);
		FOR m := 0 TO n-1 DO
			TG.paramstack[TG.paramptr+m] := TG.pstack[m]
		END (* FOR *);
		TG.paramptr := TG.paramptr+n;
	END (* IF *);
(* 10 :  *)
	TG.scannerstatus := savescannerstatus;
	TG.warningindex := savewarningindex;
END macrocall;

PROCEDURE expand*;
VAR
	t : TG.halfword;
	p, q, r : TG.halfword;
	j : LONGINT;
	cvbackup : LONGINT;
	cvlbackup, radixbackup, cobackup : TG.smallnumber;
	backupbackup : TG.halfword;
	savescannerstatus : TG.smallnumber;
BEGIN
	Debug("IO.expand");
	cvbackup := TG.curval;
	cvlbackup := TG.curvallevel;
	radixbackup := TG.radix;
	cobackup := TG.curorder;
	backupbackup := TG.mem[TG.memtop-13].hh.rh;
	IF TG.curcmd < 111 THEN
		IF TG.eqtb[12699-1].int > 1 THEN
			showcurcmdchr
		END (* IF *);
		CASE TG.curcmd OF
			110 : 			IF TG.curmark[TG.curchr] # 0 THEN
				begintokenlist(TG.curmark[TG.curchr], 14)
			END (* IF *);
			| 			102 : 			gettoken;
			t := TG.curtok;
			gettoken;
			IF TG.curcmd > 100 THEN
				expand
			ELSE
				backinput
			END (* IF *);
			TG.curtok := t;
			backinput;
			| 			103 : 			savescannerstatus := TG.scannerstatus;
			TG.scannerstatus := 0;
			gettoken;
			TG.scannerstatus := savescannerstatus;
			t := TG.curtok;
			backinput;
			IF t >= 4095 THEN
				p := getavail();
				TG.mem[p].hh.lh := 14118;
				TG.mem[p].hh.rh := TG.curinput.locfield;
				TG.curinput.startfield := p;
				TG.curinput.locfield := p;
			END (* IF *);
			| 			107 : 			r := getavail();
			p := r;
			REPEAT
				getxtoken;
				IF TG.curcs = 0 THEN
					q := getavail();
					TG.mem[p].hh.rh := q;
					TG.mem[q].hh.lh := TG.curtok;
					p := q;
				END (* IF *);
			UNTIL TG.curcs # 0;
			IF TG.curcmd # 67 THEN
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(622);
				printesc(502);
				print(623);
				TG.helpptr := 2;
				TG.helpline[1] := 624;
				TG.helpline[0] := 625;
				backerror;
			END (* IF *);
			j := TG.first;
			p := TG.mem[r].hh.rh;
			WHILE p # 0 DO
				IF j >= TG.maxbufstack THEN
					TG.maxbufstack := j+1;
					IF TG.maxbufstack = TG.bufsize THEN
						overflow(256, TG.bufsize)
					END (* IF *);
				END (* IF *);
				TG.buffer[j] := TG.mem[p].hh.lh MOD 256;
				INC(j);
				p := TG.mem[p].hh.rh;
			END (* WHILE *);
			IF j > TG.first+1 THEN
				TG.nonewcontrolsequence := FALSE;
				TG.curcs := idlookup(TG.first, j-TG.first);
				TG.nonewcontrolsequence := TRUE;
			ELSE
				IF j = TG.first THEN
					TG.curcs := 513
				ELSE
					TG.curcs := 257+TG.buffer[TG.first]
				END (* IF *)
			END (* IF *);
			flushlist(r);
			IF TG.eqtb[TG.curcs-1].hh.b0 = 101 THEN
				eqdefine(TG.curcs, 0, 256);
			END (* IF *);
			TG.curtok := TG.curcs+4095;
			backinput;
			| 			108 : 			convtoks
			| 			109 : 			insthetoks
			| 			105 : 			conditional
			| 			106 : 			IF TG.curchr > TG.iflimit THEN
				IF TG.iflimit = 1 THEN
					insertrelax
				ELSE
					IF TG.interaction = 3 THEN

					END (* IF *);
					printnl(262);
					print(773);
					printcmdchr(106, TG.curchr);
					TG.helpptr := 1;
					TG.helpline[0] := 774;
					error;
				END (* IF *)
			ELSE
				WHILE TG.curchr # 2 DO
					passtext
				END (* WHILE *);
				p := TG.condptr;
				TG.ifline := TG.mem[p+1].int;
				TG.curif := TG.mem[p].hh.b1;
				TG.iflimit := TG.mem[p].hh.b0;
				TG.condptr := TG.mem[p].hh.rh;
				freenode(p, 2);
			END (* IF *)
			| 			104 : 			IF TG.curchr > 0 THEN
				TG.forceeof := TRUE
			ELSE
				IF TG.nameinprogress THEN
					insertrelax
				ELSE
					startinput
				END (* IF *)
			END (* IF *)
		ELSE
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(616);
			TG.helpptr := 5;
			TG.helpline[4] := 617;
			TG.helpline[3] := 618;
			TG.helpline[2] := 619;
			TG.helpline[1] := 620;
			TG.helpline[0] := 621;
			error;
		END (* CASE *);
	ELSE
		IF TG.curcmd < 115 THEN
			macrocall
		ELSE
			TG.curtok := 14115;
			backinput;
		END (* IF *)
	END (* IF *);
	TG.curval := cvbackup;
	TG.curvallevel := cvlbackup;
	TG.radix := radixbackup;
	TG.curorder := cobackup;
	TG.mem[TG.memtop-13].hh.rh := backupbackup;
END expand;

PROCEDURE getxtoken*;
(* LABEL : 20, 30 *)
BEGIN
	Debug("IO.getxtoken");
(* 20 :  *)
	LOOP
		(*TG.DebugPrintValue("getxtoken1:  curinput.statefield=", TG.curinput.statefield);*)
		getnext;
		(*TG.DebugPrintValue("getxtoken2:  curinput.statefield=", TG.curinput.statefield);*)
		IF TG.curcmd <= 100 THEN
			EXIT	(* GOTO 30 *)
		END (* IF *);
		IF TG.curcmd >= 111 THEN
			IF TG.curcmd < 115 THEN
				macrocall
			ELSE
				TG.curcs := 10020;
				TG.curcmd := 9;
				EXIT	(* GOTO 30 *)
			END (* IF *)
		ELSE
			expand
		END (* IF *);
		(* GOTO 20 *)
	END; (* LOOP *)

(* 30 :  *)
	IF TG.curcs = 0 THEN
		TG.curtok := (TG.curcmd*256)+TG.curchr
	ELSE
		TG.curtok := 4095+TG.curcs
	END (* IF *);
END getxtoken;

PROCEDURE xtoken*;
BEGIN
	Debug("IO.xtoken");
	WHILE TG.curcmd > 100 DO
		expand;
		getnext;
	END (* WHILE *);
	IF TG.curcs = 0 THEN
		TG.curtok := (TG.curcmd*256)+TG.curchr
	ELSE
		TG.curtok := 4095+TG.curcs
	END (* IF *);
END xtoken;

PROCEDURE scaneightbitint*;
BEGIN
	Debug("IO.scaneightbitint");
	scanint;
	IF (TG.curval < 0) OR (TG.curval > 255) THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(684);
		TG.helpptr := 2;
		TG.helpline[1] := 685;
		TG.helpline[0] := 686;
		interror(TG.curval);
		TG.curval := 0;
	END (* IF *);
END scaneightbitint;

PROCEDURE scancharnum*;
BEGIN
	Debug("IO.scancharnum");
	scanint;
	IF (TG.curval < 0) OR (TG.curval > 255) THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(687);
		TG.helpptr := 2;
		TG.helpline[1] := 688;
		TG.helpline[0] := 686;
		interror(TG.curval);
		TG.curval := 0;
	END (* IF *);
END scancharnum;

PROCEDURE scanfifteenbitint*;
BEGIN
	Debug("IO.scanfifteenbitint");
	scanint;
	IF (TG.curval < 0) OR (TG.curval > 32767) THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(691);
		TG.helpptr := 2;
		TG.helpline[1] := 692;
		TG.helpline[0] := 686;
		interror(TG.curval);
		TG.curval := 0;
	END (* IF *);
END scanfifteenbitint;

PROCEDURE scantwentysevenbitint*;
BEGIN
	Debug("IO.scantwentysevenbitint");
	scanint;
	IF (TG.curval < 0) OR (TG.curval > 134217727) THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(693);
		TG.helpptr := 2;
		TG.helpline[1] := 694;
		TG.helpline[0] := 686;
		interror(TG.curval);
		TG.curval := 0;
	END (* IF *);
END scantwentysevenbitint;

PROCEDURE scanfourbitint*;
BEGIN
	Debug("IO.scanfourbitint");
	scanint;
	IF (TG.curval < 0) OR (TG.curval > 15) THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(689);
		TG.helpptr := 2;
		TG.helpline[1] := 690;
		TG.helpline[0] := 686;
		interror(TG.curval);
		TG.curval := 0;
	END (* IF *);
END scanfourbitint;

PROCEDURE mlistpenalties(n : LONGINT; r : TG.halfword);
(* LABEL : 30 *)
VAR
	p : TG.halfword;
	q : TG.halfword;
	s : LONGINT;
	m : TG.smallnumber;
BEGIN
	Debug("IO.mlistpenalties");
	TG.scannerstatus := 2;
	TG.warningindex := r;
	TG.defref := getavail();
	TG.mem[TG.defref].hh.lh := 0;
	p := TG.defref;
	q := getavail();
	TG.mem[p].hh.rh := q;
	TG.mem[q].hh.lh := 3584;
	p := q;
	IF (n < 0) OR (n > 15) THEN
		m := 16
	ELSE
		m := n
	END (* IF *);
	s := TG.alignstate;
	TG.alignstate := 1000000;
	REPEAT
		beginfilereading;
		TG.curinput.namefield := m+1;
		IF TG.readopen[m] = 2 THEN
			IF TG.interaction > 1 THEN
				IF n < 0 THEN
					print(335);
					terminput;
				ELSE
					println;
					sprintcs(r);
					print(61);
					terminput;
					n := -1;
				END (* IF *)
			ELSE
				fatalerror(750)
			END (* IF *)
		ELSE
			IF TG.readopen[m] = 1 THEN
				IF inputln(TG.readfilerider[m], FALSE) THEN
					TG.readopen[m] := 0
				ELSE
					aclose(TG.readfile[m]);
					TG.readopen[m] := 2;
				END (* IF *)
			ELSE
				IF ~inputln(TG.readfilerider[m], TRUE) THEN
					aclose(TG.readfile[m]);
					TG.readopen[m] := 2;
					IF TG.alignstate # 1000000 THEN
						runaway;
						IF TG.interaction = 3 THEN

						END (* IF *);
						printnl(262);
						print(751);
						printesc(531);
						TG.helpptr := 1;
						TG.helpline[0] := 752;
						TG.alignstate := 1000000;
						error;
					END (* IF *);
				END (* IF *);
			END (* IF *)
		END (* IF *);
		TG.curinput.limitfield := TG.last;
		IF (TG.eqtb[12711-1].int < 0) OR (TG.eqtb[12711-1].int > 255) THEN
			DEC(TG.curinput.limitfield)
		ELSE
			TG.buffer[TG.curinput.limitfield] := TG.eqtb[12711-1].int
		END (* IF *);
		TG.first := TG.curinput.limitfield+1;
		TG.curinput.locfield := TG.curinput.startfield;
		TG.curinput.statefield := 33;
		LOOP
			WHILE TRUE DO
				gettoken;
				IF TG.curtok = 0 THEN
					EXIT	(* GOTO 30 *)
				END (* IF *);
				IF TG.alignstate < 1000000 THEN
					REPEAT
						gettoken;
					UNTIL TG.curtok = 0;
					TG.alignstate := 1000000;
					EXIT	(* GOTO 30 *);
				END (* IF *);
				q := getavail();
				TG.mem[p].hh.rh := q;
				TG.mem[q].hh.lh := TG.curtok;
				p := q;
			END (* WHILE *)
		END; (* LOOP *)

(* 30 :  *)
		endfilereading;
	UNTIL TG.alignstate = 1000000;
	TG.curval := TG.defref;
	TG.scannerstatus := 0;
	TG.alignstate := s;
END mlistpenalties;

BEGIN (* TeXIO *)
(* Upcall To TeXGlobals *)
	TG.preparemag := preparemag;

(* From TeXGlobals *)
	triefix := TG.triefix;
	printnl := TG.printnl;
	print := TG.print;
	printchar := TG.printchar;
	jumpout := TG.jumpout;
	printint := TG.printint;
	begindiagnostic := TG.begindiagnostic;
	enddiagnostic := TG.enddiagnostic;
	showbox := TG.showbox;
	aclose := TG.aclose;
	packfilename := TG.packfilename;
	writeln := TG.writeln;
	aopenin := TG.aopenin;
	eof := TG.eof;
	eoln := TG.eoln;
	toint := TG.toint;
	sprintcs := TG.sprintcs;
	printfilename := TG.printfilename;
	printscaled := TG.printscaled;
	printesc := TG.printesc;
	println := TG.println;
	printcmdchr := TG.printcmdchr;
	xnoverd := TG.xnoverd;
	bclose := TG.bclose;
	slowprint := TG.slowprint;
	deleteglueref := TG.deleteglueref;
	wopenout := TG.wopenout;
	multandadd := TG.multandadd;
	rounddecimals := TG.rounddecimals;
	flushlist := TG.flushlist;
	wclose := TG.wclose;
	compresstrie := TG.compresstrie;
	dviswap := TG.dviswap;
	freenode := TG.freenode;
	dvifour := TG.dvifour;
	showtokenlist := TG.showtokenlist;
	tokenshow := TG.tokenshow;
	aopenout := TG.aopenout;
	deletetokenref := TG.deletetokenref;
	dvifontdef := TG.dvifontdef;
	printspec := TG.printspec;
	round := TG.round;
	dvipop := TG.dvipop;
	printtwo := TG.printtwo;
	runaway := TG.runaway;
	bopenout := TG.bopenout;
	printromanint := TG.printromanint;
	printmeaning := TG.printmeaning;
	printcs := TG.printcs;
	showcurcmdchr := TG.showcurcmdchr;
	inputln := TG.inputln;
	readln := TG.readln;
	read := TG.read;
	getc := TG.getc;
	extensionirrelevantp := TG.extensionirrelevantp;
	dumphh := TG.dumphh;
	dumpint := TG.dumpint;
	dumpthings := TG.dumpthings;
	CheckINITEX := TG.CheckINITEX;
	Debug := TG.Debug;
	DebugPrintValue := TG.DebugPrintValue;

(* From TeXError *)
	normalizeselector := TE.normalizeselector;
	error := TE.error;
	backinput := TE.backinput;
	overflow := TE.overflow;
	getavail := TE.getavail;
	makestring := TE.makestring;
	beginname := TE.beginname;
	morename := TE.morename;
	endname := TE.endname;
	makenamestring := TE.makenamestring;
	packjobname := TE.packjobname;
	gettoken := TE.gettoken ;
	promptfilename := TE.promptfilename;
	begintokenlist := TE.begintokenlist;
	getnext := TE.getnext;
	beginfilereading := TE.beginfilereading;
	endfilereading := TE.endfilereading;
	amakenamestring := TE.amakenamestring;
	openlogfile := TE.openlogfile;
	firmuptheline := TE.firmuptheline;
	endtokenlist := TE.endtokenlist;
	inserror := TE.inserror;
	idlookup := TE.idlookup;
	terminput := TE.terminput;
	fatalerror := TE.fatalerror;
	firstfit := TE.firstfit;
	confusion := TE.confusion;
	flushnodelist := TE.flushnodelist;
	eqdestroy := TE.eqdestroy;
	interror := TE.interror;
	getnode := TE.getnode;
	wmakenamestring := TE.wmakenamestring;
	sortavail := TE.sortavail;
END TeXIO.
