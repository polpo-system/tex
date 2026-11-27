(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

(* Edward Muller 20.02.1999 *)
(*
	changes to TeX code in red.
	debug code in green.
	labels & unfixed gotos in blue.
	oops! in pink
*)

MODULE TeXMC;

IMPORT TG := TeXGlobals, IO := TeXIO, TE := TeXError, TR := TeXRest, TMCU := TeXMCU, Files;


(* -------------------------------------------------------------------------- *)


VAR
(* From TeXGlobals *)
	xnoverd : PROCEDURE (x : TG.scaled; n, d : LONGINT) : TG.scaled;
	print : PROCEDURE (s : LONGINT);
	printnl : PROCEDURE (s : TG.strnumber);
	println : PROCEDURE;
	printesc : PROCEDURE (s : TG.strnumber);
	flushlist : PROCEDURE (p : TG.halfword);
	printcmdchr : PROCEDURE (cmd : TG.quarterword; chrcode : TG.halfword);
	printint : PROCEDURE (n : LONGINT);
	printmode : PROCEDURE (m : LONGINT);
	deleteglueref : PROCEDURE (p : TG.halfword);
	freenode : PROCEDURE (p : TG.halfword; s : TG.halfword);
	half : PROCEDURE (x : LONGINT) : LONGINT;
	printchar : PROCEDURE (s : TG.ASCIIcode);
	printsize : PROCEDURE (s : LONGINT);
	showbox : PROCEDURE (p : TG.halfword);
	enddiagnostic : PROCEDURE (blankline : BOOLEAN);
	begindiagnostic : PROCEDURE;
	sprintcs : PROCEDURE (p : TG.halfword);
	showactivities : PROCEDURE;
	printmeaning : PROCEDURE;
	tokenshow : PROCEDURE (p : TG.halfword);
	round : PROCEDURE (num : TG.glueratio) : LONGINT;
	slowprint : PROCEDURE (s : LONGINT);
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
	fatalerror : PROCEDURE (s : TG.strnumber);
	endtokenlist : PROCEDURE;
	flushnodelist : PROCEDURE (p : TG.halfword);
	confusion : PROCEDURE (s : TG.strnumber);
	interror : PROCEDURE (n : LONGINT);
	pushnest : PROCEDURE;
	popnest : PROCEDURE;
	finmlist : PROCEDURE (p : TG.halfword) : TG.halfword;

(* From TeXIO *)
	scankeyword : PROCEDURE (s : TG.strnumber) : BOOLEAN;
	scandimen : PROCEDURE (mu, inf, shortcut : BOOLEAN);
	getxtoken : PROCEDURE;
	scanleftbrace : PROCEDURE;
	scanoptionalequals : PROCEDURE;
	scanfilename : PROCEDURE;
	eqdefine : PROCEDURE (p : TG.halfword; t : TG.quarterword; e : TG.halfword);
	scanint : PROCEDURE;
	eqdestroy : PROCEDURE (w : TG.memoryword);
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
	newsavelevel : PROCEDURE (c : TG.groupcode);
	newskipparam : PROCEDURE (n : TG.smallnumber) : TG.halfword;
	getnode : PROCEDURE (s : LONGINT) : TG.halfword;
	newpenalty : PROCEDURE (m : LONGINT) : TG.halfword;
	shipout : PROCEDURE (p : TG.halfword);
	expand : PROCEDURE;
	newparamglue : PROCEDURE (n : TG.smallnumber) : TG.halfword;
	unsave : PROCEDURE;
	backerror : PROCEDURE;
	xtoken : PROCEDURE;
	scanfifteenbitint : PROCEDURE;
	scantwentysevenbitint :PROCEDURE;
	thetoks : PROCEDURE () : TG.halfword;
	outwhat : PROCEDURE (p : TG.halfword);
	appendtovlist : PROCEDURE (b : TG.halfword);
	readtoks : PROCEDURE (n : LONGINT; r : TG.halfword);
	scanfourbitint : PROCEDURE;
	scanfontident : PROCEDURE;
	findfontdimen : PROCEDURE (writing : BOOLEAN);
	newdisc : PROCEDURE () : TG.halfword;
	newmath : PROCEDURE (w : TG.scaled; s : TG.smallnumber) : TG.halfword;

(* From TeXRest *)
	vpackage : PROCEDURE (p : TG.halfword; h : TG.scaled; m : TG.smallnumber; l : TG.scaled) : TG.halfword;
	newnullbox : PROCEDURE () : TG.halfword;
	hpack : PROCEDURE (p : TG.halfword; w : TG.scaled; m : TG.smallnumber) : TG.halfword;
	newkern : PROCEDURE (w : TG.scaled) : TG.halfword;
	newglue : PROCEDURE (q : TG.halfword) : TG.halfword;
	charwarning : PROCEDURE (f : TG.internalfontnumber; c : TG.eightbits);
	newcharacter : PROCEDURE (f : TG.internalfontnumber; c : TG.eightbits) : TG.halfword;
	linebreak : PROCEDURE (finalwidowpenalty : LONGINT);
	newwhatsit : PROCEDURE (s : TG.smallnumber; w : TG.smallnumber);
	newwritewhatsit : PROCEDURE (w : TG.smallnumber);

(* From TeXMCU *)
	scanglue : PROCEDURE (level : TG.smallnumber);
	geqdefine : PROCEDURE (p : TG.halfword; t : TG.quarterword; e : TG.halfword);
	flushmath : PROCEDURE;
	scanspec : PROCEDURE (c : TG.groupcode; threecodes : BOOLEAN);
	normalparagraph : PROCEDURE;
	buildpage : PROCEDURE;
	boxerror : PROCEDURE (n : TG.eightbits);
	newnoad : PROCEDURE () : TG.halfword;
	copynodelist : PROCEDURE (p : TG.halfword) : TG.halfword;
	reportillegalcase : PROCEDURE;
	scanrulespec : PROCEDURE () : TG.halfword;
	getrtoken : PROCEDURE;
	trapzeroglue : PROCEDURE;
	doregistercommand : PROCEDURE (a : TG.smallnumber);
	alteraux :PROCEDURE;
	alterprevgraf : PROCEDURE;
	alterpagesofar : PROCEDURE;
	alterinteger : PROCEDURE;
	alterboxdimen : PROCEDURE;
	newhyphexceptions : PROCEDURE;
	newfont : PROCEDURE (a : TG.smallnumber);
	youcant : PROCEDURE;
	vsplit : PROCEDURE (n : TG.eightbits; h : TG.scaled) : TG.halfword;
	newchoice : PROCEDURE () : TG.halfword;
	newpatterns : PROCEDURE;
	newinteraction : PROCEDURE;
	mlisttohlist : PROCEDURE;


(* --------------------------- FORWARD DECLARATIONS ------------------------ *)


PROCEDURE ^alignpeek;
PROCEDURE ^doassignments;
PROCEDURE ^boxend(boxcontext : LONGINT);
PROCEDURE ^beginbox*(boxcontext : LONGINT);


(* -------------------------------------------------------------------------- *)


PROCEDURE saveforafter*(t : TG.halfword);
BEGIN
	Debug("TMC.saveforafter");
	IF TG.curlevel > 1 THEN
		IF TG.saveptr > TG.maxsavestack THEN
			TG.maxsavestack := TG.saveptr;
			IF TG.maxsavestack > TG.savesize-6 THEN
				overflow(538, TG.savesize)
			END (* IF *);
		END (* IF *);
		TG.savestack[TG.saveptr].hh.b0 := 2;
		TG.savestack[TG.saveptr].hh.b1 := 0;
		TG.savestack[TG.saveptr].hh.rh := t;
		INC(TG.saveptr);
	END (* IF *);
END saveforafter;

PROCEDURE newstyle*(s : TG.smallnumber) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.newstyle");
	p := getnode(3);
	TG.mem[p].hh.b0 := 14;
	TG.mem[p].hh.b1 := s;
	TG.mem[p+1].int := 0;
	TG.mem[p+2].int := 0;
	RETURN p;
END newstyle;

PROCEDURE getpreambletoken;
(* LABEL : 20 *)
VAR goto : SHORTINT;
BEGIN
	Debug("TMC.getpreambletoken");
(* 20 :  *)
	LOOP
		goto := -1;
		gettoken;
		WHILE (TG.curchr = 256) & (TG.curcmd = 4) DO
			gettoken;
			IF TG.curcmd > 100 THEN
				expand;
				gettoken;
			END (* IF *);
		END (* WHILE *);
		IF TG.curcmd = 9 THEN
			fatalerror(592)
		END (* IF *);
		IF (TG.curcmd = 75) & (TG.curchr = 10293) THEN
			scanoptionalequals;
			scanglue(2);
			IF TG.eqtb[12706-1].int > 0 THEN
				geqdefine(10293, 117, TG.curval)
			ELSE
				eqdefine(10293, 117, TG.curval)
			END (* IF *);
			goto := 20	(* GOTO 20 *)
		END; (* IF *)
		IF goto # 20 THEN
			EXIT
		END (* IF *)
	END (* LOOP *)
END getpreambletoken;

PROCEDURE pushalignment;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.pushalignment");
	p := getnode(5);
	TG.mem[p].hh.rh := TG.alignptr;
	TG.mem[p].hh.lh := TG.curalign;
	TG.mem[p+1].hh.lh := TG.mem[TG.memtop-8].hh.rh;
	TG.mem[p+1].hh.rh := TG.curspan;
	TG.mem[p+2].int := TG.curloop;
	TG.mem[p+3].int := TG.alignstate;
	TG.mem[p+4].hh.lh := TG.curhead;
	TG.mem[p+4].hh.rh := TG.curtail;
	TG.alignptr := p;
	TG.curhead := getavail();
END pushalignment;

PROCEDURE initalign*;
(* LABEL : 30, 31, 32, 22 *)
VAR
	savecsptr : TG.halfword;
	p : TG.halfword;
	goto : SHORTINT;
BEGIN
	Debug("TMC.initalign");
	savecsptr := TG.curcs;
	pushalignment;
	TG.alignstate := -1000000;
	IF (TG.curlist.modefield = 203) & ((TG.curlist.tailfield # TG.curlist.headfield) OR (TG.curlist.auxfield.int # 0)) THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(677);
		printesc(517);
		print(888);
		TG.helpptr := 3;
		TG.helpline[2] := 889;
		TG.helpline[1] := 890;
		TG.helpline[0] := 891;
		error;
		flushmath;
	END (* IF *);
	pushnest;
	IF TG.curlist.modefield = 203 THEN
		TG.curlist.modefield := -1;
		TG.curlist.auxfield.int := TG.nest[TG.nestptr-2].auxfield.int;
	ELSE
		IF TG.curlist.modefield > 0 THEN
			TG.curlist.modefield := -TG.curlist.modefield
		END (* IF *)
	END (* IF *);
	scanspec(6, FALSE);
	TG.mem[TG.memtop-8].hh.rh := 0;
	TG.curalign := TG.memtop-8;
	TG.curloop := 0;
	TG.scannerstatus := 4;
	TG.warningindex := savecsptr;
	TG.alignstate := -1000000;
	LOOP
	WHILE TRUE DO
		TG.mem[TG.curalign].hh.rh := newparamglue(11);
		TG.curalign := TG.mem[TG.curalign].hh.rh;
		IF TG.curcmd = 5 THEN
			EXIT	(* GOTO 30 *)
		END (* IF *);
		p := TG.memtop-4;
		TG.mem[p].hh.rh := 0;
		LOOP
			WHILE TRUE DO
				getpreambletoken;
				IF TG.curcmd = 6 THEN
					EXIT	(* GOTO 31 *)
				END (* IF *);
				IF (TG.curcmd <= 5) & (TG.curcmd >= 4) & (TG.alignstate = -1000000) THEN
					IF (p = TG.memtop-4) & (TG.curloop = 0) & (TG.curcmd = 4) THEN
						TG.curloop := TG.curalign
					ELSE
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(897);
						TG.helpptr := 3;
						TG.helpline[2] := 898;
						TG.helpline[1] := 899;
						TG.helpline[0] := 900;
						backerror;
						EXIT	(* GOTO 31 *)
					END (* IF *)
				ELSE
					IF (TG.curcmd # 10) OR (p # TG.memtop-4) THEN
						TG.mem[p].hh.rh := getavail();
						p := TG.mem[p].hh.rh;
						TG.mem[p].hh.lh := TG.curtok;
					END (* IF *)
				END (* IF *);
			END (* WHILE *)
		END; (* LOOP *)

(* 31 :  *)
		TG.mem[TG.curalign].hh.rh := newnullbox();
		TG.curalign := TG.mem[TG.curalign].hh.rh;
		TG.mem[TG.curalign].hh.lh := TG.memtop-9;
		TG.mem[TG.curalign+1].int := -1073741824;
		TG.mem[TG.curalign+3].int := TG.mem[TG.memtop-4].hh.rh;
		p := TG.memtop-4;
		TG.mem[p].hh.rh := 0;
		LOOP
			WHILE TRUE DO
	(* 22 :  *)
				LOOP
					getpreambletoken;
					IF (TG.curcmd <= 5) & (TG.curcmd >= 4) & (TG.alignstate = -1000000) THEN
						goto := 32;	EXIT	(* GOTO 32 *)
					END (* IF *);
					IF TG.curcmd = 6 THEN
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(901);
						TG.helpptr := 3;
						TG.helpline[2] := 898;
						TG.helpline[1] := 899;
						TG.helpline[0] := 902;
						error;
						goto := 22;	EXIT	(* GOTO 22 *)
					END (* IF *);
					TG.mem[p].hh.rh := getavail();
					p := TG.mem[p].hh.rh;
					TG.mem[p].hh.lh := TG.curtok;
					goto := -1;	EXIT
				END; (* LOOP *)
				IF goto = 32 THEN
					EXIT
				END (* IF *)
			END (* WHILE *)
		END; (* LOOP *)

(* 32 :  *)
		TG.mem[p].hh.rh := getavail();
		p := TG.mem[p].hh.rh;
		TG.mem[p].hh.lh := 14114;
		TG.mem[TG.curalign+2].int := TG.mem[TG.memtop-4].hh.rh;
	END (* WHILE *)
	END; (* LOOP *)

(* 30 :  *)
	TG.scannerstatus := 0;
	newsavelevel(6);
	IF TG.eqtb[10820-1].hh.rh # 0 THEN
		begintokenlist(TG.eqtb[10820-1].hh.rh, 13)
	END (* IF *);
	alignpeek;
END initalign;

PROCEDURE package(c : TG.smallnumber);
VAR
	h : TG.scaled;
	p : TG.halfword;
	d : TG.scaled;
BEGIN
	Debug("TMC.package");
	d := TG.eqtb[13237-1].int;
	unsave;
	TG.saveptr := TG.saveptr-3;
	IF TG.curlist.modefield = -102 THEN
		TG.curbox := hpack(TG.mem[TG.curlist.headfield].hh.rh, TG.savestack[TG.saveptr+2].int, TG.savestack[TG.saveptr+1].int)
	ELSE
		TG.curbox := vpackage(TG.mem[TG.curlist.headfield].hh.rh, TG.savestack[TG.saveptr+2].int, TG.savestack[TG.saveptr+1].int, d);
		IF c = 4 THEN
			h := 0;
			p := TG.mem[TG.curbox+5].hh.rh;
			IF p # 0 THEN
				IF TG.mem[p].hh.b0 <= 2 THEN
					h := TG.mem[p+3].int
				END (* IF *)
			END (* IF *);
			TG.mem[TG.curbox+2].int := TG.mem[TG.curbox+2].int-h+TG.mem[TG.curbox+3].int;
			TG.mem[TG.curbox+3].int := h;
		END (* IF *);
	END (* IF *);
	popnest;
	boxend(TG.savestack[TG.saveptr+0].int);
END package;

PROCEDURE extrarightbrace;
BEGIN
	Debug("TMC.extrarightbrace");
	IF TG.interaction = 3 THEN

	END (* IF *);
	printnl(262);
	print(1042);
	CASE TG.curgroup OF
		14 : 		printesc(513)
		| 		15 : 		printchar(36)
		| 		16 : 		printesc(871)
	END (* CASE *);
	TG.helpptr := 5;
	TG.helpline[4] := 1043;
	TG.helpline[3] := 1044;
	TG.helpline[2] := 1045;
	TG.helpline[1] := 1046;
	TG.helpline[0] := 1047;
	error;
	INC(TG.alignstate);
END extrarightbrace;

PROCEDURE endgraf*;
BEGIN
	Debug("TMC.endgraf");
	IF TG.curlist.modefield = 102 THEN
		IF TG.curlist.headfield = TG.curlist.tailfield THEN
			popnest
		ELSE
			linebreak(TG.eqtb[12669-1].int)
		END (* IF *);
		normalparagraph;
		TG.errorcount := 0;
	END (* IF *);
END endgraf;

PROCEDURE builddiscretionary;
(* LABEL : 30, 10 *)
VAR
	p, q : TG.halfword;
	n : LONGINT;
BEGIN
	Debug("TMC.builddiscretionary");
	unsave;
	q := TG.curlist.headfield;
	p := TG.mem[q].hh.rh;
	n := 0;
	LOOP
		WHILE p # 0 DO
			IF ~(p >= TG.himemmin) THEN
				IF TG.mem[p].hh.b0 > 2 THEN
					IF TG.mem[p].hh.b0 # 11 THEN
						IF TG.mem[p].hh.b0 # 6 THEN
							IF TG.interaction = 3 THEN
							END (* IF *);
							printnl(262);
							print(1101);
							TG.helpptr := 1;
							TG.helpline[0] := 1102;
							error;
							begindiagnostic;
							printnl(1103);
							showbox(p);
							enddiagnostic(TRUE);
							flushnodelist(p);
							TG.mem[q].hh.rh := 0;
							EXIT	(* GOTO 30 *)
						END (* IF *)
					END (* IF *)
				END (* IF *)
			END (* IF *);
			q := p;
			p := TG.mem[q].hh.rh;
			INC(n);
		END (* WHILE *);
		EXIT
	END; (* LOOP *)

(* 30 :  *)
	p := TG.mem[TG.curlist.headfield].hh.rh;
	popnest;
	CASE TG.savestack[TG.saveptr-1].int OF
			0 : 	TG.mem[TG.curlist.tailfield+1].hh.lh := p
		| 1 : 	TG.mem[TG.curlist.tailfield+1].hh.rh := p
		| 2 : 	IF (n > 0) & (ABS(TG.curlist.modefield) = 203) THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1095);
			printesc(346);
			TG.helpptr := 2;
			TG.helpline[1] := 1096;
			TG.helpline[0] := 1097;
			flushnodelist(p);
			n := 0;
			error;
		ELSE
			TG.mem[TG.curlist.tailfield].hh.rh := p
		END (* IF *);
		IF n <= 255 THEN
			TG.mem[TG.curlist.tailfield].hh.b1 := n
		ELSE
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1098);
			TG.helpptr := 2;
			TG.helpline[1] := 1099;
			TG.helpline[0] := 1100;
			error;
		END (* IF *);
		IF n > 0 THEN
			TG.curlist.tailfield := q
		END (* IF *);
		DEC(TG.saveptr);
		RETURN	(* GOTO 10 *)
	END (* CASE *);
	INC(TG.savestack[TG.saveptr-1].int);
	newsavelevel(10);
	scanleftbrace;
	pushnest;
	TG.curlist.modefield := -102;
	TG.curlist.auxfield.hh.lh := 1000;
(* 10 :  *)
END builddiscretionary;

PROCEDURE pushmath(c : TG.groupcode);
BEGIN
	Debug("TMC.pushmath");
	pushnest;
	TG.curlist.modefield := -203;
	TG.curlist.auxfield.int := 0;
	newsavelevel(c);
END pushmath;

PROCEDURE buildchoices;
(* LABEL : 10 *)
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.buildchoices");
	unsave;
	p := finmlist(0);
	CASE TG.savestack[TG.saveptr-1].int OF
		0 : 		TG.mem[TG.curlist.tailfield+1].hh.lh := p
		| 		1 : 		TG.mem[TG.curlist.tailfield+1].hh.rh := p
		| 		2 : 		TG.mem[TG.curlist.tailfield+2].hh.lh := p
		| 		3 : 		TG.mem[TG.curlist.tailfield+2].hh.rh := p;
		DEC(TG.saveptr);
		RETURN	(* GOTO 10 *)
	END (* CASE *);
	INC(TG.savestack[TG.saveptr-1].int);
	pushmath(13);
	scanleftbrace;
(* 10 :  *)
END buildchoices;

PROCEDURE handlerightbrace*;
VAR
	p, q : TG.halfword;
	d : TG.scaled;
	f : LONGINT;
BEGIN
	Debug("TMC.handlerightbrace");
	DebugPrintValue("handlerightbrace:  curgroup=", TG.curgroup);
	CASE TG.curgroup OF
			1 : 	unsave
		| 0 : 	IF TG.interaction = 3 THEN
					END (* IF *);
					printnl(262);
					print(1038);
					TG.helpptr := 2;
					TG.helpline[1] := 1039;
					TG.helpline[0] := 1040;
					error;
		| 14, 15, 16 : 	extrarightbrace
		| 2 : 	package(0)
		| 3 : 	TG.adjusttail := TG.memtop-5;
					package(0);
		| 4 : 	endgraf;
					package(0);
		| 5 : 	endgraf;
					package(4);
		| 11 : 	endgraf;
					q := TG.eqtb[10292-1].hh.rh;
					INC(TG.mem[q].hh.rh);
					d := TG.eqtb[13236-1].int;
					f := TG.eqtb[12705-1].int;
					unsave;
					DEC(TG.saveptr);
					p := vpackage(TG.mem[TG.curlist.headfield].hh.rh, 0, 1, 1073741823);
					popnest;
					IF TG.savestack[TG.saveptr+0].int < 255 THEN
						TG.mem[TG.curlist.tailfield].hh.rh := getnode(5);
						TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
						TG.mem[TG.curlist.tailfield].hh.b0 := 3;
						TG.mem[TG.curlist.tailfield].hh.b1 := TG.savestack[TG.saveptr+0].int;
						TG.mem[TG.curlist.tailfield+3].int := TG.mem[p+3].int+TG.mem[p+2].int;
						TG.mem[TG.curlist.tailfield+4].hh.lh := TG.mem[p+5].hh.rh;
						TG.mem[TG.curlist.tailfield+4].hh.rh := q;
						TG.mem[TG.curlist.tailfield+2].int := d;
						TG.mem[TG.curlist.tailfield+1].int := f;
					ELSE
						TG.mem[TG.curlist.tailfield].hh.rh := getnode(2);
						TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
						TG.mem[TG.curlist.tailfield].hh.b0 := 5;
						TG.mem[TG.curlist.tailfield].hh.b1 := 0;
						TG.mem[TG.curlist.tailfield+1].int := TG.mem[p+5].hh.rh;
						deleteglueref(q);
					END (* IF *);
					freenode(p, 7);
					IF TG.nestptr = 0 THEN
						buildpage
					END (* IF *);
		| 8 : 	IF (TG.curinput.locfield # 0) OR ((TG.curinput.indexfield # 6) & (TG.curinput.indexfield # 3)) THEN
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(1004);
						TG.helpptr := 2;
						TG.helpline[1] := 1005;
						TG.helpline[0] := 1006;
						error;
						REPEAT
							gettoken;
						UNTIL TG.curinput.locfield = 0;
					END (* IF *);
					endtokenlist;
					endgraf;
					unsave;
					TG.outputactive := FALSE;
					TG.insertpenalties := 0;
					IF TG.eqtb[11333-1].hh.rh # 0 THEN
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(1007);
						printesc(406);
						printint(255);
						TG.helpptr := 3;
						TG.helpline[2] := 1008;
						TG.helpline[1] := 1009;
						TG.helpline[0] := 1010;
						boxerror(255);
					END (* IF *);
					IF TG.curlist.tailfield # TG.curlist.headfield THEN
						TG.mem[TG.pagetail].hh.rh := TG.mem[TG.curlist.headfield].hh.rh;
						TG.pagetail := TG.curlist.tailfield;
					END (* IF *);
					IF TG.mem[TG.memtop-2].hh.rh # 0 THEN
						IF TG.mem[TG.memtop-1].hh.rh = 0 THEN
							TG.nest[0].tailfield := TG.pagetail
						END (* IF *);
						TG.mem[TG.pagetail].hh.rh := TG.mem[TG.memtop-1].hh.rh;
						TG.mem[TG.memtop-1].hh.rh := TG.mem[TG.memtop-2].hh.rh;
						TG.mem[TG.memtop-2].hh.rh := 0;
						TG.pagetail := TG.memtop-2;
					END (* IF *);
					popnest;
					buildpage;
		| 10 : 	builddiscretionary
		| 6 : 	backinput;
					TG.curtok := 14110;
					IF TG.interaction = 3 THEN
					END (* IF *);
					printnl(262);
					print(622);
					printesc(893);
					print(623);
					TG.helpptr := 1;
					TG.helpline[0] := 1119;
					inserror;
		| 7 : 	endgraf;
					unsave;
					alignpeek;
		| 12 : 	endgraf;
					unsave;
					TG.saveptr := TG.saveptr-2;
					p := vpackage(TG.mem[TG.curlist.headfield].hh.rh, TG.savestack[TG.saveptr+1].int, TG.savestack[TG.saveptr+0].int, 1073741823);
					popnest;
					TG.mem[TG.curlist.tailfield].hh.rh := newnoad();
					TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
					TG.mem[TG.curlist.tailfield].hh.b0 := 29;
					TG.mem[TG.curlist.tailfield+1].hh.rh := 2;
					TG.mem[TG.curlist.tailfield+1].hh.lh := p;
		| 13 : 	buildchoices
		| 9 : 	unsave;
					DEC(TG.saveptr);
					TG.mem[TG.savestack[TG.saveptr+0].int].hh.rh := 3;
					p := finmlist(0);
					TG.mem[TG.savestack[TG.saveptr+0].int].hh.lh := p;
					IF p # 0 THEN
						IF TG.mem[p].hh.rh = 0 THEN
							IF TG.mem[p].hh.b0 = 16 THEN
								IF TG.mem[p+3].hh.rh = 0 THEN
									IF TG.mem[p+2].hh.rh = 0 THEN
										TG.mem[TG.savestack[TG.saveptr+0].int].hh := TG.mem[p+1].hh;
										freenode(p, 4);
									END (* IF *)
								END (* IF *);
							ELSE
								IF TG.mem[p].hh.b0 = 28 THEN
									IF TG.savestack[TG.saveptr+0].int = TG.curlist.tailfield+1 THEN
										IF TG.mem[TG.curlist.tailfield].hh.b0 = 16 THEN
											q := TG.curlist.headfield;
											WHILE TG.mem[q].hh.rh # TG.curlist.tailfield DO
												q := TG.mem[q].hh.rh
											END (* WHILE *);
											TG.mem[q].hh.rh := p;
											freenode(TG.curlist.tailfield, 4);
											TG.curlist.tailfield := p;
										END (* IF *)
									END (* IF *)
								END (* IF *)
							END (* IF *)
						END (* IF *)
					END (* IF *);
	ELSE
		confusion(1041)
	END (* CASE *);
END handlerightbrace;

PROCEDURE unpackage*;
(* LABEL : 10 *)
VAR
	p : TG.halfword;
	c : LONGINT;
BEGIN
	Debug("TMC.unpackage");
	c := TG.curchr;
	scaneightbitint;
	p := TG.eqtb[11078+TG.curval-1].hh.rh;
	IF p = 0 THEN
		RETURN	(* GOTO 10 *)
	END (* IF *);
	IF (ABS(TG.curlist.modefield) = 203) OR ((ABS(TG.curlist.modefield) = 1) & (TG.mem[p].hh.b0 # 1)) OR ((ABS(TG.curlist.modefield) = 102) & (TG.mem[p].hh.b0 # 0)) THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(1091);
		TG.helpptr := 3;
		TG.helpline[2] := 1092;
		TG.helpline[1] := 1093;
		TG.helpline[0] := 1094;
		error;
		RETURN	(* GOTO 10 *)
	END (* IF *);
	IF c = 1 THEN
		TG.mem[TG.curlist.tailfield].hh.rh := copynodelist(TG.mem[p+5].hh.rh)
	ELSE
		TG.mem[TG.curlist.tailfield].hh.rh := TG.mem[p+5].hh.rh;
		TG.eqtb[11078+TG.curval-1].hh.rh := 0;
		freenode(p, 7);
	END (* IF *);
	WHILE TG.mem[TG.curlist.tailfield].hh.rh # 0 DO
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh
	END (* WHILE *);
(* 10 :  *)
END unpackage;

PROCEDURE scanmath*(p : TG.halfword);
(* LABEL : 20, 21, 10 *)
VAR
	c : LONGINT;
	goto : SHORTINT;
BEGIN
	Debug("TMC.scanmath");
(* 20 :  *)
	LOOP
		REPEAT
			getxtoken;
		UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
	
(* 21 :  *)
		LOOP
			goto := -1;
			CASE TG.curcmd OF
					11, 12, 68 : 	c := TG.eqtb[12407+TG.curchr-1].hh.rh;
											IF c = 32768 THEN
												TG.curcs := TG.curchr+1;
												TG.curcmd := TG.eqtb[TG.curcs-1].hh.b0;
												TG.curchr := TG.eqtb[TG.curcs-1].hh.rh;
												xtoken;
												backinput;
												goto := 20	(* GOTO 20 *)
											END (* IF *);
				| 16 : 	scancharnum;
								TG.curchr := TG.curval;
								TG.curcmd := 68;
								goto := 21	(* GOTO 21 *)
				| 17 : 	scanfifteenbitint;
							c := TG.curval;
				| 69 : 	c := TG.curchr
				| 15 : 	scantwentysevenbitint;
							c := TG.curval DIV 4096;
			ELSE
				backinput;
				scanleftbrace;
				TG.savestack[TG.saveptr+0].int := p;
				INC(TG.saveptr);
				pushmath(9);
				RETURN	(* GOTO 10 *)
			END (* CASE *);
			IF goto # 21 THEN
				EXIT
			END (* IF *)
		END; (* LOOP *)
		IF goto # 20 THEN
			EXIT
		END (* IF *)
	END; (* LOOP *)
	
	TG.mem[p].hh.rh := 1;
	TG.mem[p].hh.b1 := c MOD 256;
	IF (c >= 28672) & ((TG.eqtb[12707-1].int >= 0) & (TG.eqtb[12707-1].int < 16)) THEN
		TG.mem[p].hh.b0 := TG.eqtb[12707-1].int
	ELSE
		TG.mem[p].hh.b0 := (c DIV 256) MOD 16
	END (* IF *);
(* 10 :  *)
END scanmath;

PROCEDURE subsup*;
VAR
	t : TG.smallnumber;
	p : TG.halfword;
BEGIN
	Debug("TMC.subsup");
	t := 0;
	p := 0;
	IF TG.curlist.tailfield # TG.curlist.headfield THEN
		IF (TG.mem[TG.curlist.tailfield].hh.b0 >= 16) & (TG.mem[TG.curlist.tailfield].hh.b0 < 30) THEN
			p := TG.curlist.tailfield+2+TG.curcmd-7;
			t := TG.mem[p].hh.rh;
		END (* IF *)
	END (* IF *);
	IF (p = 0) OR (t # 0) THEN
		TG.mem[TG.curlist.tailfield].hh.rh := newnoad();
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		p := TG.curlist.tailfield+2+TG.curcmd-7;
		IF t # 0 THEN
			IF TG.curcmd = 7 THEN
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(1137);
				TG.helpptr := 1;
				TG.helpline[0] := 1138;
			ELSE
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(1139);
				TG.helpptr := 1;
				TG.helpline[0] := 1140;
			END (* IF *);
			error;
		END (* IF *);
	END (* IF *);
	scanmath(p);
END subsup;

PROCEDURE starteqno*;
BEGIN
	Debug("TMC.starteqno");
	TG.savestack[TG.saveptr+0].int := TG.curchr;
	INC(TG.saveptr);
	pushmath(15);
	eqworddefine(12707, -1);
	IF TG.eqtb[10815-1].hh.rh # 0 THEN
		begintokenlist(TG.eqtb[10815-1].hh.rh, 8)
	END (* IF *);
END starteqno;

PROCEDURE showwhatever*;
(* LABEL : 50 *)
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.showwhatever*");
	LOOP
		CASE TG.curchr OF
			3 : 		begindiagnostic;
			showactivities;
			| 		1 : 		scaneightbitint;
			begindiagnostic;
			printnl(1248);
			printint(TG.curval);
			printchar(61);
			IF TG.eqtb[11078+TG.curval-1].hh.rh = 0 THEN
				print(407)
			ELSE
				showbox(TG.eqtb[11078+TG.curval-1].hh.rh)
			END (* IF *);
			| 		0 : 		gettoken;
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(1242);
			IF TG.curcs # 0 THEN
				sprintcs(TG.curcs);
				printchar(61);
			END (* IF *);
			printmeaning;
			EXIT	(* GOTO 50 *)
		ELSE
			p := thetoks();
			IF TG.interaction = 3 THEN
	
			END (* IF *);
			printnl(1242);
			tokenshow(TG.memtop-3);
			flushlist(TG.mem[TG.memtop-3].hh.rh);
			EXIT	(* GOTO 50 *)
		END (* CASE *);
		enddiagnostic(TRUE);
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(1249);
		IF TG.selector = 19 THEN
			IF TG.eqtb[12692-1].int <= 0 THEN
				TG.selector := 17;
				print(1250);
				TG.selector := 19;
			END (* IF *)
		END (* IF *);
		EXIT
	END; (* LOOP *)

(* 50 :  *)
	IF TG.interaction < 3 THEN
		TG.helpptr := 0;
		DEC(TG.errorcount);
	ELSE
		IF TG.eqtb[12692-1].int > 0 THEN
			TG.helpptr := 3;
			TG.helpline[2] := 1237;
			TG.helpline[1] := 1238;
			TG.helpline[0] := 1239;
		ELSE
			TG.helpptr := 5;
			TG.helpline[4] := 1237;
			TG.helpline[3] := 1238;
			TG.helpline[2] := 1239;
			TG.helpline[1] := 1240;
			TG.helpline[0] := 1241;
		END (* IF *)
	END (* IF *);
	error
END showwhatever;

PROCEDURE shiftcase*;
VAR
	b : TG.halfword;
	p : TG.halfword;
	t : TG.halfword;
	c : TG.eightbits;
BEGIN
	Debug("TMC.shiftcase");
	b := TG.curchr;
	p := scantoks(FALSE, FALSE);
	p := TG.mem[TG.defref].hh.rh;
	WHILE p # 0 DO
		t := TG.mem[p].hh.lh;
		IF t < 4352 THEN
			c := t MOD 256;
			IF TG.eqtb[b+c-1].hh.rh # 0 THEN
				TG.mem[p].hh.lh := t-c+TG.eqtb[b+c-1].hh.rh
			END (* IF *);
		END (* IF *);
		p := TG.mem[p].hh.rh;
	END (* WHILE *);
	begintokenlist(TG.mem[TG.defref].hh.rh, 3);
	TG.mem[TG.defref].hh.rh := TG.avail;
	TG.avail := TG.defref;
END shiftcase;

PROCEDURE setmathchar*(c : LONGINT);
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.setmathchar");
	IF c >= 32768 THEN
		TG.curcs := TG.curchr+1;
		TG.curcmd := TG.eqtb[TG.curcs-1].hh.b0;
		TG.curchr := TG.eqtb[TG.curcs-1].hh.rh;
		xtoken;
		backinput;
	ELSE
		p := newnoad();
		TG.mem[p+1].hh.rh := 1;
		TG.mem[p+1].hh.b1 := c MOD 256;
		TG.mem[p+1].hh.b0 := (c DIV 256) MOD 16;
		IF c >= 28672 THEN
			IF ((TG.eqtb[12707-1].int >= 0) & (TG.eqtb[12707-1].int < 16)) THEN
				TG.mem[p+1].hh.b0 := TG.eqtb[12707-1].int
			END (* IF *);
			TG.mem[p].hh.b0 := 16;
		ELSE
			TG.mem[p].hh.b0 := 16+(c DIV 4096)
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		TG.curlist.tailfield := p;
	END (* IF *);
END setmathchar;

PROCEDURE omiterror*;
BEGIN
	Debug("TMC.omiterror");
	IF TG.interaction = 3 THEN

	END (* IF *);
	printnl(262);
	print(1108);
	printesc(527);
	TG.helpptr := 2;
	TG.helpline[1] := 1118;
	TG.helpline[0] := 1117;
	error;
END omiterror;

PROCEDURE noalignerror*;
BEGIN
	Debug("TMC.noalignerror");
	IF TG.interaction = 3 THEN

	END (* IF *);
	printnl(262);
	print(1108);
	printesc(524);
	TG.helpptr := 2;
	TG.helpline[1] := 1116;
	TG.helpline[0] := 1117;
	error;
END noalignerror;

PROCEDURE normmin(h : LONGINT) : TG.smallnumber;
BEGIN
	Debug("TMC.normmin");
	IF h <= 0 THEN
		RETURN 1
	ELSE
		IF h >= 63 THEN
			RETURN 63
		ELSE
			RETURN h
		END (* IF *)
	END (* IF *);
END normmin;

PROCEDURE newgraf*(indented : BOOLEAN);
BEGIN
	Debug("TMC.newgraf");
	TG.curlist.pgfield := 0;
	IF (TG.curlist.modefield = 1) OR (TG.curlist.headfield # TG.curlist.tailfield) THEN
		TG.mem[TG.curlist.tailfield].hh.rh := newparamglue(2);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	END (* IF *);
	pushnest;
	TG.curlist.modefield := 102;
	TG.curlist.auxfield.hh.lh := 1000;
	IF TG.eqtb[12713-1].int <= 0 THEN
		TG.curlang := 0
	ELSE
		IF TG.eqtb[12713-1].int > 255 THEN
			TG.curlang := 0
		ELSE
			TG.curlang := TG.eqtb[12713-1].int
		END (* IF *)
	END (* IF *);
	TG.curlist.auxfield.hh.rh := TG.curlang;
	TG.curlist.pgfield := (normmin(TG.eqtb[12714-1].int)*64+normmin(TG.eqtb[12715-1].int))*65536+TG.curlang;
	IF indented THEN
		TG.curlist.tailfield := newnullbox();
		TG.mem[TG.curlist.headfield].hh.rh := TG.curlist.tailfield;
		TG.mem[TG.curlist.tailfield+1].int := TG.eqtb[13230-1].int;
	END (* IF *);
	IF TG.eqtb[10814-1].hh.rh # 0 THEN
		begintokenlist(TG.eqtb[10814-1].hh.rh, 7)
	END (* IF *);
	IF TG.nestptr = 1 THEN
		buildpage
	END (* IF *);
END newgraf;

PROCEDURE scandelimiter(p : TG.halfword; r : BOOLEAN);
BEGIN
	Debug("TMC.scandelimiter");
	IF r THEN
		scantwentysevenbitint
	ELSE
		REPEAT
			getxtoken;
		UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
		CASE TG.curcmd OF
			11, 12 : 			TG.curval := TG.eqtb[12974+TG.curchr-1].int
			| 			15 : 			scantwentysevenbitint
		ELSE
			TG.curval := -1
		END (* CASE *);
	END (* IF *);
	IF TG.curval < 0 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(1126);
		TG.helpptr := 6;
		TG.helpline[5] := 1127;
		TG.helpline[4] := 1128;
		TG.helpline[3] := 1129;
		TG.helpline[2] := 1130;
		TG.helpline[1] := 1131;
		TG.helpline[0] := 1132;
		backerror;
		TG.curval := 0;
	END (* IF *);
	TG.mem[p].qqqq.b0 := (TG.curval DIV 1048576) MOD 16;
	TG.mem[p].qqqq.b1 := (TG.curval DIV 4096) MOD 256;
	TG.mem[p].qqqq.b2 := (TG.curval DIV 256) MOD 16;
	TG.mem[p].qqqq.b3 := TG.curval MOD 256;
END scandelimiter;

PROCEDURE mathradical*;
BEGIN
	Debug("TMC.mathradical");
	TG.mem[TG.curlist.tailfield].hh.rh := getnode(5);
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	TG.mem[TG.curlist.tailfield].hh.b0 := 24;
	TG.mem[TG.curlist.tailfield].hh.b1 := 0;
	TG.mem[TG.curlist.tailfield+1].hh := TG.emptyfield;
	TG.mem[TG.curlist.tailfield+3].hh := TG.emptyfield;
	TG.mem[TG.curlist.tailfield+2].hh := TG.emptyfield;
	scandelimiter(TG.curlist.tailfield+4, TRUE);
	scanmath(TG.curlist.tailfield+1);
END mathradical;

PROCEDURE offsave*;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.offsave");
	IF TG.curgroup = 0 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(773);
		printcmdchr(TG.curcmd, TG.curchr);
		TG.helpptr := 1;
		TG.helpline[0] := 1037;
		error;
	ELSE
		backinput;
		p := getavail();
		TG.mem[TG.memtop-3].hh.rh := p;
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(622);
		CASE TG.curgroup OF
			14 : 			TG.mem[p].hh.lh := 14111;
			printesc(513);
			| 			15 : 			TG.mem[p].hh.lh := 804;
			printchar(36);
			| 			16 : 			TG.mem[p].hh.lh := 14112;
			TG.mem[p].hh.rh := getavail();
			p := TG.mem[p].hh.rh;
			TG.mem[p].hh.lh := 3118;
			printesc(1036);
		ELSE
			TG.mem[p].hh.lh := 637;
			printchar(125);
		END (* CASE *);
		print(623);
		begintokenlist(TG.mem[TG.memtop-3].hh.rh, 4);
		TG.helpptr := 5;
		TG.helpline[4] := 1031;
		TG.helpline[3] := 1032;
		TG.helpline[2] := 1033;
		TG.helpline[1] := 1034;
		TG.helpline[0] := 1035;
		error;
	END (* IF *);
END offsave;

PROCEDURE mathleftright*;
VAR
	t : TG.smallnumber;
	p : TG.halfword;
BEGIN
	Debug("TMC.mathleftright");
	t := TG.curchr;
	IF (t = 31) & (TG.curgroup # 16) THEN
		IF TG.curgroup = 15 THEN
			scandelimiter(TG.memtop-12, FALSE);
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(773);
			printesc(871);
			TG.helpptr := 1;
			TG.helpline[0] := 1151;
			error;
		ELSE
			offsave
		END (* IF *);
	ELSE
		p := newnoad();
		TG.mem[p].hh.b0 := t;
		scandelimiter(p+1, FALSE);
		IF t = 30 THEN
			pushmath(16);
			TG.mem[TG.curlist.headfield].hh.rh := p;
			TG.curlist.tailfield := p;
		ELSE
			p := finmlist(p);
			unsave;
			TG.mem[TG.curlist.tailfield].hh.rh := newnoad();
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
			TG.mem[TG.curlist.tailfield].hh.b0 := 23;
			TG.mem[TG.curlist.tailfield+1].hh.rh := 3;
			TG.mem[TG.curlist.tailfield+1].hh.lh := p;
		END (* IF *);
	END (* IF *);
END mathleftright;

PROCEDURE mathfraction*;
VAR
	c : TG.smallnumber;
BEGIN
	Debug("TMC.mathfraction");
	c := TG.curchr;
	IF TG.curlist.auxfield.int # 0 THEN
		IF c >= 3 THEN
			scandelimiter(TG.memtop-12, FALSE);
			scandelimiter(TG.memtop-12, FALSE);
		END (* IF *);
		IF c MOD 3 = 0 THEN
			scandimen(FALSE, FALSE, FALSE)
		END (* IF *);
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(1147);
		TG.helpptr := 3;
		TG.helpline[2] := 1148;
		TG.helpline[1] := 1149;
		TG.helpline[0] := 1150;
		error;
	ELSE
		TG.curlist.auxfield.int := getnode(6);
		TG.mem[TG.curlist.auxfield.int].hh.b0 := 25;
		TG.mem[TG.curlist.auxfield.int].hh.b1 := 0;
		TG.mem[TG.curlist.auxfield.int+2].hh.rh := 3;
		TG.mem[TG.curlist.auxfield.int+2].hh.lh := TG.mem[TG.curlist.headfield].hh.rh;
		TG.mem[TG.curlist.auxfield.int+3].hh := TG.emptyfield;
		TG.mem[TG.curlist.auxfield.int+4].qqqq := TG.nulldelimiter;
		TG.mem[TG.curlist.auxfield.int+5].qqqq := TG.nulldelimiter;
		TG.mem[TG.curlist.headfield].hh.rh := 0;
		TG.curlist.tailfield := TG.curlist.headfield;
		IF c >= 3 THEN
			scandelimiter(TG.curlist.auxfield.int+4, FALSE);
			scandelimiter(TG.curlist.auxfield.int+5, FALSE);
		END (* IF *);
		CASE c MOD 3 OF
			0 : 			scandimen(FALSE, FALSE, FALSE);
			TG.mem[TG.curlist.auxfield.int+1].int := TG.curval;
			| 			1 : 			TG.mem[TG.curlist.auxfield.int+1].int := 1073741824
			| 			2 : 			TG.mem[TG.curlist.auxfield.int+1].int := 0
		END (* CASE *);
	END (* IF *);
END mathfraction;

PROCEDURE mathac*;
BEGIN
	Debug("TMC.mathac");
	IF TG.curcmd = 45 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(1133);
		printesc(520);
		print(1134);
		TG.helpptr := 2;
		TG.helpline[1] := 1135;
		TG.helpline[0] := 1136;
		error;
	END (* IF *);
	TG.mem[TG.curlist.tailfield].hh.rh := getnode(5);
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	TG.mem[TG.curlist.tailfield].hh.b0 := 28;
	TG.mem[TG.curlist.tailfield].hh.b1 := 0;
	TG.mem[TG.curlist.tailfield+1].hh := TG.emptyfield;
	TG.mem[TG.curlist.tailfield+3].hh := TG.emptyfield;
	TG.mem[TG.curlist.tailfield+2].hh := TG.emptyfield;
	TG.mem[TG.curlist.tailfield+4].hh.rh := 1;
	scanfifteenbitint;
	TG.mem[TG.curlist.tailfield+4].hh.b1 := TG.curval MOD 256;
	IF (TG.curval >= 28672) & ((TG.eqtb[12707-1].int >= 0) & (TG.eqtb[12707-1].int < 16)) THEN
		TG.mem[TG.curlist.tailfield+4].hh.b0 := TG.eqtb[12707-1].int
	ELSE
		TG.mem[TG.curlist.tailfield+4].hh.b0 := (TG.curval DIV 256) MOD 16
	END (* IF *);
	scanmath(TG.curlist.tailfield+1);
END mathac;

PROCEDURE makemark*;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.makemark");
	p := scantoks(FALSE, TRUE);
	p := getnode(2);
	TG.mem[p].hh.b0 := 4;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].int := TG.defref;
	TG.mem[TG.curlist.tailfield].hh.rh := p;
	TG.curlist.tailfield := p;
END makemark;

PROCEDURE mathlimitswitch*;
(* LABEL : 10 *)
BEGIN
	Debug("TMC.mathlimitswitch");
	IF TG.curlist.headfield # TG.curlist.tailfield THEN
		IF TG.mem[TG.curlist.tailfield].hh.b0 = 17 THEN
			TG.mem[TG.curlist.tailfield].hh.b1 := TG.curchr;
			RETURN	(* GOTO 10 *)
		END (* IF *)
	END (* IF *);
	IF TG.interaction = 3 THEN
	END (* IF *);
	printnl(262);
	print(1124);
	TG.helpptr := 1;
	TG.helpline[0] := 1125;
	error
(* 10 :  *)
END mathlimitswitch;

PROCEDURE makeaccent*;
VAR
	s, t : TG.glueratio;
	p, q, r : TG.halfword;
	f : TG.internalfontnumber;
	a, h, x, w, delta : TG.scaled;
	i : TG.fourquarters;
	tmp : LONGINT;
BEGIN
	Debug("TMC.makeaccent");
	scancharnum;
	f := TG.eqtb[11334-1].hh.rh;
	p := newcharacter(f, TG.curval);
	IF p # 0 THEN
		x := TG.fontinfo[5+TG.parambase[f]].int;
		s := TG.fontinfo[1+TG.parambase[f]].int/65536.0D0;
		tmp := TG.charbase[f]+TG.mem[p].hh.b1;
		a := TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
		doassignments;
		q := 0;
		f := TG.eqtb[11334-1].hh.rh;
		IF (TG.curcmd = 11) OR (TG.curcmd = 12) OR (TG.curcmd = 68) THEN
			q := newcharacter(f, TG.curchr)
		ELSE
			IF TG.curcmd = 16 THEN
				scancharnum;
				q := newcharacter(f, TG.curval);
			ELSE
				backinput
			END (* IF *)
		END (* IF *);
		IF q # 0 THEN
			t := TG.fontinfo[1+TG.parambase[f]].int/65536.0D0;
			i := TG.fontinfo[TG.charbase[f]+TG.mem[q].hh.b1].qqqq;
			w := TG.fontinfo[TG.widthbase[f]+i.b0].int;
			h := TG.fontinfo[TG.heightbase[f]+(i.b1) DIV 16].int;
			IF h # x THEN
				p := hpack(p, 0, 1);
				TG.mem[p+4].int := x-h;
			END (* IF *);
			delta := round((w-a)/2.0D0+h*t-x*s);
			r := newkern(delta);
			TG.mem[r].hh.b1 := 2;
			TG.mem[TG.curlist.tailfield].hh.rh := r;
			TG.mem[r].hh.rh := p;
			TG.curlist.tailfield := newkern(-a-delta);
			TG.mem[TG.curlist.tailfield].hh.b1 := 2;
			TG.mem[p].hh.rh := TG.curlist.tailfield;
			p := q;
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		TG.curlist.tailfield := p;
		TG.curlist.auxfield.hh.lh := 1000;
	END (* IF *);
END makeaccent;

PROCEDURE privileged*() : BOOLEAN;
BEGIN
	Debug("TMC.privileged");
	IF TG.curlist.modefield > 0 THEN
		RETURN TRUE
	ELSE
		reportillegalcase;
		RETURN FALSE;
	END (* IF *);
END privileged;

PROCEDURE itsallover*() : BOOLEAN;
(* LABEL : 10 *)
BEGIN
	Debug("TMC.itsallover");
	IF privileged() THEN
		IF (TG.memtop-2 = TG.pagetail) & (TG.curlist.headfield = TG.curlist.tailfield) & (TG.deadcycles = 0) THEN
			RETURN TRUE	(* GOTO 10 *)
		END (* IF *);
		backinput;
		TG.mem[TG.curlist.tailfield].hh.rh := newnullbox();
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.mem[TG.curlist.tailfield+1].int := TG.eqtb[13233-1].int;
		TG.mem[TG.curlist.tailfield].hh.rh := newglue(8);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(-1073741824);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		buildpage;
	END (* IF *);
	RETURN FALSE
(* 10 :  *)
END itsallover;

PROCEDURE issuemessage*;
VAR
	oldsetting : LONGINT;
	c : LONGINT;
	s : TG.strnumber;
BEGIN
	Debug("TMC.issuemessage");
	c := TG.curchr;
	TG.mem[TG.memtop-12].hh.rh := scantoks(FALSE, TRUE);
	oldsetting := TG.selector;
	TG.selector := 21;
	tokenshow(TG.defref);
	TG.selector := oldsetting;
	flushlist(TG.defref);
	IF TG.poolptr+1 > TG.poolsize THEN
		overflow(257, TG.poolsize-TG.initpoolptr)
	END (* IF *);
	s := makestring();
	IF c = 0 THEN
		IF TG.termoffset+(TG.strstart[s+1]-TG.strstart[s]) > TG.maxprintline-2 THEN
			println
		ELSE
			IF (TG.termoffset > 0) OR (TG.fileoffset > 0) THEN
				printchar(32)
			END (* IF *)
		END (* IF *);
		slowprint(s);
	ELSE
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(335);
		slowprint(s);
		IF TG.eqtb[10821-1].hh.rh # 0 THEN
			TG.useerrhelp := TRUE
		ELSE
			IF TG.longhelpseen THEN
				TG.helpptr := 1;
				TG.helpline[0] := 1226;
			ELSE
				IF TG.interaction < 3 THEN
					TG.longhelpseen := TRUE
				END (* IF *);
				TG.helpptr := 4;
				TG.helpline[3] := 1227;
				TG.helpline[2] := 1228;
				TG.helpline[1] := 1229;
				TG.helpline[0] := 1230;
			END (* IF *)
		END (* IF *);
		error;
		TG.useerrhelp := FALSE;
	END (* IF *);
	DEC(TG.strptr);
	TG.poolptr := TG.strstart[TG.strptr];
END issuemessage;

PROCEDURE initmath*;
(* LABEL : 21, 40, 45, 30 *)
VAR
	w : TG.scaled;
	l : TG.scaled;
	s : TG.scaled;
	p : TG.halfword;
	q : TG.halfword;
	f : TG.internalfontnumber;
	n : LONGINT;
	v : TG.scaled;
	d : TG.scaled;
	goto : SHORTINT;
	tmp : LONGINT;
BEGIN
	Debug("TMC.initmath");
	gettoken;
	IF (TG.curcmd = 3) & (TG.curlist.modefield > 0) THEN
		IF TG.curlist.headfield = TG.curlist.tailfield THEN
			popnest;
			w := -1073741823;
		ELSE
			linebreak(TG.eqtb[12670-1].int);
			v := TG.mem[TG.justbox+4].int+2*TG.fontinfo[6+TG.parambase[TG.eqtb[11334-1].hh.rh(*-1*)](*-1*)].int;
			w := -1073741823;
			p := TG.mem[TG.justbox+5].hh.rh;
			LOOP
			WHILE p # 0 DO
(* 21 :  *)
				LOOP
				LOOP
					IF (p >= TG.himemmin) THEN
						f := TG.mem[p].hh.b0;
						tmp := TG.charbase[f]+TG.mem[p].hh.b1;
						d := TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
						goto := 40;	EXIT	(* GOTO 40 *)
					END (* IF *);
					CASE TG.mem[p].hh.b0 OF
							0, 1, 2 : 	d := TG.mem[p+1].int;
											goto := 40;	EXIT	(* GOTO 40 *)
						| 6 : 	TG.mem[TG.memtop-12] := TG.mem[p+1];
									TG.mem[TG.memtop-12].hh.rh := TG.mem[p].hh.rh;
									p := TG.memtop-12;
									goto := 21;	EXIT	(* GOTO 21 *)
						| 11, 9 : 	d := TG.mem[p+1].int
						| 10 : 	q := TG.mem[p+1].hh.lh;
									d := TG.mem[q+1].int;
									IF TG.mem[TG.justbox+5].hh.b0 = 1 THEN
										IF (TG.mem[TG.justbox+5].hh.b1 = TG.mem[q].hh.b0) & (TG.mem[q+2].int # 0) THEN
											v := 1073741823
										END (* IF *);
									ELSE
										IF TG.mem[TG.justbox+5].hh.b0 = 2 THEN
											IF (TG.mem[TG.justbox+5].hh.b1 = TG.mem[q].hh.b1) & (TG.mem[q+3].int # 0) THEN
												v := 1073741823
											END (* IF *);
										END (* IF *)
									END (* IF *);
									IF TG.mem[p].hh.b1 >= 100 THEN
										goto := 40;	EXIT	(* GOTO 40 *)
									END (* IF *)
						| 8 : 	d := 0
					ELSE
						d := 0
					END (* CASE *);
					IF v < 1073741823 THEN
						v := v+d
					END (* IF *);
					goto := 45;	EXIT	(* GOTO 45 *)
				END; (* LOOP *)
				IF goto # 21 THEN
					EXIT
				END (* IF *)
				END; (* LOOP *)

(* 40 :  *)
				IF goto = 40 THEN
					IF v < 1073741823 THEN
						v := v+d;
						w := v;
					ELSE
						w := 1073741823;
						goto := 30;	EXIT	(* GOTO 30 *)
					END (* IF *)
				END; (* IF *)

(* 45 :  *)
				IF goto = 45 THEN
					p := TG.mem[p].hh.rh
				END; (* IF *)
			END (* WHILE *);
			EXIT
			END; (* LOOP *)

(* 30 :  *)
		END (* IF *);
		IF TG.eqtb[10812-1].hh.rh = 0 THEN
			IF (TG.eqtb[13247-1].int # 0) & (((TG.eqtb[12704-1].int >= 0) & (TG.curlist.pgfield+2 > TG.eqtb[12704-1].int)) OR (TG.curlist.pgfield+1 < -TG.eqtb[12704-1].int)) THEN
				l := TG.eqtb[13233-1].int-ABS(TG.eqtb[13247-1].int);
				IF TG.eqtb[13247-1].int > 0 THEN
					s := TG.eqtb[13247-1].int
				ELSE
					s := 0
				END (* IF *);
			ELSE
				l := TG.eqtb[13233-1].int;
				s := 0;
			END (* IF *)
		ELSE
			n := TG.mem[TG.eqtb[10812-1].hh.rh(*-1*)].hh.lh;
			IF TG.curlist.pgfield+2 >= n THEN
				p := TG.eqtb[10812-1].hh.rh+2*n
			ELSE
				p := TG.eqtb[10812-1].hh.rh+2*(TG.curlist.pgfield+2)
			END (* IF *);
			s := TG.mem[p-1].int;
			l := TG.mem[p].int;
		END (* IF *);
		pushmath(15);
		TG.curlist.modefield := 203;
		eqworddefine(12707, -1);
		eqworddefine(13243, w);
		eqworddefine(13244, l);
		eqworddefine(13245, s);
		IF TG.eqtb[10816-1].hh.rh # 0 THEN
			begintokenlist(TG.eqtb[10816-1].hh.rh, 9)
		END (* IF *);
		IF TG.nestptr = 1 THEN
			buildpage
		END (* IF *);
	ELSE
		backinput;
		pushmath(15);
		eqworddefine(12707, -1);
		IF TG.eqtb[10815-1].hh.rh # 0 THEN
			begintokenlist(TG.eqtb[10815-1].hh.rh, 8)
		END (* IF *);
	END (* IF *);
END initmath;

PROCEDURE indentinhmode*;
VAR
	p, q : TG.halfword;
BEGIN
	Debug("TMC.indentinhmode");
	IF TG.curchr > 0 THEN
		p := newnullbox();
		TG.mem[p+1].int := TG.eqtb[13230-1].int;
		IF ABS(TG.curlist.modefield) = 102 THEN
			TG.curlist.auxfield.hh.lh := 1000
		ELSE
			q := newnoad();
			TG.mem[q+1].hh.rh := 2;
			TG.mem[q+1].hh.lh := p;
			p := q;
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	END (* IF *);
END indentinhmode;

PROCEDURE headforvmode*;
BEGIN
	Debug("TMC.headforvmode");
	IF TG.curlist.modefield < 0 THEN
		IF TG.curcmd # 36 THEN
			offsave
		ELSE
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(682);
			printesc(518);
			print(1076);
			TG.helpptr := 2;
			TG.helpline[1] := 1077;
			TG.helpline[0] := 1078;
			error;
		END (* IF *)
	ELSE
		backinput;
		TG.curtok := TG.partoken;
		backinput;
		TG.curinput.indexfield := 4;
	END (* IF *);
END headforvmode;

PROCEDURE fixlanguage*;
VAR
	l : TG.ASCIIcode;
BEGIN
	Debug("TMC.fixlanguage");
	IF TG.eqtb[12713-1].int <= 0 THEN
		l := 0
	ELSE
		IF TG.eqtb[12713-1].int > 255 THEN
			l := 0
		ELSE
			l := TG.eqtb[12713-1].int
		END (* IF *)
	END (* IF *);
	IF l # TG.curlist.auxfield.hh.rh THEN
		newwhatsit(4, 2);
		TG.mem[TG.curlist.tailfield+1].hh.rh := l;
		TG.curlist.auxfield.hh.rh := l;
		TG.mem[TG.curlist.tailfield+1].hh.b0 := normmin(TG.eqtb[12714-1].int);
		TG.mem[TG.curlist.tailfield+1].hh.b1 := normmin(TG.eqtb[12715-1].int);
	END (* IF *);
END fixlanguage;

PROCEDURE doextension*;
VAR
	i, j, k : LONGINT;
	p, q, r : TG.halfword;
BEGIN
	Debug("TMC.doextension");
	CASE TG.curchr OF
		0 : 		newwritewhatsit(3);
		scanoptionalequals;
		scanfilename;
		TG.mem[TG.curlist.tailfield+1].hh.rh := TG.curname;
		TG.mem[TG.curlist.tailfield+2].hh.lh := TG.curarea;
		TG.mem[TG.curlist.tailfield+2].hh.rh := TG.curext;
		| 		1 : 		k := TG.curcs;
		newwritewhatsit(2);
		TG.curcs := k;
		p := scantoks(FALSE, FALSE);
		TG.mem[TG.curlist.tailfield+1].hh.rh := TG.defref;
		| 		2 : 		newwritewhatsit(2);
		TG.mem[TG.curlist.tailfield+1].hh.rh := 0;
		| 		3 : 		newwhatsit(3, 2);
		TG.mem[TG.curlist.tailfield+1].hh.lh := 0;
		p := scantoks(FALSE, TRUE);
		TG.mem[TG.curlist.tailfield+1].hh.rh := TG.defref;
		| 		4 : 		getxtoken;
		IF (TG.curcmd = 59) & (TG.curchr <= 2) THEN
			p := TG.curlist.tailfield;
			doextension;
			outwhat(TG.curlist.tailfield);
			flushnodelist(TG.curlist.tailfield);
			TG.curlist.tailfield := p;
			TG.mem[p].hh.rh := 0;
		ELSE
			backinput
		END (* IF *);
		| 		5 : 		IF ABS(TG.curlist.modefield) # 102 THEN
			reportillegalcase
		ELSE
			newwhatsit(4, 2);
			scanint;
			IF TG.curval <= 0 THEN
				TG.curlist.auxfield.hh.rh := 0
			ELSE
				IF TG.curval > 255 THEN
					TG.curlist.auxfield.hh.rh := 0
				ELSE
					TG.curlist.auxfield.hh.rh := TG.curval
				END (* IF *)
			END (* IF *);
			TG.mem[TG.curlist.tailfield+1].hh.rh := TG.curlist.auxfield.hh.rh;
			TG.mem[TG.curlist.tailfield+1].hh.b0 := normmin(TG.eqtb[12714-1].int);
			TG.mem[TG.curlist.tailfield+1].hh.b1 := normmin(TG.eqtb[12715-1].int);
		END (* IF *)
	ELSE
		confusion(1285)
	END (* CASE *);
END doextension;

PROCEDURE popalignment;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.popalignment");
	TG.mem[TG.curhead].hh.rh := TG.avail;
	TG.avail := TG.curhead;
	p := TG.alignptr;
	TG.curtail := TG.mem[p+4].hh.rh;
	TG.curhead := TG.mem[p+4].hh.lh;
	TG.alignstate := TG.mem[p+3].int;
	TG.curloop := TG.mem[p+2].int;
	TG.curspan := TG.mem[p+1].hh.rh;
	TG.mem[TG.memtop-8].hh.rh := TG.mem[p+1].hh.lh;
	TG.curalign := TG.mem[p].hh.lh;
	TG.alignptr := TG.mem[p].hh.rh;
	freenode(p, 5);
END popalignment;

PROCEDURE resumeafterdisplay;
BEGIN
	Debug("TMC.resumeafterdisplay");
	IF TG.curgroup # 15 THEN
		confusion(1163)
	END (* IF *);
	unsave;
	TG.curlist.pgfield := TG.curlist.pgfield+3;
	pushnest;
	TG.curlist.modefield := 102;
	TG.curlist.auxfield.hh.lh := 1000;
	IF TG.eqtb[12713-1].int <= 0 THEN
		TG.curlang := 0
	ELSE
		IF TG.eqtb[12713-1].int > 255 THEN
			TG.curlang := 0
		ELSE
			TG.curlang := TG.eqtb[12713-1].int
		END (* IF *)
	END (* IF *);
	TG.curlist.auxfield.hh.rh := TG.curlang;
	TG.curlist.pgfield := (normmin(TG.eqtb[12714-1].int)*64+normmin(TG.eqtb[12715-1].int))*65536+TG.curlang;
	getxtoken;
	IF TG.curcmd # 10 THEN
		backinput
	END (* IF *);
	IF TG.nestptr = 1 THEN
		buildpage
	END (* IF *);
END resumeafterdisplay;

PROCEDURE finalign;
VAR
	p, q, r, s, u, v : TG.halfword;
	t, w : TG.scaled;
	o : TG.scaled;
	n : TG.halfword;
	rulesave : TG.scaled;
	auxsave : TG.memoryword;
BEGIN
	Debug("TMC.finalign");
	IF TG.curgroup # 6 THEN
		confusion(909)
	END (* IF *);
	unsave;
	IF TG.curgroup # 6 THEN
		confusion(910)
	END (* IF *);
	unsave;
	IF TG.nest[TG.nestptr-1].modefield = 203 THEN
		o := TG.eqtb[13245-1].int
	ELSE
		o := 0
	END (* IF *);
	q := TG.mem[TG.mem[TG.memtop-8].hh.rh].hh.rh;
	REPEAT
		flushlist(TG.mem[q+3].int);
		flushlist(TG.mem[q+2].int);
		p := TG.mem[TG.mem[q].hh.rh].hh.rh;
		IF TG.mem[q+1].int = -1073741824 THEN
			TG.mem[q+1].int := 0;
			r := TG.mem[q].hh.rh;
			s := TG.mem[r+1].hh.lh;
			IF s # 0 THEN
				INC(TG.mem[0].hh.rh);
				deleteglueref(s);
				TG.mem[r+1].hh.lh := 0;
			END (* IF *);
		END (* IF *);
		IF TG.mem[q].hh.lh # TG.memtop-9 THEN
			t := TG.mem[q+1].int+TG.mem[TG.mem[TG.mem[q].hh.rh+1].hh.lh+1].int;
			r := TG.mem[q].hh.lh;
			s := TG.memtop-9;
			TG.mem[s].hh.lh := p;
			n := 1;
			REPEAT
				TG.mem[r+1].int := TG.mem[r+1].int-t;
				u := TG.mem[r].hh.lh;
				WHILE TG.mem[r].hh.rh > n DO
					s := TG.mem[s].hh.lh;
					n := TG.mem[TG.mem[s].hh.lh].hh.rh+1;
				END (* WHILE *);
				IF TG.mem[r].hh.rh < n THEN
					TG.mem[r].hh.lh := TG.mem[s].hh.lh;
					TG.mem[s].hh.lh := r;
					DEC(TG.mem[r].hh.rh);
					s := r;
				ELSE
					IF TG.mem[r+1].int > TG.mem[TG.mem[s].hh.lh+1].int THEN
						TG.mem[TG.mem[s].hh.lh+1].int := TG.mem[r+1].int
					END (* IF *);
					freenode(r, 2);
				END (* IF *);
				r := u;
			UNTIL r = TG.memtop-9;
		END (* IF *);
		TG.mem[q].hh.b0 := 13;
		TG.mem[q].hh.b1 := 0;
		TG.mem[q+3].int := 0;
		TG.mem[q+2].int := 0;
		TG.mem[q+5].hh.b1 := 0;
		TG.mem[q+5].hh.b0 := 0;
		TG.mem[q+6].int := 0;
		TG.mem[q+4].int := 0;
		q := p;
	UNTIL q = 0;
	TG.saveptr := TG.saveptr-2;
	TG.packbeginline := -TG.curlist.mlfield;
	IF TG.curlist.modefield = -1 THEN
		rulesave := TG.eqtb[13246-1].int;
		TG.eqtb[13246-1].int := 0;
		p := hpack(TG.mem[TG.memtop-8].hh.rh, TG.savestack[TG.saveptr+1].int, TG.savestack[TG.saveptr+0].int);
		TG.eqtb[13246-1].int := rulesave;
	ELSE
		q := TG.mem[TG.mem[TG.memtop-8].hh.rh].hh.rh;
		REPEAT
			TG.mem[q+3].int := TG.mem[q+1].int;
			TG.mem[q+1].int := 0;
			q := TG.mem[TG.mem[q].hh.rh].hh.rh;
		UNTIL q = 0;
		p := vpackage(TG.mem[TG.memtop-8].hh.rh, TG.savestack[TG.saveptr+1].int, TG.savestack[TG.saveptr+0].int, 1073741823);
		q := TG.mem[TG.mem[TG.memtop-8].hh.rh].hh.rh;
		REPEAT
			TG.mem[q+1].int := TG.mem[q+3].int;
			TG.mem[q+3].int := 0;
			q := TG.mem[TG.mem[q].hh.rh].hh.rh;
		UNTIL q = 0;
	END (* IF *);
	TG.packbeginline := 0;
	q := TG.mem[TG.curlist.headfield].hh.rh;
	s := TG.curlist.headfield;
	WHILE q # 0 DO
		IF ~(q >= TG.himemmin) THEN
			IF TG.mem[q].hh.b0 = 13 THEN
				IF TG.curlist.modefield = -1 THEN
					TG.mem[q].hh.b0 := 0;
					TG.mem[q+1].int := TG.mem[p+1].int;
				ELSE
					TG.mem[q].hh.b0 := 1;
					TG.mem[q+3].int := TG.mem[p+3].int;
				END (* IF *);
				TG.mem[q+5].hh.b1 := TG.mem[p+5].hh.b1;
				TG.mem[q+5].hh.b0 := TG.mem[p+5].hh.b0;
				TG.mem[q+6].gr := TG.mem[p+6].gr;
				TG.mem[q+4].int := o;
				r := TG.mem[TG.mem[q+5].hh.rh].hh.rh;
				s := TG.mem[TG.mem[p+5].hh.rh].hh.rh;
				REPEAT
					n := TG.mem[r].hh.b1;
					t := TG.mem[s+1].int;
					w := t;
					u := TG.memtop-4;
					WHILE n > 0 DO
						DEC(n);
						s := TG.mem[s].hh.rh;
						v := TG.mem[s+1].hh.lh;
						TG.mem[u].hh.rh := newglue(v);
						u := TG.mem[u].hh.rh;
						TG.mem[u].hh.b1 := 12;
						t := t+TG.mem[v+1].int;
						IF TG.mem[p+5].hh.b0 = 1 THEN
							IF TG.mem[v].hh.b0 = TG.mem[p+5].hh.b1 THEN
								t := t+round(TG.mem[p+6].gr*TG.mem[v+2].int)
							END (* IF *);
						ELSE
							IF TG.mem[p+5].hh.b0 = 2 THEN
								IF TG.mem[v].hh.b1 = TG.mem[p+5].hh.b1 THEN
									t := t-round(TG.mem[p+6].gr*TG.mem[v+3].int)
								END (* IF *);
							END (* IF *)
						END (* IF *);
						s := TG.mem[s].hh.rh;
						TG.mem[u].hh.rh := newnullbox();
						u := TG.mem[u].hh.rh;
						t := t+TG.mem[s+1].int;
						IF TG.curlist.modefield = -1 THEN
							TG.mem[u+1].int := TG.mem[s+1].int
						ELSE
							TG.mem[u].hh.b0 := 1;
							TG.mem[u+3].int := TG.mem[s+1].int;
						END (* IF *);
					END (* WHILE *);
					IF TG.curlist.modefield = -1 THEN
						TG.mem[r+3].int := TG.mem[q+3].int;
						TG.mem[r+2].int := TG.mem[q+2].int;
						IF t = TG.mem[r+1].int THEN
							TG.mem[r+5].hh.b0 := 0;
							TG.mem[r+5].hh.b1 := 0;
							TG.mem[r+6].gr := 0.0;
						ELSE
							IF t > TG.mem[r+1].int THEN
								TG.mem[r+5].hh.b0 := 1;
								IF TG.mem[r+6].int = 0 THEN
									TG.mem[r+6].gr := 0.0
								ELSE
									TG.mem[r+6].gr := (t-TG.mem[r+1].int)/TG.mem[r+6].int
								END (* IF *);
							ELSE
								TG.mem[r+5].hh.b1 := TG.mem[r+5].hh.b0;
								TG.mem[r+5].hh.b0 := 2;
								IF TG.mem[r+4].int = 0 THEN
									TG.mem[r+6].gr := 0.0
								ELSE
									IF (TG.mem[r+5].hh.b1 = 0) & (TG.mem[r+1].int-t > TG.mem[r+4].int) THEN
										TG.mem[r+6].gr := 1.0
									ELSE
										TG.mem[r+6].gr := (TG.mem[r+1].int-t)/TG.mem[r+4].int
									END (* IF *)
								END (* IF *);
							END (* IF *)
						END (* IF *);
						TG.mem[r+1].int := w;
						TG.mem[r].hh.b0 := 0;
					ELSE
						TG.mem[r+1].int := TG.mem[q+1].int;
						IF t = TG.mem[r+3].int THEN
							TG.mem[r+5].hh.b0 := 0;
							TG.mem[r+5].hh.b1 := 0;
							TG.mem[r+6].gr := 0.0;
						ELSE
							IF t > TG.mem[r+3].int THEN
								TG.mem[r+5].hh.b0 := 1;
								IF TG.mem[r+6].int = 0 THEN
									TG.mem[r+6].gr := 0.0
								ELSE
									TG.mem[r+6].gr := (t-TG.mem[r+3].int)/TG.mem[r+6].int
								END (* IF *);
							ELSE
								TG.mem[r+5].hh.b1 := TG.mem[r+5].hh.b0;
								TG.mem[r+5].hh.b0 := 2;
								IF TG.mem[r+4].int = 0 THEN
									TG.mem[r+6].gr := 0.0
								ELSE
									IF (TG.mem[r+5].hh.b1 = 0) & (TG.mem[r+3].int-t > TG.mem[r+4].int) THEN
										TG.mem[r+6].gr := 1.0
									ELSE
										TG.mem[r+6].gr := (TG.mem[r+3].int-t)/TG.mem[r+4].int
									END (* IF *)
								END (* IF *);
							END (* IF *)
						END (* IF *);
						TG.mem[r+3].int := w;
						TG.mem[r].hh.b0 := 1;
					END (* IF *);
					TG.mem[r+4].int := 0;
					IF u # TG.memtop-4 THEN
						TG.mem[u].hh.rh := TG.mem[r].hh.rh;
						TG.mem[r].hh.rh := TG.mem[TG.memtop-4].hh.rh;
						r := u;
					END (* IF *);
					r := TG.mem[TG.mem[r].hh.rh].hh.rh;
					s := TG.mem[TG.mem[s].hh.rh].hh.rh;
				UNTIL r = 0;
			ELSE
				IF TG.mem[q].hh.b0 = 2 THEN
					IF (TG.mem[q+1].int = -1073741824) THEN
						TG.mem[q+1].int := TG.mem[p+1].int
					END (* IF *);
					IF (TG.mem[q+3].int = -1073741824) THEN
						TG.mem[q+3].int := TG.mem[p+3].int
					END (* IF *);
					IF (TG.mem[q+2].int = -1073741824) THEN
						TG.mem[q+2].int := TG.mem[p+2].int
					END (* IF *);
					IF o # 0 THEN
						r := TG.mem[q].hh.rh;
						TG.mem[q].hh.rh := 0;
						q := hpack(q, 0, 1);
						TG.mem[q+4].int := o;
						TG.mem[q].hh.rh := r;
						TG.mem[s].hh.rh := q;
					END (* IF *);
				END (* IF *)
			END (* IF *)
		END (* IF *);
		s := q;
		q := TG.mem[q].hh.rh;
	END (* WHILE *);
	flushnodelist(p);
	popalignment;
	auxsave := TG.curlist.auxfield;
	p := TG.mem[TG.curlist.headfield].hh.rh;
	q := TG.curlist.tailfield;
	popnest;
	IF TG.curlist.modefield = 203 THEN
		doassignments;
		IF TG.curcmd # 3 THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(1164);
			TG.helpptr := 2;
			TG.helpline[1] := 889;
			TG.helpline[0] := 890;
			backerror;
		ELSE
			getxtoken;
			IF TG.curcmd # 3 THEN
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(1160);
				TG.helpptr := 2;
				TG.helpline[1] := 1161;
				TG.helpline[0] := 1162;
				backerror;
			END (* IF *);
		END (* IF *);
		popnest;
		TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(TG.eqtb[12674-1].int);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.mem[TG.curlist.tailfield].hh.rh := newparamglue(3);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		IF p # 0 THEN
			TG.curlist.tailfield := q
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(TG.eqtb[12675-1].int);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.mem[TG.curlist.tailfield].hh.rh := newparamglue(4);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.curlist.auxfield.int := auxsave.int;
		resumeafterdisplay;
	ELSE
		TG.curlist.auxfield := auxsave;
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		IF p # 0 THEN
			TG.curlist.tailfield := q
		END (* IF *);
		IF TG.curlist.modefield = 1 THEN
			buildpage
		END (* IF *);
	END (* IF *);
END finalign;

PROCEDURE initspan(p : TG.halfword);
BEGIN
	Debug("TMC.initspan");
	pushnest;
	IF TG.curlist.modefield = -102 THEN
		TG.curlist.auxfield.hh.lh := 1000
	ELSE
		TG.curlist.auxfield.int := -65536000;
		normalparagraph;
	END (* IF *);
	TG.curspan := p;
END initspan;

PROCEDURE initrow;
BEGIN
	Debug("TMC.initrow");
	pushnest;
	TG.curlist.modefield := (-103)-TG.curlist.modefield;
	IF TG.curlist.modefield = -102 THEN
		TG.curlist.auxfield.hh.lh := 0
	ELSE
		TG.curlist.auxfield.int := 0
	END (* IF *);
	TG.mem[TG.curlist.tailfield].hh.rh := newglue(TG.mem[TG.mem[TG.memtop-8].hh.rh+1].hh.lh);
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	TG.mem[TG.curlist.tailfield].hh.b1 := 12;
	TG.curalign := TG.mem[TG.mem[TG.memtop-8].hh.rh].hh.rh;
	TG.curtail := TG.curhead;
	initspan(TG.curalign);
END initrow;

PROCEDURE initcol;
BEGIN
	Debug("TMC.initcol");
	TG.mem[TG.curalign+5].hh.lh := TG.curcmd;
	IF TG.curcmd = 63 THEN
		TG.alignstate := 0
	ELSE
		backinput;
		begintokenlist(TG.mem[TG.curalign+3].int, 1);
	END (* IF *);
END initcol;

PROCEDURE alignpeek;
(* LABEL : 20 *)
VAR goto : SHORTINT;
BEGIN
	Debug("TMC.alignpeek");
(* 20 :  *)
	LOOP
		goto := -1;
		TG.alignstate := 1000000;
		REPEAT
			getxtoken;
		UNTIL TG.curcmd # 10;
		IF TG.curcmd = 34 THEN
			scanleftbrace;
			newsavelevel(7);
			IF TG.curlist.modefield = -1 THEN
				normalparagraph
			END (* IF *);
		ELSE
			IF TG.curcmd = 2 THEN
				finalign
			ELSE
				IF (TG.curcmd = 5) & (TG.curchr = 258) THEN
					goto := 20	(* GOTO 20 *)
				ELSE
					initrow;
					initcol;
				END (* IF *)
			END (* IF *)
		END (* IF *);
		IF goto # 20 THEN
			EXIT
		END (* IF *)
	END (* LOOP *)
END alignpeek;

PROCEDURE finrow;
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.finrow");
	IF TG.curlist.modefield = -102 THEN
		p := hpack(TG.mem[TG.curlist.headfield].hh.rh, 0, 1);
		popnest;
		appendtovlist(p);
		IF TG.curhead # TG.curtail THEN
			TG.mem[TG.curlist.tailfield].hh.rh := TG.mem[TG.curhead].hh.rh;
			TG.curlist.tailfield := TG.curtail;
		END (* IF *);
	ELSE
		p := vpackage(TG.mem[TG.curlist.headfield].hh.rh, 0, 1, 1073741823);
		popnest;
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		TG.curlist.tailfield := p;
		TG.curlist.auxfield.hh.lh := 1000;
	END (* IF *);
	TG.mem[p].hh.b0 := 13;
	TG.mem[p+6].int := 0;
	IF TG.eqtb[10820-1].hh.rh # 0 THEN
		begintokenlist(TG.eqtb[10820-1].hh.rh, 13)
	END (* IF *);
	alignpeek;
END finrow;

PROCEDURE fincol() : BOOLEAN;
(* LABEL : 10 *)
VAR
	p : TG.halfword;
	q, r : TG.halfword;
	s : TG.halfword;
	u : TG.halfword;
	w : TG.scaled;
	o : TG.glueord;
	n : TG.halfword;
BEGIN
	Debug("TMC.fincol");
	IF TG.curalign = 0 THEN
		confusion(903)
	END (* IF *);
	q := TG.mem[TG.curalign].hh.rh;
	IF q = 0 THEN
		confusion(903)
	END (* IF *);
	IF TG.alignstate < 500000 THEN
		fatalerror(592)
	END (* IF *);
	p := TG.mem[q].hh.rh;
	IF (p = 0) & (TG.mem[TG.curalign+5].hh.lh < 257) THEN
		IF TG.curloop # 0 THEN
			TG.mem[q].hh.rh := newnullbox();
			p := TG.mem[q].hh.rh;
			TG.mem[p].hh.lh := TG.memtop-9;
			TG.mem[p+1].int := -1073741824;
			TG.curloop := TG.mem[TG.curloop].hh.rh;
			q := TG.memtop-4;
			r := TG.mem[TG.curloop+3].int;
			WHILE r # 0 DO
				TG.mem[q].hh.rh := getavail();
				q := TG.mem[q].hh.rh;
				TG.mem[q].hh.lh := TG.mem[r].hh.lh;
				r := TG.mem[r].hh.rh;
			END (* WHILE *);
			TG.mem[q].hh.rh := 0;
			TG.mem[p+3].int := TG.mem[TG.memtop-4].hh.rh;
			q := TG.memtop-4;
			r := TG.mem[TG.curloop+2].int;
			WHILE r # 0 DO
				TG.mem[q].hh.rh := getavail();
				q := TG.mem[q].hh.rh;
				TG.mem[q].hh.lh := TG.mem[r].hh.lh;
				r := TG.mem[r].hh.rh;
			END (* WHILE *);
			TG.mem[q].hh.rh := 0;
			TG.mem[p+2].int := TG.mem[TG.memtop-4].hh.rh;
			TG.curloop := TG.mem[TG.curloop].hh.rh;
			TG.mem[p].hh.rh := newglue(TG.mem[TG.curloop+1].hh.lh);
		ELSE
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(904);
			printesc(893);
			TG.helpptr := 3;
			TG.helpline[2] := 905;
			TG.helpline[1] := 906;
			TG.helpline[0] := 907;
			TG.mem[TG.curalign+5].hh.lh := 257;
			error;
		END (* IF *)
	END (* IF *);
	IF TG.mem[TG.curalign+5].hh.lh # 256 THEN
		unsave;
		newsavelevel(6);
		IF TG.curlist.modefield = -102 THEN
			TG.adjusttail := TG.curtail;
			u := hpack(TG.mem[TG.curlist.headfield].hh.rh, 0, 1);
			w := TG.mem[u+1].int;
			TG.curtail := TG.adjusttail;
			TG.adjusttail := 0;
		ELSE
			u := vpackage(TG.mem[TG.curlist.headfield].hh.rh, 0, 1, 0);
			w := TG.mem[u+3].int;
		END (* IF *);
		n := 0;
		IF TG.curspan # TG.curalign THEN
			q := TG.curspan;
			REPEAT
				INC(n);
				q := TG.mem[TG.mem[q].hh.rh].hh.rh;
			UNTIL q = TG.curalign;
			IF n > 255 THEN
				confusion(908)
			END (* IF *);
			q := TG.curspan;
			WHILE TG.mem[TG.mem[q].hh.lh].hh.rh < n DO
				q := TG.mem[q].hh.lh
			END (* WHILE *);
			IF TG.mem[TG.mem[q].hh.lh].hh.rh > n THEN
				s := getnode(2);
				TG.mem[s].hh.lh := TG.mem[q].hh.lh;
				TG.mem[s].hh.rh := n;
				TG.mem[q].hh.lh := s;
				TG.mem[s+1].int := w;
			ELSE
				IF TG.mem[TG.mem[q].hh.lh+1].int < w THEN
					TG.mem[TG.mem[q].hh.lh+1].int := w
				END (* IF *)
			END (* IF *);
		ELSE
			IF w > TG.mem[TG.curalign+1].int THEN
				TG.mem[TG.curalign+1].int := w
			END (* IF *)
		END (* IF *);
		TG.mem[u].hh.b0 := 13;
		TG.mem[u].hh.b1 := n;
		IF TG.totalstretch[3] # 0 THEN
			o := 3
		ELSE
			IF TG.totalstretch[2] # 0 THEN
				o := 2
			ELSE
				IF TG.totalstretch[1] # 0 THEN
					o := 1
				ELSE
					o := 0
				END (* IF *)
			END (* IF *)
		END (* IF *);
		TG.mem[u+5].hh.b1 := o;
		TG.mem[u+6].int := TG.totalstretch[o];
		IF TG.totalshrink[3] # 0 THEN
			o := 3
		ELSE
			IF TG.totalshrink[2] # 0 THEN
				o := 2
			ELSE
				IF TG.totalshrink[1] # 0 THEN
					o := 1
				ELSE
					o := 0
				END (* IF *)
			END (* IF *)
		END (* IF *);
		TG.mem[u+5].hh.b0 := o;
		TG.mem[u+4].int := TG.totalshrink[o];
		popnest;
		TG.mem[TG.curlist.tailfield].hh.rh := u;
		TG.curlist.tailfield := u;
		TG.mem[TG.curlist.tailfield].hh.rh := newglue(TG.mem[TG.mem[TG.curalign].hh.rh+1].hh.lh);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.mem[TG.curlist.tailfield].hh.b1 := 12;
		IF TG.mem[TG.curalign+5].hh.lh >= 257 THEN
			RETURN TRUE	(* GOTO 10 *)
		END (* IF *);
		initspan(p);
	END (* IF *);
	TG.alignstate := 1000000;
	REPEAT
		getxtoken;
	UNTIL TG.curcmd # 10;
	TG.curalign := p;
	initcol;
	RETURN FALSE
(* 10 :  *)
END fincol;

PROCEDURE doendv*;
BEGIN
	Debug("TMC.doendv");
	IF TG.curgroup = 6 THEN
		endgraf;
		IF fincol() THEN
			finrow
		END (* IF *);
	ELSE
		offsave
	END (* IF *);
END doendv;

PROCEDURE scanbox*(boxcontext : LONGINT);
BEGIN
	Debug("TMC.scanbox");
	REPEAT
		getxtoken;
	UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
	IF TG.curcmd = 20 THEN
		beginbox(boxcontext)
	ELSE
		IF (boxcontext >= 1073742337) & ((TG.curcmd = 36) OR (TG.curcmd = 35)) THEN
			TG.curbox := scanrulespec();
			boxend(boxcontext);
		ELSE
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(1070);
			TG.helpptr := 3;
			TG.helpline[2] := 1071;
			TG.helpline[1] := 1072;
			TG.helpline[0] := 1073;
			backerror;
		END (* IF *)
	END (* IF *);
END scanbox;

PROCEDURE prefixedcommand*;
(* LABEL : 30, 10 *)
VAR
	a : TG.smallnumber;
	f : TG.internalfontnumber;
	j : TG.halfword;
	k : TG.fontindex;
	p, q : TG.halfword;
	n : LONGINT;
	e : BOOLEAN;
BEGIN
	Debug("TMC.prefixedcommand");
	LOOP
	a := 0;
	WHILE TG.curcmd = 93 DO
		IF ~ODD(a DIV TG.curchr) THEN
			a := a+TG.curchr
		END (* IF *);
		REPEAT
			getxtoken;
		UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
		IF TG.curcmd <= 70 THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(1173);
			printcmdchr(TG.curcmd, TG.curchr);
			printchar(39);
			TG.helpptr := 1;
			TG.helpline[0] := 1174;
			backerror;
			RETURN	(* GOTO 10 *)
		END (* IF *);
	END (* WHILE *);
	IF (TG.curcmd # 97) & (a MOD 4 # 0) THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(682);
		printesc(1165);
		print(1175);
		printesc(1166);
		print(1176);
		printcmdchr(TG.curcmd, TG.curchr);
		printchar(39);
		TG.helpptr := 1;
		TG.helpline[0] := 1177;
		error;
	END (* IF *);
	IF TG.eqtb[12706-1].int # 0 THEN
		IF TG.eqtb[12706-1].int < 0 THEN
			IF (a >= 4) THEN
				a := a-4
			END (* IF *);
		ELSE
			IF ~(a >= 4) THEN
				a := a+4
			END (* IF *);
		END (* IF *)
	END (* IF *);
	CASE TG.curcmd OF
		87 : 		IF (a >= 4) THEN
			geqdefine(11334, 120, TG.curchr)
		ELSE
			eqdefine(11334, 120, TG.curchr)
		END (* IF *)
		| 		97 : 		IF ODD(TG.curchr) & ~(a >= 4) & (TG.eqtb[12706-1].int >= 0) THEN
			a := a+4
		END (* IF *);
		e := (TG.curchr >= 2);
		getrtoken;
		p := TG.curcs;
		q := scantoks(TRUE, e);
		IF (a >= 4) THEN
			geqdefine(p, 111+(a MOD 4), TG.defref)
		ELSE
			eqdefine(p, 111+(a MOD 4), TG.defref)
		END (* IF *);
		| 		94 : 		n := TG.curchr;
		getrtoken;
		p := TG.curcs;
		IF n = 0 THEN
			REPEAT
				gettoken;
			UNTIL TG.curcmd # 10;
			IF TG.curtok = 3133 THEN
				gettoken;
				IF TG.curcmd = 10 THEN
					gettoken
				END (* IF *);
			END (* IF *);
		ELSE
			gettoken;
			q := TG.curtok;
			gettoken;
			backinput;
			TG.curtok := q;
			backinput;
		END (* IF *);
		IF TG.curcmd >= 111 THEN
			INC(TG.mem[TG.curchr].hh.lh)
		END (* IF *);
		IF (a >= 4) THEN
			geqdefine(p, TG.curcmd, TG.curchr)
		ELSE
			eqdefine(p, TG.curcmd, TG.curchr)
		END (* IF *);
		| 		95 : 		n := TG.curchr;
		getrtoken;
		p := TG.curcs;
		IF (a >= 4) THEN
			geqdefine(p, 0, 256)
		ELSE
			eqdefine(p, 0, 256)
		END (* IF *);
		scanoptionalequals;
		CASE n OF
			0 : 			scancharnum;
			IF (a >= 4) THEN
				geqdefine(p, 68, TG.curval)
			ELSE
				eqdefine(p, 68, TG.curval)
			END (* IF *);
			| 			1 : 			scanfifteenbitint;
			IF (a >= 4) THEN
				geqdefine(p, 69, TG.curval)
			ELSE
				eqdefine(p, 69, TG.curval)
			END (* IF *);
		ELSE
			scaneightbitint;
			CASE n OF
				2 : 				IF (a >= 4) THEN
					geqdefine(p, 73, 12718+TG.curval)
				ELSE
					eqdefine(p, 73, 12718+TG.curval)
				END (* IF *)
				| 				3 : 				IF (a >= 4) THEN
					geqdefine(p, 74, 13251+TG.curval)
				ELSE
					eqdefine(p, 74, 13251+TG.curval)
				END (* IF *)
				| 				4 : 				IF (a >= 4) THEN
					geqdefine(p, 75, 10300+TG.curval)
				ELSE
					eqdefine(p, 75, 10300+TG.curval)
				END (* IF *)
				| 				5 : 				IF (a >= 4) THEN
					geqdefine(p, 76, 10556+TG.curval)
				ELSE
					eqdefine(p, 76, 10556+TG.curval)
				END (* IF *)
				| 				6 : 				IF (a >= 4) THEN
					geqdefine(p, 72, 10822+TG.curval)
				ELSE
					eqdefine(p, 72, 10822+TG.curval)
				END (* IF *)
			END (* CASE *);
		END (* CASE *);
		| 		96 : 		scanint;
		n := TG.curval;
		IF ~scankeyword(836) THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(1067);
			TG.helpptr := 2;
			TG.helpline[1] := 1194;
			TG.helpline[0] := 1195;
			error;
		END (* IF *);
		getrtoken;
		p := TG.curcs;
		readtoks(n, p);
		IF (a >= 4) THEN
			geqdefine(p, 111, TG.curval)
		ELSE
			eqdefine(p, 111, TG.curval)
		END (* IF *);
		| 		71, 72 : 		q := TG.curcs;
		IF TG.curcmd = 71 THEN
			scaneightbitint;
			p := 10822+TG.curval;
		ELSE
			p := TG.curchr
		END (* IF *);
		scanoptionalequals;
		REPEAT
			getxtoken;
		UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
		IF TG.curcmd # 1 THEN
			IF TG.curcmd = 71 THEN
				scaneightbitint;
				TG.curcmd := 72;
				TG.curchr := 10822+TG.curval;
			END (* IF *);
			IF TG.curcmd = 72 THEN
				q := TG.eqtb[TG.curchr-1].hh.rh;
				IF q = 0 THEN
					IF (a >= 4) THEN
						geqdefine(p, 101, 0)
					ELSE
						eqdefine(p, 101, 0)
					END (* IF *)
				ELSE
					INC(TG.mem[q].hh.lh);
					IF (a >= 4) THEN
						geqdefine(p, 111, q)
					ELSE
						eqdefine(p, 111, q)
					END (* IF *);
				END (* IF *);
				EXIT	(* GOTO 30 *)
			END (* IF *);
		END (* IF *);
		backinput;
		TG.curcs := q;
		q := scantoks(FALSE, FALSE);
		IF TG.mem[TG.defref].hh.rh = 0 THEN
			IF (a >= 4) THEN
				geqdefine(p, 101, 0)
			ELSE
				eqdefine(p, 101, 0)
			END (* IF *);
			TG.mem[TG.defref].hh.rh := TG.avail;
			TG.avail := TG.defref;
		ELSE
			IF p = 10813 THEN
				TG.mem[q].hh.rh := getavail();
				q := TG.mem[q].hh.rh;
				TG.mem[q].hh.lh := 637;
				q := getavail();
				TG.mem[q].hh.lh := 379;
				TG.mem[q].hh.rh := TG.mem[TG.defref].hh.rh;
				TG.mem[TG.defref].hh.rh := q;
			END (* IF *);
			IF (a >= 4) THEN
				geqdefine(p, 111, TG.defref)
			ELSE
				eqdefine(p, 111, TG.defref)
			END (* IF *);
		END (* IF *);
		| 		73 : 		p := TG.curchr;
		scanoptionalequals;
		scanint;
		IF (a >= 4) THEN
			geqworddefine(p, TG.curval)
		ELSE
			eqworddefine(p, TG.curval)
		END (* IF *);
		| 		74 : 		p := TG.curchr;
		scanoptionalequals;
		scandimen(FALSE, FALSE, FALSE);
		IF (a >= 4) THEN
			geqworddefine(p, TG.curval)
		ELSE
			eqworddefine(p, TG.curval)
		END (* IF *);
		| 		75, 76 : 		p := TG.curchr;
		n := TG.curcmd;
		scanoptionalequals;
		IF n = 76 THEN
			scanglue(3)
		ELSE
			scanglue(2)
		END (* IF *);
		trapzeroglue;
		IF (a >= 4) THEN
			geqdefine(p, 117, TG.curval)
		ELSE
			eqdefine(p, 117, TG.curval)
		END (* IF *);
		| 		85 : 		IF TG.curchr = 11383 THEN
			n := 15
		ELSE
			IF TG.curchr = 12407 THEN
				n := 32768
			ELSE
				IF TG.curchr = 12151 THEN
					n := 32767
				ELSE
					IF TG.curchr = 12974 THEN
						n := 16777215
					ELSE
						n := 255
					END (* IF *)
				END (* IF *)
			END (* IF *)
		END (* IF *);
		p := TG.curchr;
		scancharnum;
		p := p+TG.curval;
		scanoptionalequals;
		scanint;
		IF ((TG.curval < 0) & (p < 12974)) OR (TG.curval > n) THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(1196);
			printint(TG.curval);
			IF p < 12974 THEN
				print(1197)
			ELSE
				print(1198)
			END (* IF *);
			printint(n);
			TG.helpptr := 1;
			TG.helpline[0] := 1199;
			error;
			TG.curval := 0;
		END (* IF *);
		IF p < 12407 THEN
			IF (a >= 4) THEN
				geqdefine(p, 120, TG.curval)
			ELSE
				eqdefine(p, 120, TG.curval)
			END (* IF *)
		ELSE
			IF p < 12974 THEN
				IF (a >= 4) THEN
					geqdefine(p, 120, TG.curval)
				ELSE
					eqdefine(p, 120, TG.curval)
				END (* IF *)
			ELSE
				IF (a >= 4) THEN
					geqworddefine(p, TG.curval)
				ELSE
					eqworddefine(p, TG.curval)
				END (* IF *)
			END (* IF *)
		END (* IF *);
		| 		86 : 		p := TG.curchr;
		scanfourbitint;
		p := p+TG.curval;
		scanoptionalequals;
		scanfontident;
		IF (a >= 4) THEN
			geqdefine(p, 120, TG.curval)
		ELSE
			eqdefine(p, 120, TG.curval)
		END (* IF *);
		| 		89, 90, 91, 92 : 		doregistercommand(a)
		| 		98 : 		scaneightbitint;
		IF (a >= 4) THEN
			n := 256+TG.curval
		ELSE
			n := TG.curval
		END (* IF *);
		scanoptionalequals;
		IF TG.setboxallowed THEN
			scanbox(1073741824+n)
		ELSE
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(677);
			printesc(533);
			TG.helpptr := 2;
			TG.helpline[1] := 1205;
			TG.helpline[0] := 1206;
			error;
		END (* IF *);
		| 		79 : 		alteraux
		| 		80 : 		alterprevgraf
		| 		81 : 		alterpagesofar
		| 		82 : 		alterinteger
		| 		83 : 		alterboxdimen
		| 		84 : 		scanoptionalequals;
		scanint;
		n := TG.curval;
		IF n <= 0 THEN
			p := 0
		ELSE
			p := getnode(2*n+1);
			TG.mem[p].hh.lh := n;
			FOR j := 1 TO n DO
				scandimen(FALSE, FALSE, FALSE);
				TG.mem[p+2*j-1].int := TG.curval;
				scandimen(FALSE, FALSE, FALSE);
				TG.mem[p+2*j].int := TG.curval;
			END (* FOR *);
		END (* IF *);
		IF (a >= 4) THEN
			geqdefine(10812, 118, p)
		ELSE
			eqdefine(10812, 118, p)
		END (* IF *);
		| 99 : 	IF TG.curchr = 1 THEN
						IF TG.INITEX THEN
							newpatterns;
							EXIT;	(* GOTO 30 *)
						END; (* IF *)
						IF TG.interaction = 3 THEN
						END (* IF *);
						printnl(262);
						print(1210);
						TG.helpptr := 0;
						error;
						REPEAT
							gettoken;
						UNTIL TG.curcmd = 2;
						RETURN	(* GOTO 10 *)
					ELSE
						newhyphexceptions;
						EXIT	(* GOTO 30 *)
					END (* IF *)
		| 		77 : 		findfontdimen(TRUE);
		k := TG.curval;
		scanoptionalequals;
		scandimen(FALSE, FALSE, FALSE);
		TG.fontinfo[k].int := TG.curval;
		| 		78 : 		n := TG.curchr;
		scanfontident;
		f := TG.curval;
		scanoptionalequals;
		scanint;
		IF n = 0 THEN
			TG.hyphenchar[f] := TG.curval
		ELSE
			TG.skewchar[f] := TG.curval
		END (* IF *);
		| 		88 : 		newfont(a)
		| 		100 : 		newinteraction
	ELSE
		confusion(1172)
	END (* CASE *);
	EXIT
	END; (* LOOP *)

(* 30 :  *)
	IF TG.aftertoken # 0 THEN
		TG.curtok := TG.aftertoken;
		backinput;
		TG.aftertoken := 0;
	END (* IF *)
(* 10 :  *)
END prefixedcommand;

PROCEDURE doassignments;
(* LABEL : 10 *)
BEGIN
	Debug("TMC.doassignments");
	WHILE TRUE DO
		REPEAT
			getxtoken;
		UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
		IF TG.curcmd <= 70 THEN
			RETURN	(* GOTO 10 *)
		END (* IF *);
		TG.setboxallowed := FALSE;
		prefixedcommand;
		TG.setboxallowed := TRUE;
	END (* WHILE *);
(* 10 :  *)
END doassignments;

PROCEDURE deletelast*;
(* LABEL : 10 *)
VAR
	p, q : TG.halfword;
	m : TG.quarterword;
BEGIN
	Debug("TMC.deletelast");
	IF (TG.curlist.modefield = 1) & (TG.curlist.tailfield = TG.curlist.headfield) THEN
		IF (TG.curchr # 10) OR (TG.lastglue # 262143) THEN
			youcant;
			TG.helpptr := 2;
			TG.helpline[1] := 1065;
			TG.helpline[0] := 1081;
			IF TG.curchr = 11 THEN
				TG.helpline[0] := (1082)
			ELSE
				IF TG.curchr # 10 THEN
					TG.helpline[0] := (1083)
				END (* IF *)
			END (* IF *);
			error;
		END (* IF *);
	ELSE
		IF ~(TG.curlist.tailfield >= TG.himemmin) THEN
			IF TG.mem[TG.curlist.tailfield].hh.b0 = TG.curchr THEN
				q := TG.curlist.headfield;
				REPEAT
					p := q;
					IF ~(q >= TG.himemmin) THEN
						IF TG.mem[q].hh.b0 = 7 THEN
							FOR m := 1 TO TG.mem[q].hh.b1 DO
								p := TG.mem[p].hh.rh
							END (* FOR *);
							IF p = TG.curlist.tailfield THEN
								RETURN	(* GOTO 10 *)
							END (* IF *);
						END (* IF *)
					END (* IF *);
					q := TG.mem[p].hh.rh;
				UNTIL q = TG.curlist.tailfield;
				TG.mem[p].hh.rh := 0;
				flushnodelist(TG.curlist.tailfield);
				TG.curlist.tailfield := p;
			END (* IF *)
		END (* IF *);
	END (* IF *);
(* 10 :  *)
END deletelast;

PROCEDURE cserror*;
BEGIN
	Debug("TMC.cserror");
	IF TG.interaction = 3 THEN

	END (* IF *);
	printnl(262);
	print(773);
	printesc(502);
	TG.helpptr := 1;
	TG.helpline[0] := 1120;
	error;
END cserror;

PROCEDURE begininsertoradjust*;
BEGIN
	Debug("TMC.begininsertoradjust");
	IF TG.curcmd = 38 THEN
		TG.curval := 255
	ELSE
		scaneightbitint;
		IF TG.curval = 255 THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(1079);
			printesc(327);
			printint(255);
			TG.helpptr := 1;
			TG.helpline[0] := 1080;
			error;
			TG.curval := 0;
		END (* IF *);
	END (* IF *);
	TG.savestack[TG.saveptr+0].int := TG.curval;
	INC(TG.saveptr);
	newsavelevel(11);
	scanleftbrace;
	normalparagraph;
	pushnest;
	TG.curlist.modefield := -1;
	TG.curlist.auxfield.int := -65536000;
END begininsertoradjust;

PROCEDURE appendglue*;
VAR
	s : TG.smallnumber;
BEGIN
	Debug("TMC.appendglue");
	s := TG.curchr;
	CASE s OF
			0 : 	TG.curval := 4
		| 1 : 	TG.curval := 8
		| 2 : 	TG.curval := 12
		| 3 : 	TG.curval := 16
		| 4 : 	scanglue(2)
		| 5 : 	scanglue(3)
	END (* CASE *);
	TG.mem[TG.curlist.tailfield].hh.rh := newglue(TG.curval);
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	IF s >= 4 THEN
		DEC(TG.mem[TG.curval].hh.rh);
		IF s > 4 THEN
			TG.mem[TG.curlist.tailfield].hh.b1 := 99
		END (* IF *);
	END (* IF *);
END appendglue;

PROCEDURE boxend(boxcontext : LONGINT);
VAR
	p : TG.halfword;
BEGIN
	Debug("TMC.boxend");
	IF boxcontext < 1073741824 THEN
		IF TG.curbox # 0 THEN
			TG.mem[TG.curbox+4].int := boxcontext;
			IF ABS(TG.curlist.modefield) = 1 THEN
				appendtovlist(TG.curbox);
				IF TG.adjusttail # 0 THEN
					IF TG.memtop-5 # TG.adjusttail THEN
						TG.mem[TG.curlist.tailfield].hh.rh := TG.mem[TG.memtop-5].hh.rh;
						TG.curlist.tailfield := TG.adjusttail;
					END (* IF *);
					TG.adjusttail := 0;
				END (* IF *);
				IF TG.curlist.modefield > 0 THEN
					buildpage
				END (* IF *);
			ELSE
				IF ABS(TG.curlist.modefield) = 102 THEN
					TG.curlist.auxfield.hh.lh := 1000
				ELSE
					p := newnoad();
					TG.mem[p+1].hh.rh := 2;
					TG.mem[p+1].hh.lh := TG.curbox;
					TG.curbox := p;
				END (* IF *);
				TG.mem[TG.curlist.tailfield].hh.rh := TG.curbox;
				TG.curlist.tailfield := TG.curbox;
			END (* IF *);
		END (* IF *);
	ELSE
		IF boxcontext < 1073742336 THEN
			IF boxcontext < 1073742080 THEN
				eqdefine(-1073730746+boxcontext, 119, TG.curbox)
			ELSE
				geqdefine(-1073731002+boxcontext, 119, TG.curbox)
			END (* IF *)
		ELSE
			IF TG.curbox # 0 THEN
				IF boxcontext > 1073742336 THEN
					REPEAT
						getxtoken;
					UNTIL (TG.curcmd # 10) & (TG.curcmd # 0);
					IF ((TG.curcmd = 26) & (ABS(TG.curlist.modefield) # 1)) OR ((TG.curcmd = 27) & (ABS(TG.curlist.modefield) = 1)) OR
						 ((TG.curcmd = 28) & (ABS(TG.curlist.modefield) = 203)) THEN
						appendglue;
						TG.mem[TG.curlist.tailfield].hh.b1 := boxcontext-(1073742237);
						TG.mem[TG.curlist.tailfield+1].hh.rh := TG.curbox;
					ELSE
						IF TG.interaction = 3 THEN

						END (* IF *);
						printnl(262);
						print(1060);
						TG.helpptr := 3;
						TG.helpline[2] := 1061;
						TG.helpline[1] := 1062;
						TG.helpline[0] := 1063;
						backerror;
						flushnodelist(TG.curbox);
					END (* IF *);
				ELSE
					shipout(TG.curbox)
				END (* IF *)
			END (* IF *)
		END (* IF *)
	END (* IF *);
END boxend;

PROCEDURE beginbox*(boxcontext : LONGINT);
(* LABEL : 10, 30 *)
VAR
	p, q : TG.halfword;
	m : TG.quarterword;
	k : TG.halfword;
	n : TG.eightbits;
BEGIN
	Debug("TMC.beginbox");
	CASE TG.curchr OF
		0 : 		scaneightbitint;
		TG.curbox := TG.eqtb[11078+TG.curval-1].hh.rh;
		TG.eqtb[11078+TG.curval-1].hh.rh := 0;
		| 		1 : 		scaneightbitint;
		TG.curbox := copynodelist(TG.eqtb[11078+TG.curval-1].hh.rh);
		| 		2 : 		TG.curbox := 0;
		IF ABS(TG.curlist.modefield) = 203 THEN
			youcant;
			TG.helpptr := 1;
			TG.helpline[0] := 1064;
			error;
		ELSE
			IF (TG.curlist.modefield = 1) & (TG.curlist.headfield = TG.curlist.tailfield) THEN
				youcant;
				TG.helpptr := 2;
				TG.helpline[1] := 1065;
				TG.helpline[0] := 1066;
				error;
			ELSE
				IF ~(TG.curlist.tailfield >= TG.himemmin) THEN
					IF (TG.mem[TG.curlist.tailfield].hh.b0 = 0) OR (TG.mem[TG.curlist.tailfield].hh.b0 = 1) THEN
						q := TG.curlist.headfield;
						LOOP
							REPEAT
								p := q;
								IF ~(q >= TG.himemmin) THEN
									IF TG.mem[q].hh.b0 = 7 THEN
										FOR m := 1 TO TG.mem[q].hh.b1 DO
											p := TG.mem[p].hh.rh
										END (* FOR *);
										IF p = TG.curlist.tailfield THEN
											EXIT	(* GOTO 30 *)
										END (* IF *);
									END (* IF *)
								END (* IF *);
								q := TG.mem[p].hh.rh;
							UNTIL q = TG.curlist.tailfield;
							TG.curbox := TG.curlist.tailfield;
							TG.mem[TG.curbox+4].int := 0;
							TG.curlist.tailfield := p;
							TG.mem[p].hh.rh := 0;
							EXIT
						END; (* LOOP *)
(* 30 :  *)

					END (* IF *)
				END (* IF *);
			END (* IF *)
		END (* IF *);
		| 		3 : 		scaneightbitint;
		n := TG.curval;
		IF ~scankeyword(836) THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1067);
			TG.helpptr := 2;
			TG.helpline[1] := 1068;
			TG.helpline[0] := 1069;
			error;
		END (* IF *);
		scandimen(FALSE, FALSE, FALSE);
		TG.curbox := vsplit(n, TG.curval);
	ELSE
		k := TG.curchr-4;
		TG.savestack[TG.saveptr+0].int := boxcontext;
		IF k = 102 THEN
			IF (boxcontext < 1073741824) & (ABS(TG.curlist.modefield) = 1) THEN
				scanspec(3, TRUE)
			ELSE
				scanspec(2, TRUE)
			END (* IF *)
		ELSE
			IF k = 1 THEN
				scanspec(4, TRUE)
			ELSE
				scanspec(5, TRUE);
				k := 1;
			END (* IF *);
			normalparagraph;
		END (* IF *);
		pushnest;
		TG.curlist.modefield := -k;
		IF k = 1 THEN
			TG.curlist.auxfield.int := -65536000;
			IF TG.eqtb[10818-1].hh.rh # 0 THEN
				begintokenlist(TG.eqtb[10818-1].hh.rh, 11)
			END (* IF *);
		ELSE
			TG.curlist.auxfield.hh.lh := 1000;
			IF TG.eqtb[10817-1].hh.rh # 0 THEN
				begintokenlist(TG.eqtb[10817-1].hh.rh, 10)
			END (* IF *);
		END (* IF *);
		RETURN	(* GOTO 10 *)
	END (* CASE *);
	boxend(boxcontext);
(* 10 :  *)
END beginbox;

PROCEDURE appendpenalty*;
BEGIN
	Debug("TMC.appendpenalty");
	scanint;
	TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(TG.curval);
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	IF TG.curlist.modefield = 1 THEN
		buildpage
	END (* IF *);
END appendpenalty;

PROCEDURE appendkern*;
VAR
	s : TG.quarterword;
BEGIN
	Debug("TMC.appendkern");
	s := TG.curchr;
	scandimen(s = 99, FALSE, FALSE);
	TG.mem[TG.curlist.tailfield].hh.rh := newkern(TG.curval);
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	TG.mem[TG.curlist.tailfield].hh.b1 := s;
END appendkern;

PROCEDURE appenditaliccorrection*;
(* LABEL : 10 *)
VAR
	p : TG.halfword;
	f : TG.internalfontnumber;
	tmp : LONGINT;
BEGIN
	Debug("TMC.appenditaliccorrection");
	IF TG.curlist.tailfield # TG.curlist.headfield THEN
		IF (TG.curlist.tailfield >= TG.himemmin) THEN
			p := TG.curlist.tailfield
		ELSE
			IF TG.mem[TG.curlist.tailfield].hh.b0 = 6 THEN
				p := TG.curlist.tailfield+1
			ELSE
				RETURN	(* GOTO 10 *)
			END (* IF *)
		END (* IF *);
		f := TG.mem[p].hh.b0;
		tmp := TG.charbase[f]+TG.mem[p].hh.b1;
		TG.mem[TG.curlist.tailfield].hh.rh := 
		newkern(TG.fontinfo[TG.italicbase[f]+(TG.fontinfo[tmp].qqqq.b2) DIV 4].int);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.mem[TG.curlist.tailfield].hh.b1 := 1;
	END (* IF *);
(* 10 :  *)
END appenditaliccorrection;

PROCEDURE appenddiscretionary*;
VAR
	c : LONGINT;
BEGIN
	Debug("TMC.appenddiscretionary");
	TG.mem[TG.curlist.tailfield].hh.rh := newdisc();
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	IF TG.curchr = 1 THEN
		c := TG.hyphenchar[TG.eqtb[11334-1].hh.rh-1];
		IF c >= 0 THEN
			IF c < 256 THEN
				TG.mem[TG.curlist.tailfield+1].hh.lh := newcharacter(TG.eqtb[11334-1].hh.rh, c)
			END (* IF *)
		END (* IF *);
	ELSE
		INC(TG.saveptr);
		TG.savestack[TG.saveptr-1].int := 0;
		newsavelevel(10);
		scanleftbrace;
		pushnest;
		TG.curlist.modefield := -102;
		TG.curlist.auxfield.hh.lh := 1000;
	END (* IF *);
END appenddiscretionary;

PROCEDURE appendchoices*;
BEGIN
	Debug("TMC.appendchoices");
	TG.mem[TG.curlist.tailfield].hh.rh := newchoice();
	TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	INC(TG.saveptr);
	TG.savestack[TG.saveptr-1].int := 0;
	pushmath(13);
	scanleftbrace;
END appendchoices;

PROCEDURE alignerror*;
BEGIN
	Debug("TMC.alignerror");
	IF ABS(TG.alignstate) > 2 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(1108);
		printcmdchr(TG.curcmd, TG.curchr);
		IF TG.curtok = 1062 THEN
			TG.helpptr := 6;
			TG.helpline[5] := 1109;
			TG.helpline[4] := 1110;
			TG.helpline[3] := 1111;
			TG.helpline[2] := 1112;
			TG.helpline[1] := 1113;
			TG.helpline[0] := 1114;
		ELSE
			TG.helpptr := 5;
			TG.helpline[4] := 1109;
			TG.helpline[3] := 1115;
			TG.helpline[2] := 1112;
			TG.helpline[1] := 1113;
			TG.helpline[0] := 1114;
		END (* IF *);
		error;
	ELSE
		backinput;
		IF TG.alignstate < 0 THEN
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(654);
			INC(TG.alignstate);
			TG.curtok := 379;
		ELSE
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(1104);
			DEC(TG.alignstate);
			TG.curtok := 637;
		END (* IF *);
		TG.helpptr := 3;
		TG.helpline[2] := 1105;
		TG.helpline[1] := 1106;
		TG.helpline[0] := 1107;
		inserror;
	END (* IF *);
END alignerror;

PROCEDURE aftermath*;
VAR
	l : BOOLEAN;
	danger : BOOLEAN;
	m : LONGINT;
	p : TG.halfword;
	a : TG.halfword;
	b : TG.halfword;
	w : TG.scaled;
	z : TG.scaled;
	e : TG.scaled;
	q : TG.scaled;
	d : TG.scaled;
	s : TG.scaled;
	g1, g2 : TG.smallnumber;
	r : TG.halfword;
	t : TG.halfword;
BEGIN
	Debug("TMC.aftermath");
	danger := FALSE;
	IF (TG.fontparams[TG.eqtb[11337-1].hh.rh(*-1*)] < 22) OR (TG.fontparams[TG.eqtb[11353-1].hh.rh(*-1*)] < 22) OR
		(TG.fontparams[TG.eqtb[11369-1].hh.rh(*-1*)] < 22) THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(1152);
		TG.helpptr := 3;
		TG.helpline[2] := 1153;
		TG.helpline[1] := 1154;
		TG.helpline[0] := 1155;
		error;
		flushmath;
		danger := TRUE;
	ELSE
		IF (TG.fontparams[TG.eqtb[11338-1].hh.rh(*-1*)] < 13) OR (TG.fontparams[TG.eqtb[11354-1].hh.rh(*-1*)] < 13) OR
			(TG.fontparams[TG.eqtb[11370-1].hh.rh(*-1*)] < 13) THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1156);
			TG.helpptr := 3;
			TG.helpline[2] := 1157;
			TG.helpline[1] := 1158;
			TG.helpline[0] := 1159;
			error;
			flushmath;
			danger := TRUE;
		END (* IF *)
	END (* IF *);
	m := TG.curlist.modefield;
	l := FALSE;
	p := finmlist(0);
	IF TG.curlist.modefield = -m THEN
		getxtoken;
		IF TG.curcmd # 3 THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1160);
			TG.helpptr := 2;
			TG.helpline[1] := 1161;
			TG.helpline[0] := 1162;
			backerror;
		END (* IF *);
		TG.curmlist := p;
		TG.curstyle := 2;
		TG.mlistpenalties := FALSE;
		mlisttohlist;
		a := hpack(TG.mem[TG.memtop-3].hh.rh, 0, 1);
		unsave;
		DEC(TG.saveptr);
		IF TG.savestack[TG.saveptr+0].int = 1 THEN
			l := TRUE
		END (* IF *);
		danger := FALSE;
		IF (TG.fontparams[TG.eqtb[11337-1].hh.rh(*-1*)] < 22) OR (TG.fontparams[TG.eqtb[11353-1].hh.rh(*-1*)] < 22) OR
			(TG.fontparams[TG.eqtb[11369-1].hh.rh(*-1*)] < 22) THEN
			IF TG.interaction = 3 THEN
			END (* IF *);
			printnl(262);
			print(1152);
			TG.helpptr := 3;
			TG.helpline[2] := 1153;
			TG.helpline[1] := 1154;
			TG.helpline[0] := 1155;
			error;
			flushmath;
			danger := TRUE;
		ELSE
			IF (TG.fontparams[TG.eqtb[11338-1].hh.rh(*-1*)] < 13) OR (TG.fontparams[TG.eqtb[11354-1].hh.rh(*-1*)] < 13) OR
				(TG.fontparams[TG.eqtb[11370-1].hh.rh(*-1*)] < 13) THEN
				IF TG.interaction = 3 THEN
				END (* IF *);
				printnl(262);
				print(1156);
				TG.helpptr := 3;
				TG.helpline[2] := 1157;
				TG.helpline[1] := 1158;
				TG.helpline[0] := 1159;
				error;
				flushmath;
				danger := TRUE;
			END (* IF *)
		END (* IF *);
		m := TG.curlist.modefield;
		p := finmlist(0);
	ELSE
		a := 0
	END (* IF *);
	IF m < 0 THEN
		TG.mem[TG.curlist.tailfield].hh.rh := newmath(TG.eqtb[13231-1].int, 0);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.curmlist := p;
		TG.curstyle := 2;
		TG.mlistpenalties := (TG.curlist.modefield > 0);
		mlisttohlist;
		TG.mem[TG.curlist.tailfield].hh.rh := TG.mem[TG.memtop-3].hh.rh;
		WHILE TG.mem[TG.curlist.tailfield].hh.rh # 0 DO
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh
		END (* WHILE *);
		TG.mem[TG.curlist.tailfield].hh.rh := newmath(TG.eqtb[13231-1].int, 1);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		TG.curlist.auxfield.hh.lh := 1000;
		unsave;
	ELSE
		IF a = 0 THEN
			getxtoken;
			IF TG.curcmd # 3 THEN
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(1160);
				TG.helpptr := 2;
				TG.helpline[1] := 1161;
				TG.helpline[0] := 1162;
				backerror;
			END (* IF *);
		END (* IF *);
		TG.curmlist := p;
		TG.curstyle := 0;
		TG.mlistpenalties := FALSE;
		mlisttohlist;
		p := TG.mem[TG.memtop-3].hh.rh;
		TG.adjusttail := TG.memtop-5;
		b := hpack(p, 0, 1);
		p := TG.mem[b+5].hh.rh;
		t := TG.adjusttail;
		TG.adjusttail := 0;
		w := TG.mem[b+1].int;
		z := TG.eqtb[13244-1].int;
		s := TG.eqtb[13245-1].int;
		IF (a = 0) OR danger THEN
			e := 0;
			q := 0;
		ELSE
			e := TG.mem[a+1].int;
			q := e+TG.fontinfo[6+TG.parambase[TG.eqtb[11337-1].hh.rh(*-1*)](*-1*)].int;
		END (* IF *);
		IF w+q > z THEN
			IF (e # 0) & ((w-TG.totalshrink[0]+q <= z) OR (TG.totalshrink[1] # 0) OR (TG.totalshrink[2] # 0) OR (TG.totalshrink[3] # 0)) THEN
				freenode(b, 7);
				b := hpack(p, z-q, 0);
			ELSE
				e := 0;
				IF w > z THEN
					freenode(b, 7);
					b := hpack(p, z, 0);
				END (* IF *);
			END (* IF *);
			w := TG.mem[b+1].int;
		END (* IF *);
		d := half(z-w);
		IF (e > 0) & (d < 2*e) THEN
			d := half(z-w-e);
			IF p # 0 THEN
				IF ~(p >= TG.himemmin) THEN
					IF TG.mem[p].hh.b0 = 10 THEN
						d := 0
					END (* IF *)
				END (* IF *)
			END (* IF *);
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(TG.eqtb[12674-1].int);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		IF (d+s <= TG.eqtb[13243-1].int) OR l THEN
			g1 := 3;
			g2 := 4;
		ELSE
			g1 := 5;
			g2 := 6;
		END (* IF *);
		IF l & (e = 0) THEN
			TG.mem[a+4].int := s;
			appendtovlist(a);
			TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(10000);
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		ELSE
			TG.mem[TG.curlist.tailfield].hh.rh := newparamglue(g1);
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		END (* IF *);
		IF e # 0 THEN
			r := newkern(z-w-e-d);
			IF l THEN
				TG.mem[a].hh.rh := r;
				TG.mem[r].hh.rh := b;
				b := a;
				d := 0;
			ELSE
				TG.mem[b].hh.rh := r;
				TG.mem[r].hh.rh := a;
			END (* IF *);
			b := hpack(b, 0, 1);
		END (* IF *);
		TG.mem[b+4].int := s+d;
		appendtovlist(b);
		IF (a # 0) & (e = 0) & ~l THEN
			TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(10000);
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
			TG.mem[a+4].int := s+z-TG.mem[a+1].int;
			appendtovlist(a);
			g2 := 0;
		END (* IF *);
		IF t # TG.memtop-5 THEN
			TG.mem[TG.curlist.tailfield].hh.rh := TG.mem[TG.memtop-5].hh.rh;
			TG.curlist.tailfield := t;
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(TG.eqtb[12675-1].int);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		IF g2 > 0 THEN
			TG.mem[TG.curlist.tailfield].hh.rh := newparamglue(g2);
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		END (* IF *);
		resumeafterdisplay;
	END (* IF *);
END aftermath;

PROCEDURE appspace*;
VAR
	q : TG.halfword;
BEGIN
	Debug("TMC.appspace");
	IF (TG.curlist.auxfield.hh.lh >= 2000) & (TG.eqtb[10295-1].hh.rh # 0) THEN
		q := newparamglue(13)
	ELSE
		IF TG.eqtb[10294-1].hh.rh # 0 THEN
			TG.mainp := TG.eqtb[10294-1].hh.rh
		ELSE
			TG.mainp := TG.fontglue[TG.eqtb[11334-1].hh.rh(*-1*)];
			IF TG.mainp = 0 THEN
				TG.mainp := newspec(0);
				TG.maink := TG.parambase[TG.eqtb[11334-1].hh.rh(*-1*)]+2;
				TG.mem[TG.mainp+1].int := TG.fontinfo[TG.maink].int;
				TG.mem[TG.mainp+2].int := TG.fontinfo[TG.maink+1].int;
				TG.mem[TG.mainp+3].int := TG.fontinfo[TG.maink+2].int;
				TG.fontglue[TG.eqtb[11334-1].hh.rh(*-1*)] := TG.mainp;
			END (* IF *);
		END (* IF *);
		TG.mainp := newspec(TG.mainp);
		IF TG.curlist.auxfield.hh.lh >= 2000 THEN
			TG.mem[TG.mainp+1].int := TG.mem[TG.mainp+1].int+
										TG.fontinfo[7+TG.parambase[TG.eqtb[11334-1].hh.rh(*-1*)](*-1*)].int
		END (* IF *);
		TG.mem[TG.mainp+2].int := xnoverd(TG.mem[TG.mainp+2].int, TG.curlist.auxfield.hh.lh, 1000);
		TG.mem[TG.mainp+3].int := xnoverd(TG.mem[TG.mainp+3].int, 1000, TG.curlist.auxfield.hh.lh);
		q := newglue(TG.mainp);
		TG.mem[TG.mainp].hh.rh := 0;
	END (* IF *);
	TG.mem[TG.curlist.tailfield].hh.rh := q;
	TG.curlist.tailfield := q;
END appspace;

PROCEDURE insertdollarsign*;
BEGIN
	Debug("TMC.insertdollarsign");
	backinput;
	TG.curtok := 804;
	IF TG.interaction = 3 THEN
	END (* IF *);
	printnl(262);
	print(1011);
	TG.helpptr := 2;
	TG.helpline[1] := 1012;
	TG.helpline[0] := 1013;
	inserror;
END insertdollarsign;

BEGIN (* TeXMC *)
(* From TeXGlobals *)
	xnoverd  := TG.xnoverd;
	print := TG.print;
	printnl := TG.printnl;
	println := TG.println;
	printesc := TG.printesc;
	flushlist := TG.flushlist;
	printcmdchr := TG.printcmdchr ;
	printint := TG.printint;
	printmode := TG.printmode;
	deleteglueref := TG.deleteglueref;
	freenode := TG.freenode;
	half := TG.half;
	printchar := TG.printchar;
	printsize := TG.printsize;
	showbox := TG.showbox;
	enddiagnostic := TG.enddiagnostic;
	begindiagnostic := TG.begindiagnostic;
	sprintcs := TG.sprintcs;
	showactivities := TG.showactivities;
	printmeaning := TG.printmeaning;
	tokenshow := TG.tokenshow;
	round := TG.round;
	slowprint := TG.slowprint;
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
	fatalerror := TE.fatalerror;
	endtokenlist := TE.endtokenlist;
	flushnodelist := TE.flushnodelist;
	confusion := TE.confusion;
	eqdestroy := TE.eqdestroy;
	unsave := TE.unsave;
	interror := TE.interror;
	pushnest := TE.pushnest;
	popnest := TE.popnest;
	finmlist := TE.finmlist;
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
	expand := IO.expand;
	newparamglue := IO.newparamglue;
	backerror := IO.backerror;
	xtoken := IO.xtoken;
	scanfifteenbitint := IO.scanfifteenbitint;
	scantwentysevenbitint := IO.scantwentysevenbitint;
	thetoks := IO.thetoks ;
	outwhat := IO.outwhat;
	appendtovlist := IO.appendtovlist;
	readtoks := IO.readtoks;
	scanfourbitint := IO.scanfourbitint;
	scanfontident := IO.scanfontident;
	findfontdimen := IO.findfontdimen;
	newdisc := IO.newdisc;
	newpenalty := IO.newpenalty;
	newmath := IO.newmath;

(* From TeXRest *)
	vpackage := TR.vpackage;
	newnullbox := TR.newnullbox;
	hpack := TR.hpack;
	newkern := TR.newkern;
	charwarning := TR.charwarning;
	newcharacter := TR.newcharacter;
	linebreak := TR.linebreak;
	newwhatsit := TR.newwhatsit;
	newwritewhatsit := TR.newwritewhatsit;

(* From TeXMCU *)
	scanglue := TMCU.scanglue;
	geqdefine := TMCU.geqdefine;
	flushmath := TMCU.flushmath;
	scanspec := TMCU.scanspec;
	normalparagraph := TMCU.normalparagraph;
	buildpage := TMCU.buildpage;
	boxerror := TMCU.boxerror;
	newnoad := TMCU.newnoad;
	copynodelist := TMCU.copynodelist;
	reportillegalcase := TMCU.reportillegalcase;
	scanrulespec := TMCU.scanrulespec;
	getrtoken := TMCU.getrtoken;
	trapzeroglue := TMCU.trapzeroglue;
	doregistercommand := TMCU.doregistercommand;
	alteraux := TMCU.alteraux;
	alterprevgraf := TMCU.alterprevgraf;
	alterpagesofar := TMCU.alterpagesofar;
	alterinteger := TMCU.alterinteger;
	alterboxdimen := TMCU.alterboxdimen;
	newhyphexceptions := TMCU.newhyphexceptions;
	newfont := TMCU.newfont;
	youcant := TMCU.youcant;
	vsplit := TMCU.vsplit;
	newchoice := TMCU.newchoice;
	newpatterns := TMCU.newpatterns ;
	newinteraction := TMCU.newinteraction;
	mlisttohlist := TMCU.mlisttohlist;
END TeXMC.
