(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

(* Edward Muller 20.02.1999 *)
(*
	changes to TeX code in red.
	debug code in green.
	comments & TeX code left out, labels & gotos in blue.
	oops! still have to fix this in pink
*)

MODULE TeX;

IMPORT
	TG := TeXGlobals, TE := TeXError, IO := TeXIO, TR := TeXRest, TMCU := TeXMCU, TMC := TeXMC,
	Files, SYSTEM, Out := TeXOut;

VAR
(* From TeXGlobals *)
	showcurcmdchr : PROCEDURE;
	freenode : PROCEDURE (p : TG.halfword; s : TG.halfword);
	deletetokenref : PROCEDURE (p : TG.halfword);
	printnl : PROCEDURE (s : TG.strnumber);
	aclose : PROCEDURE (VAR f : TG.alphafile);
	printcmdchr : PROCEDURE (cmd : TG.quarterword; chrcode : TG.halfword);
	print : PROCEDURE (s : LONGINT);
	printesc : PROCEDURE (s : TG.strnumber);
	printint : PROCEDURE (n : LONGINT);
	printchar : PROCEDURE (s : TG.ASCIIcode);
	slowprint : PROCEDURE (s : LONGINT);
	dviswap : PROCEDURE;
	dvifour : PROCEDURE (x : LONGINT);
	dvifontdef : PROCEDURE (f : TG.internalfontnumber);
	writedvi : PROCEDURE (x, y : LONGINT);
	writeln : PROCEDURE (VAR r : Files.Rider);
	bclose : PROCEDURE (VAR f : TG.bytefile);
	println : PROCEDURE;
	writestring : PROCEDURE (VAR r : Files.Rider; string : ARRAY OF CHAR);
	writeint : PROCEDURE (VAR r : Files.Rider; num : LONGINT);
	openfmtfile : PROCEDURE () : BOOLEAN;
	loadfmtfile : PROCEDURE () : BOOLEAN;
	wclose : PROCEDURE (VAR f : TG.wordfile);
	uexit : PROCEDURE (x : SHORTINT);
	initterminal : PROCEDURE () : BOOLEAN;
	termwritestring : PROCEDURE (str : ARRAY OF CHAR);
	termwriteint : PROCEDURE (int : LONGINT);
	termwriteln : PROCEDURE;
	dateandtime : PROCEDURE (VAR time, day, month, year : LONGINT);
	CheckINITEX : PROCEDURE (procname : ARRAY OF CHAR);
	Debug : PROCEDURE (str : ARRAY OF CHAR);
	DebugPrintValue : PROCEDURE (str : ARRAY OF CHAR; val : LONGINT);
	closefilesandterminate : PROCEDURE;

(* From TeXError *)
	begintokenlist : PROCEDURE (p : TG.halfword; t : TG.quarterword);
	backinput : PROCEDURE;
	pauseforinstructions : PROCEDURE;
	gettoken : PROCEDURE;
	getavail : PROCEDURE () : TG.halfword;
	openlogfile : PROCEDURE;
	endtokenlist : PROCEDURE;
	endfilereading : PROCEDURE;
	getnext : PROCEDURE;
	idlookup : PROCEDURE (j, l : LONGINT) : TG.halfword;
	getstringsstarted : PROCEDURE () : BOOLEAN;
	unsave : PROCEDURE;
	pushnest : PROCEDURE;

(* From TeXIO *)
	getxtoken : PROCEDURE;
	scancharnum : PROCEDURE;
	newsavelevel : PROCEDURE (c : TG.groupcode);
	scandimen : PROCEDURE (mu, inf, shortcut : BOOLEAN);
	openorclosein : PROCEDURE;
	scanfifteenbitint : PROCEDURE;
	scantwentysevenbitint :PROCEDURE;
	newspec : PROCEDURE (p : TG.halfword) : TG.halfword;
	newglue : PROCEDURE (q : TG.halfword) : TG.halfword;
	newparamglue : PROCEDURE (n : TG.smallnumber) : TG.halfword;
	storefmtfile : PROCEDURE;
	preparemag : PROCEDURE;
	newdisc : PROCEDURE () : TG.halfword;
	xtoken : PROCEDURE;
	startinput : PROCEDURE;

(* From TeXRest *)
	newkern : PROCEDURE (w : TG.scaled) : TG.halfword;
	newligature : PROCEDURE (f, c : TG.quarterword; q : TG.halfword) : TG.halfword;
	charwarning : PROCEDURE (f : TG.internalfontnumber; c : TG.eightbits);
	newligitem : PROCEDURE (c : TG.quarterword) : TG.halfword;

(* From TeXMCU *)
	reportillegalcase : PROCEDURE;
	scanrulespec : PROCEDURE () : TG.halfword;
	normalparagraph : PROCEDURE;
	buildpage : PROCEDURE;
	newnoad : PROCEDURE () : TG.halfword;
	scanspec : PROCEDURE (c : TG.groupcode; threecodes : BOOLEAN);

(* From TeXMC *)
	appspace : PROCEDURE;
	itsallover : PROCEDURE () : BOOLEAN;
	insertdollarsign : PROCEDURE;
	appendglue : PROCEDURE;
	appendkern : PROCEDURE;
	offsave : PROCEDURE;
	handlerightbrace : PROCEDURE;
	scanbox : PROCEDURE (boxcontext : LONGINT);
	beginbox : PROCEDURE (boxcontext : LONGINT);
	newgraf : PROCEDURE (indented : BOOLEAN);
	endgraf : PROCEDURE;
	headforvmode : PROCEDURE;
	begininsertoradjust : PROCEDURE;
	makemark : PROCEDURE;
	appendpenalty : PROCEDURE;
	deletelast : PROCEDURE;
	unpackage : PROCEDURE;
	alignerror : PROCEDURE;
	noalignerror : PROCEDURE;
	omiterror : PROCEDURE;
	initalign : PROCEDURE;
	doendv : PROCEDURE;
	cserror : PROCEDURE;
	initmath : PROCEDURE;
	prefixedcommand : PROCEDURE;
	saveforafter : PROCEDURE (t : TG.halfword);
	issuemessage : PROCEDURE;
	shiftcase : PROCEDURE;
	showwhatever : PROCEDURE;
	doextension : PROCEDURE;
	scanmath : PROCEDURE (p : TG.halfword);
	starteqno : PROCEDURE;
	setmathchar : PROCEDURE (c : LONGINT);
	mathlimitswitch : PROCEDURE;
	mathac : PROCEDURE;
	subsup : PROCEDURE;
	mathfraction : PROCEDURE;
	mathleftright : PROCEDURE;
	aftermath : PROCEDURE;
	mathradical : PROCEDURE;
	indentinhmode : PROCEDURE;
	appenditaliccorrection : PROCEDURE;
	appenddiscretionary : PROCEDURE;
	makeaccent : PROCEDURE;
	privileged : PROCEDURE () : BOOLEAN;
	newstyle : PROCEDURE (s : TG.smallnumber) : TG.halfword;
	appendchoices : PROCEDURE;
	fixlanguage : PROCEDURE;


(* --------------------------------------------------------------------------- *)


PROCEDURE maincontrol;
(* LABEL : 60, 21, 70, 80, 90, 91, 92, 95, 100, 101, 110, 111, 112, 120, 10 *)
VAR
	t : LONGINT;
	goto : SHORTINT;

	PROCEDURE goto120;
	BEGIN (* goto120 *)
		IF TG.eqtb[10294-1].hh.rh = 0 THEN
			TG.mainp := TG.fontglue[TG.eqtb[11334-1].hh.rh(*-1*)];
			IF TG.mainp = 0 THEN
				TG.mainp := newspec(0);
				TG.maink := TG.parambase[TG.eqtb[11334-1].hh.rh(*-1*)]+2;
				TG.mem[TG.mainp+1].int := TG.fontinfo[TG.maink].int;
				TG.mem[TG.mainp+2].int := TG.fontinfo[TG.maink+1].int;
				TG.mem[TG.mainp+3].int := TG.fontinfo[TG.maink+2].int;
				TG.fontglue[TG.eqtb[11334-1].hh.rh(*-1*)] := TG.mainp;
			END (* IF *);
			TG.tempptr := newglue(TG.mainp);
			DebugPrintValue("goto120:  tempptr(1)=", TG.tempptr);
		ELSE
			TG.tempptr := newparamglue(12);
			DebugPrintValue("goto120:  tempptr(2)=", TG.tempptr);
		END (* IF *);
		TG.mem[TG.curlist.tailfield].hh.rh := TG.tempptr;
		TG.curlist.tailfield := TG.tempptr
	END goto120;

BEGIN
	Debug("maincontrol");
	IF TG.eqtb[10819-1].hh.rh # 0 THEN
		begintokenlist(TG.eqtb[10819-1].hh.rh, 12)
	END (* IF *);

	goto := 60;
(* 60 :  *)
LOOP
LOOP
	IF goto = 60 THEN
		getxtoken
	END; (* IF *)

(* 21 :  *)
	IF TG.interrupt # 0 THEN
		IF TG.OKtointerrupt THEN
			backinput;
			IF TG.interrupt # 0 THEN
				pauseforinstructions
			END (* IF *);
			goto := 60;	DebugPrintValue("maincontrol:  goto (1)=", 60);	EXIT	(* GOTO 60 *)
		END (* IF *)
	END (* IF *);
	IF TG.eqtb[12699-1].int > 0 THEN
		showcurcmdchr
	END (* IF *);
	LOOP
	(* 0 <=> 127 *)
	Debug("");
	DebugPrintValue("maincontrol:  ABS(curlist.modefield)+curcmd=", ABS(TG.curlist.modefield)+TG.curcmd);
	DebugPrintValue("maincontrol:  curcmd= ", TG.curcmd);
	Debug("");
	IF (0 <= ABS(TG.curlist.modefield)+TG.curcmd) & (ABS(TG.curlist.modefield)+TG.curcmd <= 127) THEN
	CASE ABS(TG.curlist.modefield)+TG.curcmd OF
			113, 114 : 	goto := 70;	DebugPrintValue("maincontrol:  goto=", 70);	EXIT	(* GOTO 70 *)
		| 118 : 	scancharnum;
						TG.curchr := TG.curval;
						goto := 70;	DebugPrintValue("maincontrol:  goto=", 70);	EXIT	(* GOTO 70 *)
		| 112 : 	IF TG.curlist.auxfield.hh.lh = 1000 THEN
							goto120;	DebugPrintValue("maincontrol:  goto=", 120);	goto := 60;
							DebugPrintValue("maincontrol:  goto (120)=", 60);	EXIT	(* GOTO 120 *)
						ELSE
							appspace
						END (* IF *)
		| 1, 102, 11 : 
		| 40 : 	REPEAT
						getxtoken;
					UNTIL TG.curcmd # 10;
					goto := 21;	DebugPrintValue("maincontrol:  goto=", 21);	EXIT	(* GOTO 21 *)
		| 15 : 	IF itsallover() THEN
						RETURN	(* GOTO 10 *)
					END (* IF *)
		| 23, 123, 71, 39, 45, 49, 7, 108 : 	reportillegalcase
		| 8, 109, 9, 110, 18, 119, 70, 51, 16, 117, 50, 53, 67, 54, 55, 
			57, 56, 31, 52, 29,  47 : 	insertdollarsign
		| 37 : 	TG.mem[TG.curlist.tailfield].hh.rh := scanrulespec();
					TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
					IF ABS(TG.curlist.modefield) = 1 THEN
						TG.curlist.auxfield.int := -65536000
					ELSE
						IF ABS(TG.curlist.modefield) = 102 THEN
							TG.curlist.auxfield.hh.lh := 1000
						END (* IF *)
					END (* IF *);
		| 28 : 	appendglue
		| 30 : 	appendkern
		| 2, 103 : 	newsavelevel(1)
		| 62 : 	newsavelevel(14)
		| 63 : 	IF TG.curgroup = 14 THEN
						unsave
					ELSE
						offsave
					END (* IF *)
		| 3, 104 : 	handlerightbrace
		| 22, 124 : 	t := TG.curchr;
							scandimen(FALSE, FALSE, FALSE);
							IF t = 0 THEN
								scanbox(TG.curval)
							ELSE
								scanbox(-TG.curval)
							END (* IF *);
		| 32 : 	scanbox(1073742237+TG.curchr)
		| 21, 122 : 	beginbox(0)
		| 44 : 	newgraf(TG.curchr > 0)
		| 12, 13, 17, 69, 4, 24, 36, 46, 48, 27, 34, 65, 66 : 	backinput;
																							newgraf(TRUE);
		| 14 : 	normalparagraph;
					IF TG.curlist.modefield > 0 THEN
						buildpage
					END (* IF *)
		| 115 : 	IF TG.alignstate < 0 THEN
							offsave
						END (* IF *);
						endgraf;
						IF TG.curlist.modefield = 1 THEN
							buildpage
						END (* IF *);
		| 116, 126 : 	headforvmode
		| 38 : 	begininsertoradjust
		| 19, 120 : 	makemark
		| 43 : 	appendpenalty
		| 26, 127 : 	deletelast
		| 25, 125 : 	unpackage
		| 6, 107, 5, 106 : 	alignerror
		| 35 : 	noalignerror
		| 64 : 	omiterror
		| 33 : 	initalign
		| 10, 111 : 	doendv
		| 68 : 	cserror
		| 105 : 	initmath
		| 72..101 : 	prefixedcommand
		| 41 : 	gettoken;
					TG.aftertoken := TG.curtok;
		| 42 : 	gettoken;
					saveforafter(TG.curtok);
		| 61 : 	openorclosein
		| 59 : 	issuemessage
		| 58 : 	shiftcase
		| 20, 121 : 	showwhatever
		| 60 : 	doextension
	END (* CASE *);
	(*END; (* IF *)*)

	(* 128 <=> 255 *)
	ELSIF (128 <= ABS(TG.curlist.modefield)+TG.curcmd) & (ABS(TG.curlist.modefield)+TG.curcmd <= 255) THEN
	CASE ABS(TG.curlist.modefield)+TG.curcmd OF
			170 : 	goto := 70;	DebugPrintValue("maincontrol:  goto=", 70);	EXIT	(* GOTO 70 *)
		| 167 : 	getxtoken;
						IF (TG.curcmd = 11) OR (TG.curcmd = 12) OR (TG.curcmd = 68) OR (TG.curcmd = 16) THEN
							TG.cancelboundary := TRUE
						END (* IF *);
						goto := 21;	DebugPrintValue("maincontrol:  goto=", 21);	EXIT	(* GOTO 21 *)
		| 166 : 	goto120;	DebugPrintValue("maincontrol:  goto=", 120);	goto := 60;
						DebugPrintValue("maincontrol:  goto (120)=", 60);	EXIT	(* GOTO 120 *)
		| 203, 213 : 
		| 141, 242 : 	REPEAT
									getxtoken;
								UNTIL TG.curcmd # 10;
								goto := 21;	DebugPrintValue("maincontrol:  goto=", 21);	EXIT	(* GOTO 21 *)
		| 224, 172, 273, 150, 209 : 	reportillegalcase
		| 171, 151..158, 168, 132, 130, 148, 212, 216, 217, 230, 227, 236, 239 : 	insertdollarsign
		| 137, 238 : 	TG.mem[TG.curlist.tailfield].hh.rh := scanrulespec();
								TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
								IF ABS(TG.curlist.modefield) = 1 THEN
									TG.curlist.auxfield.int := -65536000
								ELSE
									IF ABS(TG.curlist.modefield) = 102 THEN
										TG.curlist.auxfield.hh.lh := 1000
									END (* IF *)
								END (* IF *);
		| 128, 229, 231 : 	appendglue
		| 131, 232, 233 : 	appendkern
		| 163 : 	newsavelevel(14)
		| 164 : 	IF TG.curgroup = 14 THEN
							unsave
						ELSE
							offsave
						END (* IF *)
		| 205 : 	handlerightbrace
		| 225 : 	t := TG.curchr;
						scandimen(FALSE, FALSE, FALSE);
						IF t = 0 THEN
							scanbox(TG.curval)
						ELSE
							scanbox(-TG.curval)
						END (* IF *);
		| 133, 234 : 	scanbox(1073742237+TG.curchr)
		| 223 : 	beginbox(0)
		| 145, 246 : 	indentinhmode
		| 129, 138, 134 : 	headforvmode
		| 139, 240, 140, 241 : 	begininsertoradjust
		| 221 : 	makemark
		| 144, 245 : 	appendpenalty
		| 228 : 	deletelast
		| 226 : 	unpackage
		| 146 : 	appenditaliccorrection
		| 247 : 	TG.mem[TG.curlist.tailfield].hh.rh := newkern(0);
						TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		| 149, 250 : 	appenddiscretionary
		| 147 : 	makeaccent
		| 208, 207 : 	alignerror
		| 136, 237 : 	noalignerror
		| 165 : 	omiterror
		| 33, 135 : 	initalign
		| 235 : 	IF privileged() THEN
							IF TG.curgroup = 15 THEN
								initalign
							ELSE
								offsave
							END (* IF *)
						END (* IF *)
		| 169 : 	cserror
		| 251 : 	IF privileged() THEN
							IF TG.curgroup = 15 THEN
								starteqno
							ELSE
								offsave
							END (* IF *)
						END (* IF *)
		| 204 : 	TG.mem[TG.curlist.tailfield].hh.rh := newnoad();
						TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
						backinput;
						scanmath(TG.curlist.tailfield+1);
		| 214, 215 : 	setmathchar(TG.eqtb[12407+TG.curchr-1].hh.rh)
		| 219 : 	scancharnum;
						TG.curchr := TG.curval;
						setmathchar(TG.eqtb[12407+TG.curchr-1].hh.rh);
		| 220 : 	scanfifteenbitint;
						setmathchar(TG.curval);
		| 218 : 	scantwentysevenbitint;
						setmathchar(TG.curval DIV 4096);
		| 253 : 	TG.mem[TG.curlist.tailfield].hh.rh := newnoad();
						TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
						TG.mem[TG.curlist.tailfield].hh.b0 := TG.curchr;
						scanmath(TG.curlist.tailfield+1);
		| 254 : 	mathlimitswitch
		| 248, 249 : 	mathac
		| 211, 210 : 	subsup
		| 255 : 	mathfraction
		| 252 : 	mathleftright
		| 206 : 	IF TG.curgroup = 15 THEN
							(*termwritestring("maincontrol:  before aftermath");	termwriteln;*)
							aftermath;
							(*termwritestring("maincontrol:  after aftermath");	termwriteln;*)
						ELSE
							offsave
						END (* IF *)
		| 173..202 : 	prefixedcommand
		| 142, 243 : 	gettoken;
								TG.aftertoken := TG.curtok;
		| 143, 244 : 	gettoken;
								saveforafter(TG.curtok);
		| 162 : 	openorclosein
		| 160 : 	issuemessage
		| 159 : 	shiftcase
		| 222 : 	showwhatever
		| 161, 262 : 	doextension
	END (* CASE *);
	(*END; (* IF *)*)

	(* 256 <=> 305 *)
	ELSIF (256 <= ABS(TG.curlist.modefield)+TG.curcmd) & (ABS(TG.curlist.modefield)+TG.curcmd <= 305) THEN
	CASE ABS(TG.curlist.modefield)+TG.curcmd OF
		| 267 : 	goto120;	DebugPrintValue("maincontrol:  goto=", 120);	goto := 60;
						DebugPrintValue("maincontrol:  goto (120)=", 60);	EXIT	(* GOTO 120 *)
		| 268 : 
		| 264 : 	newsavelevel(14)
		| 265 : 	IF TG.curgroup = 14 THEN
							unsave
						ELSE
							offsave
						END (* IF *)
		| 266 : 	omiterror
		| 270 : 	cserror
		| 271 : 	setmathchar(TG.eqtb[12407+TG.curchr-1].hh.rh)
		| 272 : 	setmathchar(TG.curchr)
		| 269 : 	mathradical
		| 259 : 	scanspec(12, FALSE);
						normalparagraph;
						pushnest;
						TG.curlist.modefield := -1;
						TG.curlist.auxfield.int := -65536000;
						IF TG.eqtb[10818-1].hh.rh # 0 THEN
							begintokenlist(TG.eqtb[10818-1].hh.rh, 11)
						END (* IF *);
		| 256 : 	TG.mem[TG.curlist.tailfield].hh.rh := newstyle(TG.curchr);
						TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
		| 258 : 	TG.mem[TG.curlist.tailfield].hh.rh := newglue(0);
						TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
						TG.mem[TG.curlist.tailfield].hh.b1 := 98;
		| 257 : 	appendchoices
		| 274..303 : 	prefixedcommand
		| 263 : 	openorclosein
		| 261 : 	issuemessage
		| 260 : 	shiftcase
		| 262 : 	doextension
	END (* CASE *);
	END; (* IF *)
	goto := 60;	DebugPrintValue("maincontrol:  goto (case)=", 60);	EXIT	(* GOTO 60 *)
	END; (* LOOP *)
	IF goto # 70 THEN
		EXIT
	END; (* IF *)

(* 70 :  *)
	TG.mains := TG.eqtb[12151+TG.curchr-1].hh.rh;
	IF TG.mains = 1000 THEN
		TG.curlist.auxfield.hh.lh := 1000
	ELSE
		IF TG.mains < 1000 THEN
			IF TG.mains > 0 THEN
				TG.curlist.auxfield.hh.lh := TG.mains
			END (* IF *);
		ELSE
			IF TG.curlist.auxfield.hh.lh < 1000 THEN
				TG.curlist.auxfield.hh.lh := 1000
			ELSE
				TG.curlist.auxfield.hh.lh := TG.mains
			END (* IF *)
		END (* IF *)
	END (* IF *);
	TG.mainf := TG.eqtb[11334-1].hh.rh;
	TG.bchar := TG.fontbchar[TG.mainf];
	TG.falsebchar := TG.fontfalsebchar[TG.mainf];
	IF TG.curlist.modefield > 0 THEN
		IF TG.eqtb[12713-1].int # TG.curlist.auxfield.hh.rh THEN
			fixlanguage
		END (* IF *)
	END (* IF *);
	TG.ligstack := TG.avail;
	IF TG.ligstack = 0 THEN
		TG.ligstack := getavail()
	ELSE
		TG.avail := TG.mem[TG.ligstack].hh.rh;
		TG.mem[TG.ligstack].hh.rh := 0;
	END (* IF *);
	TG.mem[TG.ligstack].hh.b0 := TG.mainf;
	TG.curl := TG.curchr;
	TG.mem[TG.ligstack].hh.b1 := TG.curl;
	TG.curq := TG.curlist.tailfield;
	IF TG.cancelboundary THEN
		TG.cancelboundary := FALSE;
		TG.maink := 0;
	ELSE
		TG.maink := TG.bcharlabel[TG.mainf];
	END (* IF *);
	LOOP
		IF TG.maink = 0 THEN
			goto := 92;	DebugPrintValue("maincontrol:  goto=", 92);	EXIT	(* GOTO 92 *)
		END (* IF *);
		TG.curr := TG.curl;
		TG.curl := 256;
		goto := 111;	DebugPrintValue("maincontrol:  goto1=", 111);	EXIT	(* GOTO 111 *)
	END; (* LOOP *)

(* 80 :  *)
	LOOP
	IF goto = 80 THEN
		IF TG.curl < 256 THEN
			IF TG.mem[TG.curlist.tailfield].hh.b1 = TG.hyphenchar[TG.mainf] THEN
				IF TG.mem[TG.curq].hh.rh > 0 THEN
					TG.insdisc := TRUE
				END (* IF *)
			END (* IF *);
			IF TG.ligaturepresent THEN
				TG.mainp := newligature(TG.mainf, TG.curl, TG.mem[TG.curq].hh.rh);
				IF TG.lfthit THEN
					TG.mem[TG.mainp].hh.b1 := 2;
					TG.lfthit := FALSE;
				END (* IF *);
				IF TG.rthit THEN
					IF TG.ligstack = 0 THEN
						INC(TG.mem[TG.mainp].hh.b1);
						TG.rthit := FALSE;
					END (* IF *)
				END (* IF *);
				TG.mem[TG.curq].hh.rh := TG.mainp;
				TG.curlist.tailfield := TG.mainp;
				TG.ligaturepresent := FALSE;
			END (* IF *);
			IF TG.insdisc THEN
				TG.insdisc := FALSE;
				IF TG.curlist.modefield > 0 THEN
					TG.mem[TG.curlist.tailfield].hh.rh := newdisc();
					TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
				END (* IF *)
			END (* IF *)
		END (* IF *);
		goto := 90
	END; (* IF *)

(* 90 :  *)
	IF goto = 90 THEN
		LOOP
			IF TG.ligstack = 0 THEN
				goto := 21;	DebugPrintValue("maincontrol:  goto=", 21);	EXIT	(* GOTO 21 *)
			END (* IF *);
			TG.curq := TG.curlist.tailfield;
			TG.curl := TG.mem[TG.ligstack].hh.b1;
			goto := 91;	EXIT
		END (* LOOP *)
	END; (* IF *)

(* 91 :  *)
	IF goto = 91 THEN
		LOOP
			IF ~(TG.ligstack >= TG.himemmin) THEN
				goto := 95;	DebugPrintValue("maincontrol:  goto=", 95);	EXIT	(* GOTO 95 *)
			END (* IF *);
			goto := 92;	EXIT
		END (* LOOP *)
	END; (* IF *)

(* 92 :  *)
	IF goto = 92 THEN
		LOOP
			IF (TG.curchr < TG.fontbc[TG.mainf]) OR (TG.curchr > TG.fontec[TG.mainf]) THEN
				charwarning(TG.mainf, TG.curchr);
				TG.mem[TG.ligstack].hh.rh := TG.avail;
				TG.avail := TG.ligstack;
				goto := 60;	DebugPrintValue("maincontrol:  goto (2)=", 60);	EXIT	(* GOTO 60 *)
			END (* IF *);
			TG.maini := TG.fontinfo[TG.charbase[TG.mainf]+TG.curl].qqqq;
			IF ~(TG.maini.b0 > 0) THEN
				charwarning(TG.mainf, TG.curchr);
				TG.mem[TG.ligstack].hh.rh := TG.avail;
				TG.avail := TG.ligstack;
				goto := 60;	DebugPrintValue("maincontrol:  goto (3)=", 60);	EXIT	(* GOTO 60 *)
			END (* IF *);
			TG.mem[TG.curlist.tailfield].hh.rh := TG.ligstack;
			TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
			goto := 100;	EXIT
		END (* LOOP *)
	END; (* IF *)

(* 100 :  *)
	IF goto = 100 THEN
		LOOP
			getnext;
			IF TG.curcmd = 11 THEN
				goto := 101;	DebugPrintValue("maincontrol:  goto=", 101);	EXIT	(* GOTO 101 *)
			END (* IF *);
			IF TG.curcmd = 12 THEN
				goto := 101;	DebugPrintValue("maincontrol:  goto=", 101);	EXIT	(* GOTO 101 *)
			END (* IF *);
			IF TG.curcmd = 68 THEN
				goto := 101;	DebugPrintValue("maincontrol:  goto=", 101);	EXIT	(* GOTO 101 *)
			END (* IF *);
			xtoken;
			IF TG.curcmd = 11 THEN
				goto := 101;	DebugPrintValue("maincontrol:  goto=", 101);	EXIT	(* GOTO 101 *)
			END (* IF *);
			IF TG.curcmd = 12 THEN
				goto := 101;	DebugPrintValue("maincontrol:  goto=", 101);	EXIT	(* GOTO 101 *)
			END (* IF *);
			IF TG.curcmd = 68 THEN
				goto := 101;	DebugPrintValue("maincontrol:  goto=", 101);	EXIT	(* GOTO 101 *)
			END (* IF *);
			IF TG.curcmd = 16 THEN
				scancharnum;
				TG.curchr := TG.curval;
				goto := 101;	DebugPrintValue("maincontrol:  goto=", 101);	EXIT	(* GOTO 101 *)
			END (* IF *);
			IF TG.curcmd = 65 THEN
				TG.bchar := 256
			END (* IF *);
			TG.curr := TG.bchar;
			TG.ligstack := 0;
			goto := 110;	DebugPrintValue("maincontrol:  goto=", 110);	EXIT	(* GOTO 110 *)
		END (* LOOP *)
	END; (* IF *)

(* 101 :  *)
	IF goto = 101 THEN
		TG.mains := TG.eqtb[12151+TG.curchr-1].hh.rh;
		IF TG.mains = 1000 THEN
			TG.curlist.auxfield.hh.lh := 1000
		ELSE
			IF TG.mains < 1000 THEN
				IF TG.mains > 0 THEN
					TG.curlist.auxfield.hh.lh := TG.mains
				END (* IF *);
			ELSE
				IF TG.curlist.auxfield.hh.lh < 1000 THEN
					TG.curlist.auxfield.hh.lh := 1000
				ELSE
					TG.curlist.auxfield.hh.lh := TG.mains
				END (* IF *)
			END (* IF *)
		END (* IF *);
		TG.ligstack := TG.avail;
		IF TG.ligstack = 0 THEN
			TG.ligstack := getavail()
		ELSE
			TG.avail := TG.mem[TG.ligstack].hh.rh;
			TG.mem[TG.ligstack].hh.rh := 0;
		END (* IF *);
		TG.mem[TG.ligstack].hh.b0 := TG.mainf;
		TG.curr := TG.curchr;
		TG.mem[TG.ligstack].hh.b1 := TG.curr;
		IF TG.curr = TG.falsebchar THEN
			TG.curr := 256
		END (* IF *);
		goto := 110
	END; (* IF *)

(* 110 :  *)
	IF goto = 110 THEN
		LOOP
			IF ((TG.maini.b2) MOD 4) # 1 THEN
				goto := 80;	DebugPrintValue("maincontrol:  goto1=", 80);	EXIT	(* GOTO 80 *)
			END (* IF *);
			TG.maink := TG.ligkernbase[TG.mainf]+TG.maini.b3;
			TG.mainj := TG.fontinfo[TG.maink].qqqq;
			IF TG.mainj.b0 <= 128 THEN
				goto := 112;	DebugPrintValue("maincontrol:  goto=", 112);	EXIT	(* GOTO 112 *)
			END (* IF *);
			TG.maink := TG.ligkernbase[TG.mainf]+256*TG.mainj.b2+TG.mainj.b3+32768-256*(128);
			goto := 111;	EXIT
		END (* LOOP *)
	END; (* IF *)

(* 111 :  *)
	IF goto = 111 THEN
		TG.mainj := TG.fontinfo[TG.maink].qqqq;	goto := 112
	END; (* IF *)

(* 112 :  *)
	IF goto = 112 THEN
	LOOP
	IF TG.mainj.b1 = TG.curr THEN
		IF TG.mainj.b0 <= 128 THEN
			IF TG.mainj.b2 >= 128 THEN
				IF TG.curl < 256 THEN
					IF TG.mem[TG.curlist.tailfield].hh.b1 = TG.hyphenchar[TG.mainf] THEN
						IF TG.mem[TG.curq].hh.rh > 0 THEN
							TG.insdisc := TRUE
						END (* IF *)
					END (* IF *);
					IF TG.ligaturepresent THEN
						TG.mainp := newligature(TG.mainf, TG.curl, TG.mem[TG.curq].hh.rh);
						IF TG.lfthit THEN
							TG.mem[TG.mainp].hh.b1 := 2;
							TG.lfthit := FALSE;
						END (* IF *);
						IF TG.rthit THEN
							IF TG.ligstack = 0 THEN
								INC(TG.mem[TG.mainp].hh.b1);
								TG.rthit := FALSE;
							END (* IF *)
						END (* IF *);
						TG.mem[TG.curq].hh.rh := TG.mainp;
						TG.curlist.tailfield := TG.mainp;
						TG.ligaturepresent := FALSE;
					END (* IF *);
					IF TG.insdisc THEN
						TG.insdisc := FALSE;
						IF TG.curlist.modefield > 0 THEN
							TG.mem[TG.curlist.tailfield].hh.rh := newdisc();
							TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
						END (* IF *);
					END (* IF *);
				END (* IF *);
				TG.mem[TG.curlist.tailfield].hh.rh := newkern(TG.fontinfo[TG.kernbase[TG.mainf]+256*TG.mainj.b2+TG.mainj.b3].int);
				TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
				goto := 90;	DebugPrintValue("maincontrol:  goto=", 90);	EXIT	(* GOTO 90 *)
			END (* IF *);
			IF TG.curl = 256 THEN
				TG.lfthit := TRUE
			ELSE
				IF TG.ligstack = 0 THEN
					TG.rthit := TRUE
				END (* IF *)
			END (* IF *);
			IF TG.interrupt # 0 THEN
				pauseforinstructions
			END (* IF *);
			CASE TG.mainj.b2 OF
				1, 5 : 				TG.curl := TG.mainj.b3;
				TG.maini := TG.fontinfo[TG.charbase[TG.mainf]+TG.curl].qqqq;
				TG.ligaturepresent := TRUE;
				| 				2, 6 : 				TG.curr := TG.mainj.b3;
				IF TG.ligstack = 0 THEN
					TG.ligstack := newligitem(TG.curr);
					TG.bchar := 256;
				ELSE
					IF (TG.ligstack >= TG.himemmin) THEN
						TG.mainp := TG.ligstack;
						TG.ligstack := newligitem(TG.curr);
						TG.mem[TG.ligstack+1].hh.rh := TG.mainp;
					ELSE
						TG.mem[TG.ligstack].hh.b1 := TG.curr
					END (* IF *)
				END (* IF *);
				| 				3 : 				TG.curr := TG.mainj.b3;
				TG.mainp := TG.ligstack;
				TG.ligstack := newligitem(TG.curr);
				TG.mem[TG.ligstack].hh.rh := TG.mainp;
				| 				7, 11 : 				IF TG.curl < 256 THEN
					IF TG.mem[TG.curlist.tailfield].hh.b1 = TG.hyphenchar[TG.mainf] THEN
						IF TG.mem[TG.curq].hh.rh > 0 THEN
							TG.insdisc := TRUE
						END (* IF *)
					END (* IF *);
					IF TG.ligaturepresent THEN
						TG.mainp := newligature(TG.mainf, TG.curl, TG.mem[TG.curq].hh.rh);
						IF TG.lfthit THEN
							TG.mem[TG.mainp].hh.b1 := 2;
							TG.lfthit := FALSE;
						END (* IF *);
						IF FALSE THEN
							IF TG.ligstack = 0 THEN
								INC(TG.mem[TG.mainp].hh.b1);
								TG.rthit := FALSE;
							END (* IF *)
						END (* IF *);
						TG.mem[TG.curq].hh.rh := TG.mainp;
						TG.curlist.tailfield := TG.mainp;
						TG.ligaturepresent := FALSE;
					END (* IF *);
					IF TG.insdisc THEN
						TG.insdisc := FALSE;
						IF TG.curlist.modefield > 0 THEN
							TG.mem[TG.curlist.tailfield].hh.rh := newdisc();
							TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
						END (* IF *);
					END (* IF *);
				END (* IF *);
				TG.curq := TG.curlist.tailfield;
				TG.curl := TG.mainj.b3;
				TG.maini := TG.fontinfo[TG.charbase[TG.mainf]+TG.curl].qqqq;
				TG.ligaturepresent := TRUE;
			ELSE
				TG.curl := TG.mainj.b3;
				TG.ligaturepresent := TRUE;
				IF TG.ligstack = 0 THEN
					goto := 80;	DebugPrintValue("maincontrol:  goto2=", 80);	EXIT	(* GOTO 80 *)
				ELSE
					goto := 91;	DebugPrintValue("maincontrol:  goto=", 91);	EXIT	(* GOTO 91 *)
				END (* IF *);
			END (* CASE *);
			IF TG.mainj.b2 > 4 THEN
				IF TG.mainj.b2 # 7 THEN
					goto := 80;	DebugPrintValue("maincontrol:  goto3=", 80);	EXIT	(* GOTO 80 *)
				END (* IF *)
			END (* IF *);
			IF TG.curl < 256 THEN
				goto := 110;	DebugPrintValue("maincontrol:  goto=", 110);	EXIT	(* GOTO 110 *)
			END (* IF *);
			TG.maink := TG.bcharlabel[TG.mainf];
			goto := 111;	DebugPrintValue("maincontrol:  goto2=", 111);	EXIT	(* GOTO 111 *)
		END (* IF *)
	END (* IF *);
	IF TG.mainj.b0 = 0 THEN
		INC(TG.maink)
	ELSE
		IF TG.mainj.b0 >= 128 THEN
			goto := 80;	DebugPrintValue("maincontrol:  goto4=", 80);	EXIT	(* GOTO 80 *)
		END (* IF *);
		TG.maink := TG.maink+TG.mainj.b0+1;
	END (* IF *);
	goto := 111;	DebugPrintValue("maincontrol:  goto3=", 111);	EXIT	(* GOTO 111 *)
	END (* LOOP *)
	END; (* IF *)

(* 95 :  *)
	IF goto = 95 THEN
		LOOP
			TG.mainp := TG.mem[TG.ligstack+1].hh.rh;
			IF TG.mainp > 0 THEN
				TG.mem[TG.curlist.tailfield].hh.rh := TG.mainp;
				TG.curlist.tailfield := TG.mem[TG.curlist.tailfield].hh.rh;
			END (* IF *);
			TG.tempptr := TG.ligstack;
			DebugPrintValue("maincontrol:  tempptr=", TG.tempptr);
			TG.ligstack := TG.mem[TG.tempptr].hh.rh;
			freenode(TG.tempptr, 2);
			TG.maini := TG.fontinfo[TG.charbase[TG.mainf]+TG.curl].qqqq;
			TG.ligaturepresent := TRUE;
			IF TG.ligstack = 0 THEN
				IF TG.mainp > 0 THEN
					goto := 100;	EXIT;	DebugPrintValue("maincontrol:  goto=", 100);	(* GOTO 100 *)
				ELSE
					TG.curr := TG.bchar
				END (* IF *)
			ELSE
				TG.curr := TG.mem[TG.ligstack].hh.b1
			END (* IF *);
			goto := 110;	EXIT;	DebugPrintValue("maincontrol:  goto=", 110);	(* GOTO 110 *)
		END (* LOOP *)
	END; (* IF *)
	IF (goto = 21) OR (goto = 60) THEN
		EXIT
	END (* IF *)
	END; (* LOOP *)
	EXIT;

(* 120 :  *)
	goto120;	goto := 60;	DebugPrintValue("maincontrol:  goto (120)=", 60);	EXIT	(* GOTO 60 *)
END (* LOOP *)
END (* LOOP *)

(* 10 :  *)
END maincontrol;


PROCEDURE finalcleanup;
(* LABEL : 10 *)
VAR
	c : TG.smallnumber;
BEGIN
	Debug("finalcleanup");
	c := TG.curchr;
	IF TG.jobname = 0 THEN
		openlogfile
	END (* IF *);
	WHILE TG.inputptr > 0 DO
		IF TG.curinput.statefield = 0 THEN
			endtokenlist
		ELSE
			endfilereading
		END (* IF *)
	END (* WHILE *);
	WHILE TG.openparens > 0 DO
		print(1270);
		DEC(TG.openparens);
	END (* WHILE *);
	IF TG.curlevel > 1 THEN
		printnl(40);
		printesc(1271);
		print(1272);
		printint(TG.curlevel-1);
		printchar(41);
	END (* IF *);
	WHILE TG.condptr # 0 DO
		printnl(40);
		printesc(1271);
		print(1273);
		printcmdchr(105, TG.curif);
		IF TG.ifline # 0 THEN
			print(1274);
			printint(TG.ifline);
		END (* IF *);
		print(1275);
		TG.ifline := TG.mem[TG.condptr+1].int;
		TG.curif := TG.mem[TG.condptr].hh.b1;
		TG.tempptr := TG.condptr;
		TG.condptr := TG.mem[TG.condptr].hh.rh;
		freenode(TG.tempptr, 2);
	END (* WHILE *);
	IF TG.history # 0 THEN
		IF ((TG.history = 1) OR (TG.interaction < 3)) THEN
			IF TG.selector = 19 THEN
				TG.selector := 17;
				printnl(1276);
				TG.selector := 19;
			END (* IF *)
		END (* IF *)
	END (* IF *);
	IF c = 1 THEN
		IF TG.INITEX THEN
			FOR c := 0 TO 4 DO
				IF TG.curmark[c] # 0 THEN
					deletetokenref(TG.curmark[c])
				END (* IF *)
			END (* FOR *);
			storefmtfile;
			RETURN	(* GOTO 10 *)
		END; (* IF *)
		printnl(1277);
		RETURN	(* GOTO 10 *)
	END (* IF *);
(* 10 :  *)
END finalcleanup;

PROCEDURE initialize;
VAR
	i : LONGINT;
	k : LONGINT;
	z : TG.hyphpointer;
BEGIN
	Debug("initialize");
	(*TG.xchr[32] := " ";	TG.xchr[33] := "!";	TG.xchr[34] := CHR(34);	(*""";*)
	TG.xchr[35] := "#";	TG.xchr[36] := "$";	TG.xchr[37] := "%";
	TG.xchr[38] := "&";	TG.xchr[39] := "'";	TG.xchr[40] := "(";
	TG.xchr[41] := ")";	TG.xchr[42] := "*";	TG.xchr[43] := "+";
	TG.xchr[44] := ",";	TG.xchr[45] := "-";	TG.xchr[46] := ".";
	TG.xchr[47] := "/";	TG.xchr[48] := "0";	TG.xchr[49] := "1";
	TG.xchr[50] := "2";	TG.xchr[51] := "3";	TG.xchr[52] := "4";
	TG.xchr[53] := "5";	TG.xchr[54] := "6";	TG.xchr[55] := "7";
	TG.xchr[56] := "8";	TG.xchr[57] := "9";	TG.xchr[58] := ":";
	TG.xchr[59] := ";";	TG.xchr[60] := "<";	TG.xchr[61] := "=";
	TG.xchr[62] := ">";	TG.xchr[63] := "?";	TG.xchr[64] := "@";
	TG.xchr[65] := "A";	TG.xchr[66] := "B";	TG.xchr[67] := "C";
	TG.xchr[68] := "D";	TG.xchr[69] := "E";	TG.xchr[70] := "F";
	TG.xchr[71] := "G";	TG.xchr[72] := "H";	TG.xchr[73] := "I";
	TG.xchr[74] := "J";	TG.xchr[75] := "K";	TG.xchr[76] := "L";
	TG.xchr[77] := "M";	TG.xchr[78] := "N";	TG.xchr[79] := "O";
	TG.xchr[80] := "P";	TG.xchr[81] := "Q";	TG.xchr[82] := "R";
	TG.xchr[83] := "S";	TG.xchr[84] := "T";	TG.xchr[85] := "U";
	TG.xchr[86] := "V";	TG.xchr[87] := "W";	TG.xchr[88] := "X";
	TG.xchr[89] := "Y";	TG.xchr[90] := "Z";	TG.xchr[91] := "[";
	TG.xchr[92] := "\";	TG.xchr[93] := "]";	TG.xchr[94] := "^";
	TG.xchr[95] := "_";	TG.xchr[96] := "`";	TG.xchr[97] := "a";
	TG.xchr[98] := "b";	TG.xchr[99] := "c";	TG.xchr[100] := "d";
	TG.xchr[101] := "e";	TG.xchr[102] := "f";	TG.xchr[103] := "g";
	TG.xchr[104] := "h";	TG.xchr[105] := "i";	TG.xchr[106] := "j";
	TG.xchr[107] := "k";	TG.xchr[108] := "l";	TG.xchr[109] := "m";
	TG.xchr[110] := "n";	TG.xchr[111] := "o";	TG.xchr[112] := "p";
	TG.xchr[113] := "q";	TG.xchr[114] := "r";	TG.xchr[115] := "s";
	TG.xchr[116] := "t";	TG.xchr[117] := "u";	TG.xchr[118] := "v";
	TG.xchr[119] := "w";	TG.xchr[120] := "x";	TG.xchr[121] := "y";
	TG.xchr[122] := "z";	TG.xchr[123] := "{";	TG.xchr[124] := "|";
	TG.xchr[125] := "}";	TG.xchr[126] := "~";
	FOR i := 0 TO 31 DO
		TG.xchr[i] := CHR(i);	(*chr(i)*)
	END (* FOR *);
	FOR i := 127 TO 255 DO
		TG.xchr[i] := CHR(i);	(*chr(i)*)
	END (* FOR *);
	FOR i := 0 TO 255 DO
		TG.xord[i] := 127	(*xord[ORD(chr(i))] := 127*)
	END (* FOR *);
	FOR i := 128 TO 255 DO
		TG.xord[ORD(TG.xchr[i])] := i
	END (* FOR *);
	FOR i := 0 TO 126 DO
		TG.xord[ORD(TG.xchr[i])] := i
	END (* FOR *);
*)
	TG.interaction := 3;
	TG.deletionsallowed := TRUE;
	TG.setboxallowed := TRUE;
	TG.errorcount := 0;
	TG.helpptr := 0;
	TG.useerrhelp := FALSE;
	TG.interrupt := 0;
	TG.OKtointerrupt := TRUE;
	TG.nestptr := 0;
	TG.maxneststack := 0;
	TG.curlist.modefield := 1;
	TG.curlist.headfield := TG.memtop-1;
	TG.curlist.tailfield := TG.memtop-1;
	TG.curlist.auxfield.int := -65536000;
	TG.curlist.mlfield := 0;
	TG.curlist.pgfield := 0;
	TG.shownmode := 0;
	TG.pagecontents := 0;
	TG.pagetail := TG.memtop-2;
	TG.mem[TG.memtop-2].hh.rh := 0;
	TG.lastglue := 262143;
	TG.lastpenalty := 0;
	TG.lastkern := 0;
	TG.pagesofar[7] := 0;
	TG.pagemaxdepth := 0;
	FOR k := 12663 TO 13506 DO
		TG.xeqlevel[k-12663] := 1
	END (* FOR *);
	TG.nonewcontrolsequence := TRUE;
	TG.hash[514-514].lh := 0;
	TG.hash[514-514].rh := 0;
	FOR k := 515 TO 10280 DO
		TG.hash[k-514] := TG.hash[514-514]
	END (* FOR *);
	TG.saveptr := 0;
	TG.curlevel := 1;
	TG.curgroup := 0;
	TG.curboundary := 0;
	TG.maxsavestack := 0;
	TG.magset := 0;
	TG.curmark[0] := 0;
	TG.curmark[1] := 0;
	TG.curmark[2] := 0;
	TG.curmark[3] := 0;
	TG.curmark[4] := 0;
	TG.curval := 0;
	TG.curvallevel := 0;
	TG.radix := 0;
	TG.curorder := 0;
	FOR k := 0 TO 16 DO
		TG.readopen[k] := 2
	END (* FOR *);
	TG.condptr := 0;
	TG.iflimit := 0;
	TG.curif := 0;
	TG.ifline := 0;
	(* initialize format filenames *)
	TG.TEXformatdefault := "plain.fmt";	TG.LaTeXformatdefault := "lplain.fmt";

	FOR k := 0 TO TG.fontmax DO
		TG.fontused[k] := FALSE
	END (* FOR *);
	TG.nullcharacter.b0 := 0;
	TG.nullcharacter.b1 := 0;
	TG.nullcharacter.b2 := 0;
	TG.nullcharacter.b3 := 0;
	TG.totalpages := 0;
	TG.maxv := 0;
	TG.maxh := 0;
	TG.maxpush := 0;
	TG.lastbop := -1;
	TG.doingleaders := FALSE;
	TG.deadcycles := 0;
	TG.curs := -1;
	TG.halfbuf := TG.dvibufsize DIV 2;
	TG.dvilimit := TG.dvibufsize;
	TG.dviptr := 0;
	TG.dvioffset := 0;
	TG.dvigone := 0;
	TG.downptr := 0;
	TG.rightptr := 0;
	TG.adjusttail := 0;
	TG.lastbadness := 0;
	TG.packbeginline := 0;
	TG.emptyfield.rh := 0;
	TG.emptyfield.lh := 0;
	TG.nulldelimiter.b0 := 0;
	TG.nulldelimiter.b1 := 0;
	TG.nulldelimiter.b2 := 0;
	TG.nulldelimiter.b3 := 0;
	TG.alignptr := 0;
	TG.curalign := 0;
	TG.curspan := 0;
	TG.curloop := 0;
	TG.curhead := 0;
	TG.curtail := 0;
	FOR z := 0 TO 607 DO
		TG.hyphword[z] := 0;
		TG.hyphlist[z] := 0;
	END (* FOR *);
	TG.hyphcount := 0;
	TG.outputactive := FALSE;
	TG.insertpenalties := 0;
	TG.ligaturepresent := FALSE;
	TG.cancelboundary := FALSE;
	TG.lfthit := FALSE;
	TG.rthit := FALSE;
	TG.insdisc := FALSE;
	TG.aftertoken := 0;
	TG.longhelpseen := FALSE;
	TG.formatident := 0;
	FOR k := 0 TO 17 DO
		TG.writeopen[k] := FALSE
	END (* FOR *);
	TG.editnamestart := 0;
	IF TG.INITEX THEN
	FOR k := 1 TO 19 DO
		TG.mem[k].int := 0
	END (* FOR *);
	k := 0;
	WHILE k <= 19 DO
		TG.mem[k].hh.rh := 1;
		TG.mem[k].hh.b0 := 0;
		TG.mem[k].hh.b1 := 0;
		k := k+4;
	END (* WHILE *);
	TG.mem[6].int := 65536;
	TG.mem[4].hh.b0 := 1;
	TG.mem[10].int := 65536;
	TG.mem[8].hh.b0 := 2;
	TG.mem[14].int := 65536;
	TG.mem[12].hh.b0 := 1;
	TG.mem[15].int := 65536;
	TG.mem[12].hh.b1 := 1;
	TG.mem[18].int := -65536;
	TG.mem[16].hh.b0 := 1;
	TG.rover := 20;
	TG.mem[TG.rover].hh.rh := 262143;
	TG.mem[TG.rover].hh.lh := 1000;
	TG.mem[TG.rover+1].hh.lh := TG.rover;
	TG.mem[TG.rover+1].hh.rh := TG.rover;
	TG.lomemmax := TG.rover+1000;
	TG.mem[TG.lomemmax].hh.rh := 0;
	TG.mem[TG.lomemmax].hh.lh := 0;
	FOR k := TG.memtop-13 TO TG.memtop DO
		TG.mem[k] := TG.mem[TG.lomemmax]
	END (* FOR *);
	TG.mem[TG.memtop-10].hh.lh := 14114;
	TG.mem[TG.memtop-9].hh.rh := 256;
	TG.mem[TG.memtop-9].hh.lh := 0;
	TG.mem[TG.memtop-7].hh.b0 := 1;
	TG.mem[TG.memtop-6].hh.lh := 262143;
	TG.mem[TG.memtop-7].hh.b1 := 0;
	TG.mem[TG.memtop].hh.b1 := 255;
	TG.mem[TG.memtop].hh.b0 := 1;
	TG.mem[TG.memtop].hh.rh := TG.memtop;
	TG.mem[TG.memtop-2].hh.b0 := 10;
	TG.mem[TG.memtop-2].hh.b1 := 0;
	TG.avail := 0;
	TG.memend := TG.memtop;
	TG.himemmin := TG.memtop-13;
	TG.varused := 20;
	TG.dynused := 14;
	TG.eqtb[10281-1].hh.b0 := 101;
	TG.eqtb[10281-1].hh.rh := 0;
	TG.eqtb[10281-1].hh.b1 := 0;
	FOR k := 1 TO 10280 DO
		TG.eqtb[k-1] := TG.eqtb[10281-1]
	END (* FOR *);
	TG.eqtb[10282-1].hh.rh := 0;
	TG.eqtb[10282-1].hh.b1 := 1;
	TG.eqtb[10282-1].hh.b0 := 117;
	FOR k := 10283 TO 10811 DO
		TG.eqtb[k-1] := TG.eqtb[10282-1]
	END (* FOR *);
	TG.mem[0].hh.rh := TG.mem[0].hh.rh+530;
	TG.eqtb[10812-1].hh.rh := 0;
	TG.eqtb[10812-1].hh.b0 := 118;
	TG.eqtb[10812-1].hh.b1 := 1;
	FOR k := 10813 TO 11077 DO
		TG.eqtb[k-1] := TG.eqtb[10281-1]
	END (* FOR *);
	TG.eqtb[11078-1].hh.rh := 0;
	TG.eqtb[11078-1].hh.b0 := 119;
	TG.eqtb[11078-1].hh.b1 := 1;
	FOR k := 11079 TO 11333 DO
		TG.eqtb[k-1] := TG.eqtb[11078-1]
	END (* FOR *);
	TG.eqtb[11334-1].hh.rh := 0;
	TG.eqtb[11334-1].hh.b0 := 120;
	TG.eqtb[11334-1].hh.b1 := 1;
	FOR k := 11335 TO 11382 DO
		TG.eqtb[k-1] := TG.eqtb[11334-1]
	END (* FOR *);
	TG.eqtb[11383-1].hh.rh := 0;
	TG.eqtb[11383-1].hh.b0 := 120;
	TG.eqtb[11383-1].hh.b1 := 1;
	FOR k := 11384 TO 12662 DO
		TG.eqtb[k-1] := TG.eqtb[11383-1]
	END (* FOR *);
	FOR k := 0 TO 255 DO
		TG.eqtb[11383+k-1].hh.rh := 12;
		TG.eqtb[12407+k-1].hh.rh := k;
		TG.eqtb[12151+k-1].hh.rh := 1000;
	END (* FOR *);
	TG.eqtb[11396-1].hh.rh := 5;
	TG.eqtb[11415-1].hh.rh := 10;
	TG.eqtb[11475-1].hh.rh := 0;
	TG.eqtb[11420-1].hh.rh := 14;
	TG.eqtb[11510-1].hh.rh := 15;
	TG.eqtb[11383-1].hh.rh := 9;
	FOR k := 48 TO 57 DO
		TG.eqtb[12407+k-1].hh.rh := k+28672
	END (* FOR *);
	FOR k := 65 TO 90 DO
		TG.eqtb[11383+k-1].hh.rh := 11;
		TG.eqtb[11383+k+32-1].hh.rh := 11;
		TG.eqtb[12407+k-1].hh.rh := k+28928;
		TG.eqtb[12407+k+32-1].hh.rh := k+28960;
		TG.eqtb[11639+k-1].hh.rh := k+32;
		TG.eqtb[11639+k+32-1].hh.rh := k+32;
		TG.eqtb[11895+k-1].hh.rh := k;
		TG.eqtb[11895+k+32-1].hh.rh := k;
		TG.eqtb[12151+k-1].hh.rh := 999;
	END (* FOR *);
	FOR k := 12663 TO 12973 DO
		TG.eqtb[k-1].int := 0
	END (* FOR *);
	TG.eqtb[12680-1].int := 1000;
	TG.eqtb[12664-1].int := 10000;
	TG.eqtb[12704-1].int := 1;
	TG.eqtb[12703-1].int := 25;
	TG.eqtb[12708-1].int := 92;
	TG.eqtb[12711-1].int := 13;
	FOR k := 0 TO 255 DO
		TG.eqtb[12974+k-1].int := -1
	END (* FOR *);
	TG.eqtb[13020-1].int := 0;
	FOR k := 13230 TO 13506 DO
		TG.eqtb[k-1].int := 0
	END (* FOR *);
	TG.hashused := 10014;
	TG.cscount := 0;
	TG.eqtb[10023-1].hh.b0 := 116;
	TG.hash[10023-514].rh := 499;
	TG.fontptr := 0;
	TG.fmemptr := 7;
	TG.fontname[0] := 795;
	TG.fontarea[0] := 335;
	TG.hyphenchar[0] := 45;
	TG.skewchar[0] := -1;
	TG.bcharlabel[0] := 0;
	TG.fontbchar[0] := 256;
	TG.fontfalsebchar[0] := 256;
	TG.fontbc[0] := 1;
	TG.fontec[0] := 0;
	TG.fontsize[0] := 0;
	TG.fontdsize[0] := 0;
	TG.charbase[0] := 0;
	TG.widthbase[0] := 0;
	TG.heightbase[0] := 0;
	TG.depthbase[0] := 0;
	TG.italicbase[0] := 0;
	TG.ligkernbase[0] := 0;
	TG.kernbase[0] := 0;
	TG.extenbase[0] := 0;
	TG.fontglue[0] := 0;
	TG.fontparams[0] := 7;
	TG.parambase[0] := -1;
	FOR k := 0 TO 6 DO
		TG.fontinfo[k].int := 0
	END (* FOR *);
	FOR k := -TG.trieopsize TO TG.trieopsize DO
		TG.trieophash[k+751] := 0
	END (* FOR *);
	FOR k := 0 TO 255 DO
		TG.trieused[k] := TG.mintrieop
	END (* FOR *);
	TG.maxopused := TG.mintrieop;
	TG.trieopptr := 0;
	TG.trienotready := TRUE;
	TG.triel[0] := 0;
	TG.triec[0] := 0;
	TG.trieptr := 0;
	TG.hash[10014-514].rh := 1184;
	TG.formatident := 1251;
	TG.hash[10022-514].rh := 1290;
	TG.eqtb[10022-1].hh.b1 := 1;
	TG.eqtb[10022-1].hh.b0 := 113;
	TG.eqtb[10022-1].hh.rh := 0
	END; (* IF *)
END initialize;

PROCEDURE primitive(s : TG.strnumber; c : TG.quarterword; o : TG.halfword);
VAR
	k : TG.poolpointer;
	j : TG.smallnumber;
	l : TG.smallnumber;
BEGIN
	CheckINITEX("primitive");
	IF s < 256 THEN
		TG.curval := s+257
	ELSE
		k := TG.strstart[s];
		l := TG.strstart[s+1]-k;
		FOR j := 0 TO l-1 DO
			TG.buffer[j] := TG.strpool[k+j]
		END (* FOR *);
		TG.curval := idlookup(0, l);
		DEC(TG.strptr);
		TG.poolptr := TG.strstart[TG.strptr];
		TG.hash[TG.curval-514].rh := s;
	END (* IF *);
	TG.eqtb[TG.curval-1].hh.b1 := 1;
	TG.eqtb[TG.curval-1].hh.b0 := c;
	TG.eqtb[TG.curval-1].hh.rh := o;
END primitive;

PROCEDURE initprim;
BEGIN
	CheckINITEX("initprim");
	TG.nonewcontrolsequence := FALSE;
	primitive(373, 75, 10282);	primitive(374, 75, 10283);	primitive(375, 75, 10284);
	primitive(376, 75, 10285);	primitive(377, 75, 10286);	primitive(378, 75, 10287);
	primitive(379, 75, 10288);	primitive(380, 75, 10289);	primitive(381, 75, 10290);
	primitive(382, 75, 10291);	primitive(383, 75, 10292);	primitive(384, 75, 10293);
	primitive(385, 75, 10294);	primitive(386, 75, 10295);	primitive(387, 75, 10296);
	primitive(388, 76, 10297);	primitive(389, 76, 10298);	primitive(390, 76, 10299);
	primitive(395, 72, 10813);	primitive(396, 72, 10814);	primitive(397, 72, 10815);
	primitive(398, 72, 10816);	primitive(399, 72, 10817);	primitive(400, 72, 10818);
	primitive(401, 72, 10819);	primitive(402, 72, 10820);	primitive(403, 72, 10821);
	primitive(417, 73, 12663);	primitive(418, 73, 12664);	primitive(419, 73, 12665);
	primitive(420, 73, 12666);	primitive(421, 73, 12667);	primitive(422, 73, 12668);
	primitive(423, 73, 12669);	primitive(424, 73, 12670);	primitive(425, 73, 12671);
	primitive(426, 73, 12672);	primitive(427, 73, 12673);	primitive(428, 73, 12674);
	primitive(429, 73, 12675);	primitive(430, 73, 12676);	primitive(431, 73, 12677);
	primitive(432, 73, 12678);	primitive(433, 73, 12679);	primitive(434, 73, 12680);
	primitive(435, 73, 12681);	primitive(436, 73, 12682);	primitive(437, 73, 12683);
	primitive(438, 73, 12684);	primitive(439, 73, 12685);	primitive(440, 73, 12686);
	primitive(441, 73, 12687);	primitive(442, 73, 12688);	primitive(443, 73, 12689);
	primitive(444, 73, 12690);	primitive(445, 73, 12691);	primitive(446, 73, 12692);
	primitive(447, 73, 12693);	primitive(448, 73, 12694);	primitive(449, 73, 12695);
	primitive(450, 73, 12696);	primitive(451, 73, 12697);	primitive(452, 73, 12698);
	primitive(453, 73, 12699);	primitive(454, 73, 12700);	primitive(455, 73, 12701);
	primitive(456, 73, 12702);	primitive(457, 73, 12703);	primitive(458, 73, 12704);
	primitive(459, 73, 12705);	primitive(460, 73, 12706);	primitive(461, 73, 12707);
	primitive(462, 73, 12708);	primitive(463, 73, 12709);	primitive(464, 73, 12710);
	primitive(465, 73, 12711);	primitive(466, 73, 12712);	primitive(467, 73, 12713);
	primitive(468, 73, 12714);	primitive(469, 73, 12715);	primitive(470, 73, 12716);
	primitive(471, 73, 12717);	primitive(475, 74, 13230);	primitive(476, 74, 13231);
	primitive(477, 74, 13232);	primitive(478, 74, 13233);	primitive(479, 74, 13234);
	primitive(480, 74, 13235);	primitive(481, 74, 13236);	primitive(482, 74, 13237);
	primitive(483, 74, 13238);	primitive(484, 74, 13239);	primitive(485, 74, 13240);
	primitive(486, 74, 13241);	primitive(487, 74, 13242);	primitive(488, 74, 13243);
	primitive(489, 74, 13244);	primitive(490, 74, 13245);	primitive(491, 74, 13246);
	primitive(492, 74, 13247);	primitive(493, 74, 13248);	primitive(494, 74, 13249);
	primitive(495, 74, 13250);	primitive(32, 64, 0);	primitive(47, 44, 0);
	primitive(505, 45, 0);	primitive(506, 90, 0);	primitive(507, 40, 0);
	primitive(508, 41, 0);	primitive(509, 61, 0);	primitive(510, 16, 0);
	primitive(501, 107, 0);	primitive(511, 15, 0);	primitive(512, 92, 0);
	primitive(502, 67, 0);	primitive(513, 62, 0);
	TG.hash[10016-514].rh := 513;
	TG.eqtb[10016-1] := TG.eqtb[TG.curval-1];
	primitive(514, 102, 0);	primitive(515, 88, 0);	primitive(516, 77, 0);
	primitive(517, 32, 0);	primitive(518, 36, 0);	primitive(519, 39, 0);
	primitive(327, 37, 0);	primitive(348, 18, 0);	primitive(520, 46, 0);
	primitive(521, 17, 0);	primitive(522, 54, 0);	primitive(523, 91, 0);
	primitive(524, 34, 0);	primitive(525, 65, 0);	primitive(526, 103, 0);
	primitive(332, 55, 0);	primitive(527, 63, 0);	primitive(405, 84, 0);
	primitive(528, 42, 0);	primitive(529, 80, 0);	primitive(530, 66, 0);
	primitive(531, 96, 0);	primitive(532, 0, 256);
	TG.hash[10021-514].rh := 532;
	TG.eqtb[10021-1] := TG.eqtb[TG.curval-1];
	primitive(533, 98, 0);	primitive(534, 109, 0);	primitive(404, 71, 0);
	primitive(349, 38, 0);	primitive(535, 33, 0);	primitive(536, 56, 0);
	primitive(537, 35, 0);	primitive(594, 13, 256);
	TG.parloc := TG.curval;
	TG.partoken := 4095+TG.parloc;
	primitive(626, 104, 0);	primitive(627, 104, 1);	primitive(628, 110, 0);
	primitive(629, 110, 1);	primitive(630, 110, 2);	primitive(631, 110, 3);
	primitive(632, 110, 4);	primitive(473, 89, 0);	primitive(497, 89, 1);
	primitive(392, 89, 2);	primitive(393, 89, 3);	primitive(665, 79, 102);
	primitive(666, 79, 1);	primitive(667, 82, 0);	primitive(668, 82, 1);
	primitive(669, 83, 1);	primitive(670, 83, 3);	primitive(671, 83, 2);
	primitive(672, 70, 0);	primitive(673, 70, 1);	primitive(674, 70, 2);
	primitive(675, 70, 3);	primitive(676, 70, 4);	primitive(732, 108, 0);
	primitive(733, 108, 1);	primitive(734, 108, 2);	primitive(735, 108, 3);
	primitive(736, 108, 4);	primitive(737, 108, 5);	primitive(753, 105, 0);
	primitive(754, 105, 1);	primitive(755, 105, 2);	primitive(756, 105, 3);
	primitive(757, 105, 4);	primitive(758, 105, 5);	primitive(759, 105, 6);
	primitive(760, 105, 7);	primitive(761, 105, 8);	primitive(762, 105, 9);
	primitive(763, 105, 10);	primitive(764, 105, 11);	primitive(765, 105, 12);
	primitive(766, 105, 13);	primitive(767, 105, 14);	primitive(768, 105, 15);
	primitive(769, 105, 16);	primitive(770, 106, 2);
	TG.hash[10018-514].rh := 770;
	TG.eqtb[10018-1] := TG.eqtb[TG.curval-1];
	primitive(771, 106, 4);	primitive(772, 106, 3);	primitive(795, 87, 0);
	TG.hash[10024-514].rh := 795;
	TG.eqtb[10024-1] := TG.eqtb[TG.curval-1];
	primitive(892, 4, 256);	primitive(893, 5, 257);
	TG.hash[10015-514].rh := 893;
	TG.eqtb[10015-1] := TG.eqtb[TG.curval-1];
	primitive(894, 5, 258);
	TG.hash[10019-514].rh := 895;
	TG.hash[10020-514].rh := 895;
	TG.eqtb[10020-1].hh.b0 := 9;
	TG.eqtb[10020-1].hh.rh := TG.memtop-11;
	TG.eqtb[10020-1].hh.b1 := 1;
	TG.eqtb[10019-1] := TG.eqtb[10020-1];
	TG.eqtb[10019-1].hh.b0 := 115;
	primitive(964, 81, 0);	primitive(965, 81, 1);	primitive(966, 81, 2);
	primitive(967, 81, 3);	primitive(968, 81, 4);	primitive(969, 81, 5);
	primitive(970, 81, 6);	primitive(971, 81, 7);	primitive(1019, 14, 0);
	primitive(1020, 14, 1);	primitive(1021, 26, 4);	primitive(1022, 26, 0);
	primitive(1023, 26, 1);	primitive(1024, 26, 2);	primitive(1025, 26, 3);
	primitive(1026, 27, 4);	primitive(1027, 27, 0);	primitive(1028, 27, 1);
	primitive(1029, 27, 2);	primitive(1030, 27, 3);	primitive(333, 28, 5);
	primitive(337, 29, 1);	primitive(339, 30, 99);	primitive(1048, 21, 1);
	primitive(1049, 21, 0);	primitive(1050, 22, 1);	primitive(1051, 22, 0);
	primitive(406, 20, 0);	primitive(1052, 20, 1);	primitive(1053, 20, 2);
	primitive(959, 20, 3);	primitive(1054, 20, 4);	primitive(961, 20, 5);
	primitive(1055, 20, 106);	primitive(1056, 31, 99);	primitive(1057, 31, 100);
	primitive(1058, 31, 101);	primitive(1059, 31, 102);	primitive(1074, 43, 1);
	primitive(1075, 43, 0);	primitive(1084, 25, 12);	primitive(1085, 25, 11);
	primitive(1086, 25, 10);	primitive(1087, 23, 0);	primitive(1088, 23, 1);
	primitive(1089, 24, 0);	primitive(1090, 24, 1);	primitive(45, 47, 1);
	primitive(346, 47, 0);	primitive(1121, 48, 0);	primitive(1122, 48, 1);
	primitive(860, 50, 16);	primitive(861, 50, 17);	primitive(862, 50, 18);
	primitive(863, 50, 19);	primitive(864, 50, 20);	primitive(865, 50, 21);
	primitive(866, 50, 22);	primitive(867, 50, 23);	primitive(869, 50, 26);
	primitive(868, 50, 27);	primitive(1123, 51, 0);	primitive(872, 51, 1);
	primitive(873, 51, 2);	primitive(855, 53, 0);	primitive(856, 53, 2);
	primitive(857, 53, 4);	primitive(858, 53, 6);	primitive(1141, 52, 0);
	primitive(1142, 52, 1);	primitive(1143, 52, 2);	primitive(1144, 52, 3);
	primitive(1145, 52, 4);	primitive(1146, 52, 5);	primitive(870, 49, 30);
	primitive(871, 49, 31);
	TG.hash[10017-514].rh := 871;
	TG.eqtb[10017-1] := TG.eqtb[TG.curval-1];
	primitive(1165, 93, 1);	primitive(1166, 93, 2);	primitive(1167, 93, 4);
	primitive(1168, 97, 0);	primitive(1169, 97, 1);	primitive(1170, 97, 2);
	primitive(1171, 97, 3);	primitive(1185, 94, 0);	primitive(1186, 94, 1);
	primitive(1187, 95, 0);	primitive(1188, 95, 1);	primitive(1189, 95, 2);
	primitive(1190, 95, 3);	primitive(1191, 95, 4);	primitive(1192, 95, 5);
	primitive(1193, 95, 6);	primitive(412, 85, 11383);	primitive(416, 85, 12407);
	primitive(413, 85, 11639);	primitive(414, 85, 11895);	primitive(415, 85, 12151);
	primitive(474, 85, 12974);	primitive(409, 86, 11335);	primitive(410, 86, 11351);
	primitive(411, 86, 11367);	primitive(935, 99, 0);	primitive(947, 99, 1);
	primitive(1211, 78, 0);	primitive(1212, 78, 1);	primitive(272, 100, 0);
	primitive(273, 100, 1);	primitive(274, 100, 2);	primitive(1221, 100, 3);
	primitive(1222, 60, 1);	primitive(1223, 60, 0);	primitive(1224, 58, 0);
	primitive(1225, 58, 1);	primitive(1231, 57, 11639);	primitive(1232, 57, 11895);
	primitive(1233, 19, 0);	primitive(1234, 19, 1);	primitive(1235, 19, 2);
	primitive(1236, 19, 3);	primitive(1279, 59, 0);	primitive(591, 59, 1);
	TG.writeloc := TG.curval;
	primitive(1280, 59, 2);	primitive(1281, 59, 3);	primitive(1282, 59, 4);
	primitive(1283, 59, 5);
	TG.nonewcontrolsequence := TRUE;
END initprim;

(* polpo: TeX and LaTeX each choose their format: after LaTeX, TeX loaded lplain.fmt too *)
PROCEDURE Run;
VAR goto : INTEGER;
BEGIN
	TG.InitGlob;
LOOP
	LOOP
	TG.history := 3;
	(*setpaths(TEXFORMATPATHBIT+TEXINPUTPATHBIT+TEXPOOLPATHBIT+TFMFILEPATHBIT);*)
	IF TG.readyalready = 314159 THEN
		goto := 1;	EXIT	(* GOTO 1 *)
	END (* IF *);
	TG.bad := 0;
	IF (TG.halferrorline < 30) OR (TG.halferrorline > TG.errorline-15) THEN
		TG.bad := 1
	END (* IF *);
	IF TG.maxprintline < 60 THEN
		TG.bad := 2
	END (* IF *);
	IF TG.dvibufsize MOD 8 # 0 THEN
		TG.bad := 3
	END (* IF *);
	IF 1100 > TG.memtop THEN
		TG.bad := 4
	END (* IF *);
	IF 7919 > 9500 THEN
		TG.bad := 5
	END (* IF *);
	IF TG.maxinopen >= 128 THEN
		TG.bad := 6
	END (* IF *);
	IF TG.memtop < 267 THEN
		TG.bad := 7
	END (* IF *);
	IF TG.INITEX THEN
		IF (TG.memmin # 0) OR (TG.memmax # TG.memtop) THEN
			TG.bad := 10
		END (* IF *)
	END (* IF *);
	IF (TG.memmin > 0) OR (TG.memmax < TG.memtop) THEN
		TG.bad := 10
	END (* IF *);
	IF (0 > 0) OR (255 < 127) THEN
		TG.bad := 11
	END (* IF *);
	IF (0 > 0) OR (262143 < 32767) THEN
		TG.bad := 12
	END (* IF *);
	IF (0 < 0) OR (255 > 262143) THEN
		TG.bad := 13
	END (* IF *);
	IF (TG.memmin < 0) OR (TG.memmax >= 262143) OR (-0-TG.memmin > 262144) THEN
		TG.bad := 14
	END (* IF *);
	IF (0 < 0) OR (TG.fontmax > 255) THEN
		TG.bad := 15
	END (* IF *);
	IF TG.fontmax > 256 THEN
		TG.bad := 16
	END (* IF *);
	IF (TG.savesize > 262143) OR (TG.maxstrings > 262143) THEN
		TG.bad := 17
	END (* IF *);
	IF TG.bufsize > 262143 THEN
		TG.bad := 18
	END (* IF *);
	IF 255 < 255 THEN
		TG.bad := 19
	END (* IF *);
	IF 14376 > 262143 THEN
		TG.bad := 21
	END (* IF *);
	IF TG.formatdefaultlength > TG.PATHMAX THEN
		TG.bad := 31
	END (* IF *);
	IF 2*262143 < TG.memtop-TG.memmin THEN
		TG.bad := 41
	END (* IF *);
	IF TG.bad > 0 THEN
		termwritestring("Ouch---my internal constants have been clobbered! ---case "(*, bad : 1*));
		termwriteint(TG.bad);
		goto := 9999;	EXIT	(* GOTO 9999 *)
	END (* IF *);
	initialize;
	IF TG.INITEX THEN
		IF ~getstringsstarted() THEN
			goto := 9999;	EXIT	(* GOTO 9999 *)
		END (* IF *);
		initprim;
		TG.initstrptr := TG.strptr;
		TG.initpoolptr := TG.poolptr;
		dateandtime(TG.eqtb[12683-1].int, TG.eqtb[12684-1].int, TG.eqtb[12685-1].int, TG.eqtb[12686-1].int);
	END; (* IF *)
	TG.readyalready := 314159;
	goto := 1;	EXIT
	END; (* LOOP *)
	IF goto = 9999 THEN
		EXIT
	END; (* IF *)

(* 1 :  *)
	TG.selector := 17;
	TG.tally := 0;
	TG.termoffset := 0;
	TG.fileoffset := 0;
	termwritestring(TG.VersionString);
	IF TG.formatident > 0 THEN
		slowprint(TG.formatident)
	END (* IF *);
	println;
	TG.jobname := 0;
	TG.nameinprogress := FALSE;
	TG.logopened := FALSE;
	TG.outputfilename := 0;
	TG.inputptr := 0;
	TG.maxinstack := 0;
	TG.inopen := 0;
	TG.openparens := 0;
	TG.maxbufstack := 0;
	TG.paramptr := 0;
	TG.maxparamstack := 0;
	TG.first := TG.bufsize;
	REPEAT
		TG.buffer[TG.first] := 0;
		DEC(TG.first);
	UNTIL TG.first = 0;
	TG.scannerstatus := 0;
	TG.warningindex := 0;
	TG.first := 1;
	TG.curinput.statefield := 33;
	TG.curinput.startfield := 1;
	TG.curinput.indexfield := 0;
	TG.line := 0;
	TG.curinput.namefield := 0;
	TG.forceeof := FALSE;
	TG.alignstate := 1000000;
	IF ~initterminal() THEN
		EXIT	(* GOTO 9999 *)
	END (* IF *);
	TG.curinput.limitfield := TG.last;
	TG.first := TG.last+1;
	IF (TG.formatident = 0) OR (TG.buffer[TG.curinput.locfield] = 38) THEN
		IF TG.formatident # 0 THEN
			initialize
		END (* IF *);
		IF ~openfmtfile() THEN
			EXIT	(* GOTO 9999 *)
		END (* IF *);
		IF ~loadfmtfile() THEN
			wclose(TG.fmtfile);
			EXIT	(* GOTO 9999 *)
		END (* IF *);
		wclose(TG.fmtfile);
		WHILE (TG.curinput.locfield < TG.curinput.limitfield) & (TG.buffer[TG.curinput.locfield] = 32) DO
			INC(TG.curinput.locfield)
		END (* WHILE *);
	END (* IF *);
	IF Out.Terminal() THEN  (* polpo: \errorstopmode with a terminal, \nonstopmode without (the formats keep the mode
		they were made in) *)
		TG.interaction := 3
	ELSE
		TG.interaction := 1
	END;
	IF (TG.eqtb[12711-1].int < 0) OR (TG.eqtb[12711-1].int > 255) THEN
		DEC(TG.curinput.limitfield)
	ELSE
		TG.buffer[TG.curinput.limitfield] := TG.eqtb[12711-1].int
	END (* IF *);
	dateandtime(TG.eqtb[12683-1].int, TG.eqtb[12684-1].int, TG.eqtb[12685-1].int, TG.eqtb[12686-1].int);
	TG.magicoffset := TG.strstart[886]-9*16;
	IF TG.interaction = 0 THEN
		TG.selector := 16
	ELSE
		TG.selector := 17
	END (* IF *);
	IF (TG.curinput.locfield < TG.curinput.limitfield) & (TG.eqtb[11383+TG.buffer[TG.curinput.locfield]-1].hh.rh # 0) THEN
		startinput
	END (* IF *);
	TG.history := 0;
	maincontrol;
	finalcleanup;
	closefilesandterminate;
	EXIT
	END; (* LOOP *)

(* 9999 :  *)
	TG.readyalready := 0;
	TG.Cleanup  (* polpo: after errors too without a trap: TeX has told what happened, and in the log *)
END Run;

PROCEDURE TeX*;
BEGIN
	TG.LaTeX := FALSE;	Run
END TeX;

PROCEDURE LaTeX*;
BEGIN (* LaTeX *)
	TG.LaTeX := TRUE;	Run
END LaTeX;

PROCEDURE TeXDebugOn*;
BEGIN (* TeXDebugOn *)
	TG.DEBUG := TRUE
END TeXDebugOn;

PROCEDURE TeXDebugOff*;
BEGIN (* TeXDebugOff *)
	TG.DEBUG := FALSE
END TeXDebugOff;

(* polpo: what the commands do *)
PROCEDURE Help*;
BEGIN
	Out.String("TeX.TeX file      typesets file.tex with plain TeX (plain.fmt) into file.dvi, the log into file.log");	Out.Ln;
	Out.String("TeX.LaTeX file    the same with LaTeX 2e (lplain.fmt)");	Out.Ln;
	Out.String("TeX looks for its files in the current directory, on the search path of polpo and in share/tex/,");	Out.Ln;
	Out.String("and writes into the current directory. On a terminal it asks after an error (Enter goes on, X stops,");	Out.Ln;
	Out.String("H explains), elsewhere it goes on as in \nonstopmode. tools/TeX.Tool has examples.");	Out.Ln
END Help;



BEGIN (* TeX *)
(* initialization *)
	TG.INITEX := FALSE;	TG.DEBUG := FALSE;	TG.LaTeX := FALSE;

(* From TeXGlobals *)
	showcurcmdchr := TG.showcurcmdchr;
	freenode := TG.freenode;
	deletetokenref := TG.deletetokenref;
	printnl := TG.printnl;
	aclose := TG.aclose;
	printcmdchr := TG.printcmdchr;
	print := TG.print;
	printesc := TG.printesc;
	printint := TG.printint;
	printchar := TG.printchar;
	slowprint := TG.slowprint;
	dviswap := TG.dviswap;
	dvifour := TG.dvifour;
	dvifontdef := TG.dvifontdef;
	writedvi := TG.writedvi;
	writeln := TG.writeln;
	bclose := TG.bclose;
	println := TG.println;
	writestring := TG.writestring;
	writeint := TG.writeint;
	openfmtfile := TG.openfmtfile;
	loadfmtfile := TG.loadfmtfile;
	wclose := TG.wclose;
	uexit := TG.uexit;
	initterminal := TG.initterminal;
	termwritestring := TG.termwritestring;
	termwriteint := TG.termwriteint;
	termwriteln := TG.termwriteln;
	dateandtime := TG.dateandtime;
	CheckINITEX := TG.CheckINITEX;
	Debug := TG.Debug;
	DebugPrintValue := TG.DebugPrintValue;
	closefilesandterminate := TG.closefilesandterminate;

(* From TeXError *)
	begintokenlist := TE.begintokenlist;
	backinput := TE.backinput;
	pauseforinstructions := TE.pauseforinstructions;
	gettoken := TE.gettoken;
	getavail := TE.getavail;
	openlogfile := TE.openlogfile;
	endtokenlist := TE.endtokenlist;
	endfilereading := TE.endfilereading;
	getnext := TE.getnext;
	idlookup := TE.idlookup;
	getstringsstarted := TE.getstringsstarted;
	unsave := TE.unsave;
	pushnest := TE.pushnest;
	newsavelevel := TE.newsavelevel;

(* From TeXIO *)
	getxtoken := IO.getxtoken;
	scancharnum := IO.scancharnum;
	scandimen := IO.scandimen;
	openorclosein := IO.openorclosein;
	scanfifteenbitint := IO.scanfifteenbitint;
	scantwentysevenbitint := IO.scantwentysevenbitint;
	newspec := IO.newspec;
	newglue := IO.newglue;
	newparamglue := IO.newparamglue;
	storefmtfile := IO.storefmtfile;
	preparemag := IO.preparemag;
	newdisc := IO.newdisc;
	xtoken := IO.xtoken;
	startinput := IO.startinput;

(* From TeXRest *)
	newkern := TR.newkern;
	newligature := TR.newligature;
	charwarning := TR.charwarning;
	newligitem := TR.newligitem;

(* From TeXMCU *)
	reportillegalcase := TMCU.reportillegalcase;
	scanrulespec := TMCU.scanrulespec;
	normalparagraph := TMCU.normalparagraph;
	buildpage := TMCU.buildpage;
	newnoad := TMCU.newnoad;
	scanspec := TMCU.scanspec;

(* From TeXMC *)
	appspace := TMC.appspace;
	itsallover := TMC.itsallover;
	insertdollarsign := TMC.insertdollarsign;
	appendglue := TMC.appendglue;
	appendkern := TMC.appendkern;
	offsave := TMC.offsave;
	handlerightbrace := TMC.handlerightbrace;
	scanbox := TMC.scanbox;
	beginbox := TMC.beginbox;
	newgraf := TMC.newgraf;
	endgraf := TMC.endgraf;
	headforvmode := TMC.headforvmode;
	begininsertoradjust := TMC.begininsertoradjust;
	makemark := TMC.makemark;
	appendpenalty := TMC.appendpenalty;
	deletelast := TMC.deletelast;
	unpackage := TMC.unpackage;
	alignerror := TMC.alignerror;
	noalignerror := TMC.noalignerror;
	omiterror := TMC.omiterror;
	initalign := TMC.initalign;
	doendv := TMC.doendv;
	cserror := TMC.cserror;
	initmath := TMC.initmath;
	prefixedcommand := TMC.prefixedcommand;
	saveforafter := TMC.saveforafter;
	issuemessage := TMC.issuemessage;
	shiftcase := TMC.shiftcase;
	showwhatever := TMC.showwhatever;
	doextension := TMC.doextension;
	scanmath := TMC.scanmath;
	starteqno := TMC.starteqno;
	setmathchar := TMC.setmathchar;
	mathlimitswitch := TMC.mathlimitswitch;
	mathac := TMC.mathac;
	subsup := TMC.subsup;
	mathfraction := TMC.mathfraction;
	mathleftright := TMC.mathleftright;
	aftermath := TMC.aftermath;
	mathradical := TMC.mathradical;
	indentinhmode := TMC.indentinhmode;
	appenditaliccorrection := TMC.appenditaliccorrection;
	appenddiscretionary := TMC.appenddiscretionary;
	makeaccent := TMC.makeaccent;
	privileged := TMC.privileged;
	newstyle := TMC.newstyle;
	appendchoices := TMC.appendchoices;
	fixlanguage := TMC.fixlanguage;
END TeX.
