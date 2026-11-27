(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

(* Edward Muller 20.02.1999 *)
(*
	changes to TeX code in red.
	debug code in green.
	comments, labels & gotos in blue.
	oops! in pink
*)

MODULE TeXError;

IMPORT TG := TeXGlobals, Files;

VAR
(* From TeXGlobals *)
	streqbuf : PROCEDURE (s : TG.strnumber; k : LONGINT) : BOOLEAN;
	runaway : PROCEDURE;
	flushlist : PROCEDURE (p : TG.halfword);
	deletetokenref : PROCEDURE (p : TG.halfword);
	begindiagnostic : PROCEDURE;
	printesc : PROCEDURE (s : TG.strnumber);
	printcmdchr : PROCEDURE (cmd : TG.quarterword; chrcode : TG.halfword);
	print : PROCEDURE (s : LONGINT);
	tokenshow : PROCEDURE (p : TG.halfword);
	enddiagnostic : PROCEDURE (blankline : BOOLEAN);
	printnl : PROCEDURE (s : TG.strnumber);
	aclose : PROCEDURE (VAR f : TG.alphafile);
	println : PROCEDURE;
	aopenout : PROCEDURE (VAR f : TG.alphafile; VAR r : TG.alphafilerider) : BOOLEAN;
	packfilename : PROCEDURE (n, a, e : TG.strnumber);
	slowprint : PROCEDURE (s : LONGINT);
	printint : PROCEDURE (n : LONGINT);
	printchar : PROCEDURE (s : TG.ASCIIcode);
	printtwo : PROCEDURE (n : LONGINT);
	showcontext : PROCEDURE;
	printfilename : PROCEDURE (n, a, e : LONGINT);
	writestring : PROCEDURE (VAR r : Files.Rider; string : ARRAY OF CHAR);
	writechar : PROCEDURE (VAR r : Files.Rider; char : CHAR);
	sprintcs : PROCEDURE (p : TG.halfword);
	inputln : PROCEDURE (VAR r : Files.Rider;	b : BOOLEAN) : BOOLEAN;
	Length : PROCEDURE (str : ARRAY OF CHAR) : LONGINT;
	aopenin : PROCEDURE (VAR f : TG.alphafile; VAR r : TG.alphafilerider) : BOOLEAN;
	eof : PROCEDURE (r : Files.Rider) : BOOLEAN;
	eoln : PROCEDURE (r : Files.Rider) : BOOLEAN;
	readln : PROCEDURE (VAR r : Files.Rider);
	read : PROCEDURE (VAR r : Files.Rider;	ch : CHAR);
	termwritestring : PROCEDURE (str : ARRAY OF CHAR);
	CheckINITEX : PROCEDURE (str : ARRAY OF CHAR);
	Debug : PROCEDURE (str : ARRAY OF CHAR);
	DebugPrintValue : PROCEDURE (str : ARRAY OF CHAR; val : LONGINT);
	jumpout : PROCEDURE;
	freenode : PROCEDURE (p : TG.halfword; s : TG.halfword);
	deleteglueref : PROCEDURE (p : TG.halfword);
	wopenout : PROCEDURE (VAR f : TG.wordfile; VAR r : TG.wordfilerider) : BOOLEAN;
	dumpint : PROCEDURE (x : LONGINT);
	dumpthings : PROCEDURE (x, y : LONGINT);
	dumphh : PROCEDURE (h : TG.twohalves);
	printscaled : PROCEDURE (s : TG.scaled);


(* ------------------------- FORWARD DECLARATIONS --------------------------- *)


PROCEDURE ^overflow*(s : TG.strnumber; n : LONGINT);
PROCEDURE ^fatalerror*(s : TG.strnumber);
PROCEDURE ^pauseforinstructions*;
PROCEDURE ^error*;


(* --------------------------------------------------------------------------- *)


PROCEDURE makestring*() : TG.strnumber;
BEGIN
	Debug("TE.makestring");
	IF TG.strptr = TG.maxstrings THEN
		overflow(258, TG.maxstrings-TG.initstrptr)
	END (* IF *);
	INC(TG.strptr);
	TG.strstart[TG.strptr] := TG.poolptr;
	RETURN TG.strptr-1;
END makestring;

PROCEDURE idlookup*(j, l : LONGINT) : TG.halfword;
(* LABEL : 40 *)
VAR
	h : LONGINT;
	d : LONGINT;
	p : TG.halfword;
	k : TG.halfword;
BEGIN
	Debug("TE.idlookup");
	h := TG.buffer[j];
	FOR k := j+1 TO j+l-1 DO
		h := h+h+TG.buffer[k];
		WHILE h >= 7919 DO
			h := h-7919
		END (* WHILE *);
	END (* FOR *);
	p := h+514;
	WHILE TRUE DO
		IF TG.hash[p-514].rh > 0 THEN
			IF (TG.strstart[TG.hash[p-514].rh+1(*-514*)]-TG.strstart[TG.hash[p-514].rh(*-514*)]) = l THEN
				IF streqbuf(TG.hash[p-514].rh, j) THEN
					RETURN p	(* GOTO 40 *)
				END (* IF *)
			END (* IF *)
		END (* IF *);
		IF TG.hash[p-514].lh = 0 THEN
			IF TG.nonewcontrolsequence THEN
				p := 10281
			ELSE
				IF TG.hash[p-514].rh > 0 THEN
					REPEAT
						IF (TG.hashused = 514) THEN
							overflow(500, 9500)
						END (* IF *);
						DEC(TG.hashused);
					UNTIL TG.hash[TG.hashused-514].rh = 0;
					TG.hash[p-514].lh := TG.hashused;
					p := TG.hashused;
				END (* IF *);
				IF TG.poolptr+l > TG.poolsize THEN
					overflow(257, TG.poolsize-TG.initpoolptr)
				END (* IF *);
				d := (TG.poolptr-TG.strstart[TG.strptr]);
				WHILE TG.poolptr > TG.strstart[TG.strptr] DO
					DEC(TG.poolptr);
					TG.strpool[TG.poolptr+l] := TG.strpool[TG.poolptr];
				END (* WHILE *);
				FOR k := j TO j+l-1 DO
					TG.strpool[TG.poolptr] := TG.buffer[k];
					INC(TG.poolptr);
				END (* FOR *);
				TG.hash[p-514].rh := makestring();
				TG.poolptr := TG.poolptr+d;
			END (* IF *);
			RETURN p	(* GOTO 40 *)
		END (* IF *);
		p := TG.hash[p-514].lh;
	END (* WHILE *);

(* 40 :  *)
	RETURN p
END idlookup;

PROCEDURE getavail*() : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TE.getavail");
	p := TG.avail;
	IF p # 0 THEN
		TG.avail := TG.mem[TG.avail].hh.rh
	ELSE
		IF TG.memend < TG.memmax THEN
			INC(TG.memend);
			p := TG.memend;
		ELSE
			DEC(TG.himemmin);
			p := TG.himemmin;
			IF TG.himemmin <= TG.lomemmax THEN
				runaway;
				overflow(298, TG.memmax+1-TG.memmin);
			END (* IF *);
		END (* IF *)
	END (* IF *);
	TG.mem[p].hh.rh := 0;
	RETURN p;
END getavail;

PROCEDURE endtokenlist*;
BEGIN
	Debug("TE.endtokenlist");
	DebugPrintValue("endtokenlist:  curinput.indexfield=", TG.curinput.indexfield);
	IF TG.curinput.indexfield >= 3 THEN
		IF TG.curinput.indexfield <= 4 THEN
			DebugPrintValue("endtokenlist:  curinput.startfield=", TG.curinput.startfield);
			flushlist(TG.curinput.startfield)
		ELSE
			deletetokenref(TG.curinput.startfield);
			IF TG.curinput.indexfield = 5 THEN
				WHILE TG.paramptr > TG.curinput.limitfield DO
					DEC(TG.paramptr);
					flushlist(TG.paramstack[TG.paramptr]);
				END (* WHILE *)
			END (* IF *);
		END (* IF *);
	ELSE
		IF TG.curinput.indexfield = 1 THEN
			IF TG.alignstate > 500000 THEN
				TG.alignstate := 0
			ELSE
				fatalerror(592)
			END (* IF *)
		END (* IF *)
	END (* IF *);
	DEC(TG.inputptr);
	DebugPrintValue("endtokenlist:  inputptr=", TG.inputptr);
	TG.curinput := TG.inputstack[TG.inputptr];
	IF TG.interrupt # 0 THEN
		pauseforinstructions
	END (* IF *);
END endtokenlist;

PROCEDURE backinput*;
VAR
	p : TG.halfword;
BEGIN
	Debug("TE.backinput");
	WHILE (TG.curinput.statefield = 0) & (TG.curinput.locfield = 0) DO
		endtokenlist
	END (* WHILE *);
	p := getavail();
	TG.mem[p].hh.lh := TG.curtok;
	IF TG.curtok < 768 THEN
		IF TG.curtok < 512 THEN
			DEC(TG.alignstate)
		ELSE
			INC(TG.alignstate)
		END (* IF *)
	END (* IF *);
	IF TG.inputptr > TG.maxinstack THEN
		TG.maxinstack := TG.inputptr;
		IF TG.inputptr = TG.stacksize THEN
			overflow(590, TG.stacksize)
		END (* IF *);
	END (* IF *);
	TG.inputstack[TG.inputptr] := TG.curinput;
	INC(TG.inputptr);
	TG.curinput.statefield := 0;
	TG.curinput.startfield := p;
	TG.curinput.indexfield := 3;
	TG.curinput.locfield := p;
END backinput;

PROCEDURE inserror*;
BEGIN
	Debug("TE.inserror");
	TG.OKtointerrupt := FALSE;
	backinput;
	TG.curinput.indexfield := 4;
	TG.OKtointerrupt := TRUE;
	error;
END inserror;

PROCEDURE begintokenlist*(p : TG.halfword; t : TG.quarterword);
BEGIN
	Debug("TE.begintokenlist");
	IF TG.inputptr > TG.maxinstack THEN
		TG.maxinstack := TG.inputptr;
		IF TG.inputptr = TG.stacksize THEN
			overflow(590, TG.stacksize)
		END (* IF *);
	END (* IF *);
	TG.inputstack[TG.inputptr] := TG.curinput;
	INC(TG.inputptr);
	TG.curinput.statefield := 0;
	TG.curinput.startfield := p;
	TG.curinput.indexfield := t;
	IF t >= 5 THEN
		INC(TG.mem[p].hh.lh);
		IF t = 5 THEN
			TG.curinput.limitfield := TG.paramptr
		ELSE
			TG.curinput.locfield := TG.mem[p].hh.rh;
			IF TG.eqtb[12693-1].int > 1 THEN
				begindiagnostic;
				printnl(335);
				CASE t OF
					14 : 					printesc(348)
					| 					15 : 					printesc(591)
				ELSE
					printcmdchr(72, t+10807)
				END (* CASE *);
				print(553);
				tokenshow(p);
				enddiagnostic(FALSE);
			END (* IF *);
		END (* IF *);
	ELSE
		TG.curinput.locfield := p
	END (* IF *);
END begintokenlist;

PROCEDURE beginfilereading*;
BEGIN
	Debug("TE.beginfilereading");
	IF TG.inopen = TG.maxinopen THEN
		overflow(593, TG.maxinopen)
	END (* IF *);
	IF TG.first = TG.bufsize THEN
		overflow(256, TG.bufsize)
	END (* IF *);
	INC(TG.inopen);
	IF TG.inputptr > TG.maxinstack THEN
		TG.maxinstack := TG.inputptr;
		IF TG.inputptr = TG.stacksize THEN
			overflow(590, TG.stacksize)
		END (* IF *);
	END (* IF *);
	TG.inputstack[TG.inputptr] := TG.curinput;
	INC(TG.inputptr);
	TG.curinput.indexfield := TG.inopen;
	TG.linestack[TG.curinput.indexfield-1] := TG.line;
	TG.curinput.startfield := TG.first;
	TG.curinput.statefield := 1;
	TG.curinput.namefield := 0;
END beginfilereading;

PROCEDURE endfilereading*;
BEGIN
	Debug("TE.endfilereading");
	TG.first := TG.curinput.startfield;
	TG.line := TG.linestack[TG.curinput.indexfield-1];
	IF TG.curinput.namefield > 17 THEN
		aclose(TG.inputfile[TG.curinput.indexfield-1])
	END (* IF *);
	DEC(TG.inputptr);
	TG.curinput := TG.inputstack[TG.inputptr];
	DEC(TG.inopen);
END endfilereading;

PROCEDURE clearforerrorprompt;
BEGIN
	Debug("TE.clearforerrorprompt");
	WHILE (TG.curinput.statefield # 0) & (TG.curinput.namefield = 0) & (TG.inputptr > 0) & (TG.curinput.locfield > TG.curinput.limitfield) DO
		endfilereading
	END (* WHILE *);
	println;
END clearforerrorprompt;

PROCEDURE terminput*;
VAR
	k : LONGINT;
BEGIN
	Debug("TE.terminput");
	IF ~TG.terminputln() THEN  (* polpo: the terminal of the console *)
		fatalerror(261)
	END (* IF *);
	TG.termoffset := 0;
	DEC(TG.selector);
	IF TG.last # TG.first THEN
		FOR k := TG.first TO TG.last-1 DO
			print(TG.buffer[k])
		END (* FOR *)
	END (* IF *);
	println;
	INC(TG.selector);
END terminput;

PROCEDURE makenamestring*() : TG.strnumber;
VAR
	k : LONGINT;
BEGIN
	Debug("TE.makenamestring");
	IF (TG.poolptr+TG.namelength > TG.poolsize) OR (TG.strptr = TG.maxstrings) OR ((TG.poolptr-TG.strstart[TG.strptr]) > 0) THEN
		RETURN 63
	ELSE
		FOR k := 1 TO TG.namelength DO
			TG.strpool[TG.poolptr] := ORD(TG.nameoffile[k-1]);	(*TG.xord[ORD(TG.nameoffile[k-1])-1];*)
			INC(TG.poolptr);
		END (* FOR *);
		RETURN makestring();
	END (* IF *);
END makenamestring;

PROCEDURE amakenamestring*(VAR f : TG.alphafile) : TG.strnumber;
BEGIN
	Debug("TE.amakenamestring");
	RETURN makenamestring();
END amakenamestring;

PROCEDURE beginname*;
BEGIN
	Debug("TE.beginname");
	TG.areadelimiter := 0;
	TG.extdelimiter := 0;
END beginname;

PROCEDURE morename*(c : TG.ASCIIcode) : BOOLEAN;
BEGIN
	Debug("TE.morename");
	IF c = 32 THEN
		RETURN FALSE
	ELSE
		IF TG.poolptr+1 > TG.poolsize THEN
			overflow(257, TG.poolsize-TG.initpoolptr)
		END (* IF *);
		TG.strpool[TG.poolptr] := c;
		INC(TG.poolptr);
		IF (c = 47) THEN
			TG.areadelimiter := (TG.poolptr-TG.strstart[TG.strptr]);
			TG.extdelimiter := 0;
		ELSE
			IF c = 46 THEN
				TG.extdelimiter := (TG.poolptr-TG.strstart[TG.strptr])
			END (* IF *)
		END (* IF *);
		RETURN TRUE;
	END (* IF *);
END morename;

PROCEDURE endname*;
BEGIN
	Debug("TE.endname");
	IF TG.strptr+3 > TG.maxstrings THEN
		overflow(258, TG.maxstrings-TG.initstrptr)
	END (* IF *);
	IF TG.areadelimiter = 0 THEN
		TG.curarea := 335
	ELSE
		TG.curarea := TG.strptr;
		TG.strstart[TG.strptr+1] := TG.strstart[TG.strptr]+TG.areadelimiter;
		INC(TG.strptr);
	END (* IF *);
	IF TG.extdelimiter = 0 THEN
		TG.curext := 335;
		TG.curname := makestring();
	ELSE
		TG.curname := TG.strptr;
		TG.strstart[TG.strptr+1] := TG.strstart[TG.strptr]+TG.extdelimiter-TG.areadelimiter-1;
		INC(TG.strptr);
		TG.curext := makestring();
	END (* IF *);
END endname;

PROCEDURE packjobname*(s : TG.strnumber);
BEGIN
	Debug("TE.packjobname");
	TG.curarea := 335;
	TG.curext := s;
	TG.curname := TG.jobname;
	packfilename(TG.curname, TG.curarea, TG.curext);
END packjobname;

PROCEDURE promptfilename*(s, e : TG.strnumber);
(* LABEL : 30 *)
VAR
	k : LONGINT;
BEGIN
	Debug("TE.promptfilename");
	IF TG.interaction = 2 THEN
	END (* IF *);
	IF s = 781 THEN
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(782);
	ELSE
		IF TG.interaction = 3 THEN
		END (* IF *);
		printnl(262);
		print(783);
	END (* IF *);
	printfilename(TG.curname, TG.curarea, TG.curext);
	print(784);
	IF e = 785 THEN
		showcontext
	END (* IF *);
	printnl(786);
	print(s);
	IF TG.interaction < 2 THEN
		fatalerror(787)
	END (* IF *);
	print(565);
	terminput;
	beginname;
	k := TG.first;
	WHILE (TG.buffer[k] = 32) & (k < TG.last) DO
		INC(k)
	END (* WHILE *);
	LOOP
		WHILE TRUE DO
			IF k = TG.last THEN
				EXIT	(* GOTO 30 *)
			END (* IF *);
			IF ~morename(TG.buffer[k]) THEN
				EXIT	(* GOTO 30 *)
			END (* IF *);
			INC(k)
		END (* WHILE *)
	END; (* LOOP *)

(* 30 :  *)
	endname;
	IF TG.curext = 335 THEN
		TG.curext := e
	END (* IF *);
	packfilename(TG.curname, TG.curarea, TG.curext);
END promptfilename;

PROCEDURE openlogfile*;
VAR
	oldsetting : LONGINT;
	k : LONGINT;
	l : LONGINT;
	months : ARRAY 37 (*36*) OF CHAR;
BEGIN
	Debug("TE.openlogfile");
	oldsetting := TG.selector;
	IF TG.jobname = 0 THEN
		TG.jobname := 790
	END (* IF *);
	packjobname(791);
	WHILE ~aopenout(TG.logfile, TG.logfilerider) DO
		TG.selector := 17;
		promptfilename(793, 791);
	END (* WHILE *);
	TG.texmflogname := amakenamestring(TG.logfile);
	TG.selector := 18;
	TG.logopened := TRUE;
	writestring(TG.logfilerider, "This is Oberon TeX, Version 0.5");
	(*writestring(TG.logfilerider, versionstring);*)
	slowprint(TG.formatident);
	print(794);
	printint(TG.eqtb[12684-1].int);
	printchar(32);
	months := "JANFEBMARAPRMAYJUNJULAUGSEPOCTNOVDEC";
	FOR k := 3*TG.eqtb[12685-1].int-2 TO 3*TG.eqtb[12685-1].int DO
		writechar(TG.logfilerider, months[k-1])
	END (* FOR *);
	printchar(32);
	printint(TG.eqtb[12686-1].int);
	printchar(32);
	printtwo(TG.eqtb[12683-1].int DIV 60);
	printchar(58);
	printtwo(TG.eqtb[12683-1].int MOD 60);
	TG.inputstack[TG.inputptr] := TG.curinput;
	printnl(792);
	l := TG.inputstack[0].limitfield;
	IF TG.buffer[l] = TG.eqtb[12711-1].int THEN
		DEC(l)
	END (* IF *);
	FOR k := 1 TO l DO
		print(TG.buffer[k])
	END (* FOR *);
	println;
	TG.selector := oldsetting+2;
END openlogfile;

PROCEDURE checkoutervalidity;
VAR
	p : TG.halfword;
	q : TG.halfword;
BEGIN
	Debug("TE.checkoutervalidity");
	IF TG.scannerstatus # 0 THEN
		TG.deletionsallowed := FALSE;
		IF TG.curcs # 0 THEN
			IF (TG.curinput.statefield = 0) OR (TG.curinput.namefield < 1) OR (TG.curinput.namefield > 17) THEN
				p := getavail();
				TG.mem[p].hh.lh := 4095+TG.curcs;
				begintokenlist(p, 3);
			END (* IF *);
			TG.curcmd := 10;
			TG.curchr := 32;
		END (* IF *);
		IF TG.scannerstatus > 1 THEN
			runaway;
			IF TG.curcs = 0 THEN
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(601);
			ELSE
				TG.curcs := 0;
				IF TG.interaction = 3 THEN

				END (* IF *);
				printnl(262);
				print(602);
			END (* IF *);
			print(603);
			p := getavail();
			CASE TG.scannerstatus OF
				2 : 				print(567);
				TG.mem[p].hh.lh := 637;
				| 				3 : 				print(609);
				TG.mem[p].hh.lh := TG.partoken;
				TG.longstate := 113;
				| 				4 : 				print(569);
				TG.mem[p].hh.lh := 637;
				q := p;
				p := getavail();
				TG.mem[p].hh.rh := q;
				TG.mem[p].hh.lh := 14110;
				TG.alignstate := -1000000;
				| 				5 : 				print(570);
				TG.mem[p].hh.lh := 637;
			END (* CASE *);
			begintokenlist(p, 4);
			print(604);
			sprintcs(TG.warningindex);
			TG.helpptr := 4;
			TG.helpline[3] := 605;
			TG.helpline[2] := 606;
			TG.helpline[1] := 607;
			TG.helpline[0] := 608;
			error;
		ELSE
			IF TG.interaction = 3 THEN

			END (* IF *);
			printnl(262);
			print(595);
			printcmdchr(105, TG.curif);
			print(596);
			printint(TG.skipline);
			TG.helpptr := 3;
			TG.helpline[2] := 597;
			TG.helpline[1] := 598;
			TG.helpline[0] := 599;
			IF TG.curcs # 0 THEN
				TG.curcs := 0
			ELSE
				TG.helpline[2] := 600
			END (* IF *);
			TG.curtok := 14113;
			inserror;
		END (* IF *);
		TG.deletionsallowed := TRUE;
	END (* IF *);
END checkoutervalidity;

PROCEDURE firmuptheline*;
VAR
	k : LONGINT;
BEGIN
	Debug("TE.firmuptheline");
	DebugPrintValue("firmuptheline:  curinput.limitfield=", TG.curinput.limitfield);
	TG.curinput.limitfield := TG.last;
	DebugPrintValue("firmuptheline:  curinput.limitfield=", TG.curinput.limitfield);
	IF TG.eqtb[12691-1].int > 0 THEN
		IF TG.interaction > 1 THEN
			println;
			IF TG.curinput.startfield < TG.curinput.limitfield THEN
				FOR k := TG.curinput.startfield TO TG.curinput.limitfield-1 DO
					print(TG.buffer[k])
				END (* FOR *)
			END (* IF *);
			TG.first := TG.curinput.limitfield;
			print(615);
			terminput;
			IF TG.last > TG.first THEN
				FOR k := TG.first TO TG.last-1 DO
					TG.buffer[k+TG.curinput.startfield-TG.first] := TG.buffer[k]
				END (* FOR *);
				TG.curinput.limitfield := TG.curinput.startfield+TG.last-TG.first;
			END (* IF *);
		END (* IF *)
	END (* IF *);
END firmuptheline;

PROCEDURE getnext*;
(* LABEL : 20, 25, 21, 26, 40, 10 *)
VAR
	k : LONGINT;
	t : TG.halfword;
	cat : LONGINT;
	c, cc : TG.ASCIIcode;
	d : LONGINT;
	goto : SHORTINT;
BEGIN
	Debug("TE.getnext");
(* 20 :  *)
	LOOP
	LOOP
	goto := -1;
	(*DebugPrintValue("getnext1:  curinput.statefield=", TG.curinput.statefield);*)
	TG.curcs := 0;
	(*DebugPrintValue("getnext2:  curinput.statefield=", TG.curinput.statefield);*)
	IF TG.curinput.statefield # 0 THEN
		(*Debug("curinput.statefield # 0");*)
(* 25 :  *)
		LOOP
		DebugPrintValue("getnext:  curinput.locfield=", TG.curinput.locfield);
		DebugPrintValue("getnext:  curinput.limitfield =", TG.curinput.limitfield);
		IF TG.curinput.locfield <= TG.curinput.limitfield THEN
			TG.curchr := TG.buffer[TG.curinput.locfield];
			(*termwritestring("TG.curchr=");	TG.termwriteint(TG.curchr);	termwritestring("  (");
			TG.termwritechar(CHR(TG.curchr));	termwritestring(")");	TG.termwriteln;*)
			INC(TG.curinput.locfield);
(* 21 :  *)
			LOOP
			LOOP
			TG.curcmd := TG.eqtb[11383+TG.curchr-1].hh.rh;
			DebugPrintValue("getnext:  curinput.statefield=", TG.curinput.statefield);
			DebugPrintValue("getnext:  curcmd=", TG.curcmd);
			DebugPrintValue("getnext:  curinput.statefield+curcmd=", TG.curinput.statefield+TG.curcmd);
			CASE TG.curinput.statefield+TG.curcmd OF
					10, 26, 42, 27, 43 : 	goto := 25;	DebugPrintValue("getnext: goto=", 25);	EXIT	(* GOTO 25 *)
				| 1, 17, 33 : 	IF TG.curinput.locfield > TG.curinput.limitfield THEN
											TG.curcs := 513
										ELSE
(* 26 :  *)
											LOOP
											LOOP
											k := TG.curinput.locfield;
											TG.curchr := TG.buffer[k];
											cat := TG.eqtb[11383+TG.curchr-1].hh.rh;
											INC(k);
											IF cat = 11 THEN
												TG.curinput.statefield := 17
											ELSE
												IF cat = 10 THEN
													TG.curinput.statefield := 17
												ELSE
													TG.curinput.statefield := 1
												END (* IF *)
											END (* IF *);
											IF (cat = 11) & (k <= TG.curinput.limitfield) THEN
												REPEAT
													TG.curchr := TG.buffer[k];
													cat := TG.eqtb[11383+TG.curchr-1].hh.rh;
													INC(k);
												UNTIL (cat # 11) OR (k > TG.curinput.limitfield);
												IF TG.buffer[k] = TG.curchr THEN
													IF cat = 7 THEN
														IF k < TG.curinput.limitfield THEN
															c := TG.buffer[k+1];
															IF c < 128 THEN
																d := 2;
																IF (((c >= 48) & (c <= 57)) OR ((c >= 97) & (c <= 102))) THEN
																	IF k+2 <= TG.curinput.limitfield THEN
																		cc := TG.buffer[k+2];
																		IF (((cc >= 48) & (cc <= 57)) OR ((cc >= 97) & (cc <= 102))) THEN
																			INC(d)
																		END (* IF *);
																	END (* IF *)
																END (* IF *);
																IF d > 2 THEN
																	IF c <= 57 THEN
																		TG.curchr := c-48
																	ELSE
																		TG.curchr := c-87
																	END (* IF *);
																	IF cc <= 57 THEN
																		TG.curchr := 16*TG.curchr+cc-48
																	ELSE
																		TG.curchr := 16*TG.curchr+cc-87
																	END (* IF *);
																	TG.buffer[k-1] := TG.curchr;
																ELSE
																	IF c < 64 THEN
																		TG.buffer[k-1] := c+64
																	ELSE
																		TG.buffer[k-1] := c-64
																	END (* IF *)
																END (* IF *);
																TG.curinput.limitfield := TG.curinput.limitfield-d;
																TG.first := TG.first-d;
																WHILE k <= TG.curinput.limitfield DO
																	TG.buffer[k] := TG.buffer[k+d];
																	INC(k);
																END (* WHILE *);
																goto := 26;	DebugPrintValue("getnext: goto=", 26);	EXIT	(* GOTO 26 *)
															END (* IF *);
														END (* IF *)
													END (* IF *)
												END (* IF *);
												IF cat # 11 THEN
													DEC(k)
												END (* IF *);
												DebugPrintValue("getnext:  k=", k);
												DebugPrintValue("getnext:  curinput.locfield+1=", TG.curinput.locfield+1);
												IF k > TG.curinput.locfield+1 THEN
													DebugPrintValue("getnext:  curcs=", TG.curcs);
													TG.curcs := idlookup(TG.curinput.locfield, k-TG.curinput.locfield);
													DebugPrintValue("getnext:  curcs=", TG.curcs);
													TG.curinput.locfield := k;
													DebugPrintValue("getnext:  curinput.locfield=", TG.curinput.locfield);
													goto := 40;	DebugPrintValue("getnext: goto=", 40);	EXIT	(* GOTO 40 *)
												END (* IF *);
											ELSE
												IF TG.buffer[k] = TG.curchr THEN
													IF cat = 7 THEN
														IF k < TG.curinput.limitfield THEN
															c := TG.buffer[k+1];
															IF c < 128 THEN
																d := 2;
																IF (((c >= 48) & (c <= 57)) OR ((c >= 97) & (c <= 102))) THEN
																	IF k+2 <= TG.curinput.limitfield THEN
																		cc := TG.buffer[k+2];
																		IF (((cc >= 48) & (cc <= 57)) OR ((cc >= 97) & (cc <= 102))) THEN
																			INC(d)
																		END (* IF *);
																	END (* IF *)
																END (* IF *);
																IF d > 2 THEN
																	IF c <= 57 THEN
																		TG.curchr := c-48
																	ELSE
																		TG.curchr := c-87
																	END (* IF *);
																	IF cc <= 57 THEN
																		TG.curchr := 16*TG.curchr+cc-48
																	ELSE
																		TG.curchr := 16*TG.curchr+cc-87
																	END (* IF *);
																	TG.buffer[k-1] := TG.curchr;
																ELSE
																	IF c < 64 THEN
																		TG.buffer[k-1] := c+64
																	ELSE
																		TG.buffer[k-1] := c-64
																	END (* IF *)
																END (* IF *);
																TG.curinput.limitfield := TG.curinput.limitfield-d;
																TG.first := TG.first-d;
																WHILE k <= TG.curinput.limitfield DO
																	TG.buffer[k] := TG.buffer[k+d];
																	INC(k);
																END (* WHILE *);
																goto := 26;	DebugPrintValue("getnext: goto=", 26);	EXIT	(* GOTO 26 *)
															END (* IF *);
														END (* IF *)
													END (* IF *)
												END (* IF *);
											END (* IF *);
											TG.curcs := 257+TG.buffer[TG.curinput.locfield];
											INC(TG.curinput.locfield);
											goto := 40;	EXIT
											END; (* LOOP *)
											IF goto # 26 THEN
												EXIT
											END (* IF *)
											END (* LOOP *)
										END (* IF *);
										(*goto := 40;	EXIT
										END; (* LOOP *)
										IF goto # 26 THEN
											EXIT
										END (* IF *)
										END; (* LOOP *)*)
										
(* 40 :  *)
										TG.curcmd := TG.eqtb[TG.curcs-1].hh.b0;
										TG.curchr := TG.eqtb[TG.curcs-1].hh.rh;
										IF TG.curcmd >= 113 THEN
											checkoutervalidity
										END (* IF *)
				| 14, 30, 46 : 	TG.curcs := TG.curchr+1;
										TG.curcmd := TG.eqtb[TG.curcs-1].hh.b0;
										TG.curchr := TG.eqtb[TG.curcs-1].hh.rh;
										TG.curinput.statefield := 1;
										IF TG.curcmd >= 113 THEN
											checkoutervalidity
										END (* IF *);
				| 8, 24, 40 : 	IF TG.curchr = TG.buffer[TG.curinput.locfield] THEN
											IF TG.curinput.locfield < TG.curinput.limitfield THEN
												c := TG.buffer[TG.curinput.locfield+1];
												IF c < 128 THEN
													TG.curinput.locfield := TG.curinput.locfield+2;
													IF (((c >= 48) & (c <= 57)) OR ((c >= 97) & (c <= 102))) THEN
														IF TG.curinput.locfield <= TG.curinput.limitfield THEN
															cc := TG.buffer[TG.curinput.locfield];
															IF (((cc >= 48) & (cc <= 57)) OR ((cc >= 97) & (cc <= 102))) THEN
																INC(TG.curinput.locfield);
																IF c <= 57 THEN
																	TG.curchr := c-48
																ELSE
																	TG.curchr := c-87
																END (* IF *);
																IF cc <= 57 THEN
																	TG.curchr := 16*TG.curchr+cc-48
																ELSE
																	TG.curchr := 16*TG.curchr+cc-87
																END (* IF *);
																goto := 21;	DebugPrintValue("getnext: goto=", 21);	EXIT	(* GOTO 21 *)
															END (* IF *);
														END (* IF *)
													END (* IF *);
													IF c < 64 THEN
														TG.curchr := c+64
													ELSE
														TG.curchr := c-64
													END (* IF *);
													goto := 21;	DebugPrintValue("getnext: goto=", 21);	EXIT	(* GOTO 21 *)
												END (* IF *);
											END (* IF *)
										END (* IF *);
										TG.curinput.statefield := 1
				| 16, 32, 48 :	IF TG.interaction = 3 THEN
										END (* IF *);
										printnl(262);
										print(610);
										TG.helpptr := 2;
										TG.helpline[1] := 611;
										TG.helpline[0] := 612;
										TG.deletionsallowed := FALSE;
										error;
										TG.deletionsallowed := TRUE;
										goto := 20;	DebugPrintValue("getnext: goto=", 20);	EXIT	(* GOTO 20 *)
				| 11 : 	TG.curinput.statefield := 17;
								TG.curchr := 32;
				| 6 : 	TG.curinput.locfield := TG.curinput.limitfield+1;
							TG.curcmd := 10;
							TG.curchr := 32;
				| 22, 15, 31, 47 : 	TG.curinput.locfield := TG.curinput.limitfield+1;
												goto := 25;	DebugPrintValue("getnext: goto=", 25);	EXIT	(* GOTO 25 *)
				| 38 : 	TG.curinput.locfield := TG.curinput.limitfield+1;
							TG.curcs := TG.parloc;
							TG.curcmd := TG.eqtb[TG.curcs-1].hh.b0;
							TG.curchr := TG.eqtb[TG.curcs-1].hh.rh;
							IF TG.curcmd >= 113 THEN
								checkoutervalidity
							END (* IF *);
				| 2 : 	INC(TG.alignstate)
				| 18, 34 : 	TG.curinput.statefield := 1;
									INC(TG.alignstate);
				| 3 : 	DEC(TG.alignstate)
				| 19, 35 : 	TG.curinput.statefield := 1;
									DEC(TG.alignstate);
				| 20, 21, 23, 25, 28, 29, 36, 37, 39, 41, 44, 45 : 	TG.curinput.statefield := 1
			ELSE
			END; (* CASE *)
			goto := -1;	EXIT
			END; (* LOOP *)
			IF goto # 21 THEN
				EXIT
			END (* IF *)
			END (* LOOP *)
		ELSE
			TG.curinput.statefield := 33;
			IF TG.curinput.namefield > 17 THEN
				INC(TG.line);
				TG.first := TG.curinput.startfield;
				IF ~TG.forceeof THEN
					IF inputln(TG.inputfilerider[TG.curinput.indexfield-1], TRUE) THEN
						firmuptheline
					ELSE
						TG.forceeof := TRUE
					END (* IF *);
				END (* IF *);
				IF TG.forceeof THEN
					printchar(41);
					DEC(TG.openparens);
					TG.forceeof := FALSE;
					endfilereading;
					checkoutervalidity;
					goto := 20;	DebugPrintValue("getnext: goto=", 20);	EXIT	(* GOTO 20 *)
				END (* IF *);
				IF (TG.eqtb[12711-1].int < 0) OR (TG.eqtb[12711-1].int > 255) THEN
					DEC(TG.curinput.limitfield)
				ELSE
					TG.buffer[TG.curinput.limitfield] := TG.eqtb[12711-1].int
				END (* IF *);
				TG.first := TG.curinput.limitfield+1;
				TG.curinput.locfield := TG.curinput.startfield;
			ELSE
				IF ~(TG.curinput.namefield = 0) THEN
					TG.curcmd := 0;
					TG.curchr := 0;
					DebugPrintValue("getnext1:  curchr=", TG.curchr);
					DebugPrintValue("getnext1:  curcmd=", TG.curcmd);
					DebugPrintValue("getnext1:  curcs=", TG.curcs);
					(*DebugPrintValue("getnext1:  curinput.statefield=", TG.curinput.statefield);*)
					RETURN	(* GOTO 10 *)
				END (* IF *);
				IF TG.inputptr > 0 THEN
					endfilereading;
					goto := 20;	DebugPrintValue("getnext: goto=", 20);	EXIT	(* GOTO 20 *)
				END (* IF *);
				IF TG.selector < 18 THEN
					openlogfile
				END (* IF *);
				IF TG.interaction > 1 THEN
					IF (TG.eqtb[12711-1].int < 0) OR (TG.eqtb[12711-1].int > 255) THEN
						INC(TG.curinput.limitfield)
					END (* IF *);
					IF TG.curinput.limitfield = TG.curinput.startfield THEN
						printnl(613)
					END (* IF *);
					println;
					TG.first := TG.curinput.startfield;
					print(42);
					terminput;
					TG.curinput.limitfield := TG.last;
					IF (TG.eqtb[12711-1].int < 0) OR (TG.eqtb[12711-1].int > 255) THEN
						DEC(TG.curinput.limitfield)
					ELSE
						TG.buffer[TG.curinput.limitfield] := TG.eqtb[12711-1].int
					END (* IF *);
					TG.first := TG.curinput.limitfield+1;
					TG.curinput.locfield := TG.curinput.startfield;
				ELSE
					fatalerror(614)
				END (* IF *);
			END (* IF *);
			IF TG.interrupt # 0 THEN
				pauseforinstructions
			END (* IF *);
			goto := 25;	DebugPrintValue("getnext: goto=", 25);	(* GOTO 25 *)
		END (* IF *);
		IF goto # 25 THEN
			EXIT
		END (* IF *)
		END (* LOOP *)
	ELSE
		IF TG.curinput.locfield # 0 THEN
			t := TG.mem[TG.curinput.locfield].hh.lh;
			TG.curinput.locfield := TG.mem[TG.curinput.locfield].hh.rh;
			IF t >= 4095 THEN
				TG.curcs := t-4095;
				TG.curcmd := TG.eqtb[TG.curcs-1].hh.b0;
				TG.curchr := TG.eqtb[TG.curcs-1].hh.rh;
				IF TG.curcmd >= 113 THEN
					IF TG.curcmd = 116 THEN
						TG.curcs := TG.mem[TG.curinput.locfield].hh.lh-4095;
						TG.curinput.locfield := 0;
						TG.curcmd := TG.eqtb[TG.curcs-1].hh.b0;
						TG.curchr := TG.eqtb[TG.curcs-1].hh.rh;
						IF TG.curcmd > 100 THEN
							TG.curcmd := 0;
							TG.curchr := 257;
						END (* IF *);
					ELSE
						checkoutervalidity
					END (* IF *)
				END (* IF *);
			ELSE
				TG.curcmd := t DIV 256;
				TG.curchr := t MOD 256;
				CASE TG.curcmd OF
						1 : 	INC(TG.alignstate)
					| 2 : 	DEC(TG.alignstate)
					| 5 : 	begintokenlist(TG.paramstack[TG.curinput.limitfield+TG.curchr-1], 0);
								goto := 20;	DebugPrintValue("getnext: goto=", 20);	EXIT	(* GOTO 20 *)
				ELSE
				END (* CASE *)
			END (* IF *)
		ELSE
			endtokenlist;
			goto := 20;	DebugPrintValue("getnext: goto=", 20);	EXIT	(* GOTO 20 *)
		END (* IF *)
	END (* IF *);
	IF goto = 20 THEN
		EXIT
	END; (* IF *)
	IF TG.curcmd <= 5 THEN
		IF TG.curcmd >= 4 THEN
			IF TG.alignstate = 0 THEN
				IF TG.scannerstatus = 4 THEN
					fatalerror(592)
				END (* IF *);
				TG.curcmd := TG.mem[TG.curalign+5].hh.lh;
				TG.mem[TG.curalign+5].hh.lh := TG.curchr;
				IF TG.curcmd = 63 THEN
					begintokenlist(TG.memtop-10, 2)
				ELSE
					begintokenlist(TG.mem[TG.curalign+2].int, 2)
				END (* IF *);
				TG.alignstate := 1000000;
				goto := 20;	DebugPrintValue("getnext: goto=", 20);	EXIT	(* GOTO 20 *)
			END (* IF *)
		END (* IF *)
	END (* IF *);
	goto := -1;	EXIT
	END; (* LOOP *)
	IF goto # 20 THEN
		EXIT
	END (* IF *)
	END (* LOOP *);

	DebugPrintValue("getnext2:  curchr=", TG.curchr);
	DebugPrintValue("getnext2:  curcmd=", TG.curcmd);
	DebugPrintValue("getnext2:  curcs=", TG.curcs);

(* 10 :  *)
END getnext;

PROCEDURE gettoken*;
BEGIN
	Debug("TE.gettoken");
	TG.nonewcontrolsequence := FALSE;
	getnext;
	TG.nonewcontrolsequence := TRUE;
	IF TG.curcs = 0 THEN
		TG.curtok := (TG.curcmd*256)+TG.curchr
	ELSE
		TG.curtok := 4095+TG.curcs
	END (* IF *);
END gettoken;

PROCEDURE giveerrhelp;
BEGIN
	Debug("TE.giveerrhelp");
	tokenshow(TG.eqtb[10821-1].hh.rh);
END giveerrhelp;

PROCEDURE normalizeselector*;
BEGIN
	Debug("TE.normalizeselector");
	IF TG.logopened THEN
		TG.selector := 19
	ELSE
		TG.selector := 17
	END (* IF *);
	IF TG.jobname = 0 THEN
		openlogfile
	END (* IF *);
	IF TG.interaction = 0 THEN
		DEC(TG.selector)
	END (* IF *);
END normalizeselector;

PROCEDURE fatalerror*(s : TG.strnumber);
BEGIN
	Debug("TE.fatalerror");
	normalizeselector;
	IF TG.interaction = 3 THEN

	END (* IF *);
	printnl(262);
	print(285);
	TG.helpptr := 1;
	TG.helpline[0] := s;
	IF TG.interaction = 3 THEN
		TG.interaction := 2
	END (* IF *);
	IF TG.logopened THEN
		error
	END (* IF *);
	TG.history := 3;
	jumpout;
END fatalerror;

PROCEDURE overflow*(s : TG.strnumber; n : LONGINT);
BEGIN
	Debug("TE.overflow");
	normalizeselector;
	IF TG.interaction = 3 THEN
	END (* IF *);
	printnl(262);
	print(286);
	print(s);
	printchar(61);
	printint(n);
	printchar(93);
	TG.helpptr := 2;
	TG.helpline[1] := 287;
	TG.helpline[0] := 288;
	IF TG.interaction = 3 THEN
		TG.interaction := 2
	END (* IF *);
	IF TG.logopened THEN
		error
	END (* IF *);
	TG.history := 3;
	jumpout;
END overflow;

PROCEDURE pauseforinstructions*;
BEGIN
	Debug("TE.pauseforinstructions");
	IF TG.OKtointerrupt THEN
		TG.interaction := 3;
		IF (TG.selector = 18) OR (TG.selector = 16) THEN
			INC(TG.selector)
		END (* IF *);
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(294);
		TG.helpptr := 3;
		TG.helpline[2] := 295;
		TG.helpline[1] := 296;
		TG.helpline[0] := 297;
		TG.deletionsallowed := FALSE;
		error;
		TG.deletionsallowed := TRUE;
		TG.interrupt := 0;
	END (* IF *);
END pauseforinstructions;

PROCEDURE error*;
(* LABEL : 22, 10 *)
VAR
	c : TG.ASCIIcode;
	s1, s2, s3, s4 : LONGINT;
BEGIN
	Debug("TE.error");
	IF TG.history < 2 THEN
		TG.history := 2
	END (* IF *);
	printchar(46);
	showcontext;
	IF TG.interaction = 3 THEN
		WHILE TRUE DO
(* 22 :  *)
			LOOP
			clearforerrorprompt;
			print(264);
			terminput;
			IF TG.last = TG.first THEN
				RETURN	(* GOTO 10 *)
			END (* IF *);
			c := TG.buffer[TG.first];
			IF c >= 97 THEN
				c := c-32
			END (* IF *);
			CASE c OF
					48..57 : 	IF TG.deletionsallowed THEN
										s1 := TG.curtok;
										s2 := TG.curcmd;
										s3 := TG.curchr;
										s4 := TG.alignstate;
										TG.alignstate := 1000000;
										TG.OKtointerrupt := FALSE;
										IF (TG.last > TG.first+1) & (TG.buffer[TG.first+1] >= 48) & (TG.buffer[TG.first+1] <= 57) THEN
											c := c*10+TG.buffer[TG.first+1]-48*11
										ELSE
											c := c-48
										END (* IF *);
										WHILE c > 0 DO
											gettoken;
											DEC(c);
										END (* WHILE *);
										TG.curtok := s1;
										TG.curcmd := s2;
										TG.curchr := s3;
										TG.alignstate := s4;
										TG.OKtointerrupt := TRUE;
										TG.helpptr := 2;
										TG.helpline[1] := 277;
										TG.helpline[0] := 278;
										showcontext;
										EXIT	(* GOTO 22 *)
									END (* IF *)
				| 69 : 	IF TG.baseptr > 0 THEN
									TG.editnamestart := TG.strstart[TG.inputstack[TG.baseptr].namefield];
									TG.editnamelength := TG.strstart[TG.inputstack[TG.baseptr].namefield+1]-TG.strstart[TG.inputstack[TG.baseptr].namefield];
									TG.editline := TG.line;
									jumpout;
								END (* IF *)
				| 72 : 	IF TG.useerrhelp THEN
								giveerrhelp;
								TG.useerrhelp := FALSE;
							ELSE
								IF TG.helpptr = 0 THEN
									TG.helpptr := 2;
									TG.helpline[1] := 279;
									TG.helpline[0] := 280;
								END (* IF *);
								REPEAT
									DEC(TG.helpptr);
									print(TG.helpline[TG.helpptr]);
									println;
								UNTIL TG.helpptr = 0;
							END (* IF *);
							TG.helpptr := 4;
							TG.helpline[3] := 281;
							TG.helpline[2] := 280;
							TG.helpline[1] := 282;
							TG.helpline[0] := 283;
							EXIT	(* GOTO 22 *)
				| 73 : 	beginfilereading;
							IF TG.last > TG.first+1 THEN
								TG.curinput.locfield := TG.first+1;
								TG.buffer[TG.first] := 32;
							ELSE
								print(276);
								terminput;
								TG.curinput.locfield := TG.first;
							END (* IF *);
							TG.first := TG.last;
							TG.curinput.limitfield := TG.last-1;
							RETURN	(* GOTO 10 *)
				| 81, 82, 83 : 	TG.errorcount := 0;
										TG.interaction := 0+c-81;
										print(271);
										CASE c OF
												81 : 	printesc(272);
															DEC(TG.selector);
											| 82 : 	printesc(273)
											| 83 : 	printesc(274)
										END (* CASE *);
										print(275);
										println;
										RETURN	(* GOTO 10 *)
				| 88 : 	TG.interaction := 2;
							jumpout;
			ELSE
			END (* CASE *);
			print(265);
			printnl(266);
			printnl(267);
			IF TG.baseptr > 0 THEN
				print(268)
			END (* IF *);
			IF TG.deletionsallowed THEN
				printnl(269)
			END (* IF *);
			printnl(270);
			END (* LOOP *)
		END (* WHILE *)
	END (* IF *);
	INC(TG.errorcount);
	IF TG.errorcount = 100 THEN
		printnl(263);
		TG.history := 3;
		jumpout;
	END (* IF *);
	IF TG.interaction > 0 THEN
		DEC(TG.selector)
	END (* IF *);
	IF TG.useerrhelp THEN
		println;
		giveerrhelp;
	ELSE
		WHILE TG.helpptr > 0 DO
			DEC(TG.helpptr);
			printnl(TG.helpline[TG.helpptr]);
		END (* WHILE *)
	END (* IF *);
	println;
	IF TG.interaction > 0 THEN
		INC(TG.selector)
	END (* IF *);
	println;
(* 10 :  *)
END error;

PROCEDURE getstringsstarted*() : BOOLEAN;
(* LABEL : 30, 10 *)
VAR
	k, l : LONGINT;
	m, n : CHAR;	(*TG.ASCIIcode;*)
	g : TG.strnumber;
	a : LONGINT;
	c : BOOLEAN;
BEGIN
	Debug("TE.getstringsstarted");
	TG.CheckINITEX("getstringstarted");
	TG.poolptr := 0;
	TG.strptr := 0;
	TG.strstart[0] := 0;
	FOR k := 0 TO 255 DO
		IF ((k < 32) OR (k > 126)) THEN
			TG.strpool[TG.poolptr] := 94;
			INC(TG.poolptr);
			TG.strpool[TG.poolptr] := 94;
			INC(TG.poolptr);
			IF k < 64 THEN
				TG.strpool[TG.poolptr] := k+64;
				INC(TG.poolptr);
			ELSE
				IF k < 128 THEN
					TG.strpool[TG.poolptr] := k-64;
					INC(TG.poolptr);
				ELSE
					l := k DIV 16;
					IF l < 10 THEN
						TG.strpool[TG.poolptr] := l+48;
						INC(TG.poolptr);
					ELSE
						TG.strpool[TG.poolptr] := l+87;
						INC(TG.poolptr);
					END (* IF *);
					l := k MOD 16;
					IF l < 10 THEN
						TG.strpool[TG.poolptr] := l+48;
						INC(TG.poolptr);
					ELSE
						TG.strpool[TG.poolptr] := l+87;
						INC(TG.poolptr);
					END (* IF *);
				END (* IF *)
			END (* IF *);
		ELSE
			TG.strpool[TG.poolptr] := k;
			INC(TG.poolptr);
		END (* IF *);
		g := makestring();
	END (* FOR *);
	TG.nameoffile := TG.poolname;
	(*vstrcpy(TG.nameoffile+1, TG.poolname);
	TG.nameoffile[0-1] := " ";
	TG.nameoffile[strlen(TG.poolname)+1-1] := " ";*)
	TG.namelength := Length(TG.poolname);	(*TG.namelength := strlen(TG.poolname);*)
	IF aopenin(TG.poolfile, TG.poolfilerider (*TEXPOOLPATH*)) THEN
		c := FALSE;
		REPEAT
			IF eof(TG.poolfilerider) THEN	(*IF eof(TG.poolfile) THEN*)
				termwritestring("! tex.pool has no check sum.");
				aclose(TG.poolfile);
				RETURN FALSE	(* GOTO 10 *)
			END (* IF *);
			read(TG.poolfilerider, m);
			read(TG.poolfilerider, n);
			IF m = "*" THEN
				a := 0;
				k := 1;
				LOOP
					WHILE TRUE DO
						IF (ORD(n) < 48) OR (ORD(n) > 57) THEN
						(*IF (TG.xord[ORD(n)] < 48) OR (TG.xord[ORD(n)] > 57) THEN*)
							termwritestring("! tex.pool check sum doesn't have nine digits.");
							aclose(TG.poolfile);
							RETURN FALSE	(* GOTO 10 *)
						END (* IF *);
						a := 10*a+ORD(n)-48;	(*a := 10*a+TG.xord[ORD(n)]-48;*)
						IF k = 9 THEN
							EXIT	(* GOTO 30 *)
						END (* IF *);
						INC(k);
						read(TG.poolfilerider, n);
					END (* WHILE *)
				END; (* LOOP *)

(* 30 :  *)
				IF a # 367403084 THEN
					termwritestring("! tex.pool doesn't match; tangle me again.");
					aclose(TG.poolfile);
					RETURN FALSE	(* GOTO 10 *)
				END (* IF *);
				c := TRUE;
			ELSE
				IF (ORD(m) < 48) OR (ORD(m) > 57) OR (ORD(n) < 48) OR (ORD(n) > 57) THEN
				(*IF (TG.xord[ORD(m)] < 48) OR (TG.xord[ORD(m)] > 57) OR (TG.xord[ORD(n)] < 48) OR (TG.xord[ORD(n)] > 57) THEN*)
					termwritestring("! tex.pool line doesn't begin with two digits.");
					aclose(TG.poolfile);
					RETURN FALSE	(* GOTO 10 *)
				END (* IF *);
				l := ORD(m)*10+ORD(n)-48*11;
				(*l := TG.xord[ORD(m)]*10+TG.xord[ORD(n)]-48*11;*)
				IF TG.poolptr+l+TG.stringvacancies > TG.poolsize THEN
					termwritestring("! You have to increase POOLSIZE.");
					aclose(TG.poolfile);
					RETURN FALSE	(* GOTO 10 *)
				END (* IF *);
				FOR k := 1 TO l DO
					IF eoln(TG.poolfilerider) THEN	(*IF eoln(TG.poolfile) THEN*)
						m := " "
					ELSE
						read(TG.poolfilerider, m)
					END (* IF *);
					TG.strpool[TG.poolptr] := ORD(m);
					(*TG.strpool[TG.poolptr] := TG.xord[ORD(m)];*)
					INC(TG.poolptr);
				END (* FOR *);
				readln(TG.poolfilerider);
				g := makestring();
			END (* IF *);
		UNTIL c;
		aclose(TG.poolfile);
		RETURN TRUE;
	ELSE
		termwritestring("! I can't read tex.pool.");
		RETURN FALSE	(* GOTO 10 *)
	END (* IF *)
(* 10 :  *)
END getstringsstarted;

PROCEDURE firstfit*(p : TG.triepointer);
(* LABEL : 45, 40 *)
VAR
	h : TG.triepointer;
	z : TG.triepointer;
	q : TG.triepointer;
	c : TG.ASCIIcode;
	l, r : TG.triepointer;
	ll : LONGINT;
	goto : SHORTINT;
BEGIN
	Debug("TE.firstfit");
	CheckINITEX("firstfit");
	c := TG.triec[p];
	z := TG.triemin[c];
	LOOP
		WHILE TRUE DO
			LOOP
				h := z-c;
				IF TG.triemax < h+256 THEN
					IF TG.triesize <= h+256 THEN
						overflow(945, TG.triesize)
					END (* IF *);
					REPEAT
						INC(TG.triemax);
						TG.trietaken[TG.triemax-1] := FALSE;
						TG.trietrl[TG.triemax] := TG.triemax+1;
						TG.trietro[TG.triemax] := TG.triemax-1;
					UNTIL TG.triemax = h+256;
				END (* IF *);
				IF TG.trietaken[h-1] THEN
					goto := 45;	EXIT	(* GOTO 45 *)
				END (* IF *);
				q := TG.trier[p];
				WHILE q > 0 DO
					IF TG.trietrl[h+TG.triec[q]] = 0 THEN
						goto := 45;	EXIT	(* GOTO 45 *)
					END (* IF *);
					q := TG.trier[q];
				END (* WHILE *);
				goto := 40;	EXIT	(* GOTO 40 *)
			END; (* LOOP *)
	
(* 45 :  *)
			IF goto = 45 THEN
				z := TG.trietrl[z]
			ELSE
				EXIT
			END (* IF *)
		END (* WHILE *);
	END; (* LOOP *)

(* 40 :  *)
	TG.trietaken[h-1] := TRUE;
	TG.triehash[p] := h;
	q := p;
	REPEAT
		z := h+TG.triec[q];
		l := TG.trietro[z];
		r := TG.trietrl[z];
		TG.trietro[r] := l;
		TG.trietrl[l] := r;
		TG.trietrl[z] := 0;
		IF l < 256 THEN
			IF z < 256 THEN
				ll := z
			ELSE
				ll := 256
			END (* IF *);
			REPEAT
				TG.triemin[l] := r;
				INC(l);
			UNTIL l = ll;
		END (* IF *);
		q := TG.trier[q];
	UNTIL q = 0;
END firstfit;

PROCEDURE confusion*(s : TG.strnumber);
BEGIN
	Debug("IO.confusion");
	normalizeselector;
	IF TG.history < 2 THEN
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(289);
		print(s);
		printchar(41);
		TG.helpptr := 1;
		TG.helpline[0] := 290;
	ELSE
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(291);
		TG.helpptr := 2;
		TG.helpline[1] := 292;
		TG.helpline[0] := 293;
	END (* IF *);
	IF TG.interaction = 3 THEN
		TG.interaction := 2
	END (* IF *);
	IF TG.logopened THEN
		error
	END (* IF *);
	TG.history := 3;
	jumpout;
END confusion;

PROCEDURE flushnodelist*(p : TG.halfword);
(* LABEL : 30 *)
VAR
	q : TG.halfword;
BEGIN
	Debug("IO.flushnodelist");
	WHILE p # 0 DO
		q := TG.mem[p].hh.rh;
		IF (p >= TG.himemmin) THEN
			TG.mem[p].hh.rh := TG.avail;
			TG.avail := p;
		ELSE
			LOOP
			CASE TG.mem[p].hh.b0 OF
					0, 1, 13 : 	flushnodelist(TG.mem[p+5].hh.rh);
										freenode(p, 7);
										EXIT	(* GOTO 30 *)
				| 2 : 	freenode(p, 4);
							EXIT	(* GOTO 30 *)
				| 3 : 	flushnodelist(TG.mem[p+4].hh.lh);
							deleteglueref(TG.mem[p+4].hh.rh);
							freenode(p, 5);
							EXIT	(* GOTO 30 *)
				| 8 : 	CASE TG.mem[p].hh.b1 OF
									0 : 	freenode(p, 3)
								| 1, 3 : 	deletetokenref(TG.mem[p+1].hh.rh);
											freenode(p, 2);
											EXIT	(* GOTO 30 *)
								| 2, 4 : 	freenode(p, 2)
							ELSE
								confusion(1289)
							END (* CASE *);
							EXIT	(* GOTO 30 *)
				| 10 : 	IF TG.mem[TG.mem[p+1].hh.lh].hh.rh = 0 THEN
								freenode(TG.mem[p+1].hh.lh, 4)
							ELSE
								DEC(TG.mem[TG.mem[p+1].hh.lh].hh.rh)
							END (* IF *);
							IF TG.mem[p+1].hh.rh # 0 THEN
								flushnodelist(TG.mem[p+1].hh.rh)
							END (* IF *);
				| 11, 9, 12 : 
				| 6 : 	flushnodelist(TG.mem[p+1].hh.rh)
				| 4 : 	deletetokenref(TG.mem[p+1].int)
				| 7 : 	flushnodelist(TG.mem[p+1].hh.lh);
							flushnodelist(TG.mem[p+1].hh.rh);
				| 5 : 	flushnodelist(TG.mem[p+1].int)
				| 14 : 	freenode(p, 3);
							EXIT	(* GOTO 30 *)
				| 15 : 	flushnodelist(TG.mem[p+1].hh.lh);
							flushnodelist(TG.mem[p+1].hh.rh);
							flushnodelist(TG.mem[p+2].hh.lh);
							flushnodelist(TG.mem[p+2].hh.rh);
							freenode(p, 3);
							EXIT	(* GOTO 30 *);
				| 16..24, 26..29 : 	IF TG.mem[p+1].hh.rh >= 2 THEN
													flushnodelist(TG.mem[p+1].hh.lh)
												END (* IF *);
												IF TG.mem[p+2].hh.rh >= 2 THEN
													flushnodelist(TG.mem[p+2].hh.lh)
												END (* IF *);
												IF TG.mem[p+3].hh.rh >= 2 THEN
													flushnodelist(TG.mem[p+3].hh.lh)
												END (* IF *);
												IF TG.mem[p].hh.b0 = 24 THEN
													freenode(p, 5)
												ELSE
													IF TG.mem[p].hh.b0 = 28 THEN
														freenode(p, 5)
													ELSE
														freenode(p, 4)
													END (* IF *)
												END (* IF *);
												EXIT	(* GOTO 30 *)
				| 30, 31 : 	freenode(p, 4);
									EXIT	(* GOTO 30 *);
				| 25 : 	flushnodelist(TG.mem[p+2].hh.lh);
							flushnodelist(TG.mem[p+3].hh.lh);
							freenode(p, 6);
							EXIT	(* GOTO 30 *)
			ELSE
				confusion(350)
			END (* CASE *);
			freenode(p, 2);
			EXIT
			END (* LOOP *)
(* 30 :  *)
		END (* IF *);
		p := q;
	END (* WHILE *);
END flushnodelist;

PROCEDURE eqdestroy*(w : TG.memoryword);
VAR
	q : TG.halfword;
BEGIN
	Debug("TE.eqdestroy");
	DebugPrintValue("eqdestroy:  w.hh.b0=", w.hh.b0);
	CASE w.hh.b0 OF
			111, 112, 113, 114 : 	deletetokenref(w.hh.rh)
		| 117 : 	deleteglueref(w.hh.rh)
		| 118 : 	q := w.hh.rh;
						IF q # 0 THEN
							freenode(q, TG.mem[q].hh.lh+TG.mem[q].hh.lh+1)
						END (* IF *);
		| 119 : 	flushnodelist(w.hh.rh)
	ELSE
	END (* CASE *);
END eqdestroy;

PROCEDURE unsave*;
(* LABEL : 30 *)
VAR
	p : TG.halfword;
	l : TG.quarterword;
	t : TG.halfword;
BEGIN
	Debug("TE.unsave");
	DebugPrintValue("unsave:  curlevel=", TG.curlevel);
	IF TG.curlevel > 1 THEN
		DEC(TG.curlevel);
		LOOP
			WHILE TRUE DO
				DEC(TG.saveptr);
				IF TG.savestack[TG.saveptr].hh.b0 = 3 THEN
					Debug("unsave:  goto=30");	EXIT	(* GOTO 30 *)
				END (* IF *);
				p := TG.savestack[TG.saveptr].hh.rh;
				IF TG.savestack[TG.saveptr].hh.b0 = 2 THEN
					t := TG.curtok;
					TG.curtok := p;
					backinput;
					TG.curtok := t;
				ELSE
					IF TG.savestack[TG.saveptr].hh.b0 = 0 THEN
						l := TG.savestack[TG.saveptr].hh.b1;
						DEC(TG.saveptr);
					ELSE
						TG.savestack[TG.saveptr] := TG.eqtb[10281-1]
					END (* IF *);
					IF p < 12663 THEN
						IF TG.eqtb[p-1].hh.b1 = 1 THEN
							eqdestroy(TG.savestack[TG.saveptr]);
						ELSE
							eqdestroy(TG.eqtb[p-1]);
							TG.eqtb[p-1] := TG.savestack[TG.saveptr];
						END (* IF *)
					ELSE
						IF TG.xeqlevel[p-12663] # 1 THEN
							TG.eqtb[p-1] := TG.savestack[TG.saveptr];
							TG.xeqlevel[p-12663] := l;
						ELSE
						END (* IF *)
					END (* IF *);
				END (* IF *);
			END (* WHILE *)
		END; (* LOOP *)
(* 30 :  *)
		DebugPrintValue("unsave:  saveptr=", TG.saveptr);
		TG.curgroup := TG.savestack[TG.saveptr].hh.b1;
		TG.curboundary := TG.savestack[TG.saveptr].hh.rh;
	ELSE
		confusion(540)
	END (* IF *);
END unsave;

PROCEDURE pushnest*;
BEGIN
	Debug("TE.pushnest");
	IF TG.nestptr > TG.maxneststack THEN
		TG.maxneststack := TG.nestptr;
		IF TG.nestptr = TG.nestsize THEN
			overflow(359, TG.nestsize)
		END (* IF *);
	END (* IF *);
	TG.nest[TG.nestptr] := TG.curlist;
	INC(TG.nestptr);
	TG.curlist.headfield := getavail();
	TG.curlist.tailfield := TG.curlist.headfield;
	TG.curlist.pgfield := 0;
	TG.curlist.mlfield := TG.line;
END pushnest;

PROCEDURE popnest*;
BEGIN
	Debug("TE.popnest");
	DebugPrintValue("popnest:  curlist.headfield=", TG.curlist.headfield);
	DebugPrintValue("popnest:  avail=", TG.avail);
	TG.mem[TG.curlist.headfield].hh.rh := TG.avail;
	TG.avail := TG.curlist.headfield;
	DEC(TG.nestptr);
	DebugPrintValue("popnest:  nestptr=", TG.nestptr);
	TG.curlist := TG.nest[TG.nestptr];
END popnest;

PROCEDURE finmlist*(p : TG.halfword) : TG.halfword;
VAR
	q : TG.halfword;
BEGIN
	Debug("TE.finmlist");
	IF TG.curlist.auxfield.int # 0 THEN
		TG.mem[TG.curlist.auxfield.int+3].hh.rh := 3;
		TG.mem[TG.curlist.auxfield.int+3].hh.lh := TG.mem[TG.curlist.headfield].hh.rh;
		IF p = 0 THEN
			q := TG.curlist.auxfield.int
		ELSE
			q := TG.mem[TG.curlist.auxfield.int+2].hh.lh;
			IF TG.mem[q].hh.b0 # 30 THEN
				confusion(871)
			END (* IF *);
			TG.mem[TG.curlist.auxfield.int+2].hh.lh := TG.mem[q].hh.rh;
			TG.mem[q].hh.rh := TG.curlist.auxfield.int;
			TG.mem[TG.curlist.auxfield.int].hh.rh := p;
		END (* IF *);
	ELSE
		TG.mem[TG.curlist.tailfield].hh.rh := p;
		q := TG.mem[TG.curlist.headfield].hh.rh;
	END (* IF *);
	popnest;
	RETURN q;
END finmlist;

PROCEDURE interror*(n : LONGINT);
BEGIN
	Debug("IO.interror");
	print(284);
	printint(n);
	printchar(41);
	error;
END interror;

PROCEDURE newsavelevel*(c : TG.groupcode);
BEGIN
	Debug("IO.newsavelevel");
	IF TG.saveptr > TG.maxsavestack THEN
		TG.maxsavestack := TG.saveptr;
		IF TG.maxsavestack > TG.savesize-6 THEN
			overflow(538, TG.savesize)
		END (* IF *);
	END (* IF *);
	TG.savestack[TG.saveptr].hh.b0 := 3;
	TG.savestack[TG.saveptr].hh.b1 := TG.curgroup;
	TG.savestack[TG.saveptr].hh.rh := TG.curboundary;
	IF TG.curlevel = 255 THEN
		overflow(539, 255)
	END (* IF *);
	TG.curboundary := TG.saveptr;
	INC(TG.curlevel);
	INC(TG.saveptr);
	TG.curgroup := c;
END newsavelevel;

PROCEDURE wmakenamestring*(VAR f : TG.wordfile) : TG.strnumber;
BEGIN
	Debug("IO.wmakenamestring");
	RETURN makenamestring();
END wmakenamestring;

PROCEDURE getnode*(s : LONGINT) : TG.halfword;
(* LABEL : 40, 10, 20 *)
VAR
	p : TG.halfword;
	q : TG.halfword;
	r : LONGINT;
	t : LONGINT;
	goto : SHORTINT;
BEGIN
	Debug("TE.getnode");
(* 20 :  *)
	LOOP
		goto := -1;
		p := TG.rover;
		REPEAT
			goto := -1;
			q := p+TG.mem[p].hh.lh;
			WHILE (TG.mem[q].hh.rh = 262143) DO
				t := TG.mem[q+1].hh.rh;
				IF q = TG.rover THEN
					TG.rover := t
				END (* IF *);
				TG.mem[t+1].hh.lh := TG.mem[q+1].hh.lh;
				TG.mem[TG.mem[q+1].hh.lh+1].hh.rh := t;
				q := q+TG.mem[q].hh.lh;
			END (* WHILE *);
			r := q-s;
			IF r > (p+1) THEN
			(*IF r > toint(p+1) THEN*)
				TG.mem[p].hh.lh := r-p;
				TG.rover := p;
				goto := 40;	EXIT	(* GOTO 40 *)
			END (* IF *);
			IF r = p THEN
				IF TG.mem[p+1].hh.rh # p THEN
					TG.rover := TG.mem[p+1].hh.rh;
					t := TG.mem[p+1].hh.lh;
					TG.mem[TG.rover+1].hh.lh := t;
					TG.mem[t+1].hh.rh := TG.rover;
					goto := 40;	EXIT	(* GOTO 40 *)
				END (* IF *)
			END (* IF *);
			TG.mem[p].hh.lh := q-p;
			p := TG.mem[p+1].hh.rh;
		UNTIL p = TG.rover;
		IF s = 1073741824 THEN
			RETURN 262143	(* GOTO 10 *)
		END (* IF *);
		IF TG.lomemmax+2 < TG.himemmin THEN
			IF TG.lomemmax+2 <= 262143 THEN
				IF TG.himemmin-TG.lomemmax >= 1998 THEN
					t := TG.lomemmax+1000
				ELSE
					t := TG.lomemmax+1+(TG.himemmin-TG.lomemmax) DIV 2
				END (* IF *);
				p := TG.mem[TG.rover+1].hh.lh;
				q := TG.lomemmax;
				TG.mem[p+1].hh.rh := q;
				TG.mem[TG.rover+1].hh.lh := q;
				IF t > 262143 THEN
					t := 262143
				END (* IF *);
				TG.mem[q+1].hh.rh := TG.rover;
				TG.mem[q+1].hh.lh := p;
				TG.mem[q].hh.rh := 262143;
				TG.mem[q].hh.lh := t-TG.lomemmax;
				TG.lomemmax := t;
				TG.mem[TG.lomemmax].hh.rh := 0;
				TG.mem[TG.lomemmax].hh.lh := 0;
				TG.rover := q;
				goto := 20;	(* GOTO 20 *)
			END (* IF *)
		END (* IF *);
		IF goto # 20 THEN
			overflow(298, TG.memmax+1-TG.memmin);	EXIT
		END (* IF *)
	END; (* LOOP *)

(* 40 :  *)
	TG.mem[r].hh.rh := 0;
	RETURN r
(* 10 :  *)
END getnode;

PROCEDURE sortavail*;
VAR
	p, q, r : TG.halfword;
	oldrover : TG.halfword;
BEGIN
	Debug("IO.sortavail");
	CheckINITEX("sortavail");
	p := getnode(1073741824);
	p := TG.mem[TG.rover+1].hh.rh;
	TG.mem[TG.rover+1].hh.rh := 262143;
	oldrover := TG.rover;
	WHILE p # oldrover DO
		IF p < TG.rover THEN
			q := p;
			p := TG.mem[q+1].hh.rh;
			TG.mem[q+1].hh.rh := TG.rover;
			TG.rover := q;
		ELSE
			q := TG.rover;
			WHILE TG.mem[q+1].hh.rh < p DO
				q := TG.mem[q+1].hh.rh
			END (* WHILE *);
			r := TG.mem[p+1].hh.rh;
			TG.mem[p+1].hh.rh := TG.mem[q+1].hh.rh;
			TG.mem[q+1].hh.rh := p;
			p := r;
		END (* IF *)
	END (* WHILE *);
	p := TG.rover;
	WHILE TG.mem[p+1].hh.rh # 262143 DO
		TG.mem[TG.mem[p+1].hh.rh+1].hh.lh := p;
		p := TG.mem[p+1].hh.rh;
	END (* WHILE *);
	TG.mem[p+1].hh.rh := TG.rover;
	TG.mem[TG.rover+1].hh.lh := p;
END sortavail;


BEGIN (* TeXError *)
(* From TeXGlobals *)
	streqbuf := TG.streqbuf;
	runaway := TG.runaway;
	flushlist := TG.flushlist;
	deletetokenref := TG.deletetokenref;
	begindiagnostic := TG.begindiagnostic;
	printesc := TG.printesc;
	printcmdchr := TG.printcmdchr;
	print := TG.print;
	tokenshow := TG.tokenshow;
	enddiagnostic := TG.enddiagnostic;
	printnl := TG.printnl;
	aclose := TG.aclose;
	println := TG.println;
	aopenout := TG.aopenout;
	packfilename := TG.packfilename;
	slowprint := TG.slowprint;
	printint := TG.printint;
	printchar := TG.printchar;
	printtwo := TG.printtwo;
	showcontext := TG.showcontext;
	printfilename := TG.printfilename;
	writestring := TG.writestring;
	writechar := TG.writechar;
	sprintcs := TG.sprintcs;
	inputln := TG.inputln;
	Length := TG.Length;
	aopenin := TG.aopenin;
	eof := TG.eof ;
	eoln := TG.eoln;
	readln := TG.readln;
	read := TG.read;
	termwritestring := TG.termwritestring;
	CheckINITEX := TG.CheckINITEX;
	Debug := TG.Debug;
	DebugPrintValue := TG.DebugPrintValue;
	jumpout := TG.jumpout;
	freenode := TG.freenode;
	deleteglueref := TG.deleteglueref;
END TeXError.
