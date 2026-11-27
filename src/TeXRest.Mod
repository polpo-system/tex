(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

(* Edward Muller 20.02.1999 *)
(*
	changes to TeX code in red.
	debug code in green.
	comments, labels & gotos in blue.
	oops! in pink
*)

MODULE TeXRest;

IMPORT TG := TeXGlobals, TE := TeXError, IO := TeXIO, Files;


(* -------------------------------------------------------------------------- *)

VAR
(* From TeXGlobals *)
	println : PROCEDURE;
	printnl : PROCEDURE (s : TG.strnumber);
	print : PROCEDURE (s : LONGINT);
	printint : PROCEDURE (n : LONGINT);
	begindiagnostic : PROCEDURE;
	showbox : PROCEDURE (p : TG.halfword);
	enddiagnostic : PROCEDURE (blankline : BOOLEAN);
	badness : PROCEDURE (t, s : TG.scaled) : TG.halfword;
	printscaled : PROCEDURE (s : TG.scaled);
	freenode : PROCEDURE (p : TG.halfword; s : TG.halfword);
	shortdisplay : PROCEDURE (p : LONGINT);
	slowprint : PROCEDURE (s : LONGINT);
	printchar : PROCEDURE (s : TG.ASCIIcode);
	deleteglueref : PROCEDURE (p : TG.halfword);
	flushlist : PROCEDURE (p : TG.halfword);
	toint : PROCEDURE (x : LONGINT) : LONGINT;
	Debug : PROCEDURE (str : ARRAY OF CHAR);

(* From TeXError *)
	getavail : PROCEDURE () : TG.halfword;
	error : PROCEDURE;
	pauseforinstructions : PROCEDURE;
	confusion : PROCEDURE (s : TG.strnumber);
	flushnodelist : PROCEDURE (p : TG.halfword);
	popnest : PROCEDURE;
	getnode : PROCEDURE (s : LONGINT) : TG.halfword;

(* From TeXIO *)
	scanfourbitint : PROCEDURE;
	scanint : PROCEDURE;
	newrule : PROCEDURE () : TG.halfword;
	newspec : PROCEDURE (p : TG.halfword) : TG.halfword;
	newparamglue : PROCEDURE (n : TG.smallnumber) : TG.halfword;
	appendtovlist : PROCEDURE (b : TG.halfword);
	newpenalty : PROCEDURE (m : LONGINT) : TG.halfword;
	inittrie : PROCEDURE;



(* -------------------------------------------------------------------------- *)


PROCEDURE newwhatsit*(s : TG.smallnumber; w : TG.smallnumber);
VAR
	p : TG.halfword;
BEGIN
	Debug("TR.newwhatsit");
	p := getnode(w);
	TG.mem[p].hh.b0 := 8;
	TG.mem[p].hh.b1 := s;
	TG.mem[TG.curlist.tailfield].hh.rh := p;
	TG.curlist.tailfield := p;
END newwhatsit;

PROCEDURE newwritewhatsit*(w : TG.smallnumber);
BEGIN
	Debug("TR.newwritewhatsit");
	newwhatsit(TG.curchr, w);
	IF w # 2 THEN
		scanfourbitint
	ELSE
		scanint;
		IF TG.curval < 0 THEN
			TG.curval := 17
		ELSE
			IF TG.curval > 15 THEN
				TG.curval := 16
			END (* IF *)
		END (* IF *);
	END (* IF *);
	TG.mem[TG.curlist.tailfield+1].hh.lh := TG.curval;
END newwritewhatsit;

PROCEDURE newnullbox*() : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TR.newnullbox");
	p := getnode(7);
	TG.mem[p].hh.b0 := 0;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].int := 0;
	TG.mem[p+2].int := 0;
	TG.mem[p+3].int := 0;
	TG.mem[p+4].int := 0;
	TG.mem[p+5].hh.rh := 0;
	TG.mem[p+5].hh.b0 := 0;
	TG.mem[p+5].hh.b1 := 0;
	TG.mem[p+6].gr := 0.0;
	RETURN p;
END newnullbox;

PROCEDURE vpackage*(p : TG.halfword; h : TG.scaled; m : TG.smallnumber; l : TG.scaled) : TG.halfword;
(* LABEL : 50, 10 *)
VAR
	r : TG.halfword;
	w, d, x : TG.scaled;
	s : TG.scaled;
	g : TG.halfword;
	o : TG.glueord;
BEGIN
	Debug("TR.vpackage");
	TG.lastbadness := 0;
	r := getnode(7);
	TG.mem[r].hh.b0 := 1;
	TG.mem[r].hh.b1 := 0;
	TG.mem[r+4].int := 0;
	TG.mem[r+5].hh.rh := p;
	w := 0;
	d := 0;
	x := 0;
	TG.totalstretch[0] := 0;
	TG.totalshrink[0] := 0;
	TG.totalstretch[1] := 0;
	TG.totalshrink[1] := 0;
	TG.totalstretch[2] := 0;
	TG.totalshrink[2] := 0;
	TG.totalstretch[3] := 0;
	TG.totalshrink[3] := 0;
	WHILE p # 0 DO
		IF (p >= TG.himemmin) THEN
			confusion(849)
		ELSE
			CASE TG.mem[p].hh.b0 OF
				0, 1, 2, 13 : 				x := x+d+TG.mem[p+3].int;
				d := TG.mem[p+2].int;
				IF TG.mem[p].hh.b0 >= 2 THEN
					s := 0
				ELSE
					s := TG.mem[p+4].int
				END (* IF *);
				IF TG.mem[p+1].int+s > w THEN
					w := TG.mem[p+1].int+s
				END (* IF *);
				| 				8 : 
				| 				10 : 				x := x+d;
				d := 0;
				g := TG.mem[p+1].hh.lh;
				x := x+TG.mem[g+1].int;
				o := TG.mem[g].hh.b0;
				TG.totalstretch[o] := TG.totalstretch[o]+TG.mem[g+2].int;
				o := TG.mem[g].hh.b1;
				TG.totalshrink[o] := TG.totalshrink[o]+TG.mem[g+3].int;
				IF TG.mem[p].hh.b1 >= 100 THEN
					g := TG.mem[p+1].hh.rh;
					IF TG.mem[g+1].int > w THEN
						w := TG.mem[g+1].int
					END (* IF *);
				END (* IF *);
				| 				11 : 				x := x+d+TG.mem[p+1].int;
				d := 0;
			ELSE

			END (* CASE *)
		END (* IF *);
		p := TG.mem[p].hh.rh;
	END (* WHILE *);
	TG.mem[r+1].int := w;
	IF d > l THEN
		x := x+d-l;
		TG.mem[r+2].int := l;
	ELSE
		TG.mem[r+2].int := d
	END (* IF *);
	IF m = 1 THEN
		h := x+h
	END (* IF *);
	TG.mem[r+3].int := h;
	x := h-x;
LOOP
	IF x = 0 THEN
		TG.mem[r+5].hh.b0 := 0;
		TG.mem[r+5].hh.b1 := 0;
		TG.mem[r+6].gr := 0.0;
		RETURN r	(* GOTO 10 *)
	ELSE
		IF x > 0 THEN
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
			TG.mem[r+5].hh.b1 := o;
			TG.mem[r+5].hh.b0 := 1;
			IF TG.totalstretch[o] # 0 THEN
				TG.mem[r+6].gr := (1.0D0*x)/TG.totalstretch[o]  (* polpo: in double precision *)
			ELSE
				TG.mem[r+5].hh.b0 := 0;
				TG.mem[r+6].gr := 0.0;
			END (* IF *);
			IF o = 0 THEN
				IF TG.mem[r+5].hh.rh # 0 THEN
					TG.lastbadness := badness(x, TG.totalstretch[0]);
					IF TG.lastbadness > TG.eqtb[12690-1].int THEN
						println;
						IF TG.lastbadness > 100 THEN
							printnl(838)
						ELSE
							printnl(839)
						END (* IF *);
						print(850);
						printint(TG.lastbadness);
						EXIT	(* GOTO 50 *)
					END (* IF *);
				END (* IF *)
			END (* IF *);
			RETURN r	(* GOTO 10 *)
		ELSE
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
			TG.mem[r+5].hh.b1 := o;
			TG.mem[r+5].hh.b0 := 2;
			IF TG.totalshrink[o] # 0 THEN
				TG.mem[r+6].gr := (-1.0D0*x)/TG.totalshrink[o]
			ELSE
				TG.mem[r+5].hh.b0 := 0;
				TG.mem[r+6].gr := 0.0;
			END (* IF *);
			IF (TG.totalshrink[o] < -x) & (o = 0) & (TG.mem[r+5].hh.rh # 0) THEN
				TG.lastbadness := 1000000;
				TG.mem[r+6].gr := 1.0;
				IF (-x-TG.totalshrink[0] > TG.eqtb[13239-1].int) OR (TG.eqtb[12690-1].int < 100) THEN
					println;
					printnl(851);
					printscaled(-x-TG.totalshrink[0]);
					print(852);
					EXIT	(* GOTO 50 *)
				END (* IF *);
			ELSE
				IF o = 0 THEN
					IF TG.mem[r+5].hh.rh # 0 THEN
						TG.lastbadness := badness(-x, TG.totalshrink[0]);
						IF TG.lastbadness > TG.eqtb[12690-1].int THEN
							println;
							printnl(853);
							printint(TG.lastbadness);
							EXIT	(* GOTO 50 *)
						END (* IF *);
					END (* IF *)
				END (* IF *)
			END (* IF *);
			RETURN r	(* GOTO 10 *)
		END (* IF *)
	END (* IF *);
	EXIT
END; (* LOOP *)

(* 50 :  *)
	IF TG.outputactive THEN
		print(841)
	ELSE
		IF TG.packbeginline # 0 THEN
			print(843);
			printint(ABS(TG.packbeginline));
			print(844);
		ELSE
			print(845)
		END (* IF *);
		printint(TG.line);
		println;
	END (* IF *);
	begindiagnostic;
	showbox(r);
	enddiagnostic(TRUE);

(* 10 :  *)
	RETURN r
END vpackage;

PROCEDURE hpack*(p : TG.halfword; w : TG.scaled; m : TG.smallnumber) : TG.halfword;
(* LABEL : 21, 50, 10 *)
VAR
	r : TG.halfword;
	q : TG.halfword;
	h, d, x : TG.scaled;
	s : TG.scaled;
	g : TG.halfword;
	o : TG.glueord;
	f : TG.internalfontnumber;
	i : TG.fourquarters;
	hd : TG.eightbits;
	goto : SHORTINT;
BEGIN
	Debug("TR.hpack");
	(*TG.termwritestring("start hpack");	TG.termwriteln;*)
	TG.DebugPrintValue("hpack: start w=", w);
	TG.DebugPrintValue("hpack: start p=", p);
	TG.lastbadness := 0;
	r := getnode(7);
	TG.DebugPrintValue("hpack:  r=", r);
	TG.mem[r].hh.b0 := 0;
	TG.mem[r].hh.b1 := 0;
	TG.mem[r+4].int := 0;
	q := r+5;
	TG.mem[q].hh.rh := p;
	h := 0;
	d := 0;
	x := 0;
	TG.totalstretch[0] := 0;
	TG.totalshrink[0] := 0;
	TG.totalstretch[1] := 0;
	TG.totalshrink[1] := 0;
	TG.totalstretch[2] := 0;
	TG.totalshrink[2] := 0;
	TG.totalstretch[3] := 0;
	TG.totalshrink[3] := 0;
	WHILE p # 0 DO
(* 21 :  *)
		LOOP
		LOOP
		WHILE (p >= TG.himemmin) DO
			f := TG.mem[p].hh.b0;
			i := TG.fontinfo[TG.charbase[f]+TG.mem[p].hh.b1].qqqq;
			hd := i.b1;
			TG.DebugPrintValue("hpack: widthbase[f]=", TG.widthbase[f]);
			TG.DebugPrintValue("hpack: fontinfo[widthbase[f]+i.b0].int=", TG.fontinfo[TG.widthbase[f]+i.b0].int);
			x := x+TG.fontinfo[TG.widthbase[f]+i.b0].int;
			s := TG.fontinfo[TG.heightbase[f]+(hd) DIV 16].int;
			IF s > h THEN
				h := s
			END (* IF *);
			s := TG.fontinfo[TG.depthbase[f]+(hd) MOD 16].int;
			IF s > d THEN
				d := s
			END (* IF *);
			p := TG.mem[p].hh.rh;
		END (* WHILE *);
		IF p # 0 THEN
			TG.DebugPrintValue("hpack:  p=", p);
			TG.DebugPrintValue("hpack:  mem[p].hh.b0=", TG.mem[p].hh.b0);
			CASE TG.mem[p].hh.b0 OF
					0, 1, 2, 13 : 	x := x+TG.mem[p+1].int;
										IF TG.mem[p].hh.b0 >= 2 THEN
											s := 0
										ELSE
											s := TG.mem[p+4].int
										END (* IF *);
										IF TG.mem[p+3].int-s > h THEN
											h := TG.mem[p+3].int-s
										END (* IF *);
										IF TG.mem[p+2].int+s > d THEN
											d := TG.mem[p+2].int+s
										END (* IF *);
				| 3, 4, 5 : 	IF TG.adjusttail # 0 THEN
										WHILE TG.mem[q].hh.rh # p DO
											q := TG.mem[q].hh.rh
										END (* WHILE *);
										IF TG.mem[p].hh.b0 = 5 THEN
											TG.mem[TG.adjusttail].hh.rh := TG.mem[p+1].int;
											WHILE TG.mem[TG.adjusttail].hh.rh # 0 DO
												TG.adjusttail := TG.mem[TG.adjusttail].hh.rh
											END (* WHILE *);
											p := TG.mem[p].hh.rh;
											freenode(TG.mem[q].hh.rh, 2);
										ELSE
											TG.mem[TG.adjusttail].hh.rh := p;
											TG.adjusttail := p;
											p := TG.mem[p].hh.rh;
										END (* IF *);
										TG.mem[q].hh.rh := p;
										p := q;
									END (* IF *)
				| 8 : 
				| 10 : 	g := TG.mem[p+1].hh.lh;
							x := x+TG.mem[g+1].int;
							o := TG.mem[g].hh.b0;
							TG.totalstretch[o] := TG.totalstretch[o]+TG.mem[g+2].int;
							o := TG.mem[g].hh.b1;
							TG.totalshrink[o] := TG.totalshrink[o]+TG.mem[g+3].int;
							IF TG.mem[p].hh.b1 >= 100 THEN
								g := TG.mem[p+1].hh.rh;
								IF TG.mem[g+3].int > h THEN
									h := TG.mem[g+3].int
								END (* IF *);
								IF TG.mem[g+2].int > d THEN
									d := TG.mem[g+2].int
								END (* IF *);
							END (* IF *);
				| 11, 9 : 	x := x+TG.mem[p+1].int
				| 6 : 	TG.mem[TG.memtop-12] := TG.mem[p+1];
							TG.mem[TG.memtop-12].hh.rh := TG.mem[p].hh.rh;
							p := TG.memtop-12;
							goto := 21;	EXIT	(* GOTO 21 *)
			ELSE
			END (* CASE *);
			p := TG.mem[p].hh.rh;
		END (* IF *);
		goto := -1;	EXIT
		END; (* LOOP *)
		IF goto # 21 THEN
			EXIT
		END (* IF *)
		END (* LOOP *)
	END (* WHILE *);
	IF TG.adjusttail # 0 THEN
		TG.mem[TG.adjusttail].hh.rh := 0
	END (* IF *);
	TG.mem[r+3].int := h;
	TG.mem[r+2].int := d;
	IF m = 1 THEN
		w := x+w
	END (* IF *);
	TG.mem[r+1].int := w;
	x := w-x;
LOOP
	TG.DebugPrintValue("hpack:  w=", w);
	TG.DebugPrintValue("hpack:  x=", x);
	IF x = 0 THEN
		TG.mem[r+5].hh.b0 := 0;
		TG.mem[r+5].hh.b1 := 0;
		TG.mem[r+6].gr := 0.0;
		TG.Debug("end hpack 1");
		RETURN r	(* GOTO 10 *)
	ELSE
		IF x > 0 THEN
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
			TG.mem[r+5].hh.b1 := o;
			TG.mem[r+5].hh.b0 := 1;
			IF TG.totalstretch[o] # 0 THEN
				TG.mem[r+6].gr := (1.0D0*x)/TG.totalstretch[o]  (* polpo: in double precision *)
			ELSE
				TG.mem[r+5].hh.b0 := 0;
				TG.mem[r+6].gr := 0.0;
			END (* IF *);
			IF o = 0 THEN
				IF TG.mem[r+5].hh.rh # 0 THEN
					TG.lastbadness := badness(x, TG.totalstretch[0]);
					IF TG.lastbadness > TG.eqtb[12689-1].int THEN
						println;
						IF TG.lastbadness > 100 THEN
							printnl(838)
						ELSE
							printnl(839)
						END (* IF *);
						print(840);
						printint(TG.lastbadness);
						EXIT	(* GOTO 50 *)
					END (* IF *);
				END (* IF *)
			END (* IF *);
			TG.Debug("end hpack 2");
			RETURN r	(* GOTO 10 *)
		ELSE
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
			TG.mem[r+5].hh.b1 := o;
			TG.mem[r+5].hh.b0 := 2;
			IF TG.totalshrink[o] # 0 THEN
				TG.mem[r+6].gr := (-1.0D0*x)/TG.totalshrink[o]
			ELSE
				TG.mem[r+5].hh.b0 := 0;
				TG.mem[r+6].gr := 0.0;
			END (* IF *);
			IF (TG.totalshrink[o] < -x) & (o = 0) & (TG.mem[r+5].hh.rh # 0) THEN
				TG.lastbadness := 1000000;
				TG.mem[r+6].gr := 1.0;
				IF (-x-TG.totalshrink[0] > TG.eqtb[13238-1].int) OR (TG.eqtb[12689-1].int < 100) THEN
					IF (TG.eqtb[13246-1].int > 0) & (-x-TG.totalshrink[0] > TG.eqtb[13238-1].int) THEN
						WHILE TG.mem[q].hh.rh # 0 DO
							q := TG.mem[q].hh.rh
						END (* WHILE *);
						TG.mem[q].hh.rh := newrule();
						TG.mem[TG.mem[q].hh.rh+1].int := TG.eqtb[13246-1].int;
					END (* IF *);
					println;
					printnl(846);
					printscaled(-x-TG.totalshrink[0]);
					print(847);
					EXIT	(* GOTO 50 *)
				END (* IF *);
			ELSE
				IF o = 0 THEN
					IF TG.mem[r+5].hh.rh # 0 THEN
						TG.lastbadness := badness(-x, TG.totalshrink[0]);
						IF TG.lastbadness > TG.eqtb[12689-1].int THEN
							println;
							printnl(848);
							printint(TG.lastbadness);
							EXIT	(* GOTO 50 *)
						END (* IF *);
					END (* IF *)
				END (* IF *)
			END (* IF *);
			TG.Debug("end hpack 3");
			RETURN r	(* GOTO 10 *)
		END (* IF *)
	END (* IF *);
	EXIT
END; (* LOOP *)

(* 50 :  *)
	IF TG.outputactive THEN
		print(841)
	ELSE
		IF TG.packbeginline # 0 THEN
			IF TG.packbeginline > 0 THEN
				print(842)
			ELSE
				print(843)
			END (* IF *);
			printint(ABS(TG.packbeginline));
			print(844);
		ELSE
			print(845)
		END (* IF *);
		printint(TG.line);
	END (* IF *);
	println;
	TG.fontinshortdisplay := 0;
	shortdisplay(TG.mem[r+5].hh.rh);
	println;
	begindiagnostic;
	showbox(r);
	enddiagnostic(TRUE);
	TG.Debug("end hpack 4");
(* 10 :  *)
	RETURN r
END hpack;

PROCEDURE charwarning*(f : TG.internalfontnumber; c : TG.eightbits);
BEGIN
	Debug("TR.charwarning");
	IF TG.eqtb[12698-1].int > 0 THEN
		begindiagnostic;
		printnl(819);
		print(c);
		print(820);
		slowprint(TG.fontname[f]);
		printchar(33);
		enddiagnostic(FALSE);
		Files.Register(TG.logfile)
	END (* IF *);
	
END charwarning;

PROCEDURE newcharacter*(f : TG.internalfontnumber; c : TG.eightbits) : TG.halfword;
(* LABEL : 10 *)
VAR
	p : TG.halfword;
BEGIN
	Debug("TR.newcharacter");
	IF TG.fontbc[f] <= c THEN
		IF TG.fontec[f] >= c THEN
			IF (TG.fontinfo[TG.charbase[f]+c].qqqq.b0 > 0) THEN
				p := getavail();
				TG.mem[p].hh.b0 := f;
				TG.mem[p].hh.b1 := c;
				RETURN p	(* GOTO 10 *)
			END (* IF *)
		END (* IF *)
	END (* IF *);
	charwarning(f, c);
	RETURN 0;
(* 10 :  *)
END newcharacter;

PROCEDURE newkern*(w : TG.scaled) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TR.newkern");
	p := getnode(2);
	TG.mem[p].hh.b0 := 11;
	TG.mem[p].hh.b1 := 0;
	TG.mem[p+1].int := w;
	RETURN p;
END newkern;

PROCEDURE finiteshrink(p : TG.halfword) : TG.halfword;
VAR
	q : TG.halfword;
BEGIN
	Debug("TR.finiteshrink");
	IF TG.noshrinkerroryet THEN
		TG.noshrinkerroryet := FALSE;
		IF TG.interaction = 3 THEN

		END (* IF *);
		printnl(262);
		print(911);
		TG.helpptr := 5;
		TG.helpline[4] := 912;
		TG.helpline[3] := 913;
		TG.helpline[2] := 914;
		TG.helpline[1] := 915;
		TG.helpline[0] := 916;
		error;
	END (* IF *);
	q := newspec(p);
	TG.mem[q].hh.b1 := 0;
	deleteglueref(p);
	RETURN q;
END finiteshrink;

PROCEDURE newligature*(f, c : TG.quarterword; q : TG.halfword) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TR.newligature");
	p := getnode(2);
	TG.mem[p].hh.b0 := 6;
	TG.mem[p+1].hh.b0 := f;
	TG.mem[p+1].hh.b1 := c;
	TG.mem[p+1].hh.rh := q;
	TG.mem[p].hh.b1 := 0;
	RETURN p;
END newligature;

PROCEDURE newligitem*(c : TG.quarterword) : TG.halfword;
VAR
	p : TG.halfword;
BEGIN
	Debug("TR.newligitem");
	p := getnode(2);
	TG.mem[p].hh.b1 := c;
	TG.mem[p+1].hh.rh := 0;
	RETURN p;
END newligitem;

PROCEDURE reconstitute(j, n : TG.smallnumber; bchar, hchar : TG.halfword) : TG.smallnumber;
(* LABEL : 22, 30 *)
VAR
	p : TG.halfword;
	t : TG.halfword;
	q : TG.fourquarters;
	currh : TG.halfword;
	testchar : TG.halfword;
	w : TG.scaled;
	k : TG.fontindex;
	goto : SHORTINT;
BEGIN
	Debug("TR.reconstitute");
	TG.hyphenpassed := 0;
	t := TG.memtop-4;
	w := 0;
	TG.mem[TG.memtop-4].hh.rh := 0;
	TG.curl := TG.hu[j];
	TG.curq := t;
	IF j = 0 THEN
		TG.ligaturepresent := TG.initlig;
		p := TG.initlist;
		IF TG.ligaturepresent THEN
			TG.lfthit := TG.initlft
		END (* IF *);
		WHILE p > 0 DO
			TG.mem[t].hh.rh := getavail();
			t := TG.mem[t].hh.rh;
			TG.mem[t].hh.b0 := TG.hf;
			TG.mem[t].hh.b1 := TG.mem[p].hh.b1;
			p := TG.mem[p].hh.rh;
		END (* WHILE *);
	ELSE
		IF TG.curl < 256 THEN
			TG.mem[t].hh.rh := getavail();
			t := TG.mem[t].hh.rh;
			TG.mem[t].hh.b0 := TG.hf;
			TG.mem[t].hh.b1 := TG.curl;
		END (* IF *)
	END (* IF *);
	TG.ligstack := 0;
	IF j < n THEN
		TG.curr := TG.hu[j+1]
	ELSE
		TG.curr := bchar
	END (* IF *);
	IF ODD(TG.hyf[j]) THEN
		currh := hchar
	ELSE
		currh := 256
	END (* IF *);

(* 22 :  *)
LOOP
LOOP
LOOP
	IF TG.curl = 256 THEN
		k := TG.bcharlabel[TG.hf];
		IF k = 0 THEN
			goto := 30;	EXIT	(* GOTO 30 *)
		ELSE
			q := TG.fontinfo[k].qqqq
		END (* IF *);
	ELSE
		q := TG.fontinfo[TG.charbase[TG.hf]+TG.curl].qqqq;
		IF ((q.b2) MOD 4) # 1 THEN
			goto := 30;	EXIT	(* GOTO 30 *)
		END (* IF *);
		k := TG.ligkernbase[TG.hf]+q.b3;
		q := TG.fontinfo[k].qqqq;
		IF q.b0 > 128 THEN
			k := TG.ligkernbase[TG.hf]+256*q.b2+q.b3+32768-256*(128);
			q := TG.fontinfo[k].qqqq;
		END (* IF *);
	END (* IF *);
	IF currh < 256 THEN
		testchar := currh
	ELSE
		testchar := TG.curr
	END (* IF *);
	WHILE TRUE DO
		IF q.b1 = testchar THEN
			IF q.b0 <= 128 THEN
				IF currh < 256 THEN
					TG.hyphenpassed := j;
					hchar := 256;
					currh := 256;
					goto := 22;	EXIT	(* GOTO 22 *)
				ELSE
					IF hchar < 256 THEN
						IF ODD(TG.hyf[j]) THEN
							TG.hyphenpassed := j;
							hchar := 256;
						END (* IF *)
					END (* IF *);
					IF q.b2 < 128 THEN
						IF TG.curl = 256 THEN
							TG.lfthit := TRUE
						END (* IF *);
						IF j = n THEN
							IF TG.ligstack = 0 THEN
								TG.rthit := TRUE
							END (* IF *)
						END (* IF *);
						IF TG.interrupt # 0 THEN
							pauseforinstructions
						END (* IF *);
						CASE q.b2 OF
							1, 5 : 							TG.curl := q.b3;
							TG.ligaturepresent := TRUE;
							| 							2, 6 : 							TG.curr := q.b3;
							IF TG.ligstack > 0 THEN
								TG.mem[TG.ligstack].hh.b1 := TG.curr
							ELSE
								TG.ligstack := newligitem(TG.curr);
								IF j = n THEN
									bchar := 256
								ELSE
									p := getavail();
									TG.mem[TG.ligstack+1].hh.rh := p;
									TG.mem[p].hh.b1 := TG.hu[j+1];
									TG.mem[p].hh.b0 := TG.hf;
								END (* IF *);
							END (* IF *);
							| 							3 : 							TG.curr := q.b3;
							p := TG.ligstack;
							TG.ligstack := newligitem(TG.curr);
							TG.mem[TG.ligstack].hh.rh := p;
							| 							7, 11 : 							IF TG.ligaturepresent THEN
								p := newligature(TG.hf, TG.curl, TG.mem[TG.curq].hh.rh);
								IF TG.lfthit THEN
									TG.mem[p].hh.b1 := 2;
									TG.lfthit := FALSE;
								END (* IF *);
								IF FALSE THEN
									IF TG.ligstack = 0 THEN
										INC(TG.mem[p].hh.b1);
										TG.rthit := FALSE;
									END (* IF *)
								END (* IF *);
								TG.mem[TG.curq].hh.rh := p;
								t := p;
								TG.ligaturepresent := FALSE;
							END (* IF *);
							TG.curq := t;
							TG.curl := q.b3;
							TG.ligaturepresent := TRUE;
						ELSE
							TG.curl := q.b3;
							TG.ligaturepresent := TRUE;
							IF TG.ligstack > 0 THEN
								IF TG.mem[TG.ligstack+1].hh.rh > 0 THEN
									TG.mem[t].hh.rh := TG.mem[TG.ligstack+1].hh.rh;
									t := TG.mem[t].hh.rh;
									INC(j);
								END (* IF *);
								p := TG.ligstack;
								TG.ligstack := TG.mem[p].hh.rh;
								freenode(p, 2);
								IF TG.ligstack = 0 THEN
									IF j < n THEN
										TG.curr := TG.hu[j+1]
									ELSE
										TG.curr := bchar
									END (* IF *);
									IF ODD(TG.hyf[j]) THEN
										currh := hchar
									ELSE
										currh := 256
									END (* IF *);
								ELSE
									TG.curr := TG.mem[TG.ligstack].hh.b1
								END (* IF *);
							ELSE
								IF j = n THEN
									goto := 30;	EXIT	(* GOTO 30 *)
								ELSE
									TG.mem[t].hh.rh := getavail();
									t := TG.mem[t].hh.rh;
									TG.mem[t].hh.b0 := TG.hf;
									TG.mem[t].hh.b1 := TG.curr;
									INC(j);
									IF j < n THEN
										TG.curr := TG.hu[j+1]
									ELSE
										TG.curr := bchar
									END (* IF *);
									IF ODD(TG.hyf[j]) THEN
										currh := hchar
									ELSE
										currh := 256
									END (* IF *);
								END (* IF *)
							END (* IF *);
						END (* CASE *);
						IF q.b2 > 4 THEN
							IF q.b2 # 7 THEN
								goto := 30;	EXIT	(* GOTO 30 *)
							END (* IF *)
						END (* IF *);
						goto := 22;	EXIT	(* GOTO 22 *)
					END (* IF *);
					w := TG.fontinfo[TG.kernbase[TG.hf]+256*q.b2+q.b3].int;
					goto := 30;	EXIT	(* GOTO 30 *)
				END (* IF *)
			END (* IF *)
		END (* IF *);
		IF q.b0 >= 128 THEN
			IF currh = 256 THEN
				goto := 30;	EXIT	(* GOTO 30 *)
			ELSE
				currh := 256;
				goto := 22;	EXIT	(* GOTO 22 *)
			END (* IF *)
		END (* IF *);
		k := k+q.b0+1;
		q := TG.fontinfo[k].qqqq;
	END (* WHILE *);
END; (* LOOP *)
IF goto = 22 THEN
	EXIT
END; (* IF *)

(* 30 :  *)
	IF TG.ligaturepresent THEN
		p := newligature(TG.hf, TG.curl, TG.mem[TG.curq].hh.rh);
		IF TG.lfthit THEN
			TG.mem[p].hh.b1 := 2;
			TG.lfthit := FALSE;
		END (* IF *);
		IF TG.rthit THEN
			IF TG.ligstack = 0 THEN
				INC(TG.mem[p].hh.b1);
				TG.rthit := FALSE;
			END (* IF *)
		END (* IF *);
		TG.mem[TG.curq].hh.rh := p;
		t := p;
		TG.ligaturepresent := FALSE;
	END (* IF *);
	IF w # 0 THEN
		TG.mem[t].hh.rh := newkern(w);
		t := TG.mem[t].hh.rh;
		w := 0;
	END (* IF *);
	IF TG.ligstack > 0 THEN
		TG.curq := t;
		TG.curl := TG.mem[TG.ligstack].hh.b1;
		TG.ligaturepresent := TRUE;
		IF TG.mem[TG.ligstack+1].hh.rh > 0 THEN
			TG.mem[t].hh.rh := TG.mem[TG.ligstack+1].hh.rh;
			t := TG.mem[t].hh.rh;
			INC(j);
		END (* IF *);
		p := TG.ligstack;
		TG.ligstack := TG.mem[p].hh.rh;
		freenode(p, 2);
		IF TG.ligstack = 0 THEN
			IF j < n THEN
				TG.curr := TG.hu[j+1]
			ELSE
				TG.curr := bchar
			END (* IF *);
			IF ODD(TG.hyf[j]) THEN
				currh := hchar
			ELSE
				currh := 256
			END (* IF *);
		ELSE
			TG.curr := TG.mem[TG.ligstack].hh.b1
		END (* IF *);
		goto := 22;	EXIT	(* GOTO 22 *)
	END (* IF *);
	RETURN j
END (* LOOP *)
END (* LOOP *)
END reconstitute;

PROCEDURE hyphenate;
(* LABEL : 50, 30, 40, 41, 42, 45, 10 *)
VAR
	i, j, l : LONGINT;
	q, r, s : TG.halfword;
	bchar : TG.halfword;
	majortail, minortail : TG.halfword;
	c : TG.ASCIIcode;
	cloc : LONGINT;
	rcount : LONGINT;
	hyfnode : TG.halfword;
	z : TG.triepointer;
	v : LONGINT;
	h : TG.hyphpointer;
	k : TG.strnumber;
	u : TG.poolpointer;
	goto : SHORTINT;
BEGIN
	Debug("TR.hyphenate");
	FOR j := 0 TO TG.hn DO
		TG.hyf[j] := 0
	END (* FOR *);
	h := TG.hc[1];
	INC(TG.hn);
	TG.hc[TG.hn] := TG.curlang;
	FOR j := 2 TO TG.hn DO
		h := (h+h+TG.hc[j]) MOD 607
	END (* FOR *);
	LOOP
		WHILE TRUE DO
			LOOP
				k := TG.hyphword[h];
				IF k = 0 THEN
					goto := 45;	EXIT	(* GOTO 45 *)
				END (* IF *);
				IF (TG.strstart[k+1]-TG.strstart[k]) < TG.hn THEN
					goto := 45;	EXIT	(* GOTO 45 *)
				END (* IF *);
				IF (TG.strstart[k+1]-TG.strstart[k]) = TG.hn THEN
					j := 1;
					u := TG.strstart[k];
					REPEAT
						IF TG.strpool[u] < TG.hc[j] THEN
							goto := 45;	EXIT	(* GOTO 45 *)
						END (* IF *);
						IF TG.strpool[u] > TG.hc[j] THEN
							goto := 30;	EXIT	(* GOTO 30 *)
						END (* IF *);
						INC(j);
						INC(u);
					UNTIL j > TG.hn;
					s := TG.hyphlist[h];
					WHILE s # 0 DO
						TG.hyf[TG.mem[s].hh.lh] := 1;
						s := TG.mem[s].hh.rh;
					END (* WHILE *);
					DEC(TG.hn);
					goto := 40;	EXIT	(* GOTO 40 *)
				END (* IF *);
				goto := 30;	EXIT
			END; (* LOOP *)

(* 30 :  *)
			IF goto = 30 THEN
				IF h > 0 THEN
					DEC(h)
				ELSE
					h := 607
				END (* IF *)
			ELSE
				EXIT
			END (* IF *)
		END (* WHILE *)
	END; (* LOOP *)

(* 45 :  *)
	IF goto = 45 THEN
		DEC(TG.hn);
		IF TG.trietrc[TG.curlang+1] # TG.curlang THEN
			RETURN	(* GOTO 10 *)
		END (* IF *);
		TG.hc[0] := 0;
		TG.hc[TG.hn+1] := 0;
		TG.hc[TG.hn+2] := 256;
		FOR j := 0 TO TG.hn-TG.rhyf+1 DO
			z := TG.trietrl[TG.curlang+1]+TG.hc[j];
			l := j;
			WHILE TG.hc[l] = TG.trietrc[z] DO
				IF TG.trietro[z] # TG.mintrieop THEN
					v := TG.trietro[z];
					REPEAT
						v := v+TG.opstart[TG.curlang];
						i := l-TG.hyfdistance[v-1];
						IF TG.hyfnum[v-1] > TG.hyf[i] THEN
							TG.hyf[i] := TG.hyfnum[v-1]
						END (* IF *);
						v := TG.hyfnext[v-1];
					UNTIL v = TG.mintrieop;
				END (* IF *);
				INC(l);
				z := TG.trietrl[z]+TG.hc[l];
			END (* WHILE *);
		END (* FOR *);
	END; (* IF *)

(* 40 :  *)
	LOOP
		FOR j := 0 TO TG.lhyf-1 DO
			TG.hyf[j] := 0
		END (* FOR *);
		FOR j := 0 TO TG.rhyf-1 DO
			TG.hyf[TG.hn-j] := 0
		END (* FOR *);
		FOR j := TG.lhyf TO TG.hn-TG.rhyf DO
			IF ODD(TG.hyf[j]) THEN
				EXIT	(* GOTO 41 *)
			END (* IF *)
		END (* FOR *);
		RETURN	(* GOTO 10 *)
	END; (* LOOP *)

(* 41 :  *)
	LOOP
		q := TG.mem[TG.hb].hh.rh;
		TG.mem[TG.hb].hh.rh := 0;
		r := TG.mem[TG.ha].hh.rh;
		TG.mem[TG.ha].hh.rh := 0;
		bchar := TG.hyfbchar;
		IF (TG.ha >= TG.himemmin) THEN
			IF TG.mem[TG.ha].hh.b0 # TG.hf THEN
				goto := 42;	EXIT	(* GOTO 42 *)
			ELSE
				TG.initlist := TG.ha;
				TG.initlig := FALSE;
				TG.hu[0] := TG.mem[TG.ha].hh.b1;
			END (* IF *)
		ELSE
			IF TG.mem[TG.ha].hh.b0 = 6 THEN
				IF TG.mem[TG.ha+1].hh.b0 # TG.hf THEN
					goto := 42;	EXIT	(* GOTO 42 *)
				ELSE
					TG.initlist := TG.mem[TG.ha+1].hh.rh;
					TG.initlig := TRUE;
					TG.initlft := (TG.mem[TG.ha].hh.b1 > 1);
					TG.hu[0] := TG.mem[TG.ha+1].hh.b1;
					IF TG.initlist = 0 THEN
						IF TG.initlft THEN
							TG.hu[0] := 256;
							TG.initlig := FALSE;
						END (* IF *)
					END (* IF *);
					freenode(TG.ha, 2);
				END (* IF *)
			ELSE
				IF ~(r >= TG.himemmin) THEN
					IF TG.mem[r].hh.b0 = 6 THEN
						IF TG.mem[r].hh.b1 > 1 THEN
							goto := 42;	EXIT	(* GOTO 42 *)
						END (* IF *)
					END (* IF *)
				END (* IF *);
				j := 1;
				s := TG.ha;
				TG.initlist := 0;
				goto := 50;	EXIT	(* GOTO 50 *)
			END (* IF *)
		END (* IF *);
		s := TG.curp;
		WHILE TG.mem[s].hh.rh # TG.ha DO
			s := TG.mem[s].hh.rh
		END (* WHILE *);
		j := 0;
		goto := 50;	EXIT	(* GOTO 50 *)
	END; (* LOOP *)

(* 42 :  *)
	IF goto = 42 THEN
		s := TG.ha;
		j := 0;
		TG.hu[0] := 256;
		TG.initlig := FALSE;
		TG.initlist := 0
	END; (* IF *)

(* 50 :  *)
	flushnodelist(r);
	REPEAT
		l := j;
		j := reconstitute(j, TG.hn, bchar, TG.hyfchar)+1;
		IF TG.hyphenpassed = 0 THEN
			TG.mem[s].hh.rh := TG.mem[TG.memtop-4].hh.rh;
			WHILE TG.mem[s].hh.rh > 0 DO
				s := TG.mem[s].hh.rh
			END (* WHILE *);
			IF ODD(TG.hyf[j-1]) THEN
				l := j;
				TG.hyphenpassed := j-1;
				TG.mem[TG.memtop-4].hh.rh := 0;
			END (* IF *);
		END (* IF *);
		IF TG.hyphenpassed > 0 THEN
			REPEAT
				r := getnode(2);
				TG.mem[r].hh.rh := TG.mem[TG.memtop-4].hh.rh;
				TG.mem[r].hh.b0 := 7;
				majortail := r;
				rcount := 0;
				WHILE TG.mem[majortail].hh.rh > 0 DO
					majortail := TG.mem[majortail].hh.rh;
					INC(rcount);
				END (* WHILE *);
				i := TG.hyphenpassed;
				TG.hyf[i] := 0;
				minortail := 0;
				TG.mem[r+1].hh.lh := 0;
				hyfnode := newcharacter(TG.hf, TG.hyfchar);
				IF hyfnode # 0 THEN
					INC(i);
					c := TG.hu[i];
					TG.hu[i] := TG.hyfchar;
					TG.mem[hyfnode].hh.rh := TG.avail;
					TG.avail := hyfnode;
				END (* IF *);
				WHILE l <= i DO
					l := reconstitute(l, i, TG.fontbchar[TG.hf], 256)+1;
					IF TG.mem[TG.memtop-4].hh.rh > 0 THEN
						IF minortail = 0 THEN
							TG.mem[r+1].hh.lh := TG.mem[TG.memtop-4].hh.rh
						ELSE
							TG.mem[minortail].hh.rh := TG.mem[TG.memtop-4].hh.rh
						END (* IF *);
						minortail := TG.mem[TG.memtop-4].hh.rh;
						WHILE TG.mem[minortail].hh.rh > 0 DO
							minortail := TG.mem[minortail].hh.rh
						END (* WHILE *);
					END (* IF *);
				END (* WHILE *);
				IF hyfnode # 0 THEN
					TG.hu[i] := c;
					l := i;
					DEC(i);
				END (* IF *);
				minortail := 0;
				TG.mem[r+1].hh.rh := 0;
				cloc := 0;
				IF TG.bcharlabel[TG.hf] # 0 THEN
					DEC(l);
					c := TG.hu[l];
					cloc := l;
					TG.hu[l] := 256;
				END (* IF *);
				WHILE l < j DO
					REPEAT
						l := reconstitute(l, TG.hn, bchar, 256)+1;
						IF cloc > 0 THEN
							TG.hu[cloc] := c;
							cloc := 0;
						END (* IF *);
						IF TG.mem[TG.memtop-4].hh.rh > 0 THEN
							IF minortail = 0 THEN
								TG.mem[r+1].hh.rh := TG.mem[TG.memtop-4].hh.rh
							ELSE
								TG.mem[minortail].hh.rh := TG.mem[TG.memtop-4].hh.rh
							END (* IF *);
							minortail := TG.mem[TG.memtop-4].hh.rh;
							WHILE TG.mem[minortail].hh.rh > 0 DO
								minortail := TG.mem[minortail].hh.rh
							END (* WHILE *);
						END (* IF *);
					UNTIL l >= j;
					WHILE l > j DO
						j := reconstitute(j, TG.hn, bchar, 256)+1;
						TG.mem[majortail].hh.rh := TG.mem[TG.memtop-4].hh.rh;
						WHILE TG.mem[majortail].hh.rh > 0 DO
							majortail := TG.mem[majortail].hh.rh;
							INC(rcount);
						END (* WHILE *);
					END (* WHILE *);
				END (* WHILE *);
				IF rcount > 127 THEN
					TG.mem[s].hh.rh := TG.mem[r].hh.rh;
					TG.mem[r].hh.rh := 0;
					flushnodelist(r);
				ELSE
					TG.mem[s].hh.rh := r;
					TG.mem[r].hh.b1 := rcount;
				END (* IF *);
				s := majortail;
				TG.hyphenpassed := j-1;
				TG.mem[TG.memtop-4].hh.rh := 0;
			UNTIL ~ODD(TG.hyf[j-1])
		END (* IF *);
	UNTIL j > TG.hn;
	TG.mem[s].hh.rh := q;
	flushlist(TG.initlist);
(* 10 :  *)
END hyphenate;

PROCEDURE postlinebreak(finalwidowpenalty : LONGINT);
(* LABEL : 30, 31 *)
VAR
	q, r, s : TG.halfword;
	discbreak : BOOLEAN;
	postdiscbreak : BOOLEAN;
	curwidth : TG.scaled;
	curindent : TG.scaled;
	t : TG.quarterword;
	pen : LONGINT;
	curline : TG.halfword;
BEGIN
	Debug("TR.postlinebreak");
	q := TG.mem[TG.bestbet+1].hh.rh;
	TG.curp := 0;
	REPEAT
		r := q;
		q := TG.mem[q+1].hh.lh;
		TG.mem[r+1].hh.lh := TG.curp;
		TG.curp := r;
	UNTIL q = 0;
	curline := TG.curlist.pgfield+1;
	REPEAT
		q := TG.mem[TG.curp+1].hh.rh;
		discbreak := FALSE;
		postdiscbreak := FALSE;
		LOOP
		IF q # 0 THEN
			IF TG.mem[q].hh.b0 = 10 THEN
				deleteglueref(TG.mem[q+1].hh.lh);
				TG.mem[q+1].hh.lh := TG.eqtb[10290-1].hh.rh;
				TG.mem[q].hh.b1 := 9;
				INC(TG.mem[TG.eqtb[10290-1].hh.rh(*-1*)].hh.rh);
				EXIT	(* GOTO 30 *)
			ELSE
				IF TG.mem[q].hh.b0 = 7 THEN
					t := TG.mem[q].hh.b1;
					IF t = 0 THEN
						r := TG.mem[q].hh.rh
					ELSE
						r := q;
						WHILE t > 1 DO
							r := TG.mem[r].hh.rh;
							DEC(t);
						END (* WHILE *);
						s := TG.mem[r].hh.rh;
						r := TG.mem[s].hh.rh;
						TG.mem[s].hh.rh := 0;
						flushnodelist(TG.mem[q].hh.rh);
						TG.mem[q].hh.b1 := 0;
					END (* IF *);
					IF TG.mem[q+1].hh.rh # 0 THEN
						s := TG.mem[q+1].hh.rh;
						WHILE TG.mem[s].hh.rh # 0 DO
							s := TG.mem[s].hh.rh
						END (* WHILE *);
						TG.mem[s].hh.rh := r;
						r := TG.mem[q+1].hh.rh;
						TG.mem[q+1].hh.rh := 0;
						postdiscbreak := TRUE;
					END (* IF *);
					IF TG.mem[q+1].hh.lh # 0 THEN
						s := TG.mem[q+1].hh.lh;
						TG.mem[q].hh.rh := s;
						WHILE TG.mem[s].hh.rh # 0 DO
							s := TG.mem[s].hh.rh
						END (* WHILE *);
						TG.mem[q+1].hh.lh := 0;
						q := s;
					END (* IF *);
					TG.mem[q].hh.rh := r;
					discbreak := TRUE;
				ELSE
					IF (TG.mem[q].hh.b0 = 9) OR (TG.mem[q].hh.b0 = 11) THEN
						TG.mem[q+1].int := 0
					END (* IF *)
				END (* IF *);
			END (* IF *)
		ELSE
			q := TG.memtop-3;
			WHILE TG.mem[q].hh.rh # 0 DO
				q := TG.mem[q].hh.rh
			END (* WHILE *);
		END (* IF *);
		r := newparamglue(8);
		TG.mem[r].hh.rh := TG.mem[q].hh.rh;
		TG.mem[q].hh.rh := r;
		q := r;
		EXIT
		END; (* LOOP *)

(* 30 :  *)
		r := TG.mem[q].hh.rh;
		TG.mem[q].hh.rh := 0;
		q := TG.mem[TG.memtop-3].hh.rh;
		TG.mem[TG.memtop-3].hh.rh := r;
		IF TG.eqtb[10289-1].hh.rh # 0 THEN
			r := newparamglue(7);
			TG.mem[r].hh.rh := q;
			q := r;
		END (* IF *);
		IF curline > TG.lastspecialline THEN
			curwidth := TG.secondwidth;
			curindent := TG.secondindent;
		ELSE
			IF TG.eqtb[10812-1].hh.rh = 0 THEN
				curwidth := TG.firstwidth;
				curindent := TG.firstindent;
			ELSE
				curwidth := TG.mem[TG.eqtb[10812-1].hh.rh+2*curline(*-1*)].int;
				curindent := TG.mem[TG.eqtb[10812-1].hh.rh+2*curline-1(*-1*)].int;
			END (* IF *)
		END (* IF *);
		TG.adjusttail := TG.memtop-5;
		TG.justbox := hpack(q, curwidth, 0);
		TG.mem[TG.justbox+4].int := curindent;
		appendtovlist(TG.justbox);
		IF TG.memtop-5 # TG.adjusttail THEN
			TG.mem[TG.curlist.tailfield].hh.rh := TG.mem[TG.memtop-5].hh.rh;
			TG.curlist.tailfield := TG.adjusttail;
		END (* IF *);
		TG.adjusttail := 0;
		IF curline+1 # TG.bestline THEN
			pen := TG.eqtb[12676-1].int;
			IF curline = TG.curlist.pgfield+1 THEN
				pen := pen+TG.eqtb[12668-1].int
			END (* IF *);
			IF curline+2 = TG.bestline THEN
				pen := pen+finalwidowpenalty
			END (* IF *);
			IF discbreak THEN
				pen := pen+TG.eqtb[12671-1].int
			END (* IF *);
			IF pen # 0 THEN
				r := newpenalty(pen);
				TG.mem[TG.curlist.tailfield].hh.rh := r;
				TG.curlist.tailfield := r;
			END (* IF *);
		END (* IF *);
		INC(curline);
		TG.curp := TG.mem[TG.curp+1].hh.lh;
		IF TG.curp # 0 THEN
			IF ~postdiscbreak THEN
				r := TG.memtop-3;
				LOOP
					WHILE TRUE DO
						q := TG.mem[r].hh.rh;
						IF q = TG.mem[TG.curp+1].hh.rh THEN
							EXIT	(* GOTO 31 *)
						END (* IF *);
						IF (q >= TG.himemmin) THEN
							EXIT	(* GOTO 31 *)
						END (* IF *);
						IF (TG.mem[q].hh.b0 < 9) THEN
							EXIT	(* GOTO 31 *)
						END (* IF *);
						IF TG.mem[q].hh.b0 = 11 THEN
							IF TG.mem[q].hh.b1 # 1 THEN
								EXIT	(* GOTO 31 *)
							END (* IF *)
						END (* IF *);
						r := q;
					END (* WHILE *)
				END; (* LOOP *)

(* 31 :  *)
				IF r # TG.memtop-3 THEN
					TG.mem[r].hh.rh := 0;
					flushnodelist(TG.mem[TG.memtop-3].hh.rh);
					TG.mem[TG.memtop-3].hh.rh := q;
				END (* IF *);
			END (* IF *)
		END (* IF *);
	UNTIL TG.curp = 0;
	IF (curline # TG.bestline) OR (TG.mem[TG.memtop-3].hh.rh # 0) THEN
		confusion(933)
	END (* IF *);
	TG.curlist.pgfield := TG.bestline-1;
END postlinebreak;

PROCEDURE trybreak(pi : LONGINT; breaktype : TG.smallnumber);
(* LABEL : 10, 30, 31, 22, 60 *)
VAR
	r : TG.halfword;
	prevr : TG.halfword;
	oldl : TG.halfword;
	nobreakyet : BOOLEAN;
	prevprevr : TG.halfword;
	s : TG.halfword;
	q : TG.halfword;
	v : TG.halfword;
	t : LONGINT;
	f : TG.internalfontnumber;
	l : TG.halfword;
	noderstaysactive : BOOLEAN;
	linewidth : TG.scaled;
	fitclass : LONGINT;
	b : TG.halfword;
	d : LONGINT;
	artificialdemerits : BOOLEAN;
	savelink : TG.halfword;
	shortfall : TG.scaled;
	goto : SHORTINT;
	tmp : LONGINT;
BEGIN
	Debug("TR.trybreak");
	IF ABS(pi) >= 10000 THEN
		IF pi > 0 THEN
			RETURN	(* GOTO 10 *)
		ELSE
			pi := -10000
		END (* IF *)
	END (* IF *);
	nobreakyet := TRUE;
	prevr := TG.memtop-7;
	oldl := 0;
	TG.curactivewidth[1-1] := TG.activewidth[1-1];
	TG.curactivewidth[2-1] := TG.activewidth[2-1];
	TG.curactivewidth[3-1] := TG.activewidth[3-1];
	TG.curactivewidth[4-1] := TG.activewidth[4-1];
	TG.curactivewidth[5-1] := TG.activewidth[5-1];
	TG.curactivewidth[6-1] := TG.activewidth[6-1];
	WHILE TRUE DO
(* 22 :  *)
		LOOP
		r := TG.mem[prevr].hh.rh;
		IF TG.mem[r].hh.b0 = 2 THEN
			TG.curactivewidth[1-1] := TG.curactivewidth[1-1]+TG.mem[r+1].int;
			TG.curactivewidth[2-1] := TG.curactivewidth[2-1]+TG.mem[r+2].int;
			TG.curactivewidth[3-1] := TG.curactivewidth[3-1]+TG.mem[r+3].int;
			TG.curactivewidth[4-1] := TG.curactivewidth[4-1]+TG.mem[r+4].int;
			TG.curactivewidth[5-1] := TG.curactivewidth[5-1]+TG.mem[r+5].int;
			TG.curactivewidth[6-1] := TG.curactivewidth[6-1]+TG.mem[r+6].int;
			prevprevr := prevr;
			prevr := r;
			goto := 22;	EXIT	(* GOTO 22 *)
		END (* IF *);
		l := TG.mem[r+1].hh.lh;
		IF l > oldl THEN
			IF (TG.minimumdemerits < 1073741823) & ((oldl # TG.easyline) OR (r = TG.memtop-7)) THEN
				IF nobreakyet THEN
					nobreakyet := FALSE;
					TG.breakwidth[1-1] := TG.background[1-1];
					TG.breakwidth[2-1] := TG.background[2-1];
					TG.breakwidth[3-1] := TG.background[3-1];
					TG.breakwidth[4-1] := TG.background[4-1];
					TG.breakwidth[5-1] := TG.background[5-1];
					TG.breakwidth[6-1] := TG.background[6-1];
					s := TG.curp;
					IF breaktype > 0 THEN
						IF TG.curp # 0 THEN
							t := TG.mem[TG.curp].hh.b1;
							v := TG.curp;
							s := TG.mem[TG.curp+1].hh.rh;
							WHILE t > 0 DO
								DEC(t);
								v := TG.mem[v].hh.rh;
								IF (v >= TG.himemmin) THEN
									f := TG.mem[v].hh.b0;
									tmp := TG.charbase[f]+TG.mem[v].hh.b1;
									TG.breakwidth[1-1] := TG.breakwidth[1-1]-TG.fontinfo[TG.widthbase[f]+
														TG.fontinfo[tmp].qqqq.b0].int;
								ELSE
									CASE TG.mem[v].hh.b0 OF
											6 : 	f := TG.mem[v+1].hh.b0;
													tmp := TG.charbase[f]+TG.mem[v+1].hh.b1;
													TG.breakwidth[1-1] := TG.breakwidth[1-1]-
														TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
										| 0, 1, 2, 11 : 	TG.breakwidth[1-1] := TG.breakwidth[1-1]-
																TG.mem[v+1].int
									ELSE
										confusion(917)
									END (* CASE *)
								END (* IF *);
							END (* WHILE *);
							WHILE s # 0 DO
								IF (s >= TG.himemmin) THEN
									f := TG.mem[s].hh.b0;
									tmp := TG.charbase[f]+TG.mem[s].hh.b1;
									TG.breakwidth[1-1] := TG.breakwidth[1-1]+
														TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
								ELSE
									CASE TG.mem[s].hh.b0 OF
											6 : 	f := TG.mem[s+1].hh.b0;
													tmp := TG.charbase[f]+TG.mem[s+1].hh.b1;
													TG.breakwidth[1-1] := TG.breakwidth[1-1]+
																TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
										| 0, 1, 2, 11 : 	TG.breakwidth[1-1] := TG.breakwidth[1-1]+
																TG.mem[s+1].int
									ELSE
										confusion(918)
									END (* CASE *)
								END (* IF *);
								s := TG.mem[s].hh.rh;
							END (* WHILE *);
							TG.breakwidth[1-1] := TG.breakwidth[1-1]+TG.discwidth;
							IF TG.mem[TG.curp+1].hh.rh = 0 THEN
								s := TG.mem[v].hh.rh
							END (* IF *);
						END (* IF *)
					END (* IF *);
					LOOP
						WHILE s # 0 DO
							IF (s >= TG.himemmin) THEN
								EXIT	(* GOTO 30 *)
							END (* IF *);
							CASE TG.mem[s].hh.b0 OF
									10 : 	v := TG.mem[s+1].hh.lh;
											TG.breakwidth[1-1] := TG.breakwidth[1-1]-TG.mem[v+1].int;
											TG.breakwidth[2+TG.mem[v].hh.b0-1] := TG.breakwidth[2+TG.mem[v].hh.b0-1]-TG.mem[v+2].int;
											TG.breakwidth[6-1] := TG.breakwidth[6-1]-TG.mem[v+3].int;
								| 12 : 
								| 9 : 	TG.breakwidth[1-1] := TG.breakwidth[1-1]-TG.mem[s+1].int
								| 11 : 	IF TG.mem[s].hh.b1 # 1 THEN
												EXIT	(* GOTO 30 *)
											ELSE
												TG.breakwidth[1-1] := TG.breakwidth[1-1]-TG.mem[s+1].int
											END (* IF *)
							ELSE
								EXIT	(* GOTO 30 *)
							END (* CASE *);
							s := TG.mem[s].hh.rh;
						END (* WHILE *);
						EXIT
					END; (* LOOP *)
(* 30 :  *)
				END (* IF *);
				IF TG.mem[prevr].hh.b0 = 2 THEN
					TG.mem[prevr+1].int := TG.mem[prevr+1].int-TG.curactivewidth[1-1]+TG.breakwidth[1-1];
					TG.mem[prevr+2].int := TG.mem[prevr+2].int-TG.curactivewidth[2-1]+TG.breakwidth[2-1];
					TG.mem[prevr+3].int := TG.mem[prevr+3].int-TG.curactivewidth[3-1]+TG.breakwidth[3-1];
					TG.mem[prevr+4].int := TG.mem[prevr+4].int-TG.curactivewidth[4-1]+TG.breakwidth[4-1];
					TG.mem[prevr+5].int := TG.mem[prevr+5].int-TG.curactivewidth[5-1]+TG.breakwidth[5-1];
					TG.mem[prevr+6].int := TG.mem[prevr+6].int-TG.curactivewidth[6-1]+TG.breakwidth[6-1];
				ELSE
					IF prevr = TG.memtop-7 THEN
						TG.activewidth[1-1] := TG.breakwidth[1-1];
						TG.activewidth[2-1] := TG.breakwidth[2-1];
						TG.activewidth[3-1] := TG.breakwidth[3-1];
						TG.activewidth[4-1] := TG.breakwidth[4-1];
						TG.activewidth[5-1] := TG.breakwidth[5-1];
						TG.activewidth[6-1] := TG.breakwidth[6-1];
					ELSE
						q := getnode(7);
						TG.mem[q].hh.rh := r;
						TG.mem[q].hh.b0 := 2;
						TG.mem[q].hh.b1 := 0;
						TG.mem[q+1].int := TG.breakwidth[1-1]-TG.curactivewidth[1-1];
						TG.mem[q+2].int := TG.breakwidth[2-1]-TG.curactivewidth[2-1];
						TG.mem[q+3].int := TG.breakwidth[3-1]-TG.curactivewidth[3-1];
						TG.mem[q+4].int := TG.breakwidth[4-1]-TG.curactivewidth[4-1];
						TG.mem[q+5].int := TG.breakwidth[5-1]-TG.curactivewidth[5-1];
						TG.mem[q+6].int := TG.breakwidth[6-1]-TG.curactivewidth[6-1];
						TG.mem[prevr].hh.rh := q;
						prevprevr := prevr;
						prevr := q;
					END (* IF *)
				END (* IF *);
				IF ABS(TG.eqtb[12679-1].int) >= 1073741823-TG.minimumdemerits THEN
					TG.minimumdemerits := 1073741822
				ELSE
					TG.minimumdemerits := TG.minimumdemerits+ABS(TG.eqtb[12679-1].int)
				END (* IF *);
				FOR fitclass := 0 TO 3 DO
					IF TG.minimaldemerits[fitclass] <= TG.minimumdemerits THEN
						q := getnode(2);
						TG.mem[q].hh.rh := TG.passive;
						TG.passive := q;
						TG.mem[q+1].hh.rh := TG.curp;
						TG.mem[q+1].hh.lh := TG.bestplace[fitclass];
						q := getnode(3);
						TG.mem[q+1].hh.rh := TG.passive;
						TG.mem[q+1].hh.lh := TG.bestplline[fitclass]+1;
						TG.mem[q].hh.b1 := fitclass;
						TG.mem[q].hh.b0 := breaktype;
						TG.mem[q+2].int := TG.minimaldemerits[fitclass];
						TG.mem[q].hh.rh := r;
						TG.mem[prevr].hh.rh := q;
						prevr := q;
					END (* IF *);
					TG.minimaldemerits[fitclass] := 1073741823;
				END (* FOR *);
				TG.minimumdemerits := 1073741823;
				IF r # TG.memtop-7 THEN
					q := getnode(7);
					TG.mem[q].hh.rh := r;
					TG.mem[q].hh.b0 := 2;
					TG.mem[q].hh.b1 := 0;
					TG.mem[q+1].int := TG.curactivewidth[1-1]-TG.breakwidth[1-1];
					TG.mem[q+2].int := TG.curactivewidth[2-1]-TG.breakwidth[2-1];
					TG.mem[q+3].int := TG.curactivewidth[3-1]-TG.breakwidth[3-1];
					TG.mem[q+4].int := TG.curactivewidth[4-1]-TG.breakwidth[4-1];
					TG.mem[q+5].int := TG.curactivewidth[5-1]-TG.breakwidth[5-1];
					TG.mem[q+6].int := TG.curactivewidth[6-1]-TG.breakwidth[6-1];
					TG.mem[prevr].hh.rh := q;
					prevprevr := prevr;
					prevr := q;
				END (* IF *);
			END (* IF *);
			IF r = TG.memtop-7 THEN
				RETURN	(* GOTO 10 *)
			END (* IF *);
			IF l > TG.easyline THEN
				linewidth := TG.secondwidth;
				oldl := 262142;
			ELSE
				oldl := l;
				IF l > TG.lastspecialline THEN
					linewidth := TG.secondwidth
				ELSE
					IF TG.eqtb[10812-1].hh.rh = 0 THEN
						linewidth := TG.firstwidth
					ELSE
						linewidth := TG.mem[TG.eqtb[10812-1].hh.rh+2*l(*-1*)].int
					END (* IF *)
				END (* IF *);
			END (* IF *);
		END (* IF *);
		artificialdemerits := FALSE;
		shortfall := linewidth-TG.curactivewidth[1-1];
		IF shortfall > 0 THEN
			IF (TG.curactivewidth[3-1] # 0) OR (TG.curactivewidth[4-1] # 0) OR (TG.curactivewidth[5-1] # 0) THEN
				b := 0;
				fitclass := 2;
			ELSE
				LOOP
					IF shortfall > 7230584 THEN
						IF TG.curactivewidth[2-1] < 1663497 THEN
							b := 10000;
							fitclass := 0;
							EXIT	(* GOTO 31 *)
						END (* IF *)
					END (* IF *);
					b := badness(shortfall, TG.curactivewidth[2-1]);
					IF b > 12 THEN
						IF b > 99 THEN
							fitclass := 0
						ELSE
							fitclass := 1
						END (* IF *)
					ELSE
						fitclass := 2
					END (* IF *);
					EXIT
				END (* LOOP *)

(* 31 :  *)
			END (* IF *)
		ELSE
			IF -shortfall > TG.curactivewidth[6-1] THEN
				b := 10001
			ELSE
				b := badness(-shortfall, TG.curactivewidth[6-1])
			END (* IF *);
			IF b > 12 THEN
				fitclass := 3
			ELSE
				fitclass := 2
			END (* IF *);
		END (* IF *);
		IF (b > 10000) OR (pi = -10000) THEN
			IF TG.finalpass & (TG.minimumdemerits = 1073741823) & (TG.mem[r].hh.rh = TG.memtop-7) & (prevr = TG.memtop-7) THEN
				artificialdemerits := TRUE
			ELSE
				IF b > TG.threshold THEN
					goto := 60;	EXIT	(* GOTO 60 *)
				END (* IF *)
			END (* IF *);
			noderstaysactive := FALSE;
		ELSE
			prevr := r;
			IF b > TG.threshold THEN
				goto := 22;	EXIT	(* GOTO 22 *)
			END (* IF *);
			noderstaysactive := TRUE;
		END (* IF *);
		IF artificialdemerits THEN
			d := 0
		ELSE
			d := TG.eqtb[12665-1].int+b;
			IF ABS(d) >= 10000 THEN
				d := 100000000
			ELSE
				d := d*d
			END (* IF *);
			IF pi # 0 THEN
				IF pi > 0 THEN
					d := d+pi*pi
				ELSE
					IF pi > -10000 THEN
						d := d-pi*pi
					END (* IF *)
				END (* IF *)
			END (* IF *);
			IF (breaktype = 1) & (TG.mem[r].hh.b0 = 1) THEN
				IF TG.curp # 0 THEN
					d := d+TG.eqtb[12677-1].int
				ELSE
					d := d+TG.eqtb[12678-1].int
				END (* IF *)
			END (* IF *);
			IF ABS(toint(fitclass)-toint(TG.mem[r].hh.b1)) > 1 THEN
				d := d+TG.eqtb[12679-1].int
			END (* IF *);
		END (* IF *);
		d := d+TG.mem[r+2].int;
		IF d <= TG.minimaldemerits[fitclass] THEN
			TG.minimaldemerits[fitclass] := d;
			TG.bestplace[fitclass] := TG.mem[r+1].hh.rh;
			TG.bestplline[fitclass] := l;
			IF d < TG.minimumdemerits THEN
				TG.minimumdemerits := d
			END (* IF *);
		END (* IF *);
		IF noderstaysactive THEN
			goto := 22;	EXIT	(* GOTO 22 *)
		END (* IF *);
		goto := 60;	EXIT
		END; (* LOOP *)

(* 60 :  *)
		IF goto = 60 THEN
		TG.mem[prevr].hh.rh := TG.mem[r].hh.rh;
		freenode(r, 3);
		IF prevr = TG.memtop-7 THEN
			r := TG.mem[TG.memtop-7].hh.rh;
			IF TG.mem[r].hh.b0 = 2 THEN
				TG.activewidth[1-1] := TG.activewidth[1-1]+TG.mem[r+1].int;
				TG.activewidth[2-1] := TG.activewidth[2-1]+TG.mem[r+2].int;
				TG.activewidth[3-1] := TG.activewidth[3-1]+TG.mem[r+3].int;
				TG.activewidth[4-1] := TG.activewidth[4-1]+TG.mem[r+4].int;
				TG.activewidth[5-1] := TG.activewidth[5-1]+TG.mem[r+5].int;
				TG.activewidth[6-1] := TG.activewidth[6-1]+TG.mem[r+6].int;
				TG.curactivewidth[1-1] := TG.activewidth[1-1];
				TG.curactivewidth[2-1] := TG.activewidth[2-1];
				TG.curactivewidth[3-1] := TG.activewidth[3-1];
				TG.curactivewidth[4-1] := TG.activewidth[4-1];
				TG.curactivewidth[5-1] := TG.activewidth[5-1];
				TG.curactivewidth[6-1] := TG.activewidth[6-1];
				TG.mem[TG.memtop-7].hh.rh := TG.mem[r].hh.rh;
				freenode(r, 7);
			END (* IF *);
		ELSE
			IF TG.mem[prevr].hh.b0 = 2 THEN
				r := TG.mem[prevr].hh.rh;
				IF r = TG.memtop-7 THEN
					TG.curactivewidth[1-1] := TG.curactivewidth[1-1]-TG.mem[prevr+1].int;
					TG.curactivewidth[2-1] := TG.curactivewidth[2-1]-TG.mem[prevr+2].int;
					TG.curactivewidth[3-1] := TG.curactivewidth[3-1]-TG.mem[prevr+3].int;
					TG.curactivewidth[4-1] := TG.curactivewidth[4-1]-TG.mem[prevr+4].int;
					TG.curactivewidth[5-1] := TG.curactivewidth[5-1]-TG.mem[prevr+5].int;
					TG.curactivewidth[6-1] := TG.curactivewidth[6-1]-TG.mem[prevr+6].int;
					TG.mem[prevprevr].hh.rh := TG.memtop-7;
					freenode(prevr, 7);
					prevr := prevprevr;
				ELSE
					IF TG.mem[r].hh.b0 = 2 THEN
						TG.curactivewidth[1-1] := TG.curactivewidth[1-1]+TG.mem[r+1].int;
						TG.curactivewidth[2-1] := TG.curactivewidth[2-1]+TG.mem[r+2].int;
						TG.curactivewidth[3-1] := TG.curactivewidth[3-1]+TG.mem[r+3].int;
						TG.curactivewidth[4-1] := TG.curactivewidth[4-1]+TG.mem[r+4].int;
						TG.curactivewidth[5-1] := TG.curactivewidth[5-1]+TG.mem[r+5].int;
						TG.curactivewidth[6-1] := TG.curactivewidth[6-1]+TG.mem[r+6].int;
						TG.mem[prevr+1].int := TG.mem[prevr+1].int+TG.mem[r+1].int;
						TG.mem[prevr+2].int := TG.mem[prevr+2].int+TG.mem[r+2].int;
						TG.mem[prevr+3].int := TG.mem[prevr+3].int+TG.mem[r+3].int;
						TG.mem[prevr+4].int := TG.mem[prevr+4].int+TG.mem[r+4].int;
						TG.mem[prevr+5].int := TG.mem[prevr+5].int+TG.mem[r+5].int;
						TG.mem[prevr+6].int := TG.mem[prevr+6].int+TG.mem[r+6].int;
						TG.mem[prevr].hh.rh := TG.mem[r].hh.rh;
						freenode(r, 7);
					END (* IF *)
				END (* IF *);
			END (* IF *)
		END (* IF *)
		END (* IF *)
	END (* WHILE *);
(* 10 :  *)
END trybreak;

PROCEDURE linebreak*(finalwidowpenalty : LONGINT);
(* LABEL : 30, 31, 32, 33, 34, 35, 22 *)
VAR
	autobreaking : BOOLEAN;
	prevp : TG.halfword;
	q, r, s, prevs : TG.halfword;
	f : TG.internalfontnumber;
	j : TG.smallnumber;
	c : LONGINT;
	goto : SHORTINT;
	tmp : LONGINT;
BEGIN
	Debug("TR.linebreak");
	TG.packbeginline := TG.curlist.mlfield;
	TG.mem[TG.memtop-3].hh.rh := TG.mem[TG.curlist.headfield].hh.rh;
	IF (TG.curlist.tailfield >= TG.himemmin) THEN
		TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(10000);
		TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
	ELSE
		IF TG.mem[TG.curlist.tailfield].hh.b0 # 10 THEN
			TG.mem[TG.curlist.tailfield].hh.rh := newpenalty(10000);
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		ELSE
			TG.mem[TG.curlist.tailfield].hh.b0 := 12;
			deleteglueref(TG.mem[TG.curlist.tailfield+1].hh.lh);
			flushnodelist(TG.mem[TG.curlist.tailfield+1].hh.rh);
			TG.mem[TG.curlist.tailfield+1].int := 10000;
		END (* IF *)
	END (* IF *);
	TG.mem[TG.curlist.tailfield].hh.rh := newparamglue(14);
	TG.initcurlang := TG.curlist.pgfield MOD 65536;
	TG.initlhyf := TG.curlist.pgfield DIV 4194304;
	TG.initrhyf := (TG.curlist.pgfield DIV 65536) MOD 64;
	popnest;
	TG.noshrinkerroryet := TRUE;
	IF (TG.mem[TG.eqtb[10289-1].hh.rh(*-1*)].hh.b1 # 0) & (TG.mem[TG.eqtb[10289-1].hh.rh+3(*-1*)].int # 0) THEN
		TG.eqtb[10289-1].hh.rh := finiteshrink(TG.eqtb[10289-1].hh.rh);
	END (* IF *);
	IF (TG.mem[TG.eqtb[10290-1].hh.rh(*-1*)].hh.b1 # 0) & (TG.mem[TG.eqtb[10290-1].hh.rh+3(*-1*)].int # 0) THEN
		TG.eqtb[10290-1].hh.rh := finiteshrink(TG.eqtb[10290-1].hh.rh);
	END (* IF *);
	q := TG.eqtb[10289-1].hh.rh;
	r := TG.eqtb[10290-1].hh.rh;
	TG.background[1-1] := TG.mem[q+1].int+TG.mem[r+1].int;
	TG.background[2-1] := 0;
	TG.background[3-1] := 0;
	TG.background[4-1] := 0;
	TG.background[5-1] := 0;
	TG.background[2+TG.mem[q].hh.b0-1] := TG.mem[q+2].int;
	TG.background[2+TG.mem[r].hh.b0-1] := TG.background[2+TG.mem[r].hh.b0-1]+TG.mem[r+2].int;
	TG.background[6-1] := TG.mem[q+3].int+TG.mem[r+3].int;
	TG.minimumdemerits := 1073741823;
	TG.minimaldemerits[3] := 1073741823;
	TG.minimaldemerits[2] := 1073741823;
	TG.minimaldemerits[1] := 1073741823;
	TG.minimaldemerits[0] := 1073741823;
	IF TG.eqtb[10812-1].hh.rh = 0 THEN
		IF TG.eqtb[13247-1].int = 0 THEN
			TG.lastspecialline := 0;
			TG.secondwidth := TG.eqtb[13233-1].int;
			TG.secondindent := 0;
		ELSE
			TG.lastspecialline := ABS(TG.eqtb[12704-1].int);
			IF TG.eqtb[12704-1].int < 0 THEN
				TG.firstwidth := TG.eqtb[13233-1].int-ABS(TG.eqtb[13247-1].int);
				IF TG.eqtb[13247-1].int >= 0 THEN
					TG.firstindent := TG.eqtb[13247-1].int
				ELSE
					TG.firstindent := 0
				END (* IF *);
				TG.secondwidth := TG.eqtb[13233-1].int;
				TG.secondindent := 0;
			ELSE
				TG.firstwidth := TG.eqtb[13233-1].int;
				TG.firstindent := 0;
				TG.secondwidth := TG.eqtb[13233-1].int-ABS(TG.eqtb[13247-1].int);
				IF TG.eqtb[13247-1].int >= 0 THEN
					TG.secondindent := TG.eqtb[13247-1].int
				ELSE
					TG.secondindent := 0
				END (* IF *);
			END (* IF *);
		END (* IF *)
	ELSE
		TG.lastspecialline := TG.mem[TG.eqtb[10812-1].hh.rh(*-1*)].hh.lh-1;
		TG.secondwidth := TG.mem[TG.eqtb[10812-1].hh.rh+2*(TG.lastspecialline+1)(*-1*)].int;
		TG.secondindent := TG.mem[TG.eqtb[10812-1].hh.rh+2*TG.lastspecialline+1(*-1*)].int;
	END (* IF *);
	IF TG.eqtb[12682-1].int = 0 THEN
		TG.easyline := TG.lastspecialline
	ELSE
		TG.easyline := 262143
	END (* IF *);
	TG.threshold := TG.eqtb[12663-1].int;
	IF TG.threshold >= 0 THEN
		TG.secondpass := FALSE;
		TG.finalpass := FALSE;
	ELSE
		TG.threshold := TG.eqtb[12664-1].int;
		TG.secondpass := TRUE;
		TG.finalpass := (TG.eqtb[13250-1].int <= 0);
	END (* IF *);
LOOP
	WHILE TRUE DO
		IF TG.threshold > 10000 THEN
			TG.threshold := 10000
		END (* IF *);
		IF TG.secondpass THEN
			IF TG.INITEX THEN
				IF TG.trienotready THEN
					inittrie
				END (* IF *);
			END; (* IF *)
			TG.curlang := TG.initcurlang;
			TG.lhyf := TG.initlhyf;
			TG.rhyf := TG.initrhyf;
		END (* IF *);
		q := getnode(3);
		TG.mem[q].hh.b0 := 0;
		TG.mem[q].hh.b1 := 2;
		TG.mem[q].hh.rh := TG.memtop-7;
		TG.mem[q+1].hh.rh := 0;
		TG.mem[q+1].hh.lh := TG.curlist.pgfield+1;
		TG.mem[q+2].int := 0;
		TG.mem[TG.memtop-7].hh.rh := q;
		TG.activewidth[1-1] := TG.background[1-1];
		TG.activewidth[2-1] := TG.background[2-1];
		TG.activewidth[3-1] := TG.background[3-1];
		TG.activewidth[4-1] := TG.background[4-1];
		TG.activewidth[5-1] := TG.background[5-1];
		TG.activewidth[6-1] := TG.background[6-1];
		TG.passive := 0;
		TG.printednode := TG.memtop-3;
		TG.passnumber := 0;
		TG.fontinshortdisplay := 0;
		TG.curp := TG.mem[TG.memtop-3].hh.rh;
		autobreaking := TRUE;
		prevp := TG.curp;
		WHILE (TG.curp # 0) & (TG.mem[TG.memtop-7].hh.rh # TG.memtop-7) DO
			IF (TG.curp >= TG.himemmin) THEN
				prevp := TG.curp;
				REPEAT
					f := TG.mem[TG.curp].hh.b0;
					tmp := TG.charbase[f]+TG.mem[TG.curp].hh.b1;
					TG.activewidth[1-1] := TG.activewidth[1-1]+TG.fontinfo[TG.widthbase[f]+
														TG.fontinfo[tmp].qqqq.b0].int;
					TG.curp := TG.mem[TG.curp].hh.rh;
				UNTIL ~(TG.curp >= TG.himemmin);
			END (* IF *);
			LOOP
			CASE TG.mem[TG.curp].hh.b0 OF
					0, 1, 2 : 	TG.activewidth[1-1] := TG.activewidth[1-1]+TG.mem[TG.curp+1].int
				| 8 : 	IF TG.mem[TG.curp].hh.b1 = 4 THEN
								TG.curlang := TG.mem[TG.curp+1].hh.rh;
								TG.lhyf := TG.mem[TG.curp+1].hh.b0;
								TG.rhyf := TG.mem[TG.curp+1].hh.b1;
							END (* IF *)
				| 10 : 	IF autobreaking THEN
									IF (prevp >= TG.himemmin) THEN
										trybreak(0, 0)
									ELSE
										IF (TG.mem[prevp].hh.b0 < 9) THEN
											trybreak(0, 0)
										ELSE
											IF (TG.mem[prevp].hh.b0 = 11) & (TG.mem[prevp].hh.b1 # 1) THEN
												trybreak(0, 0)
											END (* IF *)
										END (* IF *)
									END (* IF *);
								END (* IF *);
								IF (TG.mem[TG.mem[TG.curp+1].hh.lh].hh.b1 # 0) & (TG.mem[TG.mem[TG.curp+1].hh.lh+3].int # 0) THEN
									TG.mem[TG.curp+1].hh.lh := finiteshrink(TG.mem[TG.curp+1].hh.lh);
								END (* IF *);
								q := TG.mem[TG.curp+1].hh.lh;
								TG.activewidth[1-1] := TG.activewidth[1-1]+TG.mem[q+1].int;
								TG.activewidth[2+TG.mem[q].hh.b0-1] := TG.activewidth[2+TG.mem[q].hh.b0-1]+TG.mem[q+2].int;
								TG.activewidth[6-1] := TG.activewidth[6-1]+TG.mem[q+3].int;
								IF TG.secondpass & autobreaking THEN
									prevs := TG.curp;
									s := TG.mem[prevs].hh.rh;
									LOOP
									IF s # 0 THEN
										LOOP
											WHILE TRUE DO
												LOOP
													IF (s >= TG.himemmin) THEN
														c := TG.mem[s].hh.b1;
														TG.hf := TG.mem[s].hh.b0;
													ELSE
														IF TG.mem[s].hh.b0 = 6 THEN
															IF TG.mem[s+1].hh.rh = 0 THEN
																goto := 22;	TG.DebugPrintValue("linebreak:  goto=", goto);
																EXIT	(* GOTO 22 *)
															ELSE
																q := TG.mem[s+1].hh.rh;
																c := TG.mem[q].hh.b1;
																TG.hf := TG.mem[q].hh.b0;
															END (* IF *)
														ELSE
															IF (TG.mem[s].hh.b0 = 11) & (TG.mem[s].hh.b1 = 0) THEN
																goto := 22;	TG.DebugPrintValue("linebreak:  goto=", goto);
																EXIT	(* GOTO 22 *)
															ELSE
																IF TG.mem[s].hh.b0 = 8 THEN
																	IF TG.mem[s].hh.b1 = 4 THEN
																		TG.curlang := TG.mem[s+1].hh.rh;
																		TG.lhyf := TG.mem[s+1].hh.b0;
																		TG.rhyf := TG.mem[s+1].hh.b1;
																	END (* IF *);
																	goto := 22;	TG.DebugPrintValue("linebreak:  goto=", goto);
																	EXIT	(* GOTO 22 *)
																ELSE
																	goto := 31;	TG.DebugPrintValue("linebreak:  goto=", goto);
																	EXIT	(* GOTO 31 *)
																END (* IF *)
															END (* IF *)
														END (* IF *)
													END (* IF *);
													IF TG.eqtb[11639+c-1].hh.rh # 0 THEN
														IF (TG.eqtb[11639+c-1].hh.rh = c) OR (TG.eqtb[12701-1].int > 0) THEN
															goto := 32;	TG.DebugPrintValue("linebreak:  goto=", goto);
															EXIT	(* GOTO 32 *)
														ELSE
															goto := 31;	TG.DebugPrintValue("linebreak:  goto=", goto);
															EXIT	(* GOTO 31 *)
														END (* IF *)
													END (* IF *);
													goto := 22;	EXIT
												END; (* LOOP *)
(* 22 :  *)
												IF goto # 22 THEN
													EXIT
												END; (* IF *)
												prevs := s;
												s := TG.mem[prevs].hh.rh;
											END (* WHILE *);
										END; (* LOOP *)
(* 32 :  *)
										IF goto # 32 THEN
											EXIT
										END; (* IF *)
										TG.hyfchar := TG.hyphenchar[TG.hf];
										IF TG.hyfchar < 0 THEN
											goto := 31;	TG.DebugPrintValue("linebreak:  goto=", goto);
											EXIT	(* GOTO 31 *)
										END (* IF *);
										IF TG.hyfchar > 255 THEN
											goto := 31;	TG.DebugPrintValue("linebreak:  goto=", goto);
											EXIT	(* GOTO 31 *)
										END (* IF *);
										TG.ha := prevs;
										IF TG.lhyf+TG.rhyf > 63 THEN
											goto := 31;	TG.DebugPrintValue("linebreak:  goto=", goto);
											EXIT	(* GOTO 31 *)
										END (* IF *);
										TG.hn := 0;
										LOOP
											WHILE TRUE DO
												IF (s >= TG.himemmin) THEN
													IF TG.mem[s].hh.b0 # TG.hf THEN
														goto := 33;	TG.DebugPrintValue("linebreak:  goto=", goto);
														EXIT	(* GOTO 33 *)
													END (* IF *);
													TG.hyfbchar := TG.mem[s].hh.b1;
													c := TG.hyfbchar;
													IF TG.eqtb[11639+c-1].hh.rh = 0 THEN
														goto := 33;	TG.DebugPrintValue("linebreak:  goto=", goto);
														EXIT	(* GOTO 33 *)
													END (* IF *);
													IF TG.hn = 63 THEN
														goto := 33;	TG.DebugPrintValue("linebreak:  goto=", goto);
														EXIT	(* GOTO 33 *)
													END (* IF *);
													TG.hb := s;
													INC(TG.hn);
													TG.hu[TG.hn] := c;
													TG.hc[TG.hn] := TG.eqtb[11639+c-1].hh.rh;
													TG.hyfbchar := 256;
												ELSE
													IF TG.mem[s].hh.b0 = 6 THEN
														IF TG.mem[s+1].hh.b0 # TG.hf THEN
															goto := 33;	TG.DebugPrintValue("linebreak:  goto=", goto);
															EXIT	(* GOTO 33 *)
														END (* IF *);
														j := TG.hn;
														q := TG.mem[s+1].hh.rh;
														IF q > 0 THEN
															TG.hyfbchar := TG.mem[q].hh.b1
														END (* IF *);
														WHILE q > 0 DO
															c := TG.mem[q].hh.b1;
															IF TG.eqtb[11639+c-1].hh.rh = 0 THEN
																goto := 33;	TG.DebugPrintValue("linebreak:  goto=", goto);
																EXIT	(* GOTO 33 *)
															END (* IF *);
															IF j = 63 THEN
																goto := 33;	TG.DebugPrintValue("linebreak:  goto=", goto);
																EXIT	(* GOTO 33 *)
															END (* IF *);
															INC(j);
															TG.hu[j] := c;
															TG.hc[j] := TG.eqtb[11639+c-1].hh.rh;
															q := TG.mem[q].hh.rh;
														END (* WHILE *);
														TG.hb := s;
														TG.hn := j;
														IF ODD(TG.mem[s].hh.b1) THEN
															TG.hyfbchar := TG.fontbchar[TG.hf]
														ELSE
															TG.hyfbchar := 256
														END (* IF *);
													ELSE
														IF (TG.mem[s].hh.b0 = 11) & (TG.mem[s].hh.b1 = 0) THEN
															TG.hb := s;
															TG.hyfbchar := TG.fontbchar[TG.hf];
														ELSE
															goto := 33;	TG.DebugPrintValue("linebreak:  goto=", goto);
															EXIT	(* GOTO 33 *)
														END (* IF *)
													END (* IF *)
												END (* IF *);
												s := TG.mem[s].hh.rh;
											END (* WHILE *);
										END; (* LOOP *)
(* 33 :  *)
										IF TG.hn < TG.lhyf+TG.rhyf THEN
											goto := 31;	TG.DebugPrintValue("linebreak:  goto=", goto);
											EXIT	(* GOTO 31 *)
										END (* IF *);
										LOOP
											WHILE TRUE DO
												IF ~((s >= TG.himemmin)) THEN
													CASE TG.mem[s].hh.b0 OF
															6 : 
														| 11 : 	IF TG.mem[s].hh.b1 # 0 THEN
																		goto := 34;	TG.DebugPrintValue("linebreak:  goto=", goto);
																		EXIT	(* GOTO 34 *)
																	END (* IF *)
														| 8, 10, 12, 3, 5, 4 : 	goto := 34;	TG.DebugPrintValue("linebreak:  goto=", goto);
														EXIT	(* GOTO 34 *)
													ELSE
														goto := 31;	TG.DebugPrintValue("linebreak:  goto=", goto);
														EXIT	(* GOTO 31 *)
													END (* CASE *)
												END (* IF *);
												s := TG.mem[s].hh.rh;
											END (* WHILE *);
										END; (* LOOP *)
(* 34 :  *)
										IF goto # 34 THEN
											EXIT
										END; (* IF *)
										hyphenate;
									END (* IF *);
									goto := 31;	EXIT
									END (* LOOP *)
(* 31 :  *)
								END (* IF *);
				| 11 : 	IF TG.mem[TG.curp].hh.b1 = 1 THEN
									IF ~(TG.mem[TG.curp].hh.rh >= TG.himemmin) & autobreaking THEN
										IF TG.mem[TG.mem[TG.curp].hh.rh].hh.b0 = 10 THEN
											trybreak(0, 0)
										END (* IF *)
									END (* IF *);
									TG.activewidth[1-1] := TG.activewidth[1-1]+TG.mem[TG.curp+1].int;
								ELSE
									TG.activewidth[1-1] := TG.activewidth[1-1]+TG.mem[TG.curp+1].int
								END (* IF *)
				| 6 : 	f := TG.mem[TG.curp+1].hh.b0;
							tmp := TG.charbase[f]+TG.mem[TG.curp+1].hh.b1;
							TG.activewidth[1-1] := TG.activewidth[1-1]+TG.fontinfo[TG.widthbase[f]+
							TG.fontinfo[tmp].qqqq.b0].int;
				| 7 : 	s := TG.mem[TG.curp+1].hh.lh;
							TG.discwidth := 0;
							IF s = 0 THEN
								trybreak(TG.eqtb[12667-1].int, 1)
							ELSE
								REPEAT
									IF (s >= TG.himemmin) THEN
										f := TG.mem[s].hh.b0;
										tmp := TG.charbase[f]+TG.mem[s].hh.b1;
										TG.discwidth := TG.discwidth+TG.fontinfo[TG.widthbase[f]+
														TG.fontinfo[tmp].qqqq.b0].int;
									ELSE
										CASE TG.mem[s].hh.b0 OF
												6 : 	f := TG.mem[s+1].hh.b0;
														tmp := TG.charbase[f]+TG.mem[s+1].hh.b1;
														TG.discwidth := TG.discwidth+
														TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
											| 0, 1, 2, 11 : 	TG.discwidth := TG.discwidth+TG.mem[s+1].int
										ELSE
											confusion(931)
										END (* CASE *)
									END (* IF *);
									s := TG.mem[s].hh.rh;
								UNTIL s = 0;
								TG.activewidth[1-1] := TG.activewidth[1-1]+TG.discwidth;
								trybreak(TG.eqtb[12666-1].int, 1);
								TG.activewidth[1-1] := TG.activewidth[1-1]-TG.discwidth;
							END (* IF *);
							r := TG.mem[TG.curp].hh.b1;
							s := TG.mem[TG.curp].hh.rh;
							WHILE r > 0 DO
								IF (s >= TG.himemmin) THEN
									f := TG.mem[s].hh.b0;
									tmp := TG.charbase[f]+TG.mem[s].hh.b1;
									TG.activewidth[1-1] := TG.activewidth[1-1]+
																		TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
								ELSE
									CASE TG.mem[s].hh.b0 OF
											6 : 	f := TG.mem[s+1].hh.b0;
													tmp := TG.charbase[f]+TG.mem[s+1].hh.b1;
													TG.activewidth[1-1] := TG.activewidth[1-1]+
													TG.fontinfo[TG.widthbase[f]+TG.fontinfo[tmp].qqqq.b0].int;
										| 0, 1, 2, 11 : 	TG.activewidth[1-1] := TG.activewidth[1-1]+TG.mem[s+1].int
									ELSE
										confusion(932)
									END (* CASE *)
								END (* IF *);
								DEC(r);
								s := TG.mem[s].hh.rh;
							END (* WHILE *);
							prevp := TG.curp;
							TG.curp := s;
							goto := 35;	TG.DebugPrintValue("linebreak:  goto=", goto);
							EXIT	(* GOTO 35 *)
				| 9 : 	autobreaking := (TG.mem[TG.curp].hh.b1 = 1);
							IF ~(TG.mem[TG.curp].hh.rh >= TG.himemmin) & autobreaking THEN
								IF TG.mem[TG.mem[TG.curp].hh.rh].hh.b0 = 10 THEN
									trybreak(0, 0)
								END (* IF *)
							END (* IF *);
							TG.activewidth[1-1] := TG.activewidth[1-1]+TG.mem[TG.curp+1].int;
				| 12 : 	trybreak(TG.mem[TG.curp+1].int, 0)
				| 4, 3, 5 : 
			ELSE
				confusion(930)
			END (* CASE *);
			prevp := TG.curp;
			TG.curp := TG.mem[TG.curp].hh.rh;
			goto := 35;	EXIT
			END; (* LOOP *)
(* 35 :  *)
		END (* WHILE *);
		IF TG.curp = 0 THEN
			trybreak(-10000, 1);
			IF TG.mem[TG.memtop-7].hh.rh # TG.memtop-7 THEN
				r := TG.mem[TG.memtop-7].hh.rh;
				TG.fewestdemerits := 1073741823;
				REPEAT
					IF TG.mem[r].hh.b0 # 2 THEN
						IF TG.mem[r+2].int < TG.fewestdemerits THEN
							TG.fewestdemerits := TG.mem[r+2].int;
							TG.bestbet := r;
						END (* IF *)
					END (* IF *);
					r := TG.mem[r].hh.rh;
				UNTIL r = TG.memtop-7;
				TG.bestline := TG.mem[TG.bestbet+1].hh.lh;
				IF TG.eqtb[12682-1].int = 0 THEN
					goto := 30;	TG.DebugPrintValue("linebreak:  goto=", goto);
					EXIT	(* GOTO 30 *)
				END (* IF *);
				r := TG.mem[TG.memtop-7].hh.rh;
				TG.actuallooseness := 0;
				REPEAT
					IF TG.mem[r].hh.b0 # 2 THEN
						TG.linediff := toint(TG.mem[r+1].hh.lh)-toint(TG.bestline);
						IF ((TG.linediff < TG.actuallooseness) & (TG.eqtb[12682-1].int <= TG.linediff)) OR ((TG.linediff > TG.actuallooseness) & (TG.eqtb[12682-1].int >= TG.linediff)) THEN
							TG.bestbet := r;
							TG.actuallooseness := TG.linediff;
							TG.fewestdemerits := TG.mem[r+2].int;
						ELSE
							IF (TG.linediff = TG.actuallooseness) & (TG.mem[r+2].int < TG.fewestdemerits) THEN
								TG.bestbet := r;
								TG.fewestdemerits := TG.mem[r+2].int;
							END (* IF *)
						END (* IF *);
					END (* IF *);
					r := TG.mem[r].hh.rh;
				UNTIL r = TG.memtop-7;
				TG.bestline := TG.mem[TG.bestbet+1].hh.lh;
				IF (TG.actuallooseness = TG.eqtb[12682-1].int) OR TG.finalpass THEN
					goto := 30;	TG.DebugPrintValue("linebreak:  goto=", goto);
					EXIT	(* GOTO 30 *)
				END (* IF *);
			END (* IF *);
		END (* IF *);
		q := TG.mem[TG.memtop-7].hh.rh;
		WHILE q # TG.memtop-7 DO
			TG.curp := TG.mem[q].hh.rh;
			IF TG.mem[q].hh.b0 = 2 THEN
				freenode(q, 7)
			ELSE
				freenode(q, 3)
			END (* IF *);
			q := TG.curp;
		END (* WHILE *);
		q := TG.passive;
		WHILE q # 0 DO
			TG.curp := TG.mem[q].hh.rh;
			freenode(q, 2);
			q := TG.curp;
		END (* WHILE *);
		IF ~TG.secondpass THEN
			TG.threshold := TG.eqtb[12664-1].int;
			TG.secondpass := TRUE;
			TG.finalpass := (TG.eqtb[13250-1].int <= 0);
		ELSE
			TG.background[2-1] := TG.background[2-1]+TG.eqtb[13250-1].int;
			TG.finalpass := TRUE;
		END (* IF *);
	END (* WHILE *);
END; (* LOOP *)

(* 30 :  *)
	postlinebreak(finalwidowpenalty);
	q := TG.mem[TG.memtop-7].hh.rh;
	WHILE q # TG.memtop-7 DO
		TG.curp := TG.mem[q].hh.rh;
		IF TG.mem[q].hh.b0 = 2 THEN
			freenode(q, 7)
		ELSE
			freenode(q, 3)
		END (* IF *);
		q := TG.curp;
	END (* WHILE *);
	q := TG.passive;
	WHILE q # 0 DO
		TG.curp := TG.mem[q].hh.rh;
		freenode(q, 2);
		q := TG.curp;
	END (* WHILE *);
	TG.packbeginline := 0;
END linebreak;

BEGIN (* TeXRest *)
(* From TeXGlobals *)
	println := TG.println;
	printnl := TG.printnl;
	print := TG.print;
	printint := TG.printint;
	begindiagnostic := TG.begindiagnostic;
	showbox := TG.showbox;
	enddiagnostic := TG.enddiagnostic;
	badness := TG.badness;
	printscaled := TG.printscaled;
	freenode := TG.freenode;
	shortdisplay := TG.shortdisplay;
	slowprint := TG.slowprint;
	printchar := TG.printchar;
	deleteglueref := TG.deleteglueref;
	flushlist := TG.flushlist;
	toint := TG.toint;
	Debug := TG.Debug;

(* From TeXError *)
	getavail := TE.getavail;
	error := TE.error;
	pauseforinstructions := TE.pauseforinstructions;
	confusion := TE.confusion;
	flushnodelist := TE.flushnodelist;
	popnest := TE.popnest;
	getnode := TE.getnode;

(* From TeXIO *)
	scanfourbitint := IO.scanfourbitint;
	scanint := IO.scanint;
	newrule := IO.newrule;
	newspec := IO.newspec;
	newparamglue := IO.newparamglue;
	appendtovlist := IO.appendtovlist;
	newpenalty := IO.newpenalty;
	inittrie := IO.inittrie;
END TeXRest.
