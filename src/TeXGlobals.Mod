(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

(* Edward Muller 20.02.1999 *)
(*
	changes to TeX code in red.
	debug code in green.
	comments & TeX code left out, labels & gotos in blue.
	oops! still have to fix this in pink
*)

MODULE TeXGlobals;

IMPORT Files, In, Out := TeXOut, Strings, S := SYSTEM, Oberon := Oberon0, Texts0;

CONST
	(* change this when a new version is released *)
		VersionString* = "This is Oberon TeX, Version 0.5";

	CR* = CHR(13);	LF* = CHR(10);	SPC = CHR(32);	TAB = CHR(9);
	memmax* = 262140;
	memmin* = 0;
	bufsize* = 3000;
	errorline* = 79;
	halferrorline* = 50;
	maxprintline* = 79;
	stacksize* = 300;
	maxinopen* = 15;
	fontmax* = 255;
	fontmemsize* = 150000;
	paramsize* = 60;
	nestsize* = 40;
	maxstrings* = 15000;
	stringvacancies* = 100000;
	poolsize* = 124000;
	savesize* = 4000;
	triesize* = 30000;
	trieopsize* = 751;
	negtrieopsize* = -751;
	mintrieop* = 0;
	maxtrieop* = 500;
	dvibufsize* = 16384;
	PATHMAX* = 255;  (* polpo: the longest file name *)
	poolname* = "tex.pool";	(*"texformats:tex.pool                     ";*)
	memtop* = 262140;

TYPE
	alphafile* = Files.File;
	bytefile* = Files.File;
	wordfile* = Files.File;
	alphafilerider* = Files.Rider;
	bytefilerider* = Files.Rider;
	wordfilerider* = Files.Rider;
	ASCIIcode* = LONGINT;
	eightbits* = LONGINT;
	poolpointer* = LONGINT;
	strnumber* = LONGINT;
	packedASCIIcode* = LONGINT;
	scaled* = LONGINT;
	nonnegativeinteger* = LONGINT;
	glueratio* = LONGREAL;  (* polpo: double precision, as in TeX Live: the same glue on all machines *)
	smallnumber* = LONGINT;
	quarterword* = LONGINT;
	halfword* = LONGINT;
	twochoices* = LONGINT;
	fourchoices* = LONGINT;
	twohalves* = RECORD
		rh* : halfword;
		lh* : halfword;
		b0* : quarterword;
		b1* : quarterword;
	END (* RECORD *);
	fourquarters* = RECORD
		b0* : quarterword;
		b1* : quarterword;
		b2* : quarterword;
		b3* : quarterword;
	END (* RECORD *);
	memoryword* = RECORD
		int* : LONGINT;
		gr* : glueratio;
		hh* : twohalves;
		qqqq* : fourquarters;
	END (* RECORD *);
	glueord* = LONGINT;
	liststaterecord* = RECORD
		modefield* : LONGINT;
		headfield*, tailfield* : halfword;
		pgfield*, mlfield* : LONGINT;
		auxfield* : memoryword;
	END (* RECORD *);
	groupcode* = LONGINT;
	instaterecord* = RECORD
		statefield*, indexfield* : quarterword;
		startfield*, locfield*, limitfield*, namefield* : halfword;
	END (* RECORD *);
	internalfontnumber* = LONGINT;
	fontindex* = LONGINT;
	dviindex* = LONGINT;
	trieopcode* = LONGINT;
	triepointer* = LONGINT;
	hyphpointer* = LONGINT;
	GenMemPtrType = POINTER TO ARRAY OF memoryword;
	GenTwoHalvesPtrType = POINTER TO ARRAY OF twohalves;
	GenFourQuartersPtrType = POINTER TO ARRAY OF fourquarters;
	GenLongintPtr = POINTER TO ARRAY OF LONGINT;
	GenListStateRecordPtr = POINTER TO ARRAY OF liststaterecord;
	GenInstateRecordPtr = POINTER TO ARRAY OF instaterecord;
	GenBoolPtr = POINTER TO ARRAY OF BOOLEAN;

VAR
(* From TeXIO *)
	preparemag* : PROCEDURE;

	INITEX* : BOOLEAN;
	DEBUG* : BOOLEAN;
	LaTeX* : BOOLEAN;
	exitTeX : BOOLEAN;
	closing : BOOLEAN;  (* polpo: jumpout is closing the files *)
	debuglines : LONGINT;
	maketextex* : BOOLEAN;
	maketextfm* : BOOLEAN;
	stdout* : alphafile;
	stdoutrider* : alphafilerider;
	stdin* : alphafile;
	stdinrider* : alphafilerider;
	bad* : LONGINT;
	(*xord* : ARRAY 256 OF ASCIIcode;*)
	(*xchr* : ARRAY 256 OF CHAR;	(*ASCIIcode;*)*)
	nameoffile* : ARRAY 262 OF CHAR;  (* polpo: PATHMAX, ".tex" and 0X *)
	docdir : ARRAY 262 OF CHAR;	(* polpo: the directory of the document named in the command, with its last "/", or "" *)
	namelength* : LONGINT;
	buffer* : GenLongintPtr;	(*ARRAY 3001 OF ASCIIcode;*)
	first* : LONGINT;
	last* : LONGINT;
	maxbufstack* : LONGINT;
	strpool* : GenLongintPtr;	(*ARRAY 124001 OF packedASCIIcode;*)
	strstart* : GenLongintPtr;	(*ARRAY 15001 OF poolpointer;*)
	poolptr* : poolpointer;
	strptr* : strnumber;
	initpoolptr* : poolpointer;
	initstrptr* : strnumber;
	poolfile* : alphafile;
	poolfilerider* : alphafilerider;
	logfile* : alphafile;
	logfilerider* : alphafilerider;
	selector* : LONGINT;
	dig* : GenLongintPtr;	(*ARRAY 23 OF LONGINT;*)
	tally* : LONGINT;
	termoffset* : LONGINT;
	fileoffset* : LONGINT;
	trickbuf* : GenLongintPtr;	(*ARRAY 80 OF ASCIIcode;*)
	trickcount* : LONGINT;
	firstcount* : LONGINT;
	interaction* : LONGINT;
	deletionsallowed* : BOOLEAN;
	setboxallowed* : BOOLEAN;
	history* : LONGINT;
	errorcount* : LONGINT;
	helpline* : ARRAY 6 OF strnumber;
	helpptr* : LONGINT;
	useerrhelp* : BOOLEAN;
	interrupt* : LONGINT;
	OKtointerrupt* : BOOLEAN;
	aritherror* : BOOLEAN;
	texremainder* : scaled;
	tempptr* : halfword;
	mem* :  GenMemPtrType;	(*POINTER TO ARRAY * OF memoryword;*)
	lomemmax* : halfword;
	himemmin* : halfword;
	varused*, dynused* : LONGINT;
	avail* : halfword;
	memend* : halfword;
	rover* : halfword;
	fontinshortdisplay* : LONGINT;
	depththreshold* : LONGINT;
	breadthmax* : LONGINT;
	nest* : GenListStateRecordPtr;	(*ARRAY 41 OF liststaterecord;*)
	nestptr* : LONGINT;
	maxneststack* : LONGINT;
	curlist* : liststaterecord;
	shownmode* : LONGINT;
	oldsetting* : LONGINT;
	eqtb* : GenMemPtrType; (*POINTER TO ARRAY (*13506*) OF memoryword;*)
	xeqlevel* : GenLongintPtr;	(*ARRAY 844 OF quarterword;*)
	hash* : GenTwoHalvesPtrType;	(*ARRAY 9767 OF twohalves;*)
	hashused* : halfword;
	nonewcontrolsequence* : BOOLEAN;
	cscount* : LONGINT;
	savestack* : GenMemPtrType;	(*ARRAY 4001 OF memoryword;*)
	saveptr* : LONGINT;
	maxsavestack* : LONGINT;
	curlevel* : quarterword;
	curgroup* : groupcode;
	curboundary* : LONGINT;
	magset* : LONGINT;
	curcmd* : eightbits;
	curchr* : halfword;
	curcs* : halfword;
	curtok* : halfword;
	inputstack* : GenInstateRecordPtr;	(*ARRAY 301 OF instaterecord;*)
	inputptr* : LONGINT;
	maxinstack* : LONGINT;
	curinput* : instaterecord;
	inopen* : LONGINT;
	openparens* : LONGINT;
	inputfile* : ARRAY 15 OF alphafile;
	inputfilerider* : ARRAY 15 OF alphafilerider;
	line* : LONGINT;
	linestack* : GenLongintPtr;	(*ARRAY 15 OF LONGINT;*)
	scannerstatus* : LONGINT;
	warningindex* : halfword;
	defref* : halfword;
	paramstack* : GenLongintPtr;	(*ARRAY 61 OF halfword;*)
	paramptr* : LONGINT;
	maxparamstack* : LONGINT;
	alignstate* : LONGINT;
	baseptr* : LONGINT;
	parloc* : halfword;
	partoken* : halfword;
	forceeof* : BOOLEAN;
	curmark* : ARRAY 5 OF halfword;
	longstate* : LONGINT;
	pstack* : ARRAY 9 OF halfword;
	curval* : LONGINT;
	curvallevel* : LONGINT;
	radix* : smallnumber;
	curorder* : glueord;
	readfile* : ARRAY 16 OF alphafile;
	readfilerider* : ARRAY 16 OF alphafilerider;
	readopen* : GenLongintPtr;	(*ARRAY 17 OF LONGINT;*)
	condptr* : halfword;
	iflimit* : LONGINT;
	curif* : smallnumber;
	ifline* : LONGINT;
	skipline* : LONGINT;
	curname* : strnumber;
	curarea* : strnumber;
	curext* : strnumber;
	areadelimiter* : poolpointer;
	extdelimiter* : poolpointer;
	formatdefaultlength* : LONGINT;
	TEXformatdefault* : ARRAY 20 OF CHAR;
	LaTeXformatdefault* : ARRAY 20 OF CHAR;
	nameinprogress* : BOOLEAN;
	jobname* : strnumber;
	logopened* : BOOLEAN;
	dvifile* : bytefile;
	dvifilerider* : bytefilerider;
	outputfilename* : strnumber;
	texmflogname* : strnumber;
	tfmfile* : bytefile;
	tfmfilerider* : bytefilerider;
	fontinfo* : GenMemPtrType; (*POINTER TO ARRAY (*150001*) OF memoryword;*)
	fmemptr* : fontindex;
	fontptr* : internalfontnumber;
	fontcheck* : (*ARRAY 256 OF fourquarters;*) GenFourQuartersPtrType;
	fontsize* : GenLongintPtr;	(*ARRAY 256 OF scaled;*)
	fontdsize* : GenLongintPtr;	(*ARRAY 256 OF scaled;*)
	fontparams* : GenLongintPtr;	(*ARRAY 256 OF fontindex;*)
	fontname* : GenLongintPtr;	(*ARRAY 256 OF strnumber;*)
	fontarea* : GenLongintPtr;	(*ARRAY 256 OF strnumber;*)
	fontbc* : GenLongintPtr;	(*ARRAY 256 OF eightbits;*)
	fontec* : GenLongintPtr;	(*ARRAY 256 OF eightbits;*)
	fontglue* : GenLongintPtr;	(*ARRAY 256 OF halfword;*)
	fontused* : GenBoolPtr;	(*ARRAY 256 OF BOOLEAN;*)
	hyphenchar* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	skewchar* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	bcharlabel* : GenLongintPtr;	(*ARRAY 256 OF fontindex;*)
	fontbchar* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	fontfalsebchar* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	charbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	widthbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	heightbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	depthbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	italicbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	ligkernbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	kernbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	extenbase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	parambase* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	nullcharacter* : fourquarters;
	totalpages* : LONGINT;
	maxv* : scaled;
	maxh* : scaled;
	maxpush* : LONGINT;
	lastbop* : LONGINT;
	deadcycles* : LONGINT;
	doingleaders* : BOOLEAN;
	c*, f* : quarterword;
	ruleht*, ruledp*, rulewd* : scaled;
	g* : halfword;
	lq*, lr* : LONGINT;
	dvibuf* : GenLongintPtr;	(*ARRAY 16385 OF eightbits;*)
	halfbuf* : dviindex;
	dvilimit* : dviindex;
	dviptr* : dviindex;
	dvioffset* : LONGINT;
	dvigone* : LONGINT;
	downptr*, rightptr* : halfword;
	dvih*, dviv* : scaled;
	curh*, curv* : scaled;
	dvif* : internalfontnumber;
	curs* : LONGINT;
	totalstretch* : ARRAY 4 OF scaled;
	totalshrink* : ARRAY 4 OF scaled;
	lastbadness* : LONGINT;
	adjusttail* : halfword;
	packbeginline* : LONGINT;
	emptyfield* : twohalves;
	nulldelimiter* : fourquarters;
	curmlist* : halfword;
	curstyle* : smallnumber;
	cursize* : smallnumber;
	curmu* : scaled;
	mlistpenalties* : BOOLEAN;
	curf* : internalfontnumber;
	curc* : quarterword;
	curi* : fourquarters;
	magicoffset* : LONGINT;
	curalign* : halfword;
	curspan* : halfword;
	curloop* : halfword;
	alignptr* : halfword;
	curhead*, curtail* : halfword;
	justbox* : halfword;
	passive* : halfword;
	printednode* : halfword;
	passnumber* : halfword;
	activewidth* : ARRAY 6 OF scaled;
	curactivewidth* : ARRAY 6 OF scaled;
	background* : ARRAY 6 OF scaled;
	breakwidth* : ARRAY 6 OF scaled;
	noshrinkerroryet* : BOOLEAN;
	curp* : halfword;
	secondpass* : BOOLEAN;
	finalpass* : BOOLEAN;
	threshold* : LONGINT;
	minimaldemerits* : ARRAY 4 OF LONGINT;
	minimumdemerits* : LONGINT;
	bestplace* : ARRAY 4 OF halfword;
	bestplline* : ARRAY 4 OF halfword;
	discwidth* : scaled;
	easyline* : halfword;
	lastspecialline* : halfword;
	firstwidth* : scaled;
	secondwidth* : scaled;
	firstindent* : scaled;
	secondindent* : scaled;
	bestbet* : halfword;
	fewestdemerits* : LONGINT;
	bestline* : halfword;
	actuallooseness* : LONGINT;
	linediff* : LONGINT;
	hc* : ARRAY 66 OF LONGINT;
	hn* : smallnumber;
	ha*, hb* : halfword;
	hf* : internalfontnumber;
	hu* : GenLongintPtr;	(*ARRAY 64 OF LONGINT;*)
	hyfchar* : LONGINT;
	curlang*, initcurlang* : ASCIIcode;
	lhyf*, rhyf*, initlhyf*, initrhyf* : LONGINT;
	hyfbchar* : halfword;
	hyf* : GenLongintPtr;	(*ARRAY 65 OF LONGINT;*)
	initlist* : halfword;
	initlig* : BOOLEAN;
	initlft* : BOOLEAN;
	hyphenpassed* : smallnumber;
	curl*, curr* : halfword;
	curq* : halfword;
	ligstack* : halfword;
	ligaturepresent* : BOOLEAN;
	lfthit*, rthit* : BOOLEAN;
	trietrl* : GenLongintPtr;	(*ARRAY 30001 OF halfword;*)
	trietro* : GenLongintPtr;	(*ARRAY 30001 OF halfword;*)
	trietrc* : GenLongintPtr;	(*ARRAY 30001 OF quarterword;*)
	hyfdistance* : GenLongintPtr;	(*ARRAY 751 OF smallnumber;*)
	hyfnum* : GenLongintPtr;	(*ARRAY 751 OF smallnumber;*)
	hyfnext* : GenLongintPtr;	(*ARRAY 751 OF trieopcode;*)
	opstart* : GenLongintPtr;	(*ARRAY 256 OF LONGINT;*)
	hyphword* : GenLongintPtr;	(*ARRAY 608 OF strnumber;*)
	hyphlist* : GenLongintPtr;	(*ARRAY 608 OF halfword;*)
	hyphcount* : hyphpointer;
	trieophash* : GenLongintPtr;	(*ARRAY 1503 OF LONGINT;*)
	trieused* : GenLongintPtr;	(*ARRAY 256 OF trieopcode;*)
	trieoplang* : GenLongintPtr;	(*ARRAY 751 OF ASCIIcode;*)
	trieopval* : GenLongintPtr;	(*ARRAY 751 OF trieopcode;*)
	trieopptr* : LONGINT;
	maxopused* : trieopcode;
	smallop* : BOOLEAN;
	triec* : GenLongintPtr;	(*ARRAY 30001 OF packedASCIIcode;*)
	trieo* : GenLongintPtr;	(*ARRAY 30001 OF trieopcode;*)
	triel* : GenLongintPtr;	(*ARRAY 30001 OF triepointer;*)
	trier* : GenLongintPtr;	(*ARRAY 30001 OF triepointer;*)
	trieptr* : triepointer;
	triehash* : GenLongintPtr;	(*ARRAY 30001 OF triepointer;*)
	trietaken* : GenBoolPtr;	(*ARRAY 30000 OF BOOLEAN;*)
	triemin* : GenLongintPtr;	(*ARRAY 256 OF triepointer;*)
	triemax* : triepointer;
	trienotready* : BOOLEAN;
	bestheightplusdepth* : scaled;
	pagetail* : halfword;
	pagecontents* : LONGINT;
	pagemaxdepth* : scaled;
	bestpagebreak* : halfword;
	leastpagecost* : LONGINT;
	bestsize* : scaled;
	pagesofar* : ARRAY 8 OF scaled;
	lastglue* : halfword;
	lastpenalty* : LONGINT;
	lastkern* : scaled;
	insertpenalties* : LONGINT;
	outputactive* : BOOLEAN;
	mainf* : internalfontnumber;
	maini* : fourquarters;
	mainj* : fourquarters;
	maink* : fontindex;
	mainp* : halfword;
	mains* : LONGINT;
	bchar* : halfword;
	falsebchar* : halfword;
	cancelboundary* : BOOLEAN;
	insdisc* : BOOLEAN;
	curbox* : halfword;
	aftertoken* : halfword;
	longhelpseen* : BOOLEAN;
	formatident* : strnumber;
	fmtfile* : wordfile;
	fmtfilerider* : wordfilerider;
	readyalready* : LONGINT;
	writefile* : ARRAY 16 OF alphafile;
	writefilerider* : ARRAY 16 OF alphafilerider;
	writeopen* : GenBoolPtr;	(*ARRAY 18 OF BOOLEAN;*)
	writeloc* : halfword;
	editnamestart* : poolpointer;
	editnamelength*, editline*, tfmtemp* : LONGINT;


(* --------------------------------------------------------------------------- *)


PROCEDURE Debug*(str : ARRAY OF CHAR);
VAR f : Files.File;
	r : Files.Rider;
BEGIN (* Debug *)
	IF DEBUG & (debuglines >= 0) THEN
		f := Files.Old("TeXDebug.Text");
		IF f = NIL THEN
			Out.String("ERROR OPENING DEBUG FILE");	Out.Ln;	HALT(100)
		END; (* IF*)
		Files.Set(r, f, Files.Length(f));
		Files.WriteString(r, str);	Files.Set(r, f, Files.Pos(r)-1);
		Files.Write(r, CHR(13));	Files.Write(r, CHR(10));
		Files.Close(f)
		(*Out.String(str);	Out.Ln*)
	END; (* IF *)
	INC(debuglines)
END Debug;

PROCEDURE DebugPrintValue*(str : ARRAY OF CHAR; val : LONGINT);
VAR f : Files.File;
	r : Files.Rider;
	tmp : ARRAY 40 OF CHAR;
BEGIN (* DebugPrintValue *)
	IF DEBUG & (debuglines >= 0) THEN
		f := Files.Old("TeXDebug.Text");
		IF f = NIL THEN
			Out.String("ERROR OPENING DEBUG FILE");	Out.Ln;	HALT(100)
		END; (* IF*)
		Files.Set(r, f, Files.Length(f));
		Strings.IntToStr(val, tmp);
		Files.WriteString(r, str);	Files.Set(r, f, Files.Pos(r)-1);
		Files.WriteString(r, tmp);	Files.Set(r, f, Files.Pos(r)-1);
		Files.Write(r, CHR(13));	Files.Write(r, CHR(10));
		Files.Close(f)
		(*Out.String(str);	Out.Int(val, 1);	Out.Ln*)
	END; (* IF *)
	INC(debuglines)
END DebugPrintValue;

PROCEDURE DebugPrintArrayValue*(str1 : ARRAY OF CHAR; idx : LONGINT; str2 : ARRAY OF CHAR; val : LONGINT);
VAR f : Files.File;
	r : Files.Rider;
	tmp : ARRAY 40 OF CHAR;
BEGIN (* DebugPrintArrayValue *)
	IF DEBUG & (debuglines >= 0) THEN
		f := Files.Old("TeXDebug.Text");
		IF f = NIL THEN
			Out.String("ERROR OPENING DEBUG FILE");	Out.Ln;	HALT(100)
		END; (* IF*)
		Files.Set(r, f, Files.Length(f));
		Strings.IntToStr(idx, tmp);
		Files.WriteString(r, str1);	Files.Set(r, f, Files.Pos(r)-1);
		Files.WriteString(r, tmp);	Files.Set(r, f, Files.Pos(r)-1);
		Strings.IntToStr(val, tmp);
		Files.WriteString(r, str2);	Files.Set(r, f, Files.Pos(r)-1);
		Files.WriteString(r, tmp);	Files.Set(r, f, Files.Pos(r)-1);
		Files.Write(r, CHR(13));	Files.Write(r, CHR(10));	Files.Close(f)
		(*Out.String(str1);	Out.Int(idx, 1);	Out.String(str2);	Out.Int(val, 1);	Out.Ln*)
	END; (* IF *)
	INC(debuglines)
END DebugPrintArrayValue;

PROCEDURE Cleanup*;
BEGIN (* Cleanup *)
	Debug("TG.Cleanup");
	mem := NIL;	eqtb := NIL;	fontinfo := NIL;	hash := NIL;	savestack := NIL;
	fontcheck := NIL;	buffer := NIL;	strpool := NIL;	strstart := NIL;	xeqlevel := NIL;
	fontsize := NIL;	fontdsize := NIL;	fontparams := NIL;	fontname := NIL;	fontarea := NIL;
	fontbc := NIL;	fontec := NIL;	fontglue := NIL;	hyphenchar := NIL;	skewchar := NIL;
	bcharlabel := NIL;	fontbchar := NIL;	fontfalsebchar := NIL;	charbase := NIL;	widthbase := NIL;
	heightbase := NIL;	depthbase := NIL;	italicbase := NIL;	ligkernbase := NIL;	kernbase := NIL;
	extenbase := NIL;	parambase := NIL;	dvibuf := NIL;	trietrl := NIL;	trietro := NIL;
	trietrc := NIL;	hyfdistance := NIL;	hyfnum := NIL;	hyfnext := NIL;	opstart := NIL;
	hyphword := NIL;	hyphlist := NIL;	trieophash := NIL;	trieused := NIL;	trieoplang := NIL;
	trieopval := NIL;	triec := NIL;	trieo := NIL;	triel := NIL;	trier := NIL;	triehash := NIL;
	triemin := NIL;	dig := NIL;	trickbuf := NIL;	nest := NIL;	inputstack := NIL;
	linestack := NIL;	paramstack := NIL;	readopen := NIL;	hu := NIL;	hyf := NIL;
	trietaken := NIL;	writeopen := NIL;	fontused := NIL
END Cleanup;

PROCEDURE uexit*(x : SHORTINT);
BEGIN (* uexit *)
	Debug("TG.uexit");
	IF x # 0 THEN	(* problems *)
		Cleanup;
		Out.String("Errors encountered");	Out.Ln;	HALT(99)
	END (* IF *)
END uexit;

PROCEDURE ^closefilesandterminate*;

PROCEDURE jumpout*;
BEGIN
	Debug("TG.jumpout");
	IF ~closing THEN  (* polpo: as TeX at end_of_TEX: the DVI file and the log are finished *)
		closing := TRUE;	closefilesandterminate
	END;
	readyalready := 0;
	Cleanup;
	IF (history # 0) & (history # 1) THEN
		uexit(1)
	ELSE
		exitTeX := TRUE;	uexit(0)
	END (* IF *);
END jumpout;

PROCEDURE CheckINITEX*(procname : ARRAY OF CHAR);
BEGIN (* CheckINITEX *)
	Debug("TG.CheckINITEX");
	IF ~INITEX THEN
		Out.String(procname);	Out.String(" can only be called by INITEX.");	Out.Ln;
		Cleanup;	HALT(99)
	END (* IF *)
END CheckINITEX;


(* ---------------------------- FORWARD DECLARATIONS ----------------------- *)


PROCEDURE ^printcmdchr*(cmd : quarterword; chrcode : halfword);
PROCEDURE ^printstyle*(c : LONGINT);
PROCEDURE ^printfilename*(n, a, e : LONGINT);
PROCEDURE ^showbox*(p : halfword);
PROCEDURE ^printscaled*(s : scaled);
PROCEDURE ^printmode*(m : LONGINT);
(* polpo: the compilers other than the x86 one want a procedure declared before its use *)
PROCEDURE ^dviswap*;
PROCEDURE ^printnl*(s : strnumber);
PROCEDURE ^dvifour*(x : LONGINT);
PROCEDURE ^dvifontdef*(f : internalfontnumber);
PROCEDURE ^writedvi*(a, b : dviindex);
PROCEDURE ^slowprint*(s : LONGINT);
PROCEDURE ^print*(s : LONGINT);
PROCEDURE ^printint*(n : LONGINT);
PROCEDURE ^printchar*(s : ASCIIcode);
PROCEDURE ^println*;
PROCEDURE ^printtotals;
PROCEDURE ^showinfo;
PROCEDURE ^printskipparam(n : LONGINT);


(* -------------------------------ADDITIONS TO TeX--------------------------- *)


PROCEDURE termwritestring*(str : ARRAY OF CHAR);
BEGIN (* termwritestring *)
	(*Debug("TG.termwritestring");*)
	Out.String(str)
END termwritestring;

PROCEDURE termwritechar*(ch : CHAR);
BEGIN (* termwritechar *)
	(*Debug("TG.termwritechar");*)
	Out.Char(ch)
END termwritechar;

PROCEDURE termwriteint*(int : LONGINT);
BEGIN (* termwriteint *)
	(*Debug("TG.termwriteint");*)
	Out.Int(int, 1)
END termwriteint;

PROCEDURE termwritereal*(real : REAL);
BEGIN (* termwritereal *)
	(*Debug("TG.termwritereal");*)
	Out.Real(real, 12)
END termwritereal;

PROCEDURE termwriteln*;
BEGIN (* termwriteln *)
	(*Debug("TG.termwriteln");*)
	Out.Char(CR)
END termwriteln;

PROCEDURE Length*(str : ARRAY OF CHAR) : LONGINT;
VAR i, l : LONGINT;
BEGIN (* Length *)
	Debug("TG.Length");
	l := LEN(str); i := 0;
	WHILE (i < l) & (str[i] # 0X) DO
		INC(i)
	END;
	RETURN i
END Length;

PROCEDURE readln*(VAR r : Files.Rider);
BEGIN (* readln *)
	Debug("TG.readln");
END readln;

PROCEDURE read*(VAR r : Files.Rider;	ch : CHAR);
BEGIN (* read *)
END read;

PROCEDURE extensionirrelevantp*(name, extention : ARRAY OF CHAR) : BOOLEAN;
VAR i : LONGINT;
BEGIN (* extensionirrelevantp *)
	Debug("TG.extensionirrelevantp");
	i := 0;
	WHILE (name[i] # 0X) & (i < namelength) DO
		IF name[i] = "." THEN
			IF name[i+1] = extention[0] THEN
				IF name[i+2] = extention[1] THEN
					IF name[i+3] = extention[2] THEN
						RETURN TRUE
					ELSE
						RETURN FALSE
					END (* IF *)
				ELSE
					RETURN FALSE
				END (* IF *)
			ELSE
				RETURN FALSE
			END (* IF *)
		ELSE
			INC(i)
		END (* IF *)
	END; (* WHILE *)
	RETURN FALSE
END extensionirrelevantp;

PROCEDURE dumphh*(h : twohalves);
BEGIN (* dumphh *)
	Debug("TG.dumphh");
END dumphh;

PROCEDURE dumpint*(x : LONGINT);
BEGIN (* dumpint *)
	Debug("TG.dumpint");
END dumpint;

PROCEDURE dumpthings*(x, y : LONGINT);
BEGIN (* dumpthings *)
	Debug("TG.dumpthings");
END dumpthings;

PROCEDURE getc*(VAR r : Files.Rider) : LONGINT;
VAR ch : CHAR;
BEGIN (* getc *)
	(*Debug("TG.getc");*)
	Files.Read(r, ch);	RETURN ORD(ch)
END getc;

PROCEDURE topenin;
BEGIN (* topenin *)
	(*Debug("TG.topenin");*)
END topenin;

PROCEDURE toint*(x : LONGINT) : LONGINT;
BEGIN (* toint *)
	(*Debug("TG.toint");*)
	RETURN x
END toint;


(* ---------------------- USED WHEN READING FORMAT FILES --------------------- *)


PROCEDURE getchar() : CHAR;
VAR ch : CHAR;
BEGIN (* getchar *)
	Files.Read(fmtfilerider, ch);	RETURN ch
END getchar;

(* polpo: the four bytes of x from x[i] on as a big-endian number, on machines of either byte order *)
PROCEDURE BigEndianAt(VAR x : ARRAY OF CHAR; i : LONGINT) : LONGINT;
VAR n : LONGINT;
BEGIN
	n := ORD(x[i]);	IF n >= 128 THEN n := n - 256 END;
	RETURN ((n*256 + ORD(x[i+1]))*256 + ORD(x[i+2]))*256 + ORD(x[i+3])
END BigEndianAt;

PROCEDURE ReadLongBigEndian() : LONGINT;
VAR x : ARRAY 4 OF CHAR;
BEGIN (* ReadLongBigEndian *)
	(*Debug("TG.ReadLongBigEndian");*)
	Files.ReadBytes(fmtfilerider, x, 4);
	RETURN BigEndianAt(x, 0)
END ReadLongBigEndian;

PROCEDURE undumpint(VAR x : LONGINT);
BEGIN (* undumpint *)
	(*Debug("TG.undumpint");*)
	x := ReadLongBigEndian();
END undumpint;

PROCEDURE BigEndianToLongint(VAR tmp : ARRAY OF CHAR) : LONGINT;
BEGIN (* BigEndianToLongint *)
	RETURN BigEndianAt(tmp, 0)
END BigEndianToLongint;

PROCEDURE BigEndianToReal(VAR tmp : ARRAY OF CHAR) : glueratio;
BEGIN (* BigEndianToReal *)
	(*Debug("BigEndianToReal");*)
	RETURN 0.0
END BigEndianToReal;

(* polpo: the results in VAR parameters (the other compilers return basic types only) *)
PROCEDURE BigEndianToTwohalves(VAR x : ARRAY OF CHAR; VAR tmp : twohalves);
BEGIN (* BigEndianToTwohalves *)
(* 4 BYTE halfwords *)
	(*Debug("BigEndianToTwohalves");*)
	tmp.rh := BigEndianAt(x, 0);	tmp.lh := BigEndianAt(x, 4);
	tmp.b0 := ORD(x[4]);	tmp.b1 := ORD(x[5])
END BigEndianToTwohalves;

PROCEDURE BigEndianToFourquarters(VAR x : ARRAY OF CHAR; VAR tmp : fourquarters);
BEGIN (* BigEndianToFourquarters *)
	(*Debug("BigEndianToFourquarters");*)
	tmp.b0 := ORD(x[0]);	tmp.b1 := ORD(x[1]);	tmp.b2 := ORD(x[2]);	tmp.b3 := ORD(x[3])
END BigEndianToFourquarters;

PROCEDURE undumpmemoryword(dest: GenMemPtrType; pos, len : LONGINT);
VAR tmp : ARRAY 8 OF CHAR;
	i : LONGINT;
BEGIN (* undumpmemoryword *)
	(*Debug("TG.undumpmemoryword");*)
	FOR i := 0 TO len-1 DO
		Files.ReadBytes(fmtfilerider, tmp, 8);
		dest[pos].int := BigEndianToLongint(tmp);
		dest[pos].gr := BigEndianToReal(tmp);
		BigEndianToTwohalves(tmp, dest[pos].hh);
		BigEndianToFourquarters(tmp, dest[pos].qqqq);
		INC(pos)
	END; (* FOR *)
END undumpmemoryword;

PROCEDURE undumptwohalves(dest : GenTwoHalvesPtrType; pos, len : LONGINT);
VAR tmp : ARRAY 8 OF CHAR;
	i : LONGINT;
BEGIN (* undumptwohalves *)
	(*Debug("TG.undumptwohalves");*)
	FOR i := 0 TO len-1 DO
		Files.ReadBytes(fmtfilerider, tmp, 8);
		BigEndianToTwohalves(tmp, dest[pos]);
		INC(pos)
	END; (* FOR *)
END undumptwohalves;

PROCEDURE undumpfourquarters(dest : GenFourQuartersPtrType; pos, len : LONGINT);
VAR tmp : ARRAY 4 OF CHAR;
	i : LONGINT;
BEGIN (* undumpfourquarters *)
	(*Debug("TG.undumpfourquarters");*)
	FOR i := 0 TO len-1 DO
		Files.ReadBytes(fmtfilerider, tmp, 4);
		BigEndianToFourquarters(tmp, dest[pos]);
		INC(pos)
	END; (* FOR *)
END undumpfourquarters;

PROCEDURE undumplongint(dest : GenLongintPtr; pos, len : LONGINT);
VAR tmp : ARRAY 4 OF CHAR;
	i : LONGINT;
BEGIN (* undumplongint *)
	(*Debug("TG.undumplongint");*)
	FOR i := 0 TO len-1 DO
		Files.ReadBytes(fmtfilerider, tmp, 4);
		dest[pos] := BigEndianToLongint(tmp);
		INC(pos)
	END; (* FOR *)
END undumplongint;

PROCEDURE undumpchar(dest : GenLongintPtr; pos, len : LONGINT);
VAR tmp : CHAR;
	i : LONGINT;
BEGIN (* undumpchar *)
	(*Debug("TG.undumpchar");*)
	FOR i := 0 TO len-1 DO
		Files.Read(fmtfilerider, tmp);
		dest[pos] := ORD(tmp);
		INC(pos)
	END; (* FOR *)
END undumpchar;

PROCEDURE undump2char(dest : GenLongintPtr; pos, len : LONGINT);
VAR tmp : ARRAY 2 OF CHAR;
	i : LONGINT;
BEGIN (* undump2char *)
	(*Debug("TG.undumpchar");*)
	FOR i := 0 TO len-1 DO
		Files.ReadBytes(fmtfilerider, tmp, 2);
		dest[pos] := (LONG(ORD(tmp[0]))*256) + ORD(tmp[1]);
		INC(pos)
	END; (* FOR *)
END undump2char;

PROCEDURE undumpthings(x, y : LONGINT);
BEGIN (* undumpthings *)
	Debug("TG.undumpthings");
END undumpthings;


(* --------------------------------------------------------------------------- *)


PROCEDURE dateandtime*(VAR time, day, month, year : LONGINT);
VAR t, d : LONGINT;
BEGIN (* dateandtime *)
	Debug("TG.dateandtime");
	Oberon.GetClock(t, d);
	time := (t DIV 4096 MOD 32)*60+(t DIV 64 MOD 64);
	day := d MOD 32;
	month := d DIV 32 MOD 16;
	year := 1900 + d DIV 512
END dateandtime;

PROCEDURE round*(r : glueratio) : LONGINT;
BEGIN (* round *)
	Debug("TG.round");
	IF r > MAX(LONGINT) THEN
		RETURN MAX(LONGINT) 
	ELSE
		IF r < MIN(LONGINT) THEN
			RETURN MIN(LONGINT)
		ELSE
			IF r >= 0.0 THEN
				RETURN ENTIER(r + 0.5)
			ELSE
				RETURN -ENTIER(0.5 - r)  (* polpo: halves away from zero, as Pascal rounds *)
			END (* IF *)
		END (* IF *)
	END (* IF *)
	(*RETURN ENTIER(num + 0.5)*)
END round;

PROCEDURE reset*(VAR f : Files.File; VAR r : Files.Rider; filetype : SHORTINT) : BOOLEAN;
(* Open a file for input.  If filetype = 0 then open text file, skipping header if necessary.  If
	filetype = 1 then open binary file. *)
CONST
	TextBlockId = 0F0X;	DocBlockId = 0F7X;	NoSpex = 0X;	TextSpex = 1X;	NoSpex2 = 2X;
	OldTextBlockId = 1X;	OldTextSpex = 0F0X;
VAR
	ch, type, tag : CHAR;	len, hlen, tlen : LONGINT;
	path : ARRAY 530 OF CHAR;	i, j : LONGINT;

	PROCEDURE pchar(ch : CHAR);
	BEGIN (* pchar *)
		Out.String("ch="); Out.Char(ch); Out.String("   ("); Out.Int(ORD(ch), 1); Out.Char(")");
		Out.Ln
	END pchar;

	PROCEDURE ReadDocHeader (VAR R: Files.Rider);
	VAR ch: CHAR; x, y, w, h: INTEGER; name: ARRAY 32 OF CHAR;
	BEGIN Files.Read(R, ch);
		Files.ReadString(R, name);
		Files.ReadInt(R, x); Files.ReadInt(R, y);
		Files.ReadInt(R, w); Files.ReadInt(R, h)
	END ReadDocHeader;

BEGIN (* reset *)
	Debug("TG.reset");
	f := Files.Old(nameoffile);	(* open old file for input *)
	IF (f = NIL) & (nameoffile[0] # "/") & (docdir[0] # 0X) THEN	(* polpo: then in the directory of the document *)
		i := 0;	WHILE docdir[i] # 0X DO path[i] := docdir[i];	INC(i) END;
		j := 0;	WHILE nameoffile[j] # 0X DO path[i] := nameoffile[j];	INC(i);	INC(j) END;
		path[i] := 0X;	f := Files.Old(path)
	END;
	IF (f = NIL) & (nameoffile[0] # "/") THEN	(* polpo: then in share/tex/ of polpo, where the package keeps them *)
		path := "share/tex/";	i := 0;	j := 10;
		WHILE nameoffile[i] # 0X DO path[j] := nameoffile[i];	INC(i);	INC(j) END;
		path[j] := 0X;	f := Files.Old(path)
	END;
	IF f = NIL THEN
		RETURN FALSE	(* old file doesn't exist; polpo: TeX says so itself *)
	END; (* IF *)
	Debug("Opened old file:  ");	Debug(nameoffile);
	Files.Set(r, f, 0);
	IF filetype = 1 THEN	(* binary file *)
		RETURN TRUE
	ELSIF filetype = 0 THEN	(* text file *)
		Files.Read(r, ch);	(*pchar(ch);*)
		IF ch = DocBlockId THEN	(* Oberon text header *)
			(*termwritestring("ch = DocBlockId");	termwriteln;*)
			ReadDocHeader(r);
			Files.Read(r, ch);	(*pchar(ch);*)
			IF ch = 0F7X THEN	(* skip meta info *)
				(*termwritestring("ch = 0F7X");	termwriteln;*)
				Files.Read(r, ch);	(*pchar(ch);*)
				IF ch = 08X THEN
					(*termwritestring("ch = 08X");	termwriteln;*)
					Files.ReadLInt(r, len); Files.Set(r, f, Files.Pos(r) + len); Files.Read(r, ch); (*pchar(ch);*)
				END (* IF *)
			END (* IF *)
		END; (* IF *)
		IF (ch = TextBlockId) OR (ch = OldTextBlockId) THEN
			(*termwritestring("ch = TextBlockId");	termwriteln;*)
			Files.Read(r, type); (*pchar(type);*)
			Files.ReadLInt(r, hlen);	(*termwritestring("hlen=");	termwriteint(hlen);	termwriteln;*)
			Files.Set(r, f, Files.Pos(r) - 2 + hlen - 4);
			RETURN TRUE
		ELSE	(* plain text *)
			(*termwritestring("plain text");	termwriteln;*)
			Files.Set(r, f, Files.Pos(r)-1);	RETURN TRUE
		END (* IF *)
	END (* IF *)

(*
	Debug("TG.reset");
	f := Files.Old(nameoffile);	(* open old file for input *)
	IF f = NIL THEN
		termwritestring("Couldn't open old file:  ");	termwritestring(nameoffile);	termwriteln;
		RETURN FALSE	(* old file doesn't exist *)
	ELSE
		Debug("Opened old file:  ");	Debug(nameoffile);
		Files.Set(r, f, 0); 	RETURN TRUE
	END (* IF *)
*)
END reset;

PROCEDURE rewrite*(VAR f : Files.File; VAR r : Files.Rider) : BOOLEAN;
(* Open a file for output, setting the rider to the first byte.  If the file exists, clobber it. *)
(* polpo: always a new file in the current directory: Files.Old also finds files of polpo's root and share/,
	and the old code registered them again *)
BEGIN (* rewrite *)
	Debug("TG.rewrite");
	f := Files.New(nameoffile);
	IF f = NIL THEN
		termwritestring("Couldn't open new file:  ");	termwritestring(nameoffile);
		termwriteln;	RETURN FALSE	(* creation of new file failed *)
	END;
	Files.Register(f);	f := Files.Old(nameoffile);	(* register new file and open it again *)
	IF f = NIL THEN
		termwritestring("Couldn't open old file:  ");	termwritestring(nameoffile);
		termwriteln;	RETURN FALSE
	END;
	Debug("Opened new file:  ");	Debug(nameoffile);
	Files.Set(r, f, 0);	RETURN TRUE
END rewrite;

PROCEDURE eof*(r : Files.Rider) : BOOLEAN;
(* returns TRUE on eof, FALSE otherwise *)
BEGIN
	Debug("TG.eof");
	RETURN r.eof
END eof;

PROCEDURE eoln*(r : Files.Rider) : BOOLEAN;
(* returns TRUE on eoln, FALSE otherwise.
	OS		End Of Line
	Unix		10
	DOS		13, 10
	Mac		13, 10
	Oberon	13
*)
VAR ch : CHAR;
BEGIN
	Debug("TG.eoln");
	Files.Read(r, ch);
	IF ch = CR THEN
		Files.Read(r, ch);
		IF ch = LF THEN	(* DOS or Mac text file *)
			RETURN TRUE
		ELSE	(* Oberon text file *)
			Files.Set(r, Files.Base(r), Files.Pos(r)-1);
			RETURN TRUE
		END (* IF *)
	ELSIF ch = LF THEN	(* UNiX text file *)
		RETURN TRUE
	ELSIF ch = 0X THEN	(* EOF *)
		RETURN TRUE
	ELSE
		Files.Set(r, Files.Base(r), Files.Pos(r)-1);
		RETURN FALSE
	END (* IF *)

(*
	Files.Read(r, ch);
	IF ch = CR THEN
		Files.Read(r, ch);
		IF ch = LF THEN
			RETURN TRUE
		ELSE
			Files.Set(r, Files.Base(r), Files.Pos(r)-2);
			RETURN FALSE
		END (* IF *)
	ELSIF ch = 0X THEN
		RETURN TRUE
	ELSE
		Files.Set(r, Files.Base(r), Files.Pos(r)-1);
		RETURN FALSE
	END (* IF *)
*)
END eoln;

PROCEDURE writeln*(VAR r : Files.Rider);
BEGIN (* writeln *)
	Debug("TG.writeln");
	Files.Write(r, CR);	Files.Write(r, LF)
END writeln;

PROCEDURE writechar*(VAR r : Files.Rider; char : CHAR);
BEGIN (* writechar *)
	(*Debug("TG.writechar");*)
	Files.Write(r, char)
END writechar;

PROCEDURE writestring*(VAR r : Files.Rider; string : ARRAY OF CHAR);
BEGIN (* writestring *)
	Debug("TG.writestring");
	Files.WriteString(r, string);	Files.Set(r, Files.Base(r), Files.Pos(r)-1)
END writestring;

PROCEDURE writeint*(VAR r : Files.Rider; num : LONGINT);
VAR tmp : ARRAY 10 OF CHAR;
BEGIN (* writeint *)
	Debug("TG.writeint");
	Strings.IntToStr(num, tmp);	Files.WriteString(r, tmp)
END writeint;

PROCEDURE aopenin*(VAR f : alphafile; VAR r : alphafilerider) : BOOLEAN;
BEGIN
	Debug("TG.aopenin");
	RETURN reset(f, r, 0);	(* 0 = text file *)
END aopenin;

PROCEDURE aopenout*(VAR f : alphafile; VAR r : alphafilerider) : BOOLEAN;
BEGIN
	Debug("TG.aopenout");
	RETURN rewrite(f, r)
END aopenout;

PROCEDURE bopenin*(VAR f : bytefile; VAR r : bytefilerider) : BOOLEAN;
BEGIN
	Debug("TG.bopenin");
	RETURN reset(f, r, 1)	(* 1 = binary file *)
END bopenin;

PROCEDURE bopenout*(VAR f : bytefile; VAR r : bytefilerider) : BOOLEAN;
BEGIN
	Debug("TG.bopenout");
	RETURN rewrite(f, r)
END bopenout;

PROCEDURE wopenin*(VAR f : Files.File; VAR r : Files.Rider) : BOOLEAN;
BEGIN
	Debug("TG.wopenin");
	RETURN reset(f, r, 1)	(* 1 = binary file *)
END wopenin;

PROCEDURE wopenout*(VAR f : wordfile; VAR r : wordfilerider) : BOOLEAN;
BEGIN
	Debug("TG.wopenout");
	RETURN rewrite(f, r)
END wopenout;

PROCEDURE aclose*(VAR f : Files.File);
VAR name : ARRAY 30 OF CHAR;
BEGIN
	Debug("TG.aclose");
	Files.Close(f)
END aclose;

PROCEDURE bclose*(VAR f : Files.File);
VAR name : ARRAY 30 OF CHAR;
BEGIN
	Debug("TG.bclose");
	Files.Close(f)
END bclose;

PROCEDURE wclose*(VAR f : wordfile);
VAR name : ARRAY 30 OF CHAR;
BEGIN
	Debug("TG.wclose");
	Files.Close(f)
END wclose;


(* -------------------------------------------------------------------------- *)


PROCEDURE inputln*(VAR r : Files.Rider;	bypasseoln : BOOLEAN) : BOOLEAN;
VAR lastnonblank : LONGINT;
	ch : CHAR;
	EOLN, EOF : BOOLEAN;
	i : LONGINT;

	PROCEDURE IsBlank(int : LONGINT) : BOOLEAN;
	VAR tmpch : CHAR;
	BEGIN (* IsBlank *)
		tmpch := CHR(int);
		IF (tmpch=CR) OR (tmpch=LF) OR (tmpch=SPC) OR (tmpch=TAB) THEN
			RETURN TRUE
		ELSE
			RETURN FALSE
		END (* IF *)
	END IsBlank;

BEGIN (* inputln *)
	Debug("TG.inputln");

	(* C TeX input_line (vextra.c) *)
	last := first;	EOLN := FALSE;	EOF := FALSE;
	Files.Read(r, ch);	(*termwritechar(ch);*)
	IF ch = CR THEN
		Debug("INPUTLN:  CH=CR");
		Files.Read(r, ch);
		IF ch = LF THEN	(* DOS or Mac text file *)
			Debug("INPUTLN: CH=LF");	EOLN := TRUE
		ELSE	(* UNiX text file *)
			Files.Set(r, Files.Base(r), Files.Pos(r)-1);	EOLN := TRUE
		END (* IF *)
	ELSIF ch = LF THEN	(* Oberon text file *)
		EOLN := TRUE
	END; (* IF *)
	IF ch = 0X THEN
		Debug("INPUTLN:  CH=0X");	EOF := TRUE
	END; (* IF *)
	
	WHILE (last < bufsize) & (~EOF) & (~EOLN) DO
		buffer[last] := ORD(ch);	INC(last);
		Files.Read(r, ch);	(*termwritechar(ch);*)
		IF ch = CR THEN
			Debug("INPUTLN:  CH=CR");
			Files.Read(r, ch);	(*termwritechar(ch);*)
			IF ch = LF THEN	(* DOS or Mac text file *)
				Debug("INPUTLN: CH=LF");	EOLN := TRUE
			ELSE	(* UNiX text file *)
				Files.Set(r, Files.Base(r), Files.Pos(r)-1);	EOLN := TRUE
			END (* IF *)
		ELSIF ch = LF THEN	(* Oberon text file *)
			EOLN := TRUE
		END; (* IF *)
		IF ch = 0X THEN
			Debug("INPUTLN:  CH=0X");	EOF := TRUE
		END (* IF *)
	END; (* WHILE *)
	
	IF (EOF) & (last = first) THEN
		RETURN FALSE
	END; (* IF *)
	
	IF (~EOF) & (~EOLN) THEN
		termwriteln;	termwritestring("bufsize=");	termwriteint(bufsize);
		termwriteln;	termwritestring("last=");	termwriteint(last);
		termwriteln;	termwritestring("buffer size exceeded!");
		uexit(1)	(* GOTO 9999 *)
	END; (* IF *)
	
	buffer[last] := ORD(SPC);
	IF (last >= maxbufstack) THEN
		maxbufstack := last
	END; (* IF *)

	(* trim trailing whitespace *)
	WHILE (last > first) & (IsBlank(buffer[last-1]) OR (buffer[last-1] = ORD(CR))) DO
		DEC(last)
	END; (* WHILE *)

(*
	(* C TeX input_line (vextra.c) *)
	last := first;	EOLN := FALSE;	EOF := FALSE;
	Files.Read(r, ch);	(*termwritechar(ch);*)
	IF ch = CR THEN
		Debug("INPUTLN:  CH=CR");
		Files.Read(r, ch);
		IF ch = LF THEN
			Debug("INPUTLN: CH=LF");	EOLN := TRUE
		END (* IF *)
	END; (* IF *)
	IF ch = 0X THEN
		Debug("INPUTLN:  CH=0X");	EOF := TRUE
	END; (* IF *)
	
	WHILE (last < bufsize) & (~EOF) & (~EOLN) DO
		buffer[last] := ORD(ch);	INC(last);
		Files.Read(r, ch);	(*termwritechar(ch);*)
		IF ch = CR THEN
			Debug("INPUTLN:  CH=CR");
			Files.Read(r, ch);	(*termwritechar(ch);*)
			IF ch = LF THEN
				Debug("INPUTLN: CH=LF");	EOLN := TRUE
			END (* IF *)
		END; (* IF *)
		IF ch = 0X THEN
			Debug("INPUTLN:  CH=0X");	EOF := TRUE
		END (* IF *)
	END; (* WHILE *)
	
	IF (EOF) & (last = first) THEN
		RETURN FALSE
	END; (* IF *)
	
	IF (~EOF) & (~EOLN) THEN
		termwriteln;	termwritestring("bufsize=");	termwriteint(bufsize);
		termwriteln;	termwritestring("last=");	termwriteint(last);
		termwriteln;	termwritestring("buffer size exceeded!");
		uexit(1)	(* GOTO 9999 *)
	END; (* IF *)
	
	buffer[last] := ORD(SPC);
	IF (last >= maxbufstack) THEN
		maxbufstack := last
	END; (* IF *)

	(* trim trailing whitespace *)
	WHILE (last > first) & (IsBlank(buffer[last-1]) OR (buffer[last-1] = ORD(CR))) DO
		DEC(last)
	END; (* WHILE *)
*)
(*
	Debug("");
	FOR i := first TO last DO
		DebugPrintArrayValue("buffer[", i, "]=", buffer[i])
	END; (* FOR *)
	Debug("");
*)
	RETURN TRUE
END inputln;

(* polpo: a line from the terminal into buffer[first..last-1], as inputln reads one from a file; FALSE at the end
	of the input, and without a terminal (in the desktop, or with the input from a file) *)
PROCEDURE terminputln*() : BOOLEAN;
VAR ch : CHAR;
	ok : BOOLEAN;
BEGIN
	last := first;
	IF ~Out.Terminal() THEN RETURN FALSE END;
	ok := Out.ReadChar(ch);
	IF ~ok THEN RETURN FALSE END;
	WHILE ok & (ch # LF) DO
		IF last < bufsize THEN buffer[last] := ORD(ch); INC(last) END;
		ok := Out.ReadChar(ch)
	END;
	buffer[last] := ORD(SPC);
	IF last >= maxbufstack THEN maxbufstack := last END;
	WHILE (last > first) & ((buffer[last-1] = ORD(SPC)) OR (buffer[last-1] = ORD(TAB)) OR (buffer[last-1] = ORD(CR))) DO
		DEC(last)
	END;
	RETURN TRUE
END terminputln;

PROCEDURE closefilesandterminate*;
VAR
	k : LONGINT;
BEGIN
	Debug("closefilesandterminate");
	FOR k := 0 TO 15 DO
		IF writeopen[k] THEN
			aclose(writefile[k])
		END (* IF *)
	END (* FOR *);
	WHILE curs > -1 DO
		IF curs > 0 THEN
			dvibuf[dviptr] := 142;
			INC(dviptr);
			IF dviptr = dvilimit THEN
				dviswap
			END (* IF *);
		ELSE
			dvibuf[dviptr] := 140;
			INC(dviptr);
			IF dviptr = dvilimit THEN
				dviswap
			END (* IF *);
			INC(totalpages);
		END (* IF *);
		DEC(curs);
	END (* WHILE *);
	IF totalpages = 0 THEN
		printnl(831)
	ELSE
		dvibuf[dviptr] := 248;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
		dvifour(lastbop);
		lastbop := dvioffset+dviptr-5;
		dvifour(25400000);
		dvifour(473628672);
		preparemag;
		dvifour(eqtb[12680-1].int);
		dvifour(maxv);
		dvifour(maxh);
		dvibuf[dviptr] := maxpush DIV 256;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
		dvibuf[dviptr] := maxpush MOD 256;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
		dvibuf[dviptr] := (totalpages DIV 256) MOD 256;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
		dvibuf[dviptr] := totalpages MOD 256;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
		WHILE fontptr > 0 DO
			IF fontused[fontptr] THEN
				dvifontdef(fontptr)
			END (* IF *);
			DEC(fontptr);
		END (* WHILE *);
		dvibuf[dviptr] := 249;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
		dvifour(lastbop);
		dvibuf[dviptr] := 2;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
		k := 4+((dvibufsize-dviptr) MOD 4);
		WHILE k > 0 DO
			dvibuf[dviptr] := 223;
			INC(dviptr);
			IF dviptr = dvilimit THEN
				dviswap
			END (* IF *);
			DEC(k);
		END (* WHILE *);
		IF dvilimit = halfbuf THEN
			writedvi(halfbuf, dvibufsize-1)
		END (* IF *);
		IF dviptr > 0 THEN
			writedvi(0, dviptr-1)
		END (* IF *);
		printnl(832);
		slowprint(outputfilename);
		print(284);
		printint(totalpages);
		print(833);
		IF totalpages # 1 THEN
			printchar(115)
		END (* IF *);
		print(834);
		printint(dvioffset+dviptr);
		print(835);
		bclose(dvifile);
	END (* IF *);
	IF logopened THEN
		writeln(logfilerider);	(*writeln(logfile)*)
		aclose(logfile);
		selector := selector-2;
		IF selector = 17 THEN
			printnl(1269);
			slowprint(texmflogname);
			printchar(46);
		END (* IF *);
	END (* IF *);
	println;
	IF (editnamestart # 0) & (interaction > 0) THEN
		(*calledit(strpool, editnamestart, editnamelength, editline)*)
	END (* IF *);
END closefilesandterminate;


PROCEDURE badness*(t, s : scaled) : halfword;
VAR
	r : LONGINT;
BEGIN
	Debug("TG.badness");
	IF t = 0 THEN
		RETURN 0
	ELSE
		IF s <= 0 THEN
			RETURN 10000
		ELSE
			IF t <= 7230584 THEN
				r := (t*297) DIV s
			ELSE
				IF s >= 1663497 THEN
					r := t DIV (s DIV 297)
				ELSE
					r := t
				END (* IF *)
			END (* IF *);
			IF r > 1290 THEN
				RETURN 10000
			ELSE
				RETURN (r*r*r+131072) DIV 262144
			END (* IF *);
		END (* IF *)
	END (* IF *);
END badness;

PROCEDURE half*(x : LONGINT) : LONGINT;
BEGIN
	Debug("TG.half");
	IF ODD(x) THEN
		RETURN (x+1) DIV 2
	ELSE
		RETURN x DIV 2
	END (* IF *);
END half;

PROCEDURE streqbuf*(s : strnumber; k : LONGINT) : BOOLEAN;
(* LABEL : 45 *)
VAR
	j : poolpointer;
	result : BOOLEAN;
BEGIN
	Debug("TG.streqbuf");
	j := strstart[s];
	WHILE j < strstart[s+1] DO
		IF strpool[j] # buffer[k] THEN
			result := FALSE;
			Debug("streqbuf:  FALSE");
			RETURN result	(* GOTO 45 *)
		END (* IF *);
		INC(j);
		INC(k);
	END (* WHILE *);
	result := TRUE;
	Debug("streqbuf:  TRUE");
(* 45 :  *)
	RETURN result
END streqbuf;

PROCEDURE streqstr*(s, t : strnumber) : BOOLEAN;
(* LABEL : 45 *)
VAR
	j, k : poolpointer;
	result : BOOLEAN;
BEGIN
	(*Debug("TG.streqstr");*)
	result := FALSE;
	IF (strstart[s+1]-strstart[s]) # (strstart[t+1]-strstart[t]) THEN
		RETURN result	(* GOTO 45 *)
	END (* IF *);
	j := strstart[s];
	k := strstart[t];
	WHILE j < strstart[s+1] DO
		IF strpool[j] # strpool[k] THEN
			RETURN result	(* GOTO 45 *)
		END (* IF *);
		INC(j);
		INC(k);
	END (* WHILE *);
	result := TRUE;
(* 45 :  *)
	RETURN result
END streqstr;

PROCEDURE println*;
BEGIN
	(*Debug("TG.println");*)
	CASE selector OF
			19 : 	termwriteln;
						writeln(logfilerider);	(*writeln(logfile)*)
						termoffset := 0;
						fileoffset := 0;
		| 18 : 	writeln(logfilerider);	(*writeln(logfile)*)
					fileoffset := 0;
		| 17 : 	termwriteln;
					termoffset := 0;
		| 16, 20, 21 : 
	ELSE
		writeln(writefilerider[selector])	(*writeln(writefile[selector])*)
	END (* CASE *);
END println;

PROCEDURE printchar*(s : ASCIIcode);
(* LABEL : 10 *)
BEGIN
	(*Debug("TG.printchar");*)
	IF s = eqtb[12712-1].int THEN
		IF selector < 20 THEN
			println;
			RETURN	(* GOTO 10 *)
		END (* IF *)
	END (* IF *);
	CASE selector OF
			19 : 	termwritechar(CHR(s));	(*write(stdout, xchr[s]);*)
						writechar(logfilerider, CHR(s));	(*write(logfile, xchr[s]);*)
						INC(termoffset);
						INC(fileoffset);
						IF termoffset = maxprintline THEN
							termwriteln;
							termoffset := 0;
						END (* IF *);
						IF fileoffset = maxprintline THEN
							writeln(logfilerider);	(*writeln(logfile)*)
							fileoffset := 0;
						END (* IF *);
		| 18 :	writechar(logfilerider, CHR(s));	(*write(logfile, xchr[s]);*)
					INC(fileoffset);
					IF fileoffset = maxprintline THEN
						println
					END (* IF *);
		| 17 : 	termwritechar(CHR(s));	(*write(stdout, xchr[s]);*)
					INC(termoffset);
					IF termoffset = maxprintline THEN
						println
					END (* IF *);
		| 16 : 
		| 20 : 	IF tally < trickcount THEN
						trickbuf[tally MOD errorline] := s
					END (* IF *)
		| 21 : 	IF poolptr < poolsize THEN
						strpool[poolptr] := s;
						INC(poolptr);
					END (* IF *);
	ELSE
		writechar(writefilerider[selector], CHR(s))	(*write(writefile[selector], xchr[s])*)
	END (* CASE *);
	INC(tally);
(* 10 :  *)
END printchar;

PROCEDURE print*(s : LONGINT);
(* LABEL : 10 *)
VAR
	j : poolpointer;
	nl : LONGINT;
BEGIN
	(*Debug("TG.print");*)
	IF s >= strptr THEN
		s := 259
	ELSE
		IF s < 256 THEN
			IF s < 0 THEN
				s := 259
			ELSE
				IF selector > 20 THEN
					printchar(s);
					RETURN	(* GOTO 10 *)
				END (* IF *);
				IF (s = eqtb[12712-1].int) THEN
					IF selector < 20 THEN
						println;
						RETURN	(* GOTO 10 *)
					END (* IF *)
				END (* IF *);
				nl := eqtb[12712-1].int;
				eqtb[12712-1].int := -1;
				j := strstart[s];
				WHILE j < strstart[s+1] DO
					printchar(strpool[j]);
					INC(j);
				END (* WHILE *);
				eqtb[12712-1].int := nl;
				RETURN	(* GOTO 10 *)
			END (* IF *)
		END (* IF *)
	END (* IF *);
	j := strstart[s];
	WHILE j < strstart[s+1] DO
		printchar(strpool[j]);
		INC(j);
	END (* WHILE *);
(* 10 :  *)
END print;

PROCEDURE slowprint*(s : LONGINT);
VAR
	j : poolpointer;
BEGIN
	Debug("TG.slowprint");
	IF (s >= strptr) OR (s < 256) THEN
		print(s)
	ELSE
		j := strstart[s];
		WHILE j < strstart[s+1] DO
			print(strpool[j]);
			INC(j);
		END (* WHILE *);
	END (* IF *);
END slowprint;

PROCEDURE printnl*(s : strnumber);
BEGIN
	(*Debug("TG.printnl");*)
	IF ((termoffset > 0) & (ODD(selector))) OR ((fileoffset > 0) & (selector >= 18)) THEN
		println
	END (* IF *);
	print(s);
END printnl;

PROCEDURE printesc*(s : strnumber);
VAR
	c : LONGINT;
BEGIN
	Debug("TG.printesc");
	c := eqtb[12708-1].int;
	IF c >= 0 THEN
		IF c < 256 THEN
			print(c)
		END (* IF *)
	END (* IF *);
	slowprint(s);
END printesc;

PROCEDURE printthedigs(k : eightbits);
BEGIN
	Debug("TG.printthedigs");
	WHILE k > 0 DO
		DEC(k);
		IF dig[k] < 10 THEN
			printchar(48+dig[k])
		ELSE
			printchar(55+dig[k])
		END (* IF *);
	END (* WHILE *);
END printthedigs;

PROCEDURE printint*(n : LONGINT);
VAR
	k : LONGINT;
	m : LONGINT;
BEGIN
	Debug("TG.printint");
	k := 0;
	IF n < 0 THEN
		printchar(45);
		IF n > -100000000 THEN
			n := -n
		ELSE
			m := -1-n;
			n := m DIV 10;
			m := (m MOD 10)+1;
			k := 1;
			IF m < 10 THEN
				dig[0] := m
			ELSE
				dig[0] := 0;
				INC(n);
			END (* IF *);
		END (* IF *);
	END (* IF *);
	REPEAT
		dig[k] := n MOD 10;
		n := n DIV 10;
		INC(k);
	UNTIL n = 0;
	printthedigs(k);
END printint;

PROCEDURE printtwo*(n : LONGINT);
BEGIN
	Debug("TG.printtwo");
	n := ABS(n) MOD 100;
	printchar(48+(n DIV 10));
	printchar(48+(n MOD 10));
END printtwo;

PROCEDURE printhex(n : LONGINT);
VAR
	k : LONGINT;
BEGIN
	Debug("TG.printhex");
	k := 0;
	printchar(34);
	REPEAT
		dig[k] := n MOD 16;
		n := n DIV 16;
		INC(k);
	UNTIL n = 0;
	printthedigs(k);
END printhex;

PROCEDURE printromanint*(n : LONGINT);
(* LABEL : 10 *)
VAR
	j, k : poolpointer;
	u, v : nonnegativeinteger;
BEGIN
	Debug("TG.printromanint");
	j := strstart[260];
	v := 1000;
	WHILE TRUE DO
		WHILE n >= v DO
			printchar(strpool[j]);
			n := n-v;
		END (* WHILE *);
		IF n <= 0 THEN
			RETURN	(* GOTO 10 *)
		END (* IF *);
		k := j+2;
		u := v DIV (strpool[k-1]-48);
		IF strpool[k-1] = 50 THEN
			k := k+2;
			u := u DIV (strpool[k-1]-48);
		END (* IF *);
		IF n+u >= v THEN
			printchar(strpool[k]);
			n := n+u;
		ELSE
			j := j+2;
			v := v DIV (strpool[j-1]-48);
		END (* IF *);
	END (* WHILE *);
(* 10 :  *)
END printromanint;

PROCEDURE printcurrentstring;
VAR
	j : poolpointer;
BEGIN
	Debug("TG.printcurrentstring");
	j := strstart[strptr];
	WHILE j < poolptr DO
		printchar(strpool[j]);
		INC(j);
	END (* WHILE *);
END printcurrentstring;

PROCEDURE printcs*(p : LONGINT);
BEGIN
	Debug("TG.printcs");
	IF p < 514 THEN
		IF p >= 257 THEN
			IF p = 513 THEN
				printesc(501);
				printesc(502);
			ELSE
				printesc(p-257);
				IF eqtb[11383+p-257-1].hh.rh = 11 THEN
					printchar(32)
				END (* IF *);
			END (* IF *)
		ELSE
			IF p < 1 THEN
				printesc(503)
			ELSE
				print(p-1)
			END (* IF *)
		END (* IF *)
	ELSE
		IF p >= 10281 THEN
			printesc(503)
		ELSE
			IF (hash[p-514].rh >= strptr) THEN
				printesc(504)
			ELSE
				printesc(hash[p-514].rh);
				printchar(32);
			END (* IF *)
		END (* IF *)
	END (* IF *);
END printcs;

PROCEDURE sprintcs*(p : halfword);
BEGIN
	Debug("TG.sprintcs");
	IF p < 514 THEN
		IF p < 257 THEN
			print(p-1)
		ELSE
			IF p < 513 THEN
				printesc(p-257)
			ELSE
				printesc(501);
				printesc(502);
			END (* IF *)
		END (* IF *)
	ELSE
		printesc(hash[p-514].rh)
	END (* IF *);
END sprintcs;

PROCEDURE printsize*(s : LONGINT);
BEGIN
	Debug("TG.printsize");
	IF s = 0 THEN
		printesc(409)
	ELSE
		IF s = 16 THEN
			printesc(410)
		ELSE
			printesc(411)
		END (* IF *)
	END (* IF *);
END printsize;

PROCEDURE printwritewhatsit(s : strnumber; p : halfword);
BEGIN
	Debug("TG.printwritewhatsit");
	printesc(s);
	IF mem[p+1].hh.lh < 16 THEN
		printint(mem[p+1].hh.lh)
	ELSE
		IF mem[p+1].hh.lh = 16 THEN
			printchar(42)
		ELSE
			printchar(45)
		END (* IF *)
	END (* IF *);
END printwritewhatsit;

PROCEDURE rounddecimals*(k : smallnumber) : scaled;
VAR
	a : LONGINT;
BEGIN
	Debug("TG.rounddecimals");
	a := 0;
	WHILE k > 0 DO
		DEC(k);
		a := (a+dig[k]*131072) DIV 10;
	END (* WHILE *);
	RETURN (a+1) DIV 2;
END rounddecimals;

PROCEDURE multandadd*(n : LONGINT; x, y, maxanswer : scaled) : scaled;
BEGIN
	Debug("TG.multandadd");
	IF n < 0 THEN
		x := -x;
		n := -n;
	END (* IF *);
	IF n = 0 THEN
		RETURN y
	ELSE
		IF ((x <= (maxanswer-y) DIV n) & (-x <= (maxanswer+y) DIV n)) THEN
			RETURN n*x+y
		ELSE
			aritherror := TRUE;
			RETURN 0;
		END (* IF *)
	END (* IF *);
END multandadd;

PROCEDURE xovern*(x : scaled; n : LONGINT) : scaled;
VAR
	result : LONGINT;
	negative : BOOLEAN;
BEGIN
	Debug("TG.xovern");
	negative := FALSE;
	IF n = 0 THEN
		aritherror := TRUE;
		texremainder := x;
		result := 0;	(*RETURN 0;*)
	ELSE
		IF n < 0 THEN
			x := -x;
			n := -n;
			negative := TRUE;
		END (* IF *);
		IF x >= 0 THEN
			texremainder := x MOD n;
			result := x DIV n;	(*RETURN x DIV n;*)
		ELSE
			texremainder := -((-x) MOD n);
			result := -((-x) DIV n);	(*RETURN -((-x) DIV n);*)
		END (* IF *);
	END (* IF *);
	IF negative THEN
		texremainder := -texremainder
	END (* IF *);
	RETURN result
END xovern;

PROCEDURE xnoverd*(x : scaled; n, d : LONGINT) : scaled;
VAR
	positive : BOOLEAN;
	t, u, v : nonnegativeinteger;
BEGIN
	Debug("TG.xnoverd");
	IF x >= 0 THEN
		positive := TRUE
	ELSE
		x := -x;
		positive := FALSE;
	END (* IF *);
	t := (x MOD 32768)*n;
	u := (x DIV 32768)*n+(t DIV 32768);
	v := (u MOD d)*32768+(t MOD 32768);
	IF u DIV d >= 32768 THEN
		aritherror := TRUE
	ELSE
		u := 32768*(u DIV d)+(v DIV d)
	END (* IF *);
	IF positive THEN
		texremainder := v MOD d;
		RETURN u;
	ELSE
		texremainder := -(v MOD d);
		RETURN -u;
	END (* IF *);
END xnoverd;

PROCEDURE showactivities*;
VAR
	p : LONGINT;
	m : LONGINT;
	a : memoryword;
	q, r : halfword;
	t : LONGINT;
BEGIN
	Debug("TG.showactivities");
	nest[nestptr] := curlist;
	printnl(335);
	println;
	FOR p := nestptr TO 0 BY -1  DO
		m := nest[p].modefield;
		a := nest[p].auxfield;
		printnl(360);
		printmode(m);
		print(361);
		printint(ABS(nest[p].mlfield));
		IF m = 102 THEN
			IF nest[p].pgfield # 8585216 THEN
				print(362);
				printint(nest[p].pgfield MOD 65536);
				print(363);
				printint(nest[p].pgfield DIV 4194304);
				printchar(44);
				printint((nest[p].pgfield DIV 65536) MOD 64);
				printchar(41);
			END (* IF *)
		END (* IF *);
		IF nest[p].mlfield < 0 THEN
			print(364)
		END (* IF *);
		IF p = 0 THEN
			IF memtop-2 # pagetail THEN
				printnl(974);
				IF outputactive THEN
					print(975)
				END (* IF *);
				showbox(mem[memtop-2].hh.rh);
				IF pagecontents > 0 THEN
					printnl(976);
					printtotals;
					printnl(977);
					printscaled(pagesofar[0]);
					r := mem[memtop].hh.rh;
					WHILE r # memtop DO
						println;
						printesc(327);
						t := mem[r].hh.b1;
						printint(t);
						print(978);
						t := xovern(mem[r+3].int, 1000)*eqtb[12718+t-1].int;
						printscaled(t);
						IF mem[r].hh.b0 = 1 THEN
							q := memtop-2;
							t := 0;
							REPEAT
								q := mem[q].hh.rh;
								IF (mem[q].hh.b0 = 3) & (mem[q].hh.b1 = mem[r].hh.b1) THEN
									INC(t)
								END (* IF *);
							UNTIL q = mem[r+1].hh.lh;
							print(979);
							printint(t);
							print(980);
						END (* IF *);
						r := mem[r].hh.rh;
					END (* WHILE *);
				END (* IF *);
			END (* IF *);
			IF mem[memtop-1].hh.rh # 0 THEN
				printnl(365)
			END (* IF *);
		END (* IF *);
		showbox(mem[nest[p].headfield].hh.rh);
		CASE ABS(m) DIV (101) OF
			0 : 			printnl(366);
			IF a.int <= -65536000 THEN
				print(367)
			ELSE
				printscaled(a.int)
			END (* IF *);
			IF nest[p].pgfield # 0 THEN
				print(368);
				printint(nest[p].pgfield);
				print(369);
				IF nest[p].pgfield # 1 THEN
					printchar(115)
				END (* IF *);
			END (* IF *);
			| 			1 : 			printnl(370);
			printint(a.hh.lh);
			IF m > 0 THEN
				IF a.hh.rh > 0 THEN
					print(371);
					printint(a.hh.rh);
				END (* IF *)
			END (* IF *);
			| 			2 : 			IF a.int # 0 THEN
				print(372);
				showbox(a.int);
			END (* IF *)
		END (* CASE *);
	END (* FOR *);
END showactivities;

PROCEDURE printscaled*(s : scaled);
VAR
	delta : scaled;
BEGIN
	Debug("TG.printscaled");
	IF s < 0 THEN
		printchar(45);
		s := -s;
	END (* IF *);
	printint(s DIV 65536);
	printchar(46);
	s := 10*(s MOD 65536)+5;
	delta := 10;
	REPEAT
		IF delta > 65536 THEN
			s := s-17232
		END (* IF *);
		printchar(48+(s DIV 65536));
		s := 10*(s MOD 65536);
		delta := delta*10;
	UNTIL s <= delta;
END printscaled;

PROCEDURE freenode*(p : halfword; s : halfword);
VAR
	q : halfword;
BEGIN
	Debug("TG.freenode");
	mem[p].hh.lh := s;
	mem[p].hh.rh := 262143;
	q := mem[rover+1].hh.lh;
	mem[p+1].hh.lh := q;
	mem[p+1].hh.rh := rover;
	mem[rover+1].hh.lh := p;
	mem[q+1].hh.rh := p;
END freenode;

PROCEDURE flushlist*(p : halfword);
VAR
	q, r : halfword;
BEGIN
	Debug("TG.flushlist");
	DebugPrintValue("flushlist:  p=", p);
	IF p # 0 THEN
		r := p;
		REPEAT
			q := r;
			r := mem[r].hh.rh;
		UNTIL r = 0;
		mem[q].hh.rh := avail;
		avail := p;
	END (* IF *);
END flushlist;

PROCEDURE deletetokenref*(p : halfword);
BEGIN
	Debug("TG.deletetokenref");
	IF mem[p].hh.lh = 0 THEN
		flushlist(p)
	ELSE
		DEC(mem[p].hh.lh)
	END (* IF *);
END deletetokenref;

PROCEDURE deleteglueref*(p : halfword);
BEGIN
	Debug("TG.deleteglueref");
	IF mem[p].hh.rh = 0 THEN
		freenode(p, 4)
	ELSE
		DEC(mem[p].hh.rh)
	END (* IF *);
END deleteglueref;

PROCEDURE printmode*(m : LONGINT);
BEGIN
	Debug("TG.printmode");
	IF m > 0 THEN
		CASE m DIV (101) OF
			0 : 			print(352)
			| 			1 : 			print(353)
			| 			2 : 			print(354)
		END (* CASE *)
	ELSE
		IF m = 0 THEN
			print(355)
		ELSE
			CASE (-m) DIV (101) OF
				0 : 				print(356)
				| 				1 : 				print(357)
				| 				2 : 				print(340)
			END (* CASE *)
		END (* IF *)
	END (* IF *);
	print(358);
END printmode;

PROCEDURE showtokenlist*(p, q : LONGINT; l : LONGINT);
(* LABEL : 10 *)
VAR
	m, c : LONGINT;
	matchchr : ASCIIcode;
	n : ASCIIcode;
BEGIN
	Debug("TG.showtokenlist");
	matchchr := 35;
	n := 48;
	tally := 0;
	WHILE (p # 0) & (tally < l) DO
		IF p = q THEN
			firstcount := tally;
			trickcount := tally+1+errorline-halferrorline;
			IF trickcount < errorline THEN
				trickcount := errorline
			END (* IF *);
		END (* IF *);
		IF (p < himemmin) OR (p > memend) THEN
			printesc(307);
			RETURN	(* GOTO 10 *);
		END (* IF *);
		IF mem[p].hh.lh >= 4095 THEN
			printcs(mem[p].hh.lh-4095)
		ELSE
			m := mem[p].hh.lh DIV 256;
			c := mem[p].hh.lh MOD 256;
			IF mem[p].hh.lh < 0 THEN
				printesc(552)
			ELSE
				CASE m OF
					1, 2, 3, 4, 7, 8, 10, 11, 12 : 					print(c)
					| 					6 : 					print(c);
					print(c);
					| 					5 : 					print(matchchr);
					IF c <= 9 THEN
						printchar(c+48)
					ELSE
						printchar(33);
						RETURN	(* GOTO 10 *);
					END (* IF *);
					| 					13 : 					matchchr := c;
					print(c);
					INC(n);
					printchar(n);
					IF n > 57 THEN
						RETURN	(* GOTO 10 *)
					END (* IF *);
					| 					14 : 					print(553)
				ELSE
					printesc(552)
				END (* CASE *)
			END (* IF *);
		END (* IF *);
		p := mem[p].hh.rh;
	END (* WHILE *);
	IF p # 0 THEN
		printesc(551)
	END (* IF *);
(* 10 :  *)
END showtokenlist;

PROCEDURE tokenshow*(p : halfword);
BEGIN
	Debug("TG.tokenshow");
	IF p # 0 THEN
		showtokenlist(mem[p].hh.rh, 0, 10000000)
	END (* IF *);
END tokenshow;

PROCEDURE printmeaning*;
BEGIN
	Debug("TG.printmeaning");
	printcmdchr(curcmd, curchr);
	IF curcmd >= 111 THEN
		printchar(58);
		println;
		tokenshow(curchr);
	ELSE
		IF curcmd = 110 THEN
			printchar(58);
			println;
			tokenshow(curmark[curchr]);
		END (* IF *)
	END (* IF *);
END printmeaning;

PROCEDURE runaway*;
VAR
	p : halfword;
BEGIN
	Debug("TG.runaway");
	IF scannerstatus > 1 THEN
		printnl(566);
		CASE scannerstatus OF
			2 : 			print(567);
			p := defref;
			| 			3 : 			print(568);
			p := memtop-3;
			| 			4 : 			print(569);
			p := memtop-4;
			| 			5 : 			print(570);
			p := defref;
		END (* CASE *);
		printchar(63);
		println;
		showtokenlist(mem[p].hh.rh, 0, errorline-10);
	END (* IF *);
END runaway;

PROCEDURE showcontext*;
(* LABEL : 30 *)
VAR
	oldsetting : LONGINT;
	nn : LONGINT;
	bottomline : BOOLEAN;
	i : LONGINT;
	j : LONGINT;
	l : LONGINT;
	m : LONGINT;
	n : LONGINT;
	p : LONGINT;
	q : LONGINT;
BEGIN
	Debug("TG.showcontext");
	baseptr := inputptr;
	inputstack[baseptr] := curinput;
	nn := -1;
	bottomline := FALSE;
LOOP
	WHILE TRUE DO
		curinput := inputstack[baseptr];
		IF (curinput.statefield # 0) THEN
			IF (curinput.namefield > 17) OR (baseptr = 0) THEN
				bottomline := TRUE
			END (* IF *)
		END (* IF *);
		IF (baseptr = inputptr) OR bottomline OR (nn < eqtb[12717-1].int) THEN
			IF (baseptr = inputptr) OR (curinput.statefield # 0) OR (curinput.indexfield # 3) OR (curinput.locfield # 0) THEN
				tally := 0;
				oldsetting := selector;
				IF curinput.statefield # 0 THEN
					IF curinput.namefield <= 17 THEN
						IF (curinput.namefield = 0) THEN
							IF baseptr = 0 THEN
								printnl(571)
							ELSE
								printnl(572)
							END (* IF *)
						ELSE
							printnl(573);
							IF curinput.namefield = 17 THEN
								printchar(42)
							ELSE
								printint(curinput.namefield-1)
							END (* IF *);
							printchar(62);
						END (* IF *)
					ELSE
						printnl(574);
						printint(line);
					END (* IF *);
					printchar(32);
					l := tally;
					tally := 0;
					selector := 20;
					trickcount := 1000000;
					IF buffer[curinput.limitfield] = eqtb[12711-1].int THEN
						j := curinput.limitfield
					ELSE
						j := curinput.limitfield+1
					END (* IF *);
					IF j > 0 THEN
						FOR i := curinput.startfield TO j-1 DO
							IF i = curinput.locfield THEN
								firstcount := tally;
								trickcount := tally+1+errorline-halferrorline;
								IF trickcount < errorline THEN
									trickcount := errorline
								END (* IF *);
							END (* IF *);
							print(buffer[i]);
						END (* FOR *)
					END (* IF *);
				ELSE
					CASE curinput.indexfield OF
							0 : 	printnl(575)
						| 1, 2 : 	printnl(576)
						| 3 : 	IF curinput.locfield = 0 THEN
										printnl(577)
									ELSE
										printnl(578)
									END (* IF *)
						| 4 : 	printnl(579)
						| 5 : 	println;
									printcs(curinput.namefield);
						| 6 : 	printnl(580)
						| 7 : 	printnl(581)
						| 8 : 	printnl(582)
						| 9 : 	printnl(583)
						| 10 : 	printnl(584)
						| 11 : 	printnl(585)
						| 12 : 	printnl(586)
						| 13 : 	printnl(587)
						| 14 : 	printnl(588)
						| 15 : 	printnl(589)
					ELSE
						printnl(63)
					END (* CASE *);
					l := tally;
					tally := 0;
					selector := 20;
					trickcount := 1000000;
					IF curinput.indexfield < 5 THEN
						showtokenlist(curinput.startfield, curinput.locfield, 100000)
					ELSE
						showtokenlist(mem[curinput.startfield].hh.rh, curinput.locfield, 100000)
					END (* IF *);
				END (* IF *);
				selector := oldsetting;
				IF trickcount = 1000000 THEN
					firstcount := tally;
					trickcount := tally+1+errorline-halferrorline;
					IF trickcount < errorline THEN
						trickcount := errorline
					END (* IF *);
				END (* IF *);
				IF tally < trickcount THEN
					m := tally-firstcount
				ELSE
					m := trickcount-firstcount
				END (* IF *);
				IF l+firstcount <= halferrorline THEN
					p := 0;
					n := l+firstcount;
				ELSE
					print(275);
					p := l+firstcount-halferrorline+3;
					n := halferrorline;
				END (* IF *);
				FOR q := p TO firstcount-1 DO
					printchar(trickbuf[q MOD errorline])
				END (* FOR *);
				println;
				FOR q := 1 TO n DO
					printchar(32)
				END (* FOR *);
				IF m+n <= errorline THEN
					p := firstcount+m
				ELSE
					p := firstcount+(errorline-n-3)
				END (* IF *);
				FOR q := firstcount TO p-1 DO
					printchar(trickbuf[q MOD errorline])
				END (* FOR *);
				IF m+n > errorline THEN
					print(275)
				END (* IF *);
				INC(nn);
			END (* IF *);
		ELSE
			IF nn = eqtb[12717-1].int THEN
				printnl(275);
				INC(nn);
			END (* IF *)
		END (* IF *);
		IF bottomline THEN
			EXIT	(* GOTO 30 *)
		END (* IF *);
		DEC(baseptr);
	END (* WHILE *);
END; (* LOOP *)
(* 30 :  *)
	curinput := inputstack[inputptr];
END showcontext;

PROCEDURE shortdisplay*(p : LONGINT);
VAR
	n : LONGINT;
BEGIN
	Debug("TG.shortdisplay");
	WHILE p > memmin DO
		IF (p >= himemmin) THEN
			IF p <= memend THEN
				IF mem[p].hh.b0 # fontinshortdisplay THEN
					IF (mem[p].hh.b0 > fontmax) THEN
						printchar(42)
					ELSE
						printesc(hash[10024+mem[p].hh.b0-514].rh)
					END (* IF *);
					printchar(32);
					fontinshortdisplay := mem[p].hh.b0;
				END (* IF *);
				print(mem[p].hh.b1);
			END (* IF *);
		ELSE
			CASE mem[p].hh.b0 OF
					0, 1, 3, 8, 4, 5, 13 : 	print(306)
				| 2 : 	printchar(124)
				| 10 : 	IF mem[p+1].hh.lh # 0 THEN
								printchar(32)
							END (* IF *)
				| 9 : 	printchar(36)
				| 6 : 	shortdisplay(mem[p+1].hh.rh)
				| 7 : 	shortdisplay(mem[p+1].hh.lh);
							shortdisplay(mem[p+1].hh.rh);
							n := mem[p].hh.b1;
							WHILE n > 0 DO
								IF mem[p].hh.rh # 0 THEN
									p := mem[p].hh.rh
								END (* IF *);
								DEC(n);
							END (* WHILE *);
			ELSE
			END (* CASE *)
		END (* IF *);
		p := mem[p].hh.rh;
	END (* WHILE *);
END shortdisplay;

PROCEDURE printfontandchar(p : LONGINT);
BEGIN
	Debug("TG.printfontandchar");
	IF p > memend THEN
		printesc(307)
	ELSE
		IF (mem[p].hh.b0 > fontmax) THEN
			printchar(42)
		ELSE
			printesc(hash[10024+mem[p].hh.b0-514].rh)
		END (* IF *);
		printchar(32);
		print(mem[p].hh.b1);
	END (* IF *);
END printfontandchar;

PROCEDURE printmark(p : LONGINT);
BEGIN
	Debug("TG.printmark");
	printchar(123);
	IF (p < himemmin) OR (p > memend) THEN
		printesc(307)
	ELSE
		showtokenlist(mem[p].hh.rh, 0, maxprintline-10)
	END (* IF *);
	printchar(125);
END printmark;

PROCEDURE printruledimen(d : scaled);
BEGIN
	Debug("TG.printruledimen");
	IF (d = -1073741824) THEN
		printchar(42)
	ELSE
		printscaled(d)
	END (* IF *);
END printruledimen;

PROCEDURE printglue(d : scaled; order : LONGINT; s : strnumber);
BEGIN
	Debug("TG.printglue");
	printscaled(d);
	IF (order < 0) OR (order > 3) THEN
		print(308)
	ELSE
		IF order > 0 THEN
			print(309);
			WHILE order > 1 DO
				printchar(108);
				DEC(order);
			END (* WHILE *);
		ELSE
			IF s # 0 THEN
				print(s)
			END (* IF *)
		END (* IF *)
	END (* IF *);
END printglue;

PROCEDURE printspec*(p : LONGINT; s : strnumber);
BEGIN
	Debug("TG.printspec");
	IF (p < memmin) OR (p >= lomemmax) THEN
		printchar(42)
	ELSE
		printscaled(mem[p+1].int);
		IF s # 0 THEN
			print(s)
		END (* IF *);
		IF mem[p+2].int # 0 THEN
			print(310);
			printglue(mem[p+2].int, mem[p].hh.b0, s);
		END (* IF *);
		IF mem[p+3].int # 0 THEN
			print(311);
			printglue(mem[p+3].int, mem[p].hh.b1, s);
		END (* IF *);
	END (* IF *);
END printspec;

PROCEDURE printfamandchar(p : halfword);
BEGIN
	Debug("TG.printfamandchar");
	printesc(461);
	printint(mem[p].hh.b0);
	printchar(32);
	print(mem[p].hh.b1);
END printfamandchar;

PROCEDURE printdelimiter(p : halfword);
VAR
	a : LONGINT;
BEGIN
	Debug("TG.printdelimiter");
	a := mem[p].qqqq.b0*256+mem[p].qqqq.b1;
	a := a*4096+mem[p].qqqq.b2*256+mem[p].qqqq.b3;
	IF a < 0 THEN
		printint(a)
	ELSE
		printhex(a)
	END (* IF *);
END printdelimiter;

PROCEDURE printsubsidiarydata(p : halfword; c : ASCIIcode);
BEGIN
	Debug("TG.printsubsidiarydata");
	IF (poolptr-strstart[strptr]) >= depththreshold THEN
		IF mem[p].hh.rh # 0 THEN
			print(312)
		END (* IF *);
	ELSE
		strpool[poolptr] := c;
		INC(poolptr);
		tempptr := p;
		CASE mem[p].hh.rh OF
			1 : 			println;
			printcurrentstring;
			printfamandchar(p);
			| 			2 : 			showinfo
			| 			3 : 			IF mem[p].hh.lh = 0 THEN
				println;
				printcurrentstring;
				print(854);
			ELSE
				showinfo
			END (* IF *)
		ELSE

		END (* CASE *);
		DEC(poolptr);
	END (* IF *);
END printsubsidiarydata;

PROCEDURE shownodelist(p : LONGINT);
(* LABEL : 10 *)
VAR
	n : LONGINT;
	g : glueratio;
BEGIN
	Debug("TG.shownodelist");
	IF (poolptr-strstart[strptr]) > depththreshold THEN
		IF p > 0 THEN
			print(312)
		END (* IF *);
		RETURN	(* GOTO 10 *)
	END (* IF *);
	n := 0;
	WHILE p > memmin DO
		println;
		printcurrentstring;
		IF p > memend THEN
			print(313);
			RETURN	(* GOTO 10 *)
		END (* IF *);
		INC(n);
		IF n > breadthmax THEN
			print(314);
			RETURN	(* GOTO 10 *)
		END (* IF *);
		IF (p >= himemmin) THEN
			printfontandchar(p)
		ELSE
			CASE mem[p].hh.b0 OF
				0, 1, 13 : 				IF mem[p].hh.b0 = 0 THEN
					printesc(104)
				ELSE
					IF mem[p].hh.b0 = 1 THEN
						printesc(118)
					ELSE
						printesc(316)
					END (* IF *)
				END (* IF *);
				print(317);
				printscaled(mem[p+3].int);
				printchar(43);
				printscaled(mem[p+2].int);
				print(318);
				printscaled(mem[p+1].int);
				IF mem[p].hh.b0 = 13 THEN
					IF mem[p].hh.b1 # 0 THEN
						print(284);
						printint(mem[p].hh.b1+1);
						print(320);
					END (* IF *);
					IF mem[p+6].int # 0 THEN
						print(321);
						printglue(mem[p+6].int, mem[p+5].hh.b1, 0);
					END (* IF *);
					IF mem[p+4].int # 0 THEN
						print(322);
						printglue(mem[p+4].int, mem[p+5].hh.b0, 0);
					END (* IF *);
				ELSE
					g := mem[p+6].gr;
					IF (g # 0.0) & (mem[p+5].hh.b0 # 0) THEN
						print(323);
						IF mem[p+5].hh.b0 = 2 THEN
							print(324)
						END (* IF *);
						IF ABS(g) > 20000.0 THEN
							IF g > 0.0 THEN
								printchar(62)
							ELSE
								print(325)
							END (* IF *);
							printglue(20000*65536, mem[p+5].hh.b1, 0);
						ELSE
							printglue(round(65536*g), mem[p+5].hh.b1, 0)
						END (* IF *);
					END (* IF *);
					IF mem[p+4].int # 0 THEN
						print(319);
						printscaled(mem[p+4].int);
					END (* IF *);
				END (* IF *);
				strpool[poolptr] := 46;
				INC(poolptr);
				shownodelist(mem[p+5].hh.rh);
				DEC(poolptr);
				| 				2 : 				printesc(326);
				printruledimen(mem[p+3].int);
				printchar(43);
				printruledimen(mem[p+2].int);
				print(318);
				printruledimen(mem[p+1].int);
				| 				3 : 				printesc(327);
				printint(mem[p].hh.b1);
				print(328);
				printscaled(mem[p+3].int);
				print(329);
				printspec(mem[p+4].hh.rh, 0);
				printchar(44);
				printscaled(mem[p+2].int);
				print(330);
				printint(mem[p+1].int);
				strpool[poolptr] := 46;
				INC(poolptr);
				shownodelist(mem[p+4].hh.lh);
				DEC(poolptr);
				| 				8 : 				CASE mem[p].hh.b1 OF
					0 : 					printwritewhatsit(1279, p);
					printchar(61);
					printfilename(mem[p+1].hh.rh, mem[p+2].hh.lh, mem[p+2].hh.rh);
					| 					1 : 					printwritewhatsit(591, p);
					printmark(mem[p+1].hh.rh);
					| 					2 : 					printwritewhatsit(1280, p)
					| 					3 : 					printesc(1281);
					printmark(mem[p+1].hh.rh);
					| 					4 : 					printesc(1283);
					printint(mem[p+1].hh.rh);
					print(1286);
					printint(mem[p+1].hh.b0);
					printchar(44);
					printint(mem[p+1].hh.b1);
					printchar(41);
				ELSE
					print(1287)
				END (* CASE *)
				| 				10 : 				IF mem[p].hh.b1 >= 100 THEN
					printesc(335);
					IF mem[p].hh.b1 = 101 THEN
						printchar(99)
					ELSE
						IF mem[p].hh.b1 = 102 THEN
							printchar(120)
						END (* IF *)
					END (* IF *);
					print(336);
					printspec(mem[p+1].hh.lh, 0);
					strpool[poolptr] := 46;
					INC(poolptr);
					shownodelist(mem[p+1].hh.rh);
					DEC(poolptr);
				ELSE
					printesc(331);
					IF mem[p].hh.b1 # 0 THEN
						printchar(40);
						IF mem[p].hh.b1 < 98 THEN
							printskipparam(mem[p].hh.b1-1)
						ELSE
							IF mem[p].hh.b1 = 98 THEN
								printesc(332)
							ELSE
								printesc(333)
							END (* IF *)
						END (* IF *);
						printchar(41);
					END (* IF *);
					IF mem[p].hh.b1 # 98 THEN
						printchar(32);
						IF mem[p].hh.b1 < 98 THEN
							printspec(mem[p+1].hh.lh, 0)
						ELSE
							printspec(mem[p+1].hh.lh, 334)
						END (* IF *);
					END (* IF *);
				END (* IF *)
				| 				11 : 				IF mem[p].hh.b1 # 99 THEN
					printesc(337);
					IF mem[p].hh.b1 # 0 THEN
						printchar(32)
					END (* IF *);
					printscaled(mem[p+1].int);
					IF mem[p].hh.b1 = 2 THEN
						print(338)
					END (* IF *);
				ELSE
					printesc(339);
					printscaled(mem[p+1].int);
					print(334);
				END (* IF *)
				| 				9 : 				printesc(340);
				IF mem[p].hh.b1 = 0 THEN
					print(341)
				ELSE
					print(342)
				END (* IF *);
				IF mem[p+1].int # 0 THEN
					print(343);
					printscaled(mem[p+1].int);
				END (* IF *);
				| 				6 : 				printfontandchar(p+1);
				print(344);
				IF mem[p].hh.b1 > 1 THEN
					printchar(124)
				END (* IF *);
				fontinshortdisplay := mem[p+1].hh.b0;
				shortdisplay(mem[p+1].hh.rh);
				IF ODD(mem[p].hh.b1) THEN
					printchar(124)
				END (* IF *);
				printchar(41);
				| 				12 : 				printesc(345);
				printint(mem[p+1].int);
				| 				7 : 				printesc(346);
				IF mem[p].hh.b1 > 0 THEN
					print(347);
					printint(mem[p].hh.b1);
				END (* IF *);
				strpool[poolptr] := 46;
				INC(poolptr);
				shownodelist(mem[p+1].hh.lh);
				DEC(poolptr);
				strpool[poolptr] := 124;
				INC(poolptr);
				shownodelist(mem[p+1].hh.rh);
				DEC(poolptr);
				| 				4 : 				printesc(348);
				printmark(mem[p+1].int);
				| 				5 : 				printesc(349);
				strpool[poolptr] := 46;
				INC(poolptr);
				shownodelist(mem[p+1].int);
				DEC(poolptr);
				| 				14 : 				printstyle(mem[p].hh.b1)
				| 				15 : 				printesc(522);
				strpool[poolptr] := 68;
				INC(poolptr);
				shownodelist(mem[p+1].hh.lh);
				DEC(poolptr);
				strpool[poolptr] := 84;
				INC(poolptr);
				shownodelist(mem[p+1].hh.rh);
				DEC(poolptr);
				strpool[poolptr] := 83;
				INC(poolptr);
				shownodelist(mem[p+2].hh.lh);
				DEC(poolptr);
				strpool[poolptr] := 115;
				INC(poolptr);
				shownodelist(mem[p+2].hh.rh);
				DEC(poolptr);
				| 				16, 17, 18, 19, 20, 21, 22, 23, 24, 27, 26, 29, 28, 30, 31 : 				CASE mem[p].hh.b0 OF
					16 : 					printesc(860)
					| 					17 : 					printesc(861)
					| 					18 : 					printesc(862)
					| 					19 : 					printesc(863)
					| 					20 : 					printesc(864)
					| 					21 : 					printesc(865)
					| 					22 : 					printesc(866)
					| 					23 : 					printesc(867)
					| 					27 : 					printesc(868)
					| 					26 : 					printesc(869)
					| 					29 : 					printesc(536)
					| 					24 : 					printesc(530);
					printdelimiter(p+4);
					| 					28 : 					printesc(505);
					printfamandchar(p+4);
					| 					30 : 					printesc(870);
					printdelimiter(p+1);
					| 					31 : 					printesc(871);
					printdelimiter(p+1);
				END (* CASE *);
				IF mem[p].hh.b1 # 0 THEN
					IF mem[p].hh.b1 = 1 THEN
						printesc(872)
					ELSE
						printesc(873)
					END (* IF *)
				END (* IF *);
				IF mem[p].hh.b0 < 30 THEN
					printsubsidiarydata(p+1, 46)
				END (* IF *);
				printsubsidiarydata(p+2, 94);
				printsubsidiarydata(p+3, 95);
				| 				25 : 				printesc(874);
				IF mem[p+1].int = 1073741824 THEN
					print(875)
				ELSE
					printscaled(mem[p+1].int)
				END (* IF *);
				IF (mem[p+4].qqqq.b0 # 0) OR (mem[p+4].qqqq.b1 # 0) OR (mem[p+4].qqqq.b2 # 0) OR (mem[p+4].qqqq.b3 # 0) THEN
					print(876);
					printdelimiter(p+4);
				END (* IF *);
				IF (mem[p+5].qqqq.b0 # 0) OR (mem[p+5].qqqq.b1 # 0) OR (mem[p+5].qqqq.b2 # 0) OR (mem[p+5].qqqq.b3 # 0) THEN
					print(877);
					printdelimiter(p+5);
				END (* IF *);
				printsubsidiarydata(p+2, 92);
				printsubsidiarydata(p+3, 47);
			ELSE
				print(315)
			END (* CASE *)
		END (* IF *);
		p := mem[p].hh.rh;
	END (* WHILE *);
(* 10 :  *)
END shownodelist;

PROCEDURE showbox*(p : halfword);
BEGIN
	Debug("TG.showbox");
	depththreshold := eqtb[12688-1].int;
	breadthmax := eqtb[12687-1].int;
	IF breadthmax <= 0 THEN
		breadthmax := 5
	END (* IF *);
	IF poolptr+depththreshold >= poolsize THEN
		depththreshold := poolsize-poolptr-1
	END (* IF *);
	shownodelist(p);
	println;
END showbox;

PROCEDURE printskipparam(n : LONGINT);
BEGIN
	Debug("TG.printskipparam");
	CASE n OF
		0 : 		printesc(373)
		| 		1 : 		printesc(374)
		| 		2 : 		printesc(375)
		| 		3 : 		printesc(376)
		| 		4 : 		printesc(377)
		| 		5 : 		printesc(378)
		| 		6 : 		printesc(379)
		| 		7 : 		printesc(380)
		| 		8 : 		printesc(381)
		| 		9 : 		printesc(382)
		| 		10 : 		printesc(383)
		| 		11 : 		printesc(384)
		| 		12 : 		printesc(385)
		| 		13 : 		printesc(386)
		| 		14 : 		printesc(387)
		| 		15 : 		printesc(388)
		| 		16 : 		printesc(389)
		| 		17 : 		printesc(390)
	ELSE
		print(391)
	END (* CASE *);
END printskipparam;

PROCEDURE printparam(n : LONGINT);
BEGIN
	Debug("TG.printparam");
	CASE n OF
		0 : 		printesc(417)
		| 		1 : 		printesc(418)
		| 		2 : 		printesc(419)
		| 		3 : 		printesc(420)
		| 		4 : 		printesc(421)
		| 		5 : 		printesc(422)
		| 		6 : 		printesc(423)
		| 		7 : 		printesc(424)
		| 		8 : 		printesc(425)
		| 		9 : 		printesc(426)
		| 		10 : 		printesc(427)
		| 		11 : 		printesc(428)
		| 		12 : 		printesc(429)
		| 		13 : 		printesc(430)
		| 		14 : 		printesc(431)
		| 		15 : 		printesc(432)
		| 		16 : 		printesc(433)
		| 		17 : 		printesc(434)
		| 		18 : 		printesc(435)
		| 		19 : 		printesc(436)
		| 		20 : 		printesc(437)
		| 		21 : 		printesc(438)
		| 		22 : 		printesc(439)
		| 		23 : 		printesc(440)
		| 		24 : 		printesc(441)
		| 		25 : 		printesc(442)
		| 		26 : 		printesc(443)
		| 		27 : 		printesc(444)
		| 		28 : 		printesc(445)
		| 		29 : 		printesc(446)
		| 		30 : 		printesc(447)
		| 		31 : 		printesc(448)
		| 		32 : 		printesc(449)
		| 		33 : 		printesc(450)
		| 		34 : 		printesc(451)
		| 		35 : 		printesc(452)
		| 		36 : 		printesc(453)
		| 		37 : 		printesc(454)
		| 		38 : 		printesc(455)
		| 		39 : 		printesc(456)
		| 		40 : 		printesc(457)
		| 		41 : 		printesc(458)
		| 		42 : 		printesc(459)
		| 		43 : 		printesc(460)
		| 		44 : 		printesc(461)
		| 		45 : 		printesc(462)
		| 		46 : 		printesc(463)
		| 		47 : 		printesc(464)
		| 		48 : 		printesc(465)
		| 		49 : 		printesc(466)
		| 		50 : 		printesc(467)
		| 		51 : 		printesc(468)
		| 		52 : 		printesc(469)
		| 		53 : 		printesc(470)
		| 		54 : 		printesc(471)
	ELSE
		print(472)
	END (* CASE *);
END printparam;

PROCEDURE printlengthparam(n : LONGINT);
BEGIN
	Debug("TG.printlengthparam");
	CASE n OF
		0 : 		printesc(475)
		| 		1 : 		printesc(476)
		| 		2 : 		printesc(477)
		| 		3 : 		printesc(478)
		| 		4 : 		printesc(479)
		| 		5 : 		printesc(480)
		| 		6 : 		printesc(481)
		| 		7 : 		printesc(482)
		| 		8 : 		printesc(483)
		| 		9 : 		printesc(484)
		| 		10 : 		printesc(485)
		| 		11 : 		printesc(486)
		| 		12 : 		printesc(487)
		| 		13 : 		printesc(488)
		| 		14 : 		printesc(489)
		| 		15 : 		printesc(490)
		| 		16 : 		printesc(491)
		| 		17 : 		printesc(492)
		| 		18 : 		printesc(493)
		| 		19 : 		printesc(494)
		| 		20 : 		printesc(495)
	ELSE
		print(496)
	END (* CASE *);
END printlengthparam;

PROCEDURE begindiagnostic*;
BEGIN
	Debug("TG.begindiagnostic");
	oldsetting := selector;
	IF (eqtb[12692-1].int <= 0) & (selector = 19) THEN
		DEC(selector);
		IF history = 0 THEN
			history := 1
		END (* IF *);
	END (* IF *);
END begindiagnostic;

PROCEDURE enddiagnostic*(blankline : BOOLEAN);
BEGIN
	Debug("TG.enddiagnostic");
	printnl(335);
	IF blankline THEN
		println
	END (* IF *);
	selector := oldsetting;
END enddiagnostic;

PROCEDURE writedvi*(a, b : dviindex);
VAR k : dviindex;
BEGIN (* writedvi *)
	Debug("TG.writedvi");
	FOR k := a TO b DO
		Files.Write(dvifilerider, SHORT(SHORT(dvibuf[k])))
		(* write(dvifile, dvibuf[k]) *)
	END (* FOR *)
END writedvi;

PROCEDURE dviswap*;
BEGIN
	Debug("TG.dviswap");
	IF dvilimit = dvibufsize THEN
		writedvi(0, halfbuf-1);
		dvilimit := halfbuf;
		dvioffset := dvioffset+dvibufsize;
		dviptr := 0;
	ELSE
		writedvi(halfbuf, dvibufsize-1);
		dvilimit := dvibufsize;
	END (* IF *);
	dvigone := dvigone+halfbuf;
END dviswap;

PROCEDURE dvifour*(x : LONGINT);
BEGIN
	Debug("TG.dvifour");
	DebugPrintValue("dvifour:  dviptr=", dviptr);
	IF x >= 0 THEN
		dvibuf[dviptr] := x DIV 16777216;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
	ELSE
		x := x+1073741824;
		x := x+1073741824;
		dvibuf[dviptr] := (x DIV 16777216)+128;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
	END (* IF *);
	x := x MOD 16777216;
	dvibuf[dviptr] := x DIV 65536;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	x := x MOD 65536;
	dvibuf[dviptr] := x DIV 256;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvibuf[dviptr] := x MOD 256;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
END dvifour;

PROCEDURE dvipop*(l : LONGINT);
BEGIN
	Debug("TG.dvipop");
	DebugPrintValue("dvipop:  dviptr=", dviptr);
	IF (l = dvioffset+dviptr) & (dviptr > 0) THEN
		DEC(dviptr)
	ELSE
		dvibuf[dviptr] := 142;
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
	END (* IF *);
END dvipop;

PROCEDURE dvifontdef*(f : internalfontnumber);
VAR
	k : poolpointer;
BEGIN
	Debug("TG.dvifontdef");
	dvibuf[dviptr] := 243;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvibuf[dviptr] := f-1;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvibuf[dviptr] := fontcheck[f].b0;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvibuf[dviptr] := fontcheck[f].b1;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvibuf[dviptr] := fontcheck[f].b2;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvibuf[dviptr] := fontcheck[f].b3;
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvifour(fontsize[f]);
	dvifour(fontdsize[f]);
	dvibuf[dviptr] := (strstart[fontarea[f]+1]-strstart[fontarea[f]]);
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	dvibuf[dviptr] := (strstart[fontname[f]+1]-strstart[fontname[f]]);
	INC(dviptr);
	IF dviptr = dvilimit THEN
		dviswap
	END (* IF *);
	DebugPrintValue("dvifontdef:  dviptr=", dviptr);
	DebugPrintValue("dvifontdef:  k=", strstart[fontarea[f]]);
	DebugPrintValue("dvifontdef:  for_end=", strstart[fontarea[f]+1]-1);
	FOR k := strstart[fontarea[f]] TO strstart[fontarea[f]+1]-1 DO
		dvibuf[dviptr] := strpool[k];
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
	END (* FOR *);
	DebugPrintValue("dvifontdef:  dviptr=", dviptr);
	DebugPrintValue("dvifontdef:  k=", strstart[fontname[f]]);
	DebugPrintValue("dvifontdef:  for_end=", strstart[fontname[f]+1]-1);
	FOR k := strstart[fontname[f]] TO strstart[fontname[f]+1]-1 DO
		dvibuf[dviptr] := strpool[k];
		INC(dviptr);
		IF dviptr = dvilimit THEN
			dviswap
		END (* IF *);
	END (* FOR *);
	DebugPrintValue("dvifontdef:  dviptr=", dviptr);
END dvifontdef;

PROCEDURE showinfo;
BEGIN
	Debug("TG.showinfo");
	shownodelist(mem[tempptr].hh.lh);
END showinfo;

PROCEDURE printstyle*(c : LONGINT);
BEGIN
	Debug("TG.printstyle");
	CASE c DIV 2 OF
		0 : 		printesc(855)
		| 		1 : 		printesc(856)
		| 		2 : 		printesc(857)
		| 		3 : 		printesc(858)
	ELSE
		print(859)
	END (* CASE *);
END printstyle;

PROCEDURE printcmdchr*(cmd : quarterword; chrcode : halfword);
BEGIN
	Debug("TG.printcmdchr");
	CASE cmd OF
		1 : 		print(554);
		print(chrcode);
		| 		2 : 		print(555);
		print(chrcode);
		| 		3 : 		print(556);
		print(chrcode);
		| 		6 : 		print(557);
		print(chrcode);
		| 		7 : 		print(558);
		print(chrcode);
		| 		8 : 		print(559);
		print(chrcode);
		| 		9 : 		print(560)
		| 		10 : 		print(561);
		print(chrcode);
		| 		11 : 		print(562);
		print(chrcode);
		| 		12 : 		print(563);
		print(chrcode);
		| 		75, 76 : 		IF chrcode < 10300 THEN
			printskipparam(chrcode-10282)
		ELSE
			IF chrcode < 10556 THEN
				printesc(392);
				printint(chrcode-10300);
			ELSE
				printesc(393);
				printint(chrcode-10556);
			END (* IF *)
		END (* IF *)
		| 		72 : 		IF chrcode >= 10822 THEN
			printesc(404);
			printint(chrcode-10822);
		ELSE
			CASE chrcode OF
				10813 : 				printesc(395)
				| 				10814 : 				printesc(396)
				| 				10815 : 				printesc(397)
				| 				10816 : 				printesc(398)
				| 				10817 : 				printesc(399)
				| 				10818 : 				printesc(400)
				| 				10819 : 				printesc(401)
				| 				10820 : 				printesc(402)
			ELSE
				printesc(403)
			END (* CASE *)
		END (* IF *)
		| 		73 : 		IF chrcode < 12718 THEN
			printparam(chrcode-12663)
		ELSE
			printesc(473);
			printint(chrcode-12718);
		END (* IF *)
		| 		74 : 		IF chrcode < 13251 THEN
			printlengthparam(chrcode-13230)
		ELSE
			printesc(497);
			printint(chrcode-13251);
		END (* IF *)
		| 		45 : 		printesc(505)
		| 		90 : 		printesc(506)
		| 		40 : 		printesc(507)
		| 		41 : 		printesc(508)
		| 		77 : 		printesc(516)
		| 		61 : 		printesc(509)
		| 		42 : 		printesc(528)
		| 		16 : 		printesc(510)
		| 		107 : 		printesc(501)
		| 		88 : 		printesc(515)
		| 		15 : 		printesc(511)
		| 		92 : 		printesc(512)
		| 		67 : 		printesc(502)
		| 		62 : 		printesc(513)
		| 		64 : 		printesc(32)
		| 		102 : 		printesc(514)
		| 		32 : 		printesc(517)
		| 		36 : 		printesc(518)
		| 		39 : 		printesc(519)
		| 		37 : 		printesc(327)
		| 		44 : 		printesc(47)
		| 		18 : 		printesc(348)
		| 		46 : 		printesc(520)
		| 		17 : 		printesc(521)
		| 		54 : 		printesc(522)
		| 		91 : 		printesc(523)
		| 		34 : 		printesc(524)
		| 		65 : 		printesc(525)
		| 		103 : 		printesc(526)
		| 		55 : 		printesc(332)
		| 		63 : 		printesc(527)
		| 		66 : 		printesc(530)
		| 		96 : 		printesc(531)
		| 		0 : 		printesc(532)
		| 		98 : 		printesc(533)
		| 		80 : 		printesc(529)
		| 		84 : 		printesc(405)
		| 		109 : 		printesc(534)
		| 		71 : 		printesc(404)
		| 		38 : 		printesc(349)
		| 		33 : 		printesc(535)
		| 		56 : 		printesc(536)
		| 		35 : 		printesc(537)
		| 		13 : 		printesc(594)
		| 		104 : 		IF chrcode = 0 THEN
			printesc(626)
		ELSE
			printesc(627)
		END (* IF *)
		| 		110 : 		CASE chrcode OF
			1 : 			printesc(629)
			| 			2 : 			printesc(630)
			| 			3 : 			printesc(631)
			| 			4 : 			printesc(632)
		ELSE
			printesc(628)
		END (* CASE *)
		| 		89 : 		IF chrcode = 0 THEN
			printesc(473)
		ELSE
			IF chrcode = 1 THEN
				printesc(497)
			ELSE
				IF chrcode = 2 THEN
					printesc(392)
				ELSE
					printesc(393)
				END (* IF *)
			END (* IF *)
		END (* IF *)
		| 		79 : 		IF chrcode = 1 THEN
			printesc(666)
		ELSE
			printesc(665)
		END (* IF *)
		| 		82 : 		IF chrcode = 0 THEN
			printesc(667)
		ELSE
			printesc(668)
		END (* IF *)
		| 		83 : 		IF chrcode = 1 THEN
			printesc(669)
		ELSE
			IF chrcode = 3 THEN
				printesc(670)
			ELSE
				printesc(671)
			END (* IF *)
		END (* IF *)
		| 		70 : 		CASE chrcode OF
			0 : 			printesc(672)
			| 			1 : 			printesc(673)
			| 			2 : 			printesc(674)
			| 			3 : 			printesc(675)
		ELSE
			printesc(676)
		END (* CASE *)
		| 		108 : 		CASE chrcode OF
			0 : 			printesc(732)
			| 			1 : 			printesc(733)
			| 			2 : 			printesc(734)
			| 			3 : 			printesc(735)
			| 			4 : 			printesc(736)
		ELSE
			printesc(737)
		END (* CASE *)
		| 		105 : 		CASE chrcode OF
			1 : 			printesc(754)
			| 			2 : 			printesc(755)
			| 			3 : 			printesc(756)
			| 			4 : 			printesc(757)
			| 			5 : 			printesc(758)
			| 			6 : 			printesc(759)
			| 			7 : 			printesc(760)
			| 			8 : 			printesc(761)
			| 			9 : 			printesc(762)
			| 			10 : 			printesc(763)
			| 			11 : 			printesc(764)
			| 			12 : 			printesc(765)
			| 			13 : 			printesc(766)
			| 			14 : 			printesc(767)
			| 			15 : 			printesc(768)
			| 			16 : 			printesc(769)
		ELSE
			printesc(753)
		END (* CASE *)
		| 		106 : 		IF chrcode = 2 THEN
			printesc(770)
		ELSE
			IF chrcode = 4 THEN
				printesc(771)
			ELSE
				printesc(772)
			END (* IF *)
		END (* IF *)
		| 		4 : 		IF chrcode = 256 THEN
			printesc(892)
		ELSE
			print(896);
			print(chrcode);
		END (* IF *)
		| 		5 : 		IF chrcode = 257 THEN
			printesc(893)
		ELSE
			printesc(894)
		END (* IF *)
		| 		81 : 		CASE chrcode OF
			0 : 			printesc(964)
			| 			1 : 			printesc(965)
			| 			2 : 			printesc(966)
			| 			3 : 			printesc(967)
			| 			4 : 			printesc(968)
			| 			5 : 			printesc(969)
			| 			6 : 			printesc(970)
		ELSE
			printesc(971)
		END (* CASE *)
		| 		14 : 		IF chrcode = 1 THEN
			printesc(1020)
		ELSE
			printesc(1019)
		END (* IF *)
		| 		26 : 		CASE chrcode OF
			4 : 			printesc(1021)
			| 			0 : 			printesc(1022)
			| 			1 : 			printesc(1023)
			| 			2 : 			printesc(1024)
		ELSE
			printesc(1025)
		END (* CASE *)
		| 		27 : 		CASE chrcode OF
			4 : 			printesc(1026)
			| 			0 : 			printesc(1027)
			| 			1 : 			printesc(1028)
			| 			2 : 			printesc(1029)
		ELSE
			printesc(1030)
		END (* CASE *)
		| 		28 : 		printesc(333)
		| 		29 : 		printesc(337)
		| 		30 : 		printesc(339)
		| 		21 : 		IF chrcode = 1 THEN
			printesc(1048)
		ELSE
			printesc(1049)
		END (* IF *)
		| 		22 : 		IF chrcode = 1 THEN
			printesc(1050)
		ELSE
			printesc(1051)
		END (* IF *)
		| 		20 : 		CASE chrcode OF
			0 : 			printesc(406)
			| 			1 : 			printesc(1052)
			| 			2 : 			printesc(1053)
			| 			3 : 			printesc(959)
			| 			4 : 			printesc(1054)
			| 			5 : 			printesc(961)
		ELSE
			printesc(1055)
		END (* CASE *)
		| 		31 : 		IF chrcode = 100 THEN
			printesc(1057)
		ELSE
			IF chrcode = 101 THEN
				printesc(1058)
			ELSE
				IF chrcode = 102 THEN
					printesc(1059)
				ELSE
					printesc(1056)
				END (* IF *)
			END (* IF *)
		END (* IF *)
		| 		43 : 		IF chrcode = 0 THEN
			printesc(1075)
		ELSE
			printesc(1074)
		END (* IF *)
		| 		25 : 		IF chrcode = 10 THEN
			printesc(1086)
		ELSE
			IF chrcode = 11 THEN
				printesc(1085)
			ELSE
				printesc(1084)
			END (* IF *)
		END (* IF *)
		| 		23 : 		IF chrcode = 1 THEN
			printesc(1088)
		ELSE
			printesc(1087)
		END (* IF *)
		| 		24 : 		IF chrcode = 1 THEN
			printesc(1090)
		ELSE
			printesc(1089)
		END (* IF *)
		| 		47 : 		IF chrcode = 1 THEN
			printesc(45)
		ELSE
			printesc(346)
		END (* IF *)
		| 		48 : 		IF chrcode = 1 THEN
			printesc(1122)
		ELSE
			printesc(1121)
		END (* IF *)
		| 		50 : 		CASE chrcode OF
			16 : 			printesc(860)
			| 			17 : 			printesc(861)
			| 			18 : 			printesc(862)
			| 			19 : 			printesc(863)
			| 			20 : 			printesc(864)
			| 			21 : 			printesc(865)
			| 			22 : 			printesc(866)
			| 			23 : 			printesc(867)
			| 			26 : 			printesc(869)
		ELSE
			printesc(868)
		END (* CASE *)
		| 		51 : 		IF chrcode = 1 THEN
			printesc(872)
		ELSE
			IF chrcode = 2 THEN
				printesc(873)
			ELSE
				printesc(1123)
			END (* IF *)
		END (* IF *)
		| 		53 : 		printstyle(chrcode)
		| 		52 : 		CASE chrcode OF
			1 : 			printesc(1142)
			| 			2 : 			printesc(1143)
			| 			3 : 			printesc(1144)
			| 			4 : 			printesc(1145)
			| 			5 : 			printesc(1146)
		ELSE
			printesc(1141)
		END (* CASE *)
		| 		49 : 		IF chrcode = 30 THEN
			printesc(870)
		ELSE
			printesc(871)
		END (* IF *)
		| 		93 : 		IF chrcode = 1 THEN
			printesc(1165)
		ELSE
			IF chrcode = 2 THEN
				printesc(1166)
			ELSE
				printesc(1167)
			END (* IF *)
		END (* IF *)
		| 		97 : 		IF chrcode = 0 THEN
			printesc(1168)
		ELSE
			IF chrcode = 1 THEN
				printesc(1169)
			ELSE
				IF chrcode = 2 THEN
					printesc(1170)
				ELSE
					printesc(1171)
				END (* IF *)
			END (* IF *)
		END (* IF *)
		| 		94 : 		IF chrcode # 0 THEN
			printesc(1186)
		ELSE
			printesc(1185)
		END (* IF *)
		| 		95 : 		CASE chrcode OF
			0 : 			printesc(1187)
			| 			1 : 			printesc(1188)
			| 			2 : 			printesc(1189)
			| 			3 : 			printesc(1190)
			| 			4 : 			printesc(1191)
			| 			5 : 			printesc(1192)
		ELSE
			printesc(1193)
		END (* CASE *)
		| 		68 : 		printesc(510);
		printhex(chrcode);
		| 		69 : 		printesc(521);
		printhex(chrcode);
		| 		85 : 		IF chrcode = 11383 THEN
			printesc(412)
		ELSE
			IF chrcode = 12407 THEN
				printesc(416)
			ELSE
				IF chrcode = 11639 THEN
					printesc(413)
				ELSE
					IF chrcode = 11895 THEN
						printesc(414)
					ELSE
						IF chrcode = 12151 THEN
							printesc(415)
						ELSE
							printesc(474)
						END (* IF *)
					END (* IF *)
				END (* IF *)
			END (* IF *)
		END (* IF *)
		| 		86 : 		printsize(chrcode-11335)
		| 		99 : 		IF chrcode = 1 THEN
			printesc(947)
		ELSE
			printesc(935)
		END (* IF *)
		| 		78 : 		IF chrcode = 0 THEN
			printesc(1211)
		ELSE
			printesc(1212)
		END (* IF *)
		| 		87 : 		print(1220);
		slowprint(fontname[chrcode]);
		IF fontsize[chrcode] # fontdsize[chrcode] THEN
			print(738);
			printscaled(fontsize[chrcode]);
			print(394);
		END (* IF *);
		| 		100 : 		CASE chrcode OF
			0 : 			printesc(272)
			| 			1 : 			printesc(273)
			| 			2 : 			printesc(274)
		ELSE
			printesc(1221)
		END (* CASE *)
		| 		60 : 		IF chrcode = 0 THEN
			printesc(1223)
		ELSE
			printesc(1222)
		END (* IF *)
		| 		58 : 		IF chrcode = 0 THEN
			printesc(1224)
		ELSE
			printesc(1225)
		END (* IF *)
		| 		57 : 		IF chrcode = 11639 THEN
			printesc(1231)
		ELSE
			printesc(1232)
		END (* IF *)
		| 		19 : 		CASE chrcode OF
			1 : 			printesc(1234)
			| 			2 : 			printesc(1235)
			| 			3 : 			printesc(1236)
		ELSE
			printesc(1233)
		END (* CASE *)
		| 		101 : 		print(1243)
		| 		111 : 		print(1244)
		| 		112 : 		printesc(1245)
		| 		113 : 		printesc(1246)
		| 		114 : 		printesc(1165);
		printesc(1246);
		| 		115 : 		printesc(1247)
		| 		59 : 		CASE chrcode OF
			0 : 			printesc(1279)
			| 			1 : 			printesc(591)
			| 			2 : 			printesc(1280)
			| 			3 : 			printesc(1281)
			| 			4 : 			printesc(1282)
			| 			5 : 			printesc(1283)
		ELSE
			print(1284)
		END (* CASE *)
	ELSE
		print(564)
	END (* CASE *);
END printcmdchr;

PROCEDURE showcurcmdchr*;
BEGIN
	Debug("TG.showcurcmdchr");
	begindiagnostic;
	printnl(123);
	IF curlist.modefield # shownmode THEN
		printmode(curlist.modefield);
		print(565);
		shownmode := curlist.modefield;
	END (* IF *);
	printcmdchr(curcmd, curchr);
	printchar(125);
	enddiagnostic(FALSE);
END showcurcmdchr;

PROCEDURE printfilename*(n, a, e : LONGINT);
BEGIN
	Debug("TG.printfilename");
	slowprint(a);
	slowprint(n);
	slowprint(e);
END printfilename;

PROCEDURE packfilename*(n, a, e : strnumber);
VAR
	k : LONGINT;
	c : ASCIIcode;
	j : poolpointer;
BEGIN
	Debug("TG.packfilename");
	k := 0;
	FOR j := strstart[a] TO strstart[a+1]-1 DO
		c := strpool[j];
		INC(k);
		IF k <= PATHMAX THEN
			nameoffile[k-1] := CHR(c);	(*xchr[c]*)
		END (* IF *);
	END (* FOR *);
	FOR j := strstart[n] TO strstart[n+1]-1 DO
		c := strpool[j];
		INC(k);
		IF k <= PATHMAX THEN
			nameoffile[k-1] := CHR(c);	(*xchr[c]*)
		END (* IF *);
	END (* FOR *);
	FOR j := strstart[e] TO strstart[e+1]-1 DO
		c := strpool[j];
		INC(k);
		IF k <= PATHMAX THEN
			nameoffile[k-1] := CHR(c);	(*xchr[c]*)
		END (* IF *);
	END (* FOR *);
	IF k > PATHMAX THEN k := PATHMAX END;  (* polpo: the 0X below stays in nameoffile *)
	IF k < PATHMAX THEN
		namelength := k
	ELSE
		namelength := k	(*PATHMAX-1*)
	END (* IF *);
	nameoffile[k] := 0X;
(*
	FOR k := namelength+1 TO PATHMAX DO
		nameoffile[k-1] := " "
	END (* FOR *);
*)
END packfilename;

PROCEDURE packbufferedname(n : smallnumber; a, b : LONGINT);
(* LaTeX:  n=a=b=0
	TeX:	  n=a=b=1 *)
VAR
	k : LONGINT;
	c : ASCIIcode;
	j : LONGINT;
BEGIN
	Debug("TG.packbufferedname");
	IF (n = 0) & (a = 0) & (b = 0) THEN
		COPY(LaTeXformatdefault, nameoffile)
	ELSIF (n = 1) & (a = 1) & (b = 1) THEN
		COPY(TEXformatdefault, nameoffile)
	ELSE
		Cleanup;	Out.String("Tried to pack an unknown format file name");	Out.Ln;	HALT(99)
	END (* IF *)
(*
	IF n+b-a+5 > PATHMAX THEN
		b := a+PATHMAX-n-5
	END (* IF *);
	k := 0;
	FOR j := 1 TO n DO
		c := ORD(TEXformatdefault[j-1]);	(*xord[ORD(TEXformatdefault[j-1])-1];*)
		INC(k);
		IF k <= PATHMAX THEN
			nameoffile[k-1] := CHR(c);	(*xchr[c]*)
		END (* IF *);
	END (* FOR *);
	FOR j := a TO b DO
		c := buffer[j];
		INC(k);
		IF k <= PATHMAX THEN
			nameoffile[k-1] := CHR(c);	(*xchr[c]*)
		END (* IF *);
	END (* FOR *);
	FOR j := formatdefaultlength-3 TO formatdefaultlength DO
		c := ORD(TEXformatdefault[j-1]);	(*xord[ORD(TEXformatdefault[j-1])-1];*)
		INC(k);
		IF k <= PATHMAX THEN
			nameoffile[k-1] := CHR(c);	(*xchr[c]*)
		END (* IF *);
	END (* FOR *);
	IF k < PATHMAX THEN
		namelength := k
	ELSE
		namelength := k	(*PATHMAX-1*)
	END (* IF *);
	FOR k := namelength+1 TO PATHMAX DO
		nameoffile[k-1] := " "
	END (* FOR *);
*)
END packbufferedname;

PROCEDURE openfmtfile*() : BOOLEAN;
(* LABEL : 40, 10 *)
VAR
	j : LONGINT;
BEGIN
	Debug("TG.openfmtfile");
	j := curinput.locfield;
	IF LaTeX THEN
		packbufferedname(0, 0, 0);	(* Load LaTeX format file (lplain.fmt) *)
		IF wopenin(fmtfile, fmtfilerider) THEN
			curinput.locfield := j;	RETURN TRUE
		END; (* IF *)
		termwritestring("Sorry, I can't find the LaTeX format; will try the default.");
		termwriteln
	END; (* IF *)
	packbufferedname(1, 1, 1);	(* Load TeX format file (plain.fmt) *)
	IF ~wopenin(fmtfile, fmtfilerider) THEN
		termwritestring("I can't find the default format file!");
		RETURN FALSE
	END (* IF *);
	curinput.locfield := j;	RETURN TRUE

(*
	IF buffer[curinput.locfield] = 38 THEN
		INC(curinput.locfield);
		j := curinput.locfield;
		buffer[last] := 32;
		WHILE buffer[j] # 32 DO
			INC(j)
		END (* WHILE *);
		packbufferedname(0, curinput.locfield, j-1);
		IF wopenin(fmtfile, fmtfilerider) THEN
			curinput.locfield := j;	RETURN TRUE	(* GOTO 40 *)
		END (* IF *);
		termwritestring("Sorry, I can't find that format; will try the default.");
		flush(stdoutrider);
	END (* IF *);
	packbufferedname(5, 1, 0);
	(*packbufferedname(formatdefaultlength-4, 1, 0);*)
	IF ~wopenin(fmtfile, fmtfilerider) THEN
		termwritestring("I can't find the default format file!");
		RETURN FALSE	(* GOTO 10 *)
	END (* IF *);
(* 40 :  *)
	curinput.locfield := j;
	RETURN TRUE
(* 10 :  *)
*)
END openfmtfile;

PROCEDURE trienode(p : triepointer) : triepointer;
(* LABEL : 10 *)
VAR
	h : triepointer;
	q : triepointer;
BEGIN
	Debug("TG.trienode");
	CheckINITEX("trienode");
	h := ABS(toint(triec[p])+1009*toint(trieo[p])+2718*toint(triel[p])+3142*toint(trier[p])) MOD triesize;
	WHILE TRUE DO
		q := triehash[h];
		IF q = 0 THEN
			triehash[h] := p;
			RETURN p	(* GOTO 10 *)
		END (* IF *);
		IF (triec[q] = triec[p]) & (trieo[q] = trieo[p]) & (triel[q] = triel[p]) & (trier[q] = trier[p]) THEN
			RETURN q	(* GOTO 10 *)
		END (* IF *);
		IF h > 0 THEN
			DEC(h)
		ELSE
			h := triesize
		END (* IF *);
	END (* WHILE *)
(* 10 :  *)
END trienode;

PROCEDURE compresstrie*(p : triepointer) : triepointer;
BEGIN
	Debug("TG.compresstrie");
	CheckINITEX("compresstrie");
	IF p = 0 THEN
		RETURN 0
	ELSE
		triel[p] := compresstrie(triel[p]);
		trier[p] := compresstrie(trier[p]);
		RETURN trienode(p);
	END (* IF *);
END compresstrie;

PROCEDURE triefix*(p : triepointer);
VAR
	q : triepointer;
	c : ASCIIcode;
	z : triepointer;
BEGIN
	Debug("TG.triefix");
	CheckINITEX("triefix");
	z := triehash[p];
	REPEAT
		q := triel[p];
		c := triec[p];
		trietrl[z+c] := triehash[q];
		trietrc[z+c] := c;
		trietro[z+c] := trieo[p];
		IF q > 0 THEN
			triefix(q)
		END (* IF *);
		p := trier[p];
	UNTIL p = 0;
END triefix;

PROCEDURE printtotals;
BEGIN
	Debug("TG.printtotals");
	printscaled(pagesofar[1]);
	IF pagesofar[2] # 0 THEN
		print(310);
		printscaled(pagesofar[2]);
		print(335);
	END (* IF *);
	IF pagesofar[3] # 0 THEN
		print(310);
		printscaled(pagesofar[3]);
		print(309);
	END (* IF *);
	IF pagesofar[4] # 0 THEN
		print(310);
		printscaled(pagesofar[4]);
		print(972);
	END (* IF *);
	IF pagesofar[5] # 0 THEN
		print(310);
		printscaled(pagesofar[5]);
		print(973);
	END (* IF *);
	IF pagesofar[6] # 0 THEN
		print(311);
		printscaled(pagesofar[6]);
	END (* IF *);
END printtotals;

PROCEDURE loadfmtfile*() : BOOLEAN;
(* LABEL : 6666, 10 *)
VAR
	j, k : LONGINT;
	p, q : halfword;
	x : LONGINT;
BEGIN
	Debug("TG.loadfmtfile");
	Debug("***************************************************************");
LOOP
	undumpint(x);
	DebugPrintValue("367403084=", x);
	IF x # 367403084 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	undumpint(x);
	DebugPrintValue("0=", x);
	IF x # 0 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	undumpint(x);
	DebugPrintValue("memtop=", x);
	IF x # memtop THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	undumpint(x);
	DebugPrintValue("13506=", x);
	IF x # 13506 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	undumpint(x);
	IF x # 7919 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	undumpint(x);
	IF x # 607 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	undumpint(x);
	DebugPrintValue("poolptr=", x);
	IF x < 0 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	IF x > poolsize THEN
		termwritestring("---! Must increase the string pool size");
		EXIT	(* GOTO 6666 *);
	ELSE
		poolptr := x
	END (* IF *);
	undumpint(x);
	DebugPrintValue("strptr=", x);
	IF x < 0 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	IF x > maxstrings THEN
		termwritestring("---! Must increase the max strings");
		EXIT	(* GOTO 6666 *);
	ELSE
		strptr := x
	END (* IF *);
	(*undumpthings(strstart[0], strptr+1);*)
	FOR k := 0 TO strptr DO
		strstart[k] := ReadLongBigEndian()
	END; (* FOR *)
	(*undumpthings(strpool[0], poolptr);*)
	FOR k := 0 TO poolptr-1 DO
		strpool[k] := ORD(getchar())
	END; (* FOR *)
	initstrptr := strptr;
	initpoolptr := poolptr;
	undumpint(x);
	DebugPrintValue("lomemmax=", x);
	IF (x < 1019) OR (x > memtop-14) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		lomemmax := x
	END (* IF *);
	undumpint(x);
	DebugPrintValue("rover=", x);
	IF (x < 20) OR (x > lomemmax) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		rover := x
	END (* IF *);
	p := 0;
	q := rover;
	REPEAT
		(*undumpthings(mem[p], q+2-p);*)
		undumpmemoryword(mem, p, q+2-p);
		p := q+mem[q].hh.lh;
		IF (p > lomemmax) OR ((q >= mem[q+1].hh.rh) & (mem[q+1].hh.rh # rover)) THEN
			EXIT	(* GOTO 6666 *)
		END (* IF *);
		q := mem[q+1].hh.rh;
	UNTIL q = rover;
	(*undumpthings(mem[p], lomemmax+1-p);*)
	undumpmemoryword(mem, p, lomemmax+1-p);
	IF memmin < -2 THEN
		p := mem[rover+1].hh.lh;
		q := memmin+1;
		mem[memmin].hh.rh := 0;
		mem[memmin].hh.lh := 0;
		mem[p+1].hh.rh := q;
		mem[rover+1].hh.lh := q;
		mem[q+1].hh.rh := rover;
		mem[q+1].hh.lh := p;
		mem[q].hh.rh := 262143;
		mem[q].hh.lh := -0-q;
	END (* IF *);
	undumpint(x);
	DebugPrintValue("himemmin=", x);
	IF (x < lomemmax+1) OR (x > memtop-13) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		himemmin := x
	END (* IF *);
	undumpint(x);
	DebugPrintValue("avail=", x);
	IF (x < 0) OR (x > memtop) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		avail := x
	END (* IF *);
	memend := memtop;
	(*undumpthings(mem[himemmin], memend+1-himemmin);*)
	undumpmemoryword(mem, himemmin, memend+1-himemmin);
	undumpint(varused);
	DebugPrintValue("varused=", varused);
	undumpint(dynused);
	DebugPrintValue("dynused=", dynused);
	k := 1;
	REPEAT
		undumpint(x);
		IF (x < 1) OR (k+x > 13507) THEN
			EXIT	(* GOTO 6666 *)
		END (* IF *);
		(*undumpthings(eqtb[k-1], x);*)
		undumpmemoryword(eqtb, k-1, x);
		k := k+x;
		undumpint(x);
		IF (x < 0) OR (k+x > 13507) THEN
			EXIT	(* GOTO 6666 *)
		END (* IF *);
		FOR j := k TO k+x-1 DO
			eqtb[j-1] := eqtb[k-1-1]
		END (* FOR *);
		k := k+x;
	UNTIL k > 13506;
	undumpint(x);
	DebugPrintValue("parloc= ", x);
	IF (x < 514) OR (x > 10014) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		parloc := x
	END (* IF *);
	partoken := 4095+parloc;
	undumpint(x);
	DebugPrintValue("writeloc= ", x);
	IF (x < 514) OR (x > 10014) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		writeloc := x
	END (* IF *);
	undumpint(x);
	DebugPrintValue("hashused= ", x);
	IF (x < 514) OR (x > 10014) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		hashused := x
	END (* IF *);
	p := 513;
	REPEAT
		undumpint(x);
		IF (x < p+1) OR (x > hashused) THEN
			EXIT	(* GOTO 6666 *)
		ELSE
			p := x
		END (* IF *);
		(*undumphh(hash[p-514]);*)
		undumptwohalves(hash, p-514, 1);
	UNTIL p = hashused;
	(*undumpthings(hash[hashused+1-514], 10280-hashused);*)
	undumptwohalves(hash, hashused+1-514, 10280-hashused);
(*
	FOR k := hashused+1-514 TO 1-514+10280 DO
		termwritestring("hash[");	termwriteint(k);	termwritestring("].rh=");	termwriteint(hash[k].rh);
		termwritestring("  hash[");	termwriteint(k);	termwritestring("].lh=");	termwriteint(hash[k].lh);
		termwriteln
	END; (* FOR *)
*)
	undumpint(cscount);
	DebugPrintValue("cscount= ", cscount);
	undumpint(x);
	DebugPrintValue("fmemptr= ", x);
	IF x < 7 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	IF x > fontmemsize THEN
		termwritestring("---! Must increase the font mem size");
		EXIT	(* GOTO 6666 *);
	ELSE
		fmemptr := x
	END (* IF *);
	(*undumpthings(fontinfo[0], fmemptr);*)
	undumpmemoryword(fontinfo, 0, fmemptr);
	undumpint(x);
	DebugPrintValue("fontptr= ", x);
	IF x < 0 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	IF x > fontmax THEN
		termwritestring("---! Must increase the font max");
		EXIT	(* GOTO 6666 *);
	ELSE
		fontptr := x
	END (* IF *);
	(*undumpthings(fontcheck[0], fontptr+1);*)
	undumpfourquarters(fontcheck, 0, fontptr+1);
	(*undumpthings(fontsize[0], fontptr+1);*)
	undumplongint(fontsize, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("fontsize[");	termwriteint(k);	termwritestring("]=");
		termwriteint(fontsize[k]);	termwriteln
	END; (* FOR *)
*)
	(*undumpthings(fontdsize[0], fontptr+1);*)
	undumplongint(fontdsize, 0, fontptr+1);
	(*undumpthings(fontparams[0], fontptr+1);*)
	undumplongint(fontparams, 0, fontptr+1);
	(*undumpthings(hyphenchar[0], fontptr+1);*)
	undumplongint(hyphenchar, 0, fontptr+1);
	(*undumpthings(skewchar[0], fontptr+1);*)
	undumplongint(skewchar, 0, fontptr+1);
	(*undumpthings(fontname[0], fontptr+1);*)
	undumplongint(fontname, 0, fontptr+1);
	(*undumpthings(fontarea[0], fontptr+1);*)
	undumplongint(fontarea, 0, fontptr+1);
	(*undumpthings(fontbc[0], fontptr+1);*)
	undumpchar(fontbc, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("fontbc["); 	termwriteint(k);	termwritestring("]=");
		termwriteint(fontbc[k]);	termwriteln
	END; (* FOR *)
*)
	(*undumpthings(fontec[0], fontptr+1);*)
	undumpchar(fontec, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("fontec["); 	termwriteint(k);	termwritestring("]=");
		termwriteint(fontec[k]);	termwriteln
	END; (* FOR *)
*)
	(*undumpthings(charbase[0], fontptr+1);*)
	undumplongint(charbase, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("charbase[");	termwriteint(k);	termwritestring("]=");
		termwriteint(charbase[k]);	termwriteln
	END; (* FOR *)
*)
	(*undumpthings(widthbase[0], fontptr+1);*)
	undumplongint(widthbase, 0, fontptr+1);
	(*undumpthings(heightbase[0], fontptr+1);*)
	undumplongint(heightbase, 0, fontptr+1);
	(*undumpthings(depthbase[0], fontptr+1);*)
	undumplongint(depthbase, 0, fontptr+1);
	(*undumpthings(italicbase[0], fontptr+1);*)
	undumplongint(italicbase, 0, fontptr+1);
	(*undumpthings(ligkernbase[0], fontptr+1);*)
	undumplongint(ligkernbase, 0, fontptr+1);
	(*undumpthings(kernbase[0], fontptr+1);*)
	undumplongint(kernbase, 0, fontptr+1);
	(*undumpthings(extenbase[0], fontptr+1);*)
	undumplongint(extenbase, 0, fontptr+1);
	(*undumpthings(parambase[0], fontptr+1);*)
	undumplongint(parambase, 0, fontptr+1);
	(*undumpthings(fontglue[0], fontptr+1);*)
	undumplongint(fontglue, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("fontglue[");	termwriteint(k);	termwritestring("]=");
		termwriteint(fontglue[k]);	termwriteln
	END; (* FOR *)
*)
	(*undumpthings(bcharlabel[0], fontptr+1);*)
	undumplongint(bcharlabel, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("bcharlabel[");	termwriteint(k);	termwritestring("]=");
		termwriteint(bcharlabel[k]);	termwriteln
	END; (* FOR *)
*)
	(*undumpthings(fontbchar[0], fontptr+1);*)
	undump2char(fontbchar, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("fontbchar[");	termwriteint(k);	termwritestring("]=");
		termwriteint(fontbchar[k]);	termwriteln
	END; (* FOR *)
*)
	(*undumpthings(fontfalsebchar[0], fontptr+1);*)
	undump2char(fontfalsebchar, 0, fontptr+1);
(*
	FOR k := 0 TO fontptr DO
		termwritestring("fontfalsebchar[");	termwriteint(k);	termwritestring("]=");
		termwriteint(fontfalsebchar[k]);	termwriteln
	END; (* FOR *)
*)
	undumpint(x);
	DebugPrintValue("hyphcount=", x);
	IF (x < 0) OR (x > 607) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		hyphcount := x
	END (* IF *);
	FOR k := 1 TO hyphcount DO
		undumpint(x);
		IF (x < 0) OR (x > 607) THEN
			EXIT	(* GOTO 6666 *)
		ELSE
			j := x
		END (* IF *);
		undumpint(x);
		IF (x < 0) OR (x > strptr) THEN
			EXIT	(* GOTO 6666 *)
		ELSE
			hyphword[j] := x
		END (* IF *);
		undumpint(x);
		IF (x < 0) OR (x > 262143) THEN
			EXIT	(* GOTO 6666 *)
		ELSE
			hyphlist[j] := x
		END (* IF *);
	END (* FOR *);
	undumpint(x);
	DebugPrintValue("j=", x);
	IF x < 0 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	IF x > triesize THEN
		termwritestring("---! Must increase the trie size");
		EXIT	(* GOTO 6666 *);
	ELSE
		j := x
	END (* IF *);
	IF INITEX THEN
		triemax := j
	END; (* IF *)
	(*undumpthings(trietrl[0], j+1);*)
	undumplongint(trietrl, 0, j+1);
	(*undumpthings(trietro[0], j+1);*)
	undumplongint(trietro, 0, j+1);
	(*undumpthings(trietrc[0], j+1);*)
	undumpchar(trietrc, 0, j+1);
	undumpint(x);
	DebugPrintValue("j=", x);
	IF x < 0 THEN
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	IF x > trieopsize THEN
		termwritestring("---! Must increase the trie op size");
		EXIT	(* GOTO 6666 *);
	ELSE
		j := x
	END (* IF *);
	IF INITEX THEN
		trieopptr := j
	END; (* IF *)
	(*undumpthings(hyfdistance[1-1], j);*)
	undumpchar(hyfdistance, 0, j);
	(*undumpthings(hyfnum[1-1], j);*)
	undumpchar(hyfnum, 0, j);
	(*undumpthings(hyfnext[1-1], j);*)
	undumplongint(hyfnext, 0, j);
	IF INITEX THEN
		FOR k := 0 TO 255 DO
			trieused[k] := 0
		END (* FOR *)
	END; (* IF *)
	k := 256;
	WHILE j > 0 DO
		undumpint(x);
		DebugPrintValue("k=", x);
		IF (x < 0) OR (x > k-1) THEN
			EXIT	(* GOTO 6666 *)
		ELSE
			k := x
		END (* IF *);
		undumpint(x);
		DebugPrintValue("x=", x);
		IF (x < 1) OR (x > j) THEN
			EXIT	(* GOTO 6666 *)
		ELSE
			x := x
		END (* IF *);
		IF INITEX THEN
			trieused[k] := x
		END; (* IF *)
		j := j-x;
		opstart[k] := j;
	END (* WHILE *);
	IF INITEX THEN
		trienotready := FALSE
	END; (* IF *)
	undumpint(x);
	DebugPrintValue("interaction=", x);
	IF (x < 0) OR (x > 3) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		interaction := 1	(*0 = batchmode, 1 = nonstopmode, 3 = errorstopmode	interaction := x;*)
	END (* IF *);
	undumpint(x);
	DebugPrintValue("formatident=", x);
	IF (x < 0) OR (x > strptr) THEN
		EXIT	(* GOTO 6666 *)
	ELSE
		formatident := x
	END (* IF *);
	undumpint(x);
	DebugPrintValue("x=69069? =", x);
	IF (x # 69069) OR eof(fmtfilerider) THEN	(*IF (x # 69069) OR feof(fmtfile) THEN*)
		EXIT	(* GOTO 6666 *)
	END (* IF *);
	Debug("***************************************************************");
	RETURN TRUE	(* GOTO 10 *)
END; (* LOOP *)

(* 6666 :  *)
	termwritestring("(Fatal format file error; I'm stymied)");
	Debug("***************************************************************");
	RETURN FALSE
(* 10 :  *)
END loadfmtfile;

(* polpo: the file name (with .tex when it has no extension), where TeX looks for it: else TeX stops with a fatal
	error in nonstop mode, which ends in a trap *)
PROCEDURE Found(name : ARRAY OF CHAR; VAR path : ARRAY OF CHAR) : BOOLEAN;
VAR f : Files.File;	i, j : LONGINT;	ext : BOOLEAN;
BEGIN
	i := 0;	ext := FALSE;
	WHILE (name[i] # 0X) & (i < LEN(path) - 15) DO
		IF name[i] = "." THEN ext := TRUE ELSIF name[i] = "/" THEN ext := FALSE END;
		path[i] := name[i];	INC(i)
	END;
	IF ~ext THEN path[i] := ".";	path[i+1] := "t";	path[i+2] := "e";	path[i+3] := "x";	INC(i, 4) END;
	path[i] := 0X;
	f := Files.Old(path);
	IF (f = NIL) & (path[0] # "/") THEN
		j := i;	WHILE j >= 0 DO path[j + 10] := path[j];	DEC(j) END;
		path[0] := "s";	path[1] := "h";	path[2] := "a";	path[3] := "r";	path[4] := "e";
		path[5] := "/";	path[6] := "t";	path[7] := "e";	path[8] := "x";	path[9] := "/";
		f := Files.Old(path)
	END;
	IF f # NIL THEN Files.ReleaseRead(f)
	ELSE COPY(name, path);	IF ~ext THEN path[i-4] := ".";	path[i-3] := "t";	path[i-2] := "e";	path[i-1] := "x";	path[i] := 0X END
	END;
	RETURN f # NIL
END Found;

(* polpo: the word after the command, or the "string", or with ^ that of the selection, up to LEN(name) - 1
	characters (In.String cut it at 63) *)
PROCEDURE Argument(VAR name : ARRAY OF CHAR) : BOOLEAN;
VAR R : Texts0.Reader;	T : Texts0.Text;	ch : CHAR;	i, beg, end, time : LONGINT;	q : BOOLEAN;
BEGIN
	Texts0.OpenReader(R, Oberon.Par.text, Oberon.Par.pos);	Texts0.Read(R, ch);
	WHILE ~R.eot & ((ch = " ") OR (ch = 9X)) DO Texts0.Read(R, ch) END;
	IF (ch = "^") & (In.selection # NIL) THEN
		In.selection(T, beg, end, time);
		IF time < 0 THEN RETURN FALSE END;
		Texts0.OpenReader(R, T, beg);	Texts0.Read(R, ch);
		WHILE ~R.eot & (ch <= " ") DO Texts0.Read(R, ch) END
	END;
	q := ch = 22X;
	IF q THEN Texts0.Read(R, ch) END;
	i := 0;
	WHILE ~R.eot & (i < LEN(name) - 1) & (q & (ch # 22X) & (ch # 0DX) & (ch # 0AX) OR ~q & (ch > " ") & (ch # "~")) DO
		name[i] := ch;	INC(i);	Texts0.Read(R, ch)
	END;
	name[i] := 0X;
	RETURN i > 0
END Argument;

PROCEDURE initterminal*() : BOOLEAN;
(* LABEL : 10 *)
VAR i, k : LONGINT;
	name : ARRAY 256 OF CHAR;	path : ARRAY 270 OF CHAR;
BEGIN
	Debug("TG.initterminal");
	IF ~Argument(name) THEN
		termwritestring("usage: TeX.TeX file (plain TeX) or TeX.LaTeX file (LaTeX); TeX.Help says more");	termwriteln;
		RETURN FALSE
	END; (* IF *)
	IF (name[0] # "\") & (name[0] # "&") & ~Found(name, path) THEN	(* polpo *)
		termwritestring("TeX: ");	termwritestring(path);
		termwritestring(" not found in the current directory or on the search path of polpo");	termwriteln;
		RETURN FALSE
	END; (* IF *)
	i := 0;	k := -1;	(* polpo: TeX looks for the files it reads in the directory of the document too *)
	WHILE name[i] # 0X DO
		IF name[i] = "/" THEN k := i END;
		docdir[i] := name[i];	INC(i)
	END;
	docdir[k + 1] := 0X;
	i := 0;	last := first;
	WHILE name[i] # 0X DO
		buffer[last] := ORD(name[i]);	INC(i);	INC(last);
		termwritechar(CHR(buffer[last-1]))
	END; (* WHILE *)
	buffer[last] := 32;
	termwriteln;
	curinput.locfield := first;
	RETURN TRUE
(* 10 :  *)
END initterminal;

PROCEDURE InitGlob*;
VAR f : Files.File;
BEGIN
	Cleanup;
	debuglines := 0;
	exitTeX := FALSE;
	closing := FALSE;
	NEW(mem, 262141);
	(*Out.String("Init: ADR(mem)="); Out.Int(S.VAL(LONGINT, mem),1); Out.Ln;*)
	NEW(eqtb, 13506);
	(*Out.String("Init: ADR(eqtb)="); Out.Int(S.VAL(LONGINT, eqtb),1); Out.Ln;*)
	NEW(fontinfo, 150001);
	(*Out.String("Init: ADR(fontinfo)="); Out.Int(S.VAL(LONGINT, fontinfo),1); Out.Ln;*)
	NEW(hash, 9767);
	(*Out.String("Init: ADR(hash)="); Out.Int(S.VAL(LONGINT, hash),1); Out.Ln;*)
	NEW(savestack, 4001);
	(*Out.String("Init: ADR(savestack)="); Out.Int(S.VAL(LONGINT, savestack),1); Out.Ln;*)
	NEW(fontcheck, 256);
	(*Out.String("Init: ADR(fontcheck)="); Out.Int(S.VAL(LONGINT, fontcheck),1); Out.Ln;*)
	NEW(buffer, 3001);
	(*Out.String("Init: ADR(buffer)="); Out.Int(S.VAL(LONGINT, buffer),1); Out.Ln;*)
	NEW(strpool, 124001);
	(*Out.String("Init: ADR(strpool)="); Out.Int(S.VAL(LONGINT, strpool),1); Out.Ln;*)
	NEW(strstart, 15001);
	(*Out.String("Init: ADR(strstart)="); Out.Int(S.VAL(LONGINT, strstart),1); Out.Ln;*)
	NEW(xeqlevel, 844);
	(*Out.String("Init: ADR(xeqlevel)="); Out.Int(S.VAL(LONGINT, xeqlevel),1); Out.Ln;*)
	NEW(fontsize, 256);
	(*Out.String("Init: ADR(fontsize)="); Out.Int(S.VAL(LONGINT, fontsize),1); Out.Ln;*)
	NEW(fontdsize, 256);
	(*Out.String("Init: ADR(fontdsize)="); Out.Int(S.VAL(LONGINT, fontdsize),1); Out.Ln;*)
	NEW(fontparams, 256);
	(*Out.String("Init: ADR(fontparams)="); Out.Int(S.VAL(LONGINT, fontparams),1); Out.Ln;*)
	NEW(fontname, 256);
	(*Out.String("Init: ADR(fontname)="); Out.Int(S.VAL(LONGINT, fontname),1); Out.Ln;*)
	NEW(fontarea, 256);
	(*Out.String("Init: ADR(fontarea)="); Out.Int(S.VAL(LONGINT, fontarea),1); Out.Ln;*)
	NEW(fontbc, 256);
	(*Out.String("Init: ADR(fontbc)="); Out.Int(S.VAL(LONGINT, fontbc),1); Out.Ln;*)
	NEW(fontec, 256);
	(*Out.String("Init: ADR(fontec)="); Out.Int(S.VAL(LONGINT, fontec),1); Out.Ln;*)
	NEW(fontglue, 256);
	(*Out.String("Init: ADR(fontglue)="); Out.Int(S.VAL(LONGINT, fontglue),1); Out.Ln;*)
	NEW(hyphenchar, 256);
	(*Out.String("Init: ADR(hyphenchar)="); Out.Int(S.VAL(LONGINT, hyphenchar),1); Out.Ln;*)
	NEW(skewchar, 256);
	(*Out.String("Init: ADR(skewchar)="); Out.Int(S.VAL(LONGINT, skewchar),1); Out.Ln;*)
	NEW(bcharlabel, 256);
	(*Out.String("Init: ADR(bcharlabel)="); Out.Int(S.VAL(LONGINT, bcharlabel),1); Out.Ln;*)
	NEW(fontbchar, 256);
	(*Out.String("Init: ADR(fontbchar)="); Out.Int(S.VAL(LONGINT, fontbchar),1); Out.Ln;*)
	NEW(fontfalsebchar, 256);
	(*Out.String("Init: ADR(fontfalsebchar)="); Out.Int(S.VAL(LONGINT, fontfalsebchar),1); Out.Ln;*)
	NEW(charbase, 256);
	(*Out.String("Init: ADR(charbase)="); Out.Int(S.VAL(LONGINT, charbase),1); Out.Ln;*)
	NEW(widthbase, 256);
	(*Out.String("Init: ADR(widthbase)="); Out.Int(S.VAL(LONGINT, widthbase),1); Out.Ln;*)
	NEW(heightbase, 256);
	(*Out.String("Init: ADR(heightbase)="); Out.Int(S.VAL(LONGINT, heightbase),1); Out.Ln;*)
	NEW(depthbase, 256);
	(*Out.String("Init: ADR(depthbase)="); Out.Int(S.VAL(LONGINT, depthbase),1); Out.Ln;*)
	NEW(italicbase, 256);
	(*Out.String("Init: ADR(italicbase)="); Out.Int(S.VAL(LONGINT, italicbase),1); Out.Ln;*)
	NEW(ligkernbase, 256);
	(*Out.String("Init: ADR(ligkernbase)="); Out.Int(S.VAL(LONGINT, ligkernbase),1); Out.Ln;*)
	NEW(kernbase, 256);
	(*Out.String("Init: ADR(kernbase)="); Out.Int(S.VAL(LONGINT, kernbase),1); Out.Ln;*)
	NEW(extenbase, 256);
	(*Out.String("Init: ADR(extenbase)="); Out.Int(S.VAL(LONGINT, extenbase),1); Out.Ln;*)
	NEW(parambase, 256);
	(*Out.String("Init: ADR(parambase)="); Out.Int(S.VAL(LONGINT, parambase),1); Out.Ln;*)
	NEW(dvibuf, 16385);
	(*Out.String("Init: ADR(dvibuf)="); Out.Int(S.VAL(LONGINT, dvibuf),1); Out.Ln;*)
	NEW(trietrl, 30001);
	(*Out.String("Init: ADR(trietrl)="); Out.Int(S.VAL(LONGINT, trietrl),1); Out.Ln;*)
	NEW(trietro, 30001);
	(*Out.String("Init: ADR(trietro)="); Out.Int(S.VAL(LONGINT, trietro),1); Out.Ln;*)
	NEW(trietrc, 30001);
	(*Out.String("Init: ADR(trietrc)="); Out.Int(S.VAL(LONGINT, trietrc),1); Out.Ln;*)
	NEW(hyfdistance, 751);
	(*Out.String("Init: ADR(hyfdistance)="); Out.Int(S.VAL(LONGINT, hyfdistance),1); Out.Ln;*)
	NEW(hyfnum, 751);
	(*Out.String("Init: ADR(hyfnum)="); Out.Int(S.VAL(LONGINT, hyfnum),1); Out.Ln;*)
	NEW(hyfnext, 751);
	(*Out.String("Init: ADR(hyfnext)="); Out.Int(S.VAL(LONGINT, hyfnext),1); Out.Ln;*)
	NEW(opstart, 256);
	(*Out.String("Init: ADR(opstart)="); Out.Int(S.VAL(LONGINT, opstart),1); Out.Ln;*)
	NEW(hyphword, 608);
	(*Out.String("Init: ADR(hyphword)="); Out.Int(S.VAL(LONGINT, hyphword),1); Out.Ln;*)
	NEW(hyphlist, 608);
	(*Out.String("Init: ADR(hyphlist)="); Out.Int(S.VAL(LONGINT, hyphlist),1); Out.Ln;*)
	NEW(trieophash, 1503);
	(*Out.String("Init: ADR(trieophash)="); Out.Int(S.VAL(LONGINT, trieophash),1); Out.Ln;*)
	NEW(trieused, 256);
	(*Out.String("Init: ADR(trieused)="); Out.Int(S.VAL(LONGINT, trieused),1); Out.Ln;*)
	NEW(trieoplang, 751);
	(*Out.String("Init: ADR(trieoplang)="); Out.Int(S.VAL(LONGINT, trieoplang),1); Out.Ln;*)
	NEW(trieopval, 751);
	(*Out.String("Init: ADR(trieopval)="); Out.Int(S.VAL(LONGINT, trieopval),1); Out.Ln;*)
	NEW(triec, 30001);
	(*Out.String("Init: ADR(triec)="); Out.Int(S.VAL(LONGINT, triec),1); Out.Ln;*)
	NEW(trieo, 30001);
	(*Out.String("Init: ADR(trieo)="); Out.Int(S.VAL(LONGINT, trieo),1); Out.Ln;*)
	NEW(triel, 30001);
	(*Out.String("Init: ADR(triel)="); Out.Int(S.VAL(LONGINT, triel),1); Out.Ln;*)
	NEW(trier, 30001);
	(*Out.String("Init: ADR(trier)="); Out.Int(S.VAL(LONGINT, trier),1); Out.Ln;*)
	NEW(triehash, 30001);
	(*Out.String("Init: ADR(triehash)="); Out.Int(S.VAL(LONGINT, triehash),1); Out.Ln;*)
	NEW(triemin, 256);
	(*Out.String("Init: ADR(triemin)="); Out.Int(S.VAL(LONGINT, triemin),1); Out.Ln;*)
	NEW(dig, 23);
	(*Out.String("Init: ADR(dig)="); Out.Int(S.VAL(LONGINT, dig),1); Out.Ln;*)
	NEW(trickbuf, 80);
	(*Out.String("Init: ADR(trickbuf)="); Out.Int(S.VAL(LONGINT, trickbuf),1); Out.Ln;*)
	NEW(nest, 41);
	(*Out.String("Init: ADR(nest)="); Out.Int(S.VAL(LONGINT, nest),1); Out.Ln;*)
	NEW(inputstack, 301);
	(*Out.String("Init: ADR(inputstack)="); Out.Int(S.VAL(LONGINT, inputstack),1); Out.Ln;*)
	NEW(linestack, 15);
	(*Out.String("Init: ADR(linestack)="); Out.Int(S.VAL(LONGINT, linestack),1); Out.Ln;*)
	NEW(paramstack, 61);
	(*Out.String("Init: ADR(paramstack)="); Out.Int(S.VAL(LONGINT, paramstack),1); Out.Ln;*)
	NEW(readopen, 17);
	(*Out.String("Init: ADR(readopen)="); Out.Int(S.VAL(LONGINT, readopen),1); Out.Ln;*)
	NEW(hu, 64);
	(*Out.String("Init: ADR(hu)="); Out.Int(S.VAL(LONGINT, hu),1); Out.Ln;*)
	NEW(hyf, 65);
	(*Out.String("Init: ADR(hyf)="); Out.Int(S.VAL(LONGINT, hyf),1); Out.Ln;*)
	NEW(trietaken, 30000);
	(*Out.String("Init: ADR(trietaken)="); Out.Int(S.VAL(LONGINT, trietaken),1); Out.Ln;*)
	NEW(writeopen, 18);
	(*Out.String("Init: ADR(writeopen)="); Out.Int(S.VAL(LONGINT, writeopen),1); Out.Ln;*)
	NEW(fontused, 256);
	(*Out.String("Init: ADR(fontused)="); Out.Int(S.VAL(LONGINT, fontused),1); Out.Ln;*)
	IF DEBUG THEN
		f := Files.New("TeXDebug.Text");	Files.Register(f)
	END (* IF *)
END InitGlob;


BEGIN (* TeXGlobals *)
END TeXGlobals.
