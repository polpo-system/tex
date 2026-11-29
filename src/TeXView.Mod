(* Edward Muller 19.04.1999 *)

MODULE TeXView;	(* polpo: the pages are shown in viewers, see the end of the module *)
IMPORT Out, Files, Texts, SYSTEM, Oberon, Display, Objects, Viewers, MenuViewers, TextFrames,
Input, Pictures, TPK := TeXViewPK, TVA := TeXViewAdmin;

CONST
(* ---------------------- DVI stuff ---------------------------- *)

	maxsize = 500000;		(* max size of DVI file *)
	maxfont = 100;					(* max # of fonts per DVI file *)
	maxwidth = maxfont * 256;			(* max # of diff. chars among all fonts; polpo: 256 for each font *)
	linelength = 79;					(* length of bracketed output lines *)
	stacksize = 100;					(* max depth of stack *)
	namesize = 1000;				(* total length of all font file names *)
	namelength = 50;				(* max filename length *)
	invalidwidth = 1777777777;
	infinity = 1777777777;
	maxdrift = 2;
	invalidfont = maxfont-1;

	idbyte = 2;		
	set1 = 128;	setrule = 132;	put1 = 133;	putrule = 137;	nop = 138;
	bop = 139;	eop = 140;	push = 141;	pop = 142;	right1 = 143;
	w0 = 147;	w1 = 148;	x0 = 152;	x1 = 153;	down1 = 157;	y0 = 161;
	y1 = 162;	z0 = 166;	z1 = 167;	fntnum0 = 171;	fnt1 = 235;
	xxx1 = 239;	xxx4 = 242;	fntdef1 = 243;	pre = 247;	post = 248;
	postpost = 249;
	
	white = 0;	black = 15;

	MinZoom = 2;	MaxZoom = 15;	(* polpo: 600 dpi pixels in a pixel of the screen, each way *)
	Step = 48;	(* pixels the arrow keys scroll *)
	Menu = "System.Close System.Copy System.Grow TeXView.Prev TeXView.Next TeXView.Reload ";


(* ------------------------ PK stuff --------------------------- *)


	pkid = 89;	pkxxx1 = 240;	pkyyy = 244;	pkpost = 245;
	pknoop = 246;	pkpre = 247;


TYPE
	StackArray = ARRAY stacksize OF LONGINT;	(* stack for h,v,w,x,y,z,hh,vv *)

	(* polpo: a frame shows page page of the DVI file name, zoom pixels of 600 dpi in one of the screen each way;
		the picture of the page has its lower left corner at X + ox, Y + oy *)
	Frame* = POINTER TO FrameDesc;
	FrameDesc* = RECORD (Display.FrameDesc)
		name: ARRAY 256 OF CHAR;
		page, zoom, ox, oy: LONGINT;
		focus, fit: BOOLEAN;	(* keys go to the frame; the zoom follows the size of the frame *)
		pict: Pictures.Picture;
		pictPage, pictZoom: LONGINT;	(* what pict shows *)
		titlePage, titleCount: LONGINT	(* what the menu says *)
	END;


VAR
(* ---------------------- DVI stuff ---------------------------- *)


	currentF : LONGINT;						(* current internal font # *)
	h, v, w, x, y, z, hh, vv : LONGINT;	(* current state values *)
	hstack, vstack, wstack, xstack, ystack, zstack : StackArray;	(* DVI units *)
	hhstack, vvstack : StackArray;		(* values in pixels *)
	nf,													(* # of known fonts *)
	widthptr : LONGINT;						(* 1st unused position in width array *)
	dvifile : POINTER TO TVA.ByteFile;		(* current DVI file *)
	tfmfile : POINTER TO TVA.ByteFile;		(* current font metric file *)
	curname : ARRAY namelength OF CHAR;	(* name of current TFM file *)
	pos, tpos, size, tfmsize : LONGINT;
	b0, b1, b2, b3 : LONGINT;		(* ??? 4 bytes read from TFM file *)

	fontnum,					(* external font #s *)
	fontname,					(* starting pos of external font names *)
	fontchecksum,			(* check sums *)
	fontscaledsize,			(* scale factors *)
	fontdesignsize,			(* design sizes *)
	fontspace,					(* boundary between 'small' and 'large' spaces *)
	fontBC,						(* beginning chars in font *)
	fontEC,						(* ending chars in fonts *)
	widthbase,					(* index into width table *)
	fontmag : ARRAY maxfont + 1 OF LONGINT;	(* polpo: the size of the font against its PK file, in thousandths *)
	fontpk : ARRAY maxfont OF TVA.PKCachePtr;	(* polpo: the PK file of the font, or NIL *)
	width : ARRAY maxwidth OF LONGINT;		(* char widths  *)
	names : ARRAY namesize OF CHAR;			(* all names *)

	inwidth : ARRAY 256 OF LONGINT;	(* TFM width data *)
	tfmchecksum,										(* check sum found in tfmfile *)
	tfmdesignsize : LONGINT;					(* design size found in tfmfile *)
	tfmconv : REAL;									(* DVI units per absolute TFM unit *)

	pixelwidth : ARRAY maxwidth OF LONGINT;	(* actual widths in pixels *)
	conv,									(* DVI units to pixels *)
	trueconv : REAL;					(* unmagnified DVI units to pixels *)
	numerator, denominator, resolution, mag : LONGINT;		(* conversion ration *)
	maxpages,							(* max # of bop...eop printed *)
	newmag : LONGINT;			(* if pos, overrides postamble mag *)
	startcount,										(* count values to select starting page*)
	count  : ARRAY 10 OF LONGINT;	(* count values on the current page *)
	startthere : ARRAY 10 OF BOOLEAN;	(* is startcount value relevant? *)
	startvals : LONGINT;			(* last count considered significant *)

	inpostamble : BOOLEAN;		(* are we reading the postamble? *)
	textptr : LONGINT;							(* #s of chars in textbuf *)
	textbuf : ARRAY linelength-1 OF CHAR;		(* saved characters *)

	maxv,				(* abs(v) should not exceed this *)
	maxh,				(* abs(h) should not exceed this *)
	maxs,				(* max stack depth *)
	maxvsofar, maxhsofar, maxssofar,		(* record high levels *)
	totalpages,									(* total number of pages *)
	pagecount : LONGINT;					(* total number of pages so far *)

	s,									(* current stack size *)
	ss : LONGINT;				(* stack size to print *)
	showing : BOOLEAN;	(* current command translated in full? *)

	oldbackpointer,						(* previous bop command *)
	newbackpointer : LONGINT;	(* current bop command *)
	started : BOOLEAN;				(* starting page found? *)

	postloc,							(* start of postable *)
	firstbackpointer,				(* pointer following post *)
	startloc,							(* first page to process *)
	afterpre : LONGINT;		(* byte loc immediately after preamble *)

	k,m,n,p,q : LONGINT;		(* general purpose registers *)

	r : Files.Rider;					(* rider for TFM file *)
	TFMFile : Files.File;			(* current TFM file *)

	DVIname : ARRAY 256 OF CHAR;	(* current DVI filename *)
	toOut : BOOLEAN;	(* polpo: the messages of error go to Out, the others nowhere *)


(* ------------------------ PK stuff --------------------------- *)


	dynf,									(* dynamic packing variable *)
	repeatcount,						(* how many times to repeat the next row *)
	rowsleft,								(* how many rows left? *)
	hbit,									(* what is our horizontal position? *)
	pkcount,								(* how many bits of current color left? *)
	bitweight,							(* weight of the current bit *)
	inputbyte : LONGINT;		(* byte we are currently decimating *)

	pkrider : Files.Rider;
	pkpos : LONGINT;

	pkdesignsize,					(* design size in FIXes *)
	pkchecksum,					(* checksum of pixel file *)
	pkmagnification,			(* resolution at which pixel file is prepared *)
	hppp,								(* horizontal points per inch *)
	vppp : LONGINT;			(* vertical points per inch *)

	flagbyte : LONGINT;		(* byte that introduces the character definition *)

	turnon : BOOLEAN;		(* are we black here? *)
	endofpacket : LONGINT;	(* where we expect the end of the packet to be *)
	packetlength,					(* length of the character packet *)
	chr,									(* character we are reading *)
	tfmwidth,							(* character tfm width *)
	xoff, yoff,							(* x & y offsets of character *)
	pkwidth, pkheight,				(* pixel width & height of character *)
	dx, dy : LONGINT;			(* escapement values *)

	i, j : LONGINT;				(* general purpose variables *)

	PKFilename : ARRAY namelength OF CHAR;		(* PK font filename *)
	PKFilesize : LONGINT;										(* Size of PK file *)
	PKptr : TVA.PKCachePtr;								(* pointer to PK file *)

	found,								(* character found in PK file *)
	draw : BOOLEAN;			(* draw the current character *)
	CharBitmap : POINTER TO ARRAY OF SHORTINT;	(* bitmap of char; polpo: as large as needed *)

	curlinepos, fntpos, linerepcnt, rpos : LONGINT;
	PKCharCounter : LONGINT;

	alpha, beta : LONGINT;


	beginofpage : POINTER TO ARRAY OF LONGINT;	(* beginning of pages *)
	pagenumber : LONGINT;	(* index into array beginofpage *)

	(* polpo: the page being drawn into the picture pict: zoom pixels of the page in a pixel of pict each way,
		the page pageW by pageH pixels, the DVI origin one inch from its upper left corner *)
	pict : Pictures.Picture;
	zoom, pageW, pageH, pictW, pictH : LONGINT;
	loaded : ARRAY 256 OF CHAR;	(* the DVI file read *)


(*--------------------------- Forward Declarations ------------------------------*)


PROCEDURE ^error(n : INTEGER);
PROCEDURE ^GetByte() : LONGINT;
PROCEDURE ^SignedByte() : LONGINT;
PROCEDURE ^GetTwoBytes() : LONGINT;
PROCEDURE ^SignedPair() : LONGINT;
PROCEDURE ^GetThreeBytes() : LONGINT;
PROCEDURE ^SignedTrio() : LONGINT;
PROCEDURE ^SignedQuad() : LONGINT;
PROCEDURE ^MoveToByte(n : LONGINT);
PROCEDURE ^ReadTFMWord();
PROCEDURE ^PixelRound(p : LONGINT) : LONGINT;
PROCEDURE ^StartMatch() : BOOLEAN;


(*--------------------PK Procedures ---------------------------*)


PROCEDURE PKByte() : LONGINT;
VAR chr : CHAR;
BEGIN (* PKByte *)
	TPK.Read(PKptr, pkpos, chr);
	INC(pkpos);
	RETURN ORD(chr)
END PKByte;


PROCEDURE Get2Bytes() : LONGINT;
VAR a : LONGINT;
BEGIN (* Get2Bytes *)
	a := PKByte();
	RETURN a * 256 + PKByte()
END Get2Bytes;


PROCEDURE Get4Bytes() : LONGINT;
VAR a : LONGINT;
BEGIN (* Get4Bytes *)
	a := Get2Bytes();
	IF a > 32767 THEN DEC(a, 65536) END; (* IF *)
	RETURN a * 65536 + Get2Bytes()
END Get4Bytes;


PROCEDURE GetNybble() : LONGINT;
VAR temp : LONGINT;
BEGIN (* GetNybble *)
	IF bitweight = 0 THEN inputbyte := PKByte(); bitweight := 16 END; (* IF *)
	temp := inputbyte DIV bitweight;	DEC(inputbyte, temp * bitweight);
	bitweight := bitweight DIV 16;	RETURN temp
END GetNybble;


PROCEDURE GetBit() : BOOLEAN;
VAR temp : BOOLEAN;
BEGIN (* GetBit *)
	bitweight := bitweight DIV 2;
	IF bitweight = 0 THEN inputbyte := PKByte(); bitweight := 128 END; (* IF *)
	temp := inputbyte >= bitweight;
	IF temp THEN DEC(inputbyte, bitweight) END; (* IF *)
	RETURN temp
END GetBit;


(*----------------------------------------------------------*)


PROCEDURE PackFont(repcnt : BOOLEAN;	val : LONGINT);
(* create bitmap of character to draw *)

	PROCEDURE AddChar(col : SHORTINT;	repcnt : LONGINT);
	VAR i, j, k : LONGINT;
	BEGIN (* AddChar *)
		FOR i := 0 TO repcnt-1 DO
			CharBitmap[fntpos] := col;
			INC(fntpos);	INC(curlinepos);
			IF curlinepos >= pkwidth THEN
				FOR j := 0 TO linerepcnt-1 DO
					FOR k := fntpos-pkwidth TO fntpos-1 DO
						CharBitmap[fntpos] := CharBitmap[k];
						INC(fntpos)
					END (* FOR *)
				END; (* FOR *)
				curlinepos := 0;	linerepcnt := 0
			END (* IF *)
		END (* FOR *)
	END AddChar;

BEGIN (* PackFont *)
	IF draw THEN	(* drawing this character *)
		IF repcnt THEN	(* repeat *)
			INC(linerepcnt, val)
		ELSE IF turnon THEN	(* BLACK *)
				AddChar(black, val)
			ELSE	(* WHITE *)
				AddChar(white, val)
			END (* IF *)
		END (* IF *)
	END (* IF *)
END PackFont;


PROCEDURE PKPackedNum() : LONGINT;
VAR i, j : LONGINT;
BEGIN (* PKPackedNum *)
	i := GetNybble();
	IF i = 0 THEN
		REPEAT j := GetNybble(); INC(i)
		UNTIL j # 0;
		WHILE i > 0 DO j := j * 16 + GetNybble(); DEC(i) END; (* WHILE *)
		RETURN (j - 15 + (13 - dynf) * 16 + dynf)
	ELSE
		IF i <= dynf THEN RETURN i
		ELSE
			IF i < 14 THEN RETURN (i - dynf - 1) * 16 + GetNybble() + dynf + 1
			ELSE
				IF repeatcount # 0 THEN error(100) END; (* IF *)
				repeatcount := 1;
				IF i = 14 THEN repeatcount := PKPackedNum() END; (* IF *)
				PackFont(TRUE, repeatcount);	RETURN PKPackedNum()
			END (* IF *)
		END (* IF *)
	END (* IF *)
END PKPackedNum;


PROCEDURE SkipSpecials();
VAR i, j, tmp : LONGINT;
BEGIN (* SkipSpecials *)
	REPEAT
		flagbyte := PKByte();
		IF flagbyte >= 240 THEN
			CASE flagbyte OF
				pkxxx1..243 : i := 0;
					FOR j := pkxxx1 TO flagbyte DO i := 256 * i + PKByte() END; (* FOR *)
					FOR j := 1 TO i DO tmp := PKByte() END; (* FOR *)
				|pkyyy : tmp := Get4Bytes()
				|pkpost :
				|pknoop :
				|pkpre..255 : error(104)
			END (* CASE *)
		END (* IF *)
	UNTIL (flagbyte < 240) OR (flagbyte = pkpost)
END SkipSpecials;


PROCEDURE ReadLongCharPreamble();
BEGIN (* ReadLongCharPreamble *)
	packetlength := Get4Bytes();	chr := Get4Bytes();
	endofpacket := packetlength + pkpos;
	INC(packetlength, 9);	tfmwidth := Get4Bytes();	dx := Get4Bytes();
	dy := Get4Bytes();	pkwidth := Get4Bytes();	pkheight := Get4Bytes();
	xoff := Get4Bytes();	yoff := Get4Bytes()
END ReadLongCharPreamble;


PROCEDURE ReadExtShortCharPreamble();
BEGIN (* ReadExtShortCharPreamble *)
	packetlength := (flagbyte - 4) * 65536 + Get2Bytes();	chr := PKByte();
	endofpacket := packetlength + pkpos;	INC(packetlength, 4);	i := PKByte();
	tfmwidth := i * 65536 + Get2Bytes();	dx := Get2Bytes() * 65536;	dy := 0;
	pkwidth := Get2Bytes();	pkheight := Get2Bytes();
	xoff := Get2Bytes();	yoff := Get2Bytes();
	IF xoff > 32767 THEN DEC(xoff, 65536) END; (* IF *)
	IF yoff > 32767 THEN DEC(yoff, 65536) END (* IF *)
END ReadExtShortCharPreamble;


PROCEDURE ReadShortCharPreamble();
BEGIN (* ReadShortCharPreamble *)
	packetlength := flagbyte * 256 + PKByte();	chr := PKByte();
	endofpacket := packetlength + pkpos;	INC(packetlength, 3);	i := PKByte();
	tfmwidth := i * 65536 + Get2Bytes();	dx := PKByte() * 65536;	dy := 0;
	pkwidth := PKByte();	pkheight := PKByte();
	xoff := PKByte();	yoff := PKByte();
	IF xoff > 127 THEN DEC(xoff, 256) END; (* IF *)
	IF yoff > 127 THEN DEC(yoff, 256) END (* IF *)
END ReadShortCharPreamble;


PROCEDURE TranslatePK();
BEGIN (* TranslatePK *)
	bitweight := 0;
	IF dynf = 14 THEN	(* get raster representation one bit at a time *)
		FOR i := 1 TO pkheight DO
			FOR j := 1 TO pkwidth DO
				IF GetBit() THEN	(* polpo: the bits were read, not kept *)
					IF draw THEN CharBitmap[fntpos] := black END
				ELSIF draw THEN CharBitmap[fntpos] := white
				END; (* IF *)
				INC(fntpos)
			END (* FOR *)
		END (* FOR *)
	ELSE	(* create normally packed raster *)
		rowsleft := pkheight;	hbit := pkwidth;	repeatcount := 0;
		WHILE rowsleft > 0 DO
			pkcount := PKPackedNum();	PackFont(FALSE, pkcount);
			IF pkcount >= hbit THEN
				DEC(rowsleft, repeatcount+1);	repeatcount := 0;
				DEC(pkcount, hbit);	hbit := pkwidth;	DEC(rowsleft, pkcount DIV pkwidth);
				pkcount := pkcount MOD pkwidth
			END; (* IF *)
			DEC(hbit, pkcount);	turnon := ~turnon
		END; (* WHILE *)
		IF (rowsleft # 0) OR (hbit # pkwidth) THEN error(106) END (* IF *)
	END (* IF *)
END TranslatePK;


PROCEDURE UnpackPK(ch : LONGINT; z : LONGINT);
VAR tmp, a, b, c : LONGINT;
BEGIN (* UnpackPK *)
	dynf := flagbyte DIV 16;
	flagbyte := flagbyte MOD 16;	turnon := flagbyte >= 8;
	IF turnon THEN DEC(flagbyte, 8) END; (* IF *)
	IF flagbyte = 7 THEN ReadLongCharPreamble()
	ELSE
		IF flagbyte > 3 THEN ReadExtShortCharPreamble()
		ELSE ReadShortCharPreamble()
		END (* IF *)
	END; (* IF *)
	INC(PKCharCounter);
	IF (chr < 0) OR (chr > 255) THEN pkpos := endofpacket;	RETURN END;	(* polpo: only 256 characters a font *)
	a := tfmwidth DIV 256;	b := a DIV 256;	c := b DIV 256;
	b0 := c;	b1 := b - c;	b2 := a - b*256;	b3 := tfmwidth - a*256;
	width[widthptr+chr] := (((((b3*z) DIV 400)+(b2*z)) DIV 400)+(b1*z)) DIV beta;
	IF b0 > 0 THEN
		IF b0 < 255 THEN error(35)
		ELSE DEC(width[widthptr+chr], alpha)
		END (* IF *)
	END; (* IF *)

	IF width[widthptr+chr] = 0 THEN
		width[widthptr+chr] := invalidwidth;	pixelwidth[widthptr+chr] := 0
	ELSE
		pixelwidth[widthptr+chr] := PixelRound(width[widthptr+chr])	(* polpo: was pkwidth, the width of the bitmap *)
	END; (* IF *)
	IF ch = chr THEN draw := TRUE;	found := TRUE
	ELSE draw := FALSE END; (* IF *)
	IF draw THEN
		TranslatePK();
		IF endofpacket # pkpos THEN error(105) END (* IF *)
	ELSE pkpos := endofpacket	(* polpo: only the widths are needed *)
	END (* IF *)
END UnpackPK;


PROCEDURE ReadPK(z : LONGINT);
VAR tmp, i, j : LONGINT;
BEGIN (* ReadPK *)
	IF PKByte() # pkpre THEN error(101) END; (* IF *)
	IF PKByte() # pkid THEN error(102) END; (* IF *)
	j := PKByte();
	FOR i := 1 TO j DO tmp := PKByte() END; (* FOR *)
	pkdesignsize := Get4Bytes();	pkchecksum := Get4Bytes();
	hppp := Get4Bytes();	vppp := Get4Bytes();
	pkmagnification := ENTIER(hppp * 72.27/65536 + 0.5);
	IF hppp # vppp THEN error(103) END; (* IF *)

	SkipSpecials();
	widthbase[nf] := widthptr;	PKCharCounter := 0;
	FOR i := widthptr TO widthptr + 255 DO width[i] := invalidwidth;	pixelwidth[i] := 0 END;	(* polpo *)
	fontBC[nf] := 0;	fontEC[nf] := 255;
	alpha := 16;
	WHILE z >= 40000000 DO
		z := z DIV 2;	INC(alpha, alpha)
	END; (* WHILE *)
	beta := 256 DIV alpha;	alpha := alpha * z;
	WHILE flagbyte # pkpost DO
		UnpackPK(-1, z);	SkipSpecials()
	END; (* WHILE *)
	INC(widthptr, 256)	(* polpo: was PKCharCounter: the next font took the widths of characters beyond it *)
END ReadPK;


(* polpo: the file name in the current directory or on the search path of polpo, else in dir (a directory of the
	root such as "share/tex/") *)
PROCEDURE OldIn(dir, name : ARRAY OF CHAR) : Files.File;
VAR F : Files.File;	path : ARRAY 192 OF CHAR;	i, j : LONGINT;
BEGIN (* OldIn *)
	F := Files.Old(name);
	IF (F = NIL) & (name[0] # "/") THEN
		i := 0;	WHILE dir[i] # 0X DO path[i] := dir[i];	INC(i) END;
		j := 0;	WHILE (name[j] # 0X) & (i < LEN(path) - 1) DO path[i] := name[j];	INC(i);	INC(j) END;
		path[i] := 0X;	F := Files.Old(path)
	END; (* IF *)
	RETURN F
END OldIn;


PROCEDURE OpenPKFile(name : ARRAY OF CHAR) : BOOLEAN;
VAR
	F : Files.File;	R : Files.Rider;
BEGIN (* OpenPKFile *)
	F := OldIn("share/tex/pk/", name);	(* polpo: where the package tex-fonts puts them *)
	IF F = NIL THEN F := OldIn("share/tex/", name) END; (* IF *)
	IF F = NIL THEN	(* PK file does not exist *)
		PKFilesize := -1;	PKptr := NIL;	RETURN FALSE
	END; (* IF *)
	PKFilesize := Files.Length(F);
	PKptr := NIL;	NEW(PKptr, PKFilesize);
	Files.Set(R, F, 0);	Files.ReadBytes(R, PKptr^, PKFilesize);
	Files.ReleaseRead(F);	pkpos := 0;	RETURN TRUE
END OpenPKFile;


(* -----------------------DVI Procedures ----------------------*)


PROCEDURE Initialize();
(* sets all initial values *)
BEGIN (* Initialize *)
	nf := 0;
	widthptr := 0;
	fontname[0] := 1;
	fontspace[invalidfont] := 0;
	fontBC[invalidfont] := 1;
	fontEC[invalidfont] := 0;
	fontpk[invalidfont] := NIL;
	maxpages := 1000000;
	startvals := 0;
	startthere[0] := FALSE;
	inpostamble := FALSE;
	textptr := 0;
	maxv := 1777777777;
	oldbackpointer := -1;
	started := FALSE;
	resolution := 600;
	newmag := 0;
	pagenumber := 0;	pagecount := 0;	(* polpo: a file is read again by Reload *)
	maxvsofar := 0;	maxhsofar := 0;	maxssofar := 0
END Initialize;


PROCEDURE CloseUp();
(* tidies everything up nicely *)
BEGIN (* CloseUp *)
	dvifile := NIL;	tfmfile := NIL;	CharBitmap := NIL;	PKptr := NIL;	loaded := ""
END CloseUp;


PROCEDURE Terminate();
(* quit program *)
BEGIN (* Terminate *)
	CloseUp();	HALT(100)
END Terminate;


(* polpo: the messages of error go to Out; the log, which nobody read, is gone *)
PROCEDURE LStr(s : ARRAY OF CHAR);
BEGIN IF toOut THEN Out.String(s) END
END LStr;

PROCEDURE LInt(n : LONGINT);
BEGIN IF toOut THEN Out.Int(n, 1) END
END LInt;

PROCEDURE LLn;
BEGIN IF toOut THEN Out.Ln END
END LLn;


PROCEDURE Log(str1 : ARRAY OF CHAR);
BEGIN (* Log *)
	LStr(str1);	LLn
END Log;


PROCEDURE Log2(str1 : ARRAY OF CHAR; n1 : LONGINT);
BEGIN (* Log2 *)
	LStr(str1);
	LInt(n1);	LLn
END Log2;


PROCEDURE Log3(str1 : ARRAY OF CHAR; n1 : LONGINT; 
								str2 : ARRAY OF CHAR);
BEGIN (* Log3 *)
	LStr(str1);
	LInt(n1);
	LStr(str2);	LLn
END Log3;


PROCEDURE Log4(str1 : ARRAY OF CHAR; n1 : LONGINT; 
								str2 : ARRAY OF CHAR; n2 : LONGINT);
BEGIN (* Log4 *)
	LStr(str1);
	LInt(n1);
	LStr(str2);
	LInt(n2);	LLn
END Log4;


PROCEDURE Log5(str1 : ARRAY OF CHAR; n1 : LONGINT; 
						str2 : ARRAY OF CHAR; n2 : REAL; str3 : ARRAY OF CHAR);
BEGIN (* Log5 *)
	LStr(str1);
	LInt(n1);
	LStr(str2);
	LInt(ENTIER(n2));
	LStr(str3);	LLn
END Log5;


PROCEDURE Abort(str1 : ARRAY OF CHAR; n1 : LONGINT; 
								str2 : ARRAY OF CHAR; n2 : LONGINT);
BEGIN (* Abort *)
	Log4(str1, n1, str2, n2);
	Terminate()
END Abort;

PROCEDURE BadDVI(str1 : ARRAY OF CHAR; n1 : LONGINT; 
								str2 : ARRAY OF CHAR; n2 : LONGINT);
BEGIN (* BadDVI *)
	Log("    Bad DVI file: ");
	Log4(str1, n1, str2, n2);
	Terminate()
END BadDVI;


PROCEDURE OpenDVIFile(name : ARRAY OF CHAR) : BOOLEAN;
(* open a new DVI file for viewing; polpo: the name as parameter, FALSE with a message for a file that is not a
	finished DVI file (TeX writes the postamble and its 223s last) *)
VAR
	F : Files.File;	R : Files.Rider;
BEGIN (* OpenDVIFile *)
	COPY(name, DVIname);	dvifile := NIL;	size := 0;
	F := Files.Old(name);
	IF F # NIL THEN
		size := Files.Length(F);
		IF size >= 53 THEN
			NEW(dvifile, size);	Files.Set(R, F, 0);	Files.ReadBytes(R, dvifile^, size)
		END; (* IF *)
		Files.ReleaseRead(F)
	END; (* IF *)
	pos := 0;
	IF F = NIL THEN Out.String("TeXView: ");	Out.String(name);	Out.String(" not found");	Out.Ln;	RETURN FALSE
	ELSIF (dvifile = NIL) OR (ORD(dvifile[0]) # pre) OR (ORD(dvifile[1]) # idbyte) OR (ORD(dvifile[size-1]) # 223) THEN
		Out.String("TeXView: ");	Out.String(name);	Out.String(" is not a finished DVI file");	Out.Ln;
		dvifile := NIL;	RETURN FALSE
	END; (* IF *)
	RETURN TRUE
END OpenDVIFile;


PROCEDURE error(n : INTEGER);
(* output errormessages and take necessary actions *)
BEGIN (* error *)
	toOut := TRUE;	Out.String("TeXView: ");
	CASE n OF
			0 : BadDVI("FirstByte isn't start of preamble!", -1, "#", -1)
		|  1 :	Log3("identificaion in byte 1 should be ", idbyte, "!")
		|  2 :	BadDVI("numerator is ", numerator, "#", -1)
		|  3 :	BadDVI("denominator is ", denominator, "#", -1)
		|  4 :	BadDVI("magnification is ", mag, "#", -1)
		|  5 :	BadDVI("only ", n, " bytes long", -1)
		|  6 :	BadDVI("all 223's", -1, "#", -1)
		|  7 :	BadDVI("ID byte is ", k, "#", -1)
		|  8 :	BadDVI("post pointer ", q, " at byte ", m-3)
		|  9 :	BadDVI("byte ", q, " is not post", -1)
		| 10:	Log("numerator doesn't match the preamble!")
		| 11:	Log("denominator doesn't match the preamble!")
		| 12:	Log("magnification doesn't match the preamble!")
		| 13:	Log2("warning: observed maxv was ", maxvsofar)
		| 14:	Log2("warning: observed maxh was ", maxhsofar)
		| 15:	Log2("warning: observed maxstackdepth was ", maxssofar)
		| 16:	Log3("byte ", pos-1, " is not postpost!")
		| 17:	Log3("bad postamble pointer in byte ", pos - 4, "!")
		| 18:	Log5("identification in byte ", pos - 1, " should be ", idbyte, "!")
		| 19:	BadDVI("signature in byte ", pos - 1, " should be 223", -1)
		| 20:	Log3("not enough signature bytes at end of file (", pos - k, ")")
		| 21:	Abort("DVI capacity exceeded (max fonts = ", maxfont, "!", -1)
		| 22:	Abort("DVI capacity exceeded (name size = ", namesize, "!", -1)
		| 23:	Abort("DVI capacity exceeded (max font name length = ",
						namelength, "!", -1)
		| 24:	Log("---not loaded, TFM file can't be opened!")
		| 25:	Log3("---not loaded, bad scale (", q, "!")
		| 26:	Log("---not loaded, bad design size!")
		| 27:	Log("---beware: check sums do not agree!")
		| 28:	Log("---beware: design sizes do not agree!")
		| 29:	Log("---check sum doesn't match previous definition!")
		| 30:	Log("---scaled size doesn't match previous definition!")
		| 31:	Log("---design size doesn't match previous definition!")
		| 32:	Log("---font name doesn't match previous definition!")
		| 33:	Log("Unable to open TFM file")
		| 34:	Log("---not loaded, DVI needs larger width table")
		| 35:	Log("---not loaded, TFM file is bad")
		| 36:	BadDVI("page link ", p, " after byte ", q)
		| 37:	BadDVI("byte ", q, " is not bop", -1)
		| 38:	Abort("starting page number could not be found!", -1, "#", -1)
		| 39:	Log5("there are really ", pagecount, " pages, not ", totalpages, "!")
		| 40:	BadDVI("the file ended prematurely", -1, "#", -1)
		| 41:	BadDVI("byte ", pos-1, " is not bop", -1)
		| 42:	Log5("backpointer in byte ", pos-4, " should be ", oldbackpointer, "!")
		| 43:	BadDVI("page ended unexpectedly", -1, "#", -1)
		| 44:	Log("bop occurred before eop!")
		| 45:	Log3("stack not empty at end of page (level ", s, ")!")
		| 46:	Log("deeper than claimed in postamble!")
		| 47:	Log3("DVI capacity exceeded (stack size = ", stacksize, ")")
		| 48:	Log("(illegal at level zero)!")
		| 49:	Log4("arithmetic overflow! parameter changed from ", q, " to ", infinity-h)
		| 50:	Log4("arithmetic overflow! parameter changed from ", q, " to ", -h-infinity)
		| 51:	Log3("warning: |h| > ", maxh, "!")
		| 52:	Log("string of negative length!")
		| 53:	Log("non-ASCII character in xxx command!")
		| 54:	Log("preamble command within a page!")
		| 55:	Log("postamble command within a page!")
		| 56:	Log("undefined command!")
		| 57:	Log4("arithmetic overflow! parameter changed from ", p, " to ", infinity - v)
		| 58:	Log4("arithmetic overflow! parameter changed from ", p, " to ", -v-infinity)
		| 59:	Log3("warning: |v| > ", maxv, "!")
		| 60:	Log3("invalid font selection : font ", p, " was never defined!")
		| 61:	Log5("backpointer in byte ", pos-4, " should be ", oldbackpointer, "!")
		| 80:	Log3("character ", p, " invalid in font ")

(* PK errors *)
		|100: Out.String("Second repeat count for this row")
		|101: Out.String("Bad PK file:  pre command missing!")
		|102: Out.String("Wrong version of PK file!")
		|103: Out.String("Warning:  aspect ration not 1:1!")
		|104: Out.String("Unexpected ");	Out.Int(flagbyte, 1);	Out.String("!")
		|105: Out.String("Bad PK file: Bad packet length!")
		|106: Out.String("Bad PK file: More bits than required!")
		
		|107: Out.String("PK File Missing!  ");	Out.String(PKFilename);	Out.Ln
	END; (* CASE *)
	toOut := FALSE
END error;


PROCEDURE ProcessPreamble();
(* Process the preamble of the DVI file *)
BEGIN (* ProcessPreamble *)
	p := GetByte();
	IF p # pre THEN
		error(0)
	END; (* IF *)
	p := GetByte();
	IF p # idbyte THEN
		error(1)
	END; (* IF *)
	
	(* compute conversion factors *)
	numerator := SignedQuad();	denominator := SignedQuad();
	IF numerator <= 0 THEN error(2) END; (* IF *)
	IF denominator <= 0 THEN error(3) END; (* IF *)
	Log4("numerator/denominator = ", numerator, "/", denominator);
	tfmconv := (25400000.0/numerator)*(denominator/473628672)/16.0;
	conv := (numerator/254000.0)*(resolution/denominator);
	mag := SignedQuad();
	IF newmag > 0 THEN mag := newmag
	ELSE IF mag <= 0 THEN error(4) END (* IF *)
	END; (* IF *)
	trueconv := conv;	conv := trueconv*(mag/1000.0);
	Log5("magnification = ", mag, " ; ", conv, " pixels per DVI unit");

	p := GetByte();
	afterpre := pos + p;
END ProcessPreamble;


PROCEDURE FindPostamble();
(* find the postamble, working back from the end of the DVI file *)
BEGIN (* FindPostamble *)
	n := size;
	IF n < 53 THEN error(5) END; (* IF *)
	m := n - 4;
	REPEAT
		IF m = 0 THEN error(6) END; (* IF *)
		MoveToByte(m);	k := GetByte();	DEC(m)
	UNTIL k # 223;
	IF k # idbyte THEN error(7) END; (* IF *)
	MoveToByte(m - 3);	q := SignedQuad();
	IF (q < 0) OR (q > m - 33) THEN error(8) END; (* IF *)
	MoveToByte(q);	k := GetByte();
	IF k # post THEN error(9) END; (* IF *)
	postloc := q;	firstbackpointer := SignedQuad()
END FindPostamble;


PROCEDURE FirstPar(o : LONGINT) : LONGINT;
(* computes first parameter of each opcode *)
BEGIN (* FirstPar *)
	CASE o OF
		0..127 : RETURN o
		|set1, put1, fnt1, xxx1, fntdef1 : RETURN GetByte()
		|set1+1, put1+1, fnt1+1, xxx1+1, fntdef1+1 : RETURN GetTwoBytes()
		|set1+2, put1+2, fnt1+2, xxx1+2, fntdef1+2 : RETURN GetThreeBytes()
		|right1, w1, x1, down1, y1, z1 : RETURN SignedByte()
		|right1+1, w1+1, x1+1, down1+1, y1+1, z1+1 : RETURN SignedPair()
		|right1+2, w1+2, x1+2, down1+2, y1+2, z1+2 : RETURN SignedTrio()
		|set1+3, put1+3, fnt1+3, xxx1+3, fntdef1+3, right1+3, w1+3, x1+3, 
			down1+3, y1+3, z1+3, setrule, putrule : RETURN SignedQuad()
		|nop, bop, eop, push, pop, pre, post, postpost, 250..255 : RETURN 0
		|w0 : RETURN w
		|x0 : RETURN x
		|y0 : RETURN y
		|z0 : RETURN z
		|171..234 : RETURN o - fntnum0
	END (* CASE *)
END FirstPar;


PROCEDURE PrintFont(f : LONGINT);
VAR s : ARRAY 2 OF CHAR;
BEGIN (* PrintFont *)
	IF f = invalidfont THEN Log("Undefined font!")
	ELSE
		FOR k := fontname[f] TO fontname[f+1] - 1 DO
			s[0] := names[k];	s[1] := 0X;	LStr(s)
		END (* FOR *)
	END; (* IF *)
	LLn
END PrintFont;


PROCEDURE OpenTFMFile();
(* opens and intializes the current TFM file *)
BEGIN (* OpenTFMFile *)
	tpos := 0;	tfmsize := 0;
	TFMFile := OldIn("share/tex/", curname);	(* polpo: where TeX finds them too; tfmsize 0 without one *)
	IF TFMFile = NIL THEN RETURN END; (* IF *)
	tfmsize := Files.Length(TFMFile);
	Files.Set(r, TFMFile, tpos);
END OpenTFMFile;


PROCEDURE InTFM(z : LONGINT) : BOOLEAN;
(* input TFM data or return false *)
VAR
	k, lh, nw, wp, alpha, beta : LONGINT;
BEGIN (* InTFM *)
	(* read past the header data *)
	ReadTFMWord();	lh := b2 * 256 + b3;	ReadTFMWord();
	fontBC[nf] := b0 * 256 + b1;	fontEC[nf] := b2 * 256 + b3;
	IF fontEC[nf] < fontBC[nf] THEN fontBC[nf] := fontEC[nf] + 1 END; (* IF *)
	IF widthptr + fontEC[nf] - fontBC[nf] + 1 > maxwidth THEN
		error(34);	RETURN FALSE
	END;  (* IF *)
	wp := widthptr + fontEC[nf] - fontBC[nf] + 1;	ReadTFMWord();
	nw := b0 * 256 + b1;
	IF (nw = 0) OR (nw > 256) THEN 
		error(35); RETURN FALSE END; (* IF *)
	FOR k := 1 TO 3 + lh DO
		IF tpos = tfmsize THEN 
			error(35) END; (* IF *)
		ReadTFMWord();
		IF k = 4 THEN
			IF b0 < 128 THEN
				tfmchecksum := (((b0 * 256 + b1) * 256 + b2) * 256 + b3)
			ELSE
				tfmchecksum := ((((b0 - 256) * 256 + b1) * 256 + b2) * 256 + b3)
			END (* IF *)
		ELSIF k = 5 THEN
			IF b0 < 128 THEN
				tfmdesignsize := ENTIER(tfmconv * (((b0 * 256 + b1) * 256 + b2) * 256 + b3) + 0.5)
			ELSE 
				error(35); RETURN FALSE END (* IF *)
		END (* IF *)
	END; (* FOR *)

	(* store character-width indices at the end of the width table *)
	IF wp > 0 THEN
		FOR k := widthptr TO wp - 1 DO
			ReadTFMWord();
			IF b0 > nw THEN 
			error(35); RETURN FALSE END; (* IF *)
			width[k] := b0
		END (* FOR *)
	END; (* IF *)

	(* read and convert the width values, setting up the inwidth table *)
	alpha := 16;
	WHILE z >= 40000000 DO
		z := z DIV 2;	INC(alpha, alpha)
	END; (* WHILE *)
	beta := 256 DIV alpha;	alpha := alpha * z;
	FOR k := 0 TO nw - 1 DO
		ReadTFMWord();
		inwidth[k] := (((((b3*z) DIV 400)+(b2*z)) DIV 400)+(b1*z)) DIV beta;
		IF b0 > 0 THEN
			IF b0 < 255 THEN 
				error(35); RETURN FALSE
			ELSE inwidth[k] := inwidth[k] - alpha END (* IF *)
		END (* IF *)
	END; (* FOR *)

	(* move widths from inwidth to width, and append pixelwidth values *)
	IF inwidth[0] # 0 THEN 
		error(35); RETURN FALSE END; (* IF *)
	widthbase[nf] := widthptr - fontBC[nf];
	IF wp > 0 THEN
		FOR k := widthptr TO wp - 1 DO
			IF width[k] = 0 THEN width[k] := invalidwidth;	pixelwidth[k] := 0
			ELSE
				width[k] := inwidth[width[k]];
				pixelwidth[k] := PixelRound(width[k])
			END (* IF *)
		END (* FOR *)
	END; (* IF *)
	widthptr := wp;	RETURN TRUE
END InTFM;


PROCEDURE DefineFont(e : LONGINT);
(* does the necessary things when a fntdef command is being processed *)
VAR
	f, c, d, r, j, p, q, m, n, k, tmpcount : LONGINT;
	mismatch, done : BOOLEAN;
BEGIN (* DefineFont *)
	IF nf = maxfont THEN error(21) END; (* IF *)
	fontnum[nf] := e;	f := 0;
	WHILE fontnum[f] # e DO INC(f) END; (* WHILE *)

	(* read font parameters into position for font nf, and print font name *)
	c := SignedQuad();	fontchecksum[nf] := c;
	q := SignedQuad();	fontscaledsize[nf] := q;
	d := SignedQuad();	fontdesignsize[nf] := d;
	IF (q <= 0) OR (d <= 0) THEN m := 1000
	ELSE m := ENTIER((1000.0 * conv * q)/(trueconv * d) + 0.5) END; (* IF *)
	p := GetByte();	n := GetByte();
	IF fontname[nf] + n + p > namesize THEN error(22) END; (* IF *)
	fontname[nf+1] := fontname[nf] + n + p;	Log2("Font: ", e);
	IF n + p = 0 THEN Log("null font name!")
	ELSE
		FOR k := fontname[nf] TO fontname[nf+1] - 1 DO
			names[k] := CHR(GetByte());
		END  (* FOR *)
	END; (* IF *)
	IF inpostamble THEN
		PrintFont(nf);
		IF m # 1000 THEN Log2(" scaled ", m) END (* IF *)
	END; (* IF *)

	IF f = nf THEN	(* define new font *)
		r := 0;
		FOR k := fontname[nf] TO fontname[nf+1] - 1 DO
			IF r + 4 > namelength THEN error(23) END; (* IF *)
			IF ((names[k] >= " ") & (names[k] <= "~")) THEN
				PKFilename[r] := names[k];	INC(r);
			END  (* IF *)
		END; (* FOR *)
		PKFilename[r] := ".";	PKFilename[r+1] := "6";
		PKFilename[r+2] := "0";	PKFilename[r+3] := "0";
		PKFilename[r+4] := "p";	PKFilename[r+5] := "k";
		PKFilename[r+6] := 0X;
		
		IF TPK.Find(PKFilename) THEN	(* polpo: from the cache, read for an earlier file *)
			PKptr := TPK.GetFont(PKFilename);	done := TRUE
		ELSE
			done := OpenPKFile(PKFilename) & TPK.Insert(PKFilename, PKFilesize, SYSTEM.VAL(LONGINT, PKptr))
		END; (* IF *)
		IF done THEN	(* get pk info from file *)
			pkpos := 0;	ReadPK(q);	fontpk[nf] := PKptr;	fontmag[nf] := m;	PKptr := NIL;
			fontspace[nf] := q DIV 6;
			INC(nf)
		END; (* IF *)
		IF ~done THEN	(* error with PK file => get TFM file *)

			(* load new TFM font *)
			r := 0;
			FOR k := fontname[nf] TO fontname[nf+1] - 1 DO
				IF r + 4 > namelength THEN error(23) END; (* IF *)
				IF ((names[k] >= " ") & (names[k] <= "~")) THEN
					curname[r] := names[k];	INC(r);
				END  (* IF *)
			END; (* FOR *)
			curname[r] := ".";	curname[r+1] := "t";	curname[r+2] := "f";
			curname[r+3] := "m";	curname[r+4] := 0X;
	
			OpenTFMFile();
			IF tpos = tfmsize THEN
				Out.String("TeXView: neither ");	Out.String(PKFilename);	Out.String(" nor ");	Out.String(curname);	Out.Ln
			ELSE
				IF (q <= 0) OR (q >= 1000000000) THEN error(25)
				ELSE IF (d <= 0) OR (d >= 1000000000) THEN error(26)
						ELSE IF InTFM(q) THEN
							fontspace[nf] := q DIV 6;
							IF (c # 0) & (tfmchecksum # 0) & (c # tfmchecksum) THEN error(27) END; (* IF *)
							IF ABS(tfmdesignsize - d) > 2 THEN error(28) END; (* IF *)
							Log3("---loaded at size ", q, " DVI units");
							d := ENTIER((100.0 * conv * q)/(trueconv * d) + 0.5);
							IF d # 100 THEN Log3(" (this font is magnified ", d, "%)") END; (* IF *)
							Out.String("TeXView: no ");	Out.String(PKFilename);	Out.String(", its characters are left out");	Out.Ln;
							fontpk[nf] := NIL;	INC(nf)
							END (* IF *)
						END (* IF *)
				END (* IF *)
			END (* IF *)
		END (* IF *)

	ELSE	(* f # nf *)
	(*	Out.String("Checking previous font definition");	Out.Ln;*)
		(* check that current font definition matches old one *)
		IF fontchecksum[f] # c THEN error(29) END; (* IF *)
		IF fontscaledsize[f] # q THEN error(30) END; (* IF *)
		IF fontdesignsize[f] # d THEN error(31) END; (* IF *)
		j := fontname[f];	k := fontname[nf];
		IF fontname[f+1] - j # fontname[nf+1] - k THEN mismatch := TRUE
		ELSE
			mismatch := FALSE;
			WHILE j < fontname[f+1] DO
				IF names[j] # names[k] THEN mismatch := TRUE END; (* IF *)
				INC(j);	INC(k)
			END (* WHILE *)
		END; (* IF *)
		IF mismatch THEN error(32) END (* IF *)
	END (* IF *)
END DefineFont;


PROCEDURE ProcessPostamble();
(* process font definitions of the postamble *)
BEGIN (* ProcessPostamble *)
	REPEAT
		k := GetByte();
		IF ((k >= fntdef1) & (k < fntdef1 + 4)) THEN
			p := FirstPar(k);	DefineFont(p);	Log(" ");	k := nop
		END (* IF *)
	UNTIL k # nop;
	IF k # postpost THEN error(16) END (* IF *)
END ProcessPostamble;


PROCEDURE CheckEOF();
(* make sure that the End Of File is well formed *)
BEGIN (* CheckEOF *)
	q := SignedQuad();
	IF q # postloc THEN error(17) END; (* IF *)
	m := GetByte();
	IF m # idbyte THEN error(18) END; (* IF *)
	k := pos;	m := 223;
	WHILE (m = 223) & ~(pos = size) DO
		m := GetByte()
	END; (* WHILE *)
	IF ~(pos = size) THEN error(19)
	ELSIF pos < k + 4 THEN error(20) END (* IF *)
END CheckEOF;


PROCEDURE ReadPostamble();
(* called when positioned 4 bytes after post command.
	read, translate and check the rest of the postamble *)
BEGIN (* ReadPostamble *)
	postloc := pos - 5;
	Log3("Postamble starts at byte ", postloc, ".");
	IF SignedQuad() # numerator THEN error(10) END; (* IF *)
	IF SignedQuad() # denominator THEN error(11) END; (* IF *)
	IF SignedQuad() # mag THEN
		IF newmag = 0 THEN error(12) END; (* IF *)
	END;  (* IF *)
	maxv := SignedQuad();	maxh := SignedQuad();
	Log4("maxv = ", maxv, " maxh = ", maxh);
	maxs := GetTwoBytes();	totalpages := GetTwoBytes();
	Log4("maxstackdepth = ", maxs, ", totalpages = ", totalpages);

	(* compare 'lust' parameters with accumulated facts *)
	IF maxv + 99 < maxvsofar THEN error(13) END; (* IF *)
	IF maxh + 99 < maxhsofar THEN error(14) END; (* IF *)
	IF maxs < maxssofar THEN error(15) END; (* IF *)
	ProcessPostamble();
	CheckEOF();
END ReadPostamble;


PROCEDURE ScanBOP();
(* reads commands following preamble or eop *)
BEGIN (* ScanBOP *)
	REPEAT
		IF pos = size THEN error(40) END; (* IF *)
		k := GetByte();
		IF (k >= fntdef1) & (k < fntdef1 + 4) THEN
			DefineFont(FirstPar(k));	k := nop
		END (* IF *)
	UNTIL k # nop;
	IF k = post THEN inpostamble := TRUE
	ELSE
		IF k # bop THEN error(41) END; (* IF *)
		newbackpointer := pos - 1;	INC(pagecount);
		FOR k := 0 TO 9 DO count[k] := SignedQuad() END; (* FOR *)
		IF SignedQuad() # oldbackpointer THEN error(42) END; (* IF *)
		oldbackpointer := newbackpointer
	END (* IF *)
END ScanBOP;


PROCEDURE SkipPages(bopseen : BOOLEAN);
(* skips over pages that are not being translated *)
VAR downthedrain : LONGINT;
BEGIN (* SkipPages *)
	LOOP
		IF ~bopseen THEN ScanBOP() END; (* IF *)
		IF inpostamble THEN EXIT END; (* IF *)
		IF ~started THEN
			IF StartMatch() THEN
				started := TRUE;	EXIT
			END (* IF *)
		END; (* IF *)
		(* skip until finding eop *)
		REPEAT
			IF pos = size THEN error(40) END;  (* IF *)
			k := GetByte();	p := FirstPar(k);
			CASE k OF
				setrule,putrule : downthedrain := SignedQuad()
				|fntdef1..246 : DefineFont(p)
				|xxx1..242 : WHILE p > 0 DO
										downthedrain := GetByte(); DEC(p)
									END (* WHILE *)
				|bop,pre,post,postpost,250..255 : error(41)
			ELSE END (* CASE *)
		UNTIL k = eop;
		bopseen := FALSE
	END (* LOOP *)
END SkipPages;


PROCEDURE StartMatch() : BOOLEAN;
(* tests if current page might be starting page *)
VAR	match : BOOLEAN;
BEGIN (* StartMatch *)
	match := TRUE;
	FOR k := 0 TO startvals DO
		IF startthere[k] & (startcount[k] # count[k]) THEN match := FALSE END (* IF *)
	END;  (* FOR *)
	RETURN match
END StartMatch;


PROCEDURE MovBOP();
(* count pages, and move to starting page *)
BEGIN (* MovBOP *)
	NEW(beginofpage, totalpages + 1);	(* polpo: as many as there are *)
	q := postloc;	p := firstbackpointer;	startloc := -1;
	IF p < 0 THEN inpostamble := TRUE
	ELSE
		REPEAT
			IF p > q - 46 THEN error (36) END; (* IF *)
			q := p;	MoveToByte(q);	k := GetByte();
			IF k = bop THEN
				INC(pagecount); beginofpage[totalpages-pagenumber-1] := p+45; INC(pagenumber);
			ELSE error(37) END; (* IF *)
			FOR k := 0 TO 9 DO count[k] := SignedQuad() END; (* FOR *)
			p := SignedQuad();
			IF StartMatch() THEN
				startloc := q;	oldbackpointer := p
			END (* IF *)
		UNTIL p < 0;
		IF startloc < 0 THEN error(38) END; (* IF *)
		IF oldbackpointer < 0 THEN startloc := afterpre END; (* IF *)
		MoveToByte(startloc)
	END; (* IF *)
	IF pagecount# totalpages THEN error(39) END (* IF *)
END MovBOP;


PROCEDURE FlushText();
VAR k : LONGINT;
BEGIN (* FlushText *)
	IF textptr > 0 THEN
		Log("[");
(*		FOR k := 1 TO textptr DO Out.Char(textbuf[k]) END; (* IF *)*)
		Log("]");
		textptr := 0
	END (* IF *)
END FlushText;


PROCEDURE OutText(c : CHAR);
BEGIN (* OutText *)
	IF textptr = linelength - 2 THEN FlushText() END; (* IF *)
	INC(textptr);	textbuf[textptr] := c;
END OutText;


PROCEDURE PixelRound(p : LONGINT) : LONGINT;
(* computes pixel widths *)
BEGIN (* PixelRound *)
	RETURN ENTIER(conv * p + 0.5)
END PixelRound;


PROCEDURE OutSpace(p : LONGINT; VAR q : LONGINT);
BEGIN (* OutSpace *)
	IF (p >= fontspace[currentF]) OR (p <= -4 * fontspace[currentF]) THEN
		OutText(" ");	hh := PixelRound(h + p)
	ELSE hh := hh + PixelRound(p) END; (* IF *)
	q := p;
END OutSpace;


PROCEDURE OutVMove(p : LONGINT);
BEGIN (* OutVMove *)
	IF ABS(p) >= 5 * fontspace[currentF] THEN vv := PixelRound(v + p)
	ELSE vv := vv + PixelRound(p) END (* IF *)
END OutVMove;


PROCEDURE SpecialCases(o, p, a : LONGINT) : BOOLEAN;
VAR
	choice, vvv, q, k, r : LONGINT;
	pure, badchar : BOOLEAN;
BEGIN (* SpecialCases *)
	pure := TRUE;
	CASE o OF
		down1..160 : OutVMove(o - down1 + 1);	choice := 1
		|y0..165 : y := p;	OutVMove(o - y0);	choice := 1
		|z0..170 : z := p;	OutVMove(o - z0);	choice := 1
		|fntnum0..234 : choice := 2
		|fnt1..238 : choice := 2
		|fntdef1..246 : DefineFont(p);	choice := 3
		|xxx1..242 : badchar := FALSE;
								IF p < 0 THEN error(52) END; (* IF *)
								FOR k := 1 TO p DO
									q := GetByte();
									IF (q < ORD(" ")) OR (q > ORD("~")) THEN
										badchar := TRUE
									END; (* IF *)
								END; (* FOR *)
								IF badchar THEN error(53) END; (* IF *)
								choice := 3
		|pre : error(54);	RETURN FALSE
		|post, postpost : error(55);	RETURN FALSE
	ELSE
		error(56);	choice := 3
	END; (* CASE *)

	IF choice = 1 THEN	(* finish a command that sets v := v+p *)
		IF (v > 0) & (p > 0) THEN
			IF v > infinity - p THEN 
				Log4("arithmetic overflow! parameter changed from ", p, " to ", infinity - v);
				p := infinity - v END (* IF *)
		END; (* IF *)
		IF (v < 0) & (p < 0) THEN
			IF -v > p + infinity THEN 
			Log4("arithmetic overflow! parameter changed from ", p, " to ", -v-infinity);
			p := -v - infinity END (* IF *)
		END; (* IF *)
		vvv := PixelRound(v + p);
		IF ABS(vvv - vv) > maxdrift THEN
			IF vvv > vv THEN vv := vvv - maxdrift
			ELSE vv := vvv + maxdrift END (* IF *)
		END; (* IF *)
		v := v + p;
		IF ABS(v) > maxvsofar THEN
			IF ABS(v) > maxv + 99 THEN error(59);	maxv := ABS(v) END; (* IF *)
			maxvsofar := ABS(v)
		END; (* IF *)
		choice := 3
	END; (* IF *)

	IF choice = 2 THEN	(* finish a command that changes the current font *)
		fontnum[nf] := p;	currentF := 0;
		WHILE fontnum[currentF] # p DO INC(currentF) END; (* WHILE *)
		IF currentF = nf THEN currentF := invalidfont;
			Log3("invalid font selection : font ", p, " was never defined!")
		ELSE	(* assign current PK font name *)
			r := 0;
			FOR k := fontname[currentF] TO fontname[currentF+1] - 1 DO
				PKFilename[r] :=  names[k];	INC(r)
			END; (* FOR *)
			PKFilename[r] := ".";	PKFilename[r+1] := "6";
			PKFilename[r+2] := "0";	PKFilename[r+3] := "0";
			PKFilename[r+4] := "p";	PKFilename[r+5] := "k";
			PKFilename[r+6] := 0X;
			PKptr := fontpk[currentF]	(* polpo: NIL for a font without its PK file *)
		END; (* IF *)
		choice := 3
	END; (* IF *)

	RETURN pure	(* polpo: without the log line "current font is" after each command *)
END SpecialCases;


PROCEDURE RulePixels(x : LONGINT) : LONGINT;
(* computes the number of pixels in the height or width of a rule *)
VAR n : LONGINT;
BEGIN (* RulePixels *)
	n := ENTIER(conv * x);
	IF n < conv*x THEN RETURN n + 1
	ELSE RETURN n END (* IF *)
END RulePixels;


(* ---------------------------------------------------------- *)
(* polpo: the page is drawn into pict; each byte of it first counts the pixels of the page that are black
	in its zoom by zoom square, Grey makes the counts colours *)
PROCEDURE AddSpan(y, x0, x1 : LONGINT);
(* the pixels x0 <= x < x1 of row y of the page (0 at the top) are black *)
VAR a, cx, nx, c : LONGINT;	ch : CHAR;
BEGIN (* AddSpan *)
	IF (y >= 0) & (y < pageH) THEN
		IF x0 < 0 THEN x0 := 0 END; (* IF *)
		IF x1 > pageW THEN x1 := pageW END; (* IF *)
		IF x0 < x1 THEN
			cx := x0 DIV zoom;	a := pict.address + (pictH - 1 - y DIV zoom) * pictW;
			WHILE x0 < x1 DO
				nx := (cx + 1) * zoom;
				IF nx > x1 THEN nx := x1 END; (* IF *)
				SYSTEM.GET(a + cx, ch);	c := ORD(ch) + nx - x0;
				IF c > 255 THEN c := 255 END; (* IF *)
				SYSTEM.PUT(a + cx, CHR(c));
				x0 := nx;	INC(cx)
			END (* WHILE *)
		END (* IF *)
	END (* IF *)
END AddSpan;


PROCEDURE Draw();
(* draw the character bitmap; polpo: at hh, vv into the page, scaled by the size of the font against its PK file *)
VAR	r, c, c0, s, m, gx, gy, x0, x1, y0, y1, yy : LONGINT;
BEGIN (* Draw *)
	m := fontmag[currentF];	gx := hh + resolution;	gy := vv + resolution;	s := 0;
	FOR r := 0 TO pkheight - 1 DO
		y0 := gy + (r - yoff) * m DIV 1000;	y1 := gy + (r + 1 - yoff) * m DIV 1000;
		c := 0;
		WHILE c < pkwidth DO
			IF CharBitmap[s + c] = black THEN
				c0 := c;
				WHILE (c < pkwidth) & (CharBitmap[s + c] = black) DO INC(c) END; (* WHILE *)
				x0 := gx + (c0 - xoff) * m DIV 1000;	x1 := gx + (c - xoff) * m DIV 1000;
				FOR yy := y0 TO y1 - 1 DO AddSpan(yy, x0, x1) END (* FOR *)
			ELSE INC(c)
			END (* IF *)
		END; (* WHILE *)
		INC(s, pkwidth)
	END (* FOR *)
END Draw;


PROCEDURE DrawChar(ch : LONGINT);
(* find the character to draw *)
VAR i, j, tmp : LONGINT;
BEGIN (* DrawChar *)
	pkpos := 2;
	j := PKByte();
	FOR i := 1 TO j DO tmp := PKByte() END; (* FOR *)
	INC(pkpos, 16);
	SkipSpecials();
	found := FALSE;
	curlinepos := 0;	fntpos := 0;	linerepcnt := 0;	rpos := 0;
	WHILE (flagbyte # pkpost) & (~found) DO
		dynf := flagbyte DIV 16;
		flagbyte := flagbyte MOD 16;	turnon := flagbyte >= 8;
		IF turnon THEN DEC(flagbyte, 8) END; (* IF *)
		IF flagbyte = 7 THEN ReadLongCharPreamble()
		ELSE
			IF flagbyte > 3 THEN ReadExtShortCharPreamble()
			ELSE ReadShortCharPreamble()
			END (* IF *)
		END; (* IF *)
		IF ch = chr THEN
			draw := TRUE;	found := TRUE;
			IF (CharBitmap = NIL) OR (LEN(CharBitmap^) < pkwidth * pkheight) THEN	(* polpo: was 100000 pixels *)
				NEW(CharBitmap, pkwidth * pkheight + 1)
			END; (* IF *)
			TranslatePK();
			IF endofpacket # pkpos THEN error(105) END (* IF *)
		ELSE
			draw := FALSE;	pkpos := endofpacket;
			SkipSpecials()
		END; (* IF *)
	END; (* WHILE *)
	IF found THEN Draw() END (* IF *)
END DrawChar;


PROCEDURE DrawRule(a, b : LONGINT);
(* typeset a solid black rectangle of height a and width b; polpo: its lower left corner at hh, vv *)
VAR y : LONGINT;
BEGIN (* DrawRule *)
	IF (a > 0) & (b > 0) THEN
		FOR y := vv - a + 1 TO vv DO AddSpan(y + resolution, hh + resolution, hh + resolution + b) END (* FOR *)
	END (* IF *)
END DrawRule;


PROCEDURE GetFontChar(o : LONGINT);
(* polpo: a character of a font without its PK file is left out *)
BEGIN (* GetFontChar *)
	IF (currentF # invalidfont) & (PKptr # NIL) THEN DrawChar(o) END (* IF *)
END GetFontChar;


(* ---------------------------------------------------------- *)


PROCEDURE DoPage() : BOOLEAN;
VAR	option, o, p, q, a, hhh : LONGINT;
BEGIN (* DoPage *)
	currentF := invalidfont;	s := 0;	h := 0;	v := 0;	w := 0;
	x := 0;	y := 0;	z := 0;	hh := 0;	vv := 0;
	LOOP
		a := pos;	o := GetByte();	p := FirstPar(o);
		IF pos = size THEN error(40) END; (* IF*)
		(* start translation of command o *)
		IF o < 128 THEN
			option := 1;	(* polpo: the character is drawn below, as those of set1 and put1 *)
		ELSE
			CASE o OF
				set1..131 : option := 1
				|put1..136 : option := 1
				|setrule : option := 2
				|putrule : option := 2
				|nop : option := 5
				|bop : error(44);	RETURN FALSE
				|eop : IF s # 0 THEN error(45) END; (* IF*)	RETURN TRUE
				|push : IF s = maxssofar THEN
								maxssofar := s + 1;
								IF s = maxs THEN error(46) END; (* IF *)
								IF s = stacksize THEN error(47);	RETURN FALSE END (* IF *)
							END; (* IF *)
							hstack[s] := h;	vstack[s] := v;	wstack[s] := w;
							xstack[s] := x;	ystack[s] := y;	zstack[s] := z;
							hhstack[s] := hh;	vvstack[s] := vv;	INC(s);	ss := s-1;
							option := 4
				|pop : IF s = 0 THEN error(48)
							ELSE
								DEC(s);	hh := hhstack[s];	vv := vvstack[s];
								h := hstack[s];	v := vstack[s];	w := wstack[s];
								x := xstack[s];	y := ystack[s];	z := zstack[s]
							END; (* IF *)
							ss := s;	option := 4
				|right1..146 : OutSpace(p, q);	option := 3
				|w0..151 : w := p;	OutSpace(p, q);	option := 3
				|x0..156 : x := p;	OutSpace(p, q);	option := 3
			ELSE
				IF SpecialCases(o, p, a) THEN option := 5
				ELSE RETURN FALSE END (* IF *)
			END (* CASE *)
		END; (* IF *)

		IF option = 1 THEN	(* finish a command that either sets of puts a char *)
			IF p < 0 THEN p := 255 - (( -1 - p) MOD 256)
			ELSE IF p >= 256 THEN p := p MOD 256 END (* IF *)
			END; (* IF *)
			IF (p < fontBC[currentF]) OR (p > fontEC[currentF]) THEN q := invalidwidth	(* polpo: as in DVItype *)
			ELSE q := width[widthbase[currentF] + p]
			END; (* IF *)
			IF q = invalidwidth THEN
				Log3("character ", p, " invalid in font ");	PrintFont(currentF);
				IF currentF # invalidfont THEN Log("!") END (* IF *)
			ELSE GetFontChar(p)
			END; (* IF *)
			IF o >= put1 THEN option := 5 END; (* IF *)
			IF option # 5 THEN
				IF q = invalidwidth THEN q := 0
				ELSE hh := hh + pixelwidth[widthbase[currentF] + p] END; (* IF *)
				option := 3
			END (* IF *)
		END; (* IF *)

		IF option = 2 THEN	(* finish a command that either sets of puts a rule *)
			q := SignedQuad();
			(*Out.String("height=");	Out.Int(p, 1);	Out.String("   width=");	Out.Int(q, 1);	Out.Ln;
			IF (p <= 0) OR (q <= 0) THEN
				Out.String("invisible");	Out.Ln
			ELSE
				Out.Int(RulePixels(p), 1); Out.String("x"); Out.Int(RulePixels(q), 1); Out.String(" pixels");
				Out.Ln
			END; (* IF *)*)
			IF o = putrule THEN DrawRule(RulePixels(p), RulePixels(q)); option := 5 END; (* IF *)
			IF option # 5 THEN
				DrawRule(RulePixels(p), RulePixels(q));
				hh := hh + RulePixels(q);	option := 3
			END (* IF *)
		END; (* IF *)
(*
		IF option = 2 THEN	(* finish a command that either sets of puts a rule *)
			q := SignedQuad();
			IF o = putrule THEN option := 5 END; (* IF *)
			IF option # 5 THEN hh := hh + RulePixels(q) END; (* IF *)
			option := 3
		END; (* IF *)
*)
		IF option = 3 THEN	(* finish a command that sets h := h + q *)
			IF (h > 0) & (q > 0) THEN
				IF h > infinity - q THEN 
					Log4("arithmetic overflow! parameter changed from ", q, " to ", infinity-h);
					q := infinity - h END (* IF *)
			END; (* IF*)
			IF (h < 0) & (q < 0) THEN
				IF -h > q + infinity THEN 
					Log4("arithmetic overflow! parameter changed from ", q, " to ", -h-infinity);
					q := -h - infinity END (* IF *)
			END; (* IF *)
			hhh := PixelRound(h + q);
			IF ABS(hhh - hh) > maxdrift THEN
				IF hhh > hh THEN hh := hhh - maxdrift
				ELSE hh := hhh + maxdrift END (* IF *)
			END; (* IF *)
			h := h + q;
			IF ABS(h) > maxhsofar THEN
				IF ABS(h) > maxh + 99 THEN error(51);	maxh := ABS(h) END; (* IF *)
				maxhsofar := ABS(h)
			END; (* IF *)
			option := 5
		END; (* IF *)

		IF option = 4 THEN option := 5 END; (* IF *)
		
		IF option = 5 THEN END (* IF *)
	END (* LOOP *)
END DoPage;


(* --------------------------------------------------------*)
(* Read bytes from DVI files *)

PROCEDURE GetByte() : LONGINT;
VAR b : LONGINT;
BEGIN (* GetByte *)
	b := ORD(dvifile[pos]);
	INC(pos);
	RETURN b
END GetByte;

PROCEDURE SignedByte() : LONGINT;
VAR b : LONGINT;
BEGIN (* SignedByte *)
	b := ORD(dvifile[pos]);
	INC(pos);
	IF b < 128 THEN RETURN b
	ELSE RETURN (b-256) END
END SignedByte;

PROCEDURE GetTwoBytes() : LONGINT;
VAR a, b : LONGINT;
BEGIN (* GetTwoBytes *)
	a := ORD(dvifile[pos]);	b := ORD(dvifile[pos+1]);
	INC(pos, 2);
	RETURN ((a*256) + b)
END GetTwoBytes;

PROCEDURE SignedPair() : LONGINT;
VAR a, b : LONGINT;
BEGIN (* SignedPair *)
	a := ORD(dvifile[pos]);	b := ORD(dvifile[pos+1]);
	INC(pos, 2);
	IF a < 128 THEN RETURN ((a*256) + b)
	ELSE RETURN ((a-256) * 256 + b) END
END SignedPair;

PROCEDURE GetThreeBytes() : LONGINT;
VAR a, b, c : LONGINT;
BEGIN (* GetThreeBytes *)
	a := ORD(dvifile[pos]);	b := ORD(dvifile[pos+1]);	c := ORD(dvifile[pos+2]);
	INC(pos, 3);
	RETURN (((a*256) + b) * 256 + c)
END GetThreeBytes;

PROCEDURE SignedTrio() : LONGINT;
VAR a, b, c : LONGINT;
BEGIN (* SignedTrio *)
	a := ORD(dvifile[pos]);	b := ORD(dvifile[pos+1]);	c := ORD(dvifile[pos+2]);
	INC(pos, 3);
	IF a < 128 THEN RETURN (((a*256) + b) * 256 + c)
	ELSE RETURN (((a-256) * 256 + b) * 256 + c) END
END SignedTrio;

PROCEDURE SignedQuad() : LONGINT;
VAR a, b, c, d : LONGINT;
BEGIN (* SignedQuad *)
	a := ORD(dvifile[pos]);	b := ORD(dvifile[pos+1]);
	c := ORD(dvifile[pos+2]);	d := ORD(dvifile[pos+3]);
	INC(pos, 4);
	IF a < 128 THEN RETURN ((((a*256) + b) * 256 + c) * 256 + d)
	ELSE RETURN ((((a-256) * 256 + b) * 256 + c) * 256 + d) END
END SignedQuad;


(* --------------------------------------------------------*)


PROCEDURE MoveToByte(n : LONGINT);
BEGIN (* MoveToByte *)
	pos := n
END MoveToByte;


PROCEDURE ReadTFMWord();
(* reads four bytes from the current TFM file *)
VAR val : CHAR;
BEGIN (* ReadTFMWord *)
	Files.Read(r, val);	b0 := ORD(val);
	Files.Read(r, val);	b1 := ORD(val);
	Files.Read(r, val);	b2 := ORD(val);
	Files.Read(r, val);	b3 := ORD(val);
	tpos := Files.Pos(r);
END ReadTFMWord;


(* ------------------ polpo: pages in viewers ------------------ *)


PROCEDURE Load(name : ARRAY OF CHAR) : BOOLEAN;
(* read the DVI file name, its fonts and where its pages begin *)
BEGIN (* Load *)
	loaded := "";
	IF ~OpenDVIFile(name) THEN RETURN FALSE END; (* IF *)
	Initialize;
	ProcessPreamble;	FindPostamble;
	inpostamble := TRUE;	ReadPostamble();	inpostamble := FALSE;
	(* the paper: the widest and the tallest page with an inch around, at least US letter *)
	pageW := PixelRound(maxh) + 2 * resolution;	pageH := PixelRound(maxv) + 2 * resolution;
	IF pageW < resolution * 17 DIV 2 THEN pageW := resolution * 17 DIV 2 END; (* IF *)
	IF pageH < resolution * 11 THEN pageH := resolution * 11 END; (* IF *)
	MovBOP();
	COPY(name, loaded);	RETURN TRUE
END Load;


PROCEDURE Greys(VAR col : ARRAY OF CHAR);
(* col[n]: the colour of a pixel of the picture with n of its zoom * zoom pixels black, the nearest grey of the
	palette *)
VAR i, n, v, d, bd, best, ng, all : LONGINT;	r, g, b : INTEGER;	gi, gv : ARRAY 256 OF INTEGER;
BEGIN (* Greys *)
	ng := 0;
	FOR i := 0 TO 255 DO
		Display.GetColor(i, r, g, b);
		IF (r = g) & (g = b) THEN gi[ng] := SHORT(i);	gv[ng] := r;	INC(ng) END (* IF *)
	END; (* FOR *)
	all := zoom * zoom;
	FOR n := 0 TO 255 DO
		IF n >= all THEN v := 0 ELSE v := 255 - 255 * n DIV all END; (* IF *)
		best := white;	bd := MAX(LONGINT);
		FOR i := 0 TO ng - 1 DO
			d := ABS(gv[i] - v);
			IF d < bd THEN bd := d;	best := gi[i] END (* IF *)
		END; (* FOR *)
		col[n] := CHR(best)
	END (* FOR *)
END Greys;


PROCEDURE Render(F : Frame);
(* draw page F.page at F.zoom into F.pict *)
VAR col : ARRAY 256 OF CHAR;	a, e : LONGINT;	ch : CHAR;
BEGIN (* Render *)
	zoom := F.zoom;	pictW := (pageW + zoom - 1) DIV zoom;	pictH := (pageH + zoom - 1) DIV zoom;
	IF (F.pict = NIL) OR (F.pict.width # pictW) OR (F.pict.height # pictH) THEN
		F.pict := NIL;	NEW(F.pict);	Pictures.Create(F.pict, SHORT(pictW), SHORT(pictH), 8)
	ELSE Pictures.ReplConst(F.pict, white, 0, 0, SHORT(pictW), SHORT(pictH), Display.replace)
	END; (* IF *)
	pict := F.pict;
	pos := beginofpage[F.page];
	IF ~DoPage() THEN error(43) END; (* IF *)
	Greys(col);
	a := pict.address;	e := a + pictW * pictH;
	WHILE a < e DO SYSTEM.GET(a, ch);	SYSTEM.PUT(a, col[ORD(ch)]);	INC(a) END; (* WHILE *)
	F.pictPage := F.page;	F.pictZoom := F.zoom;	pict := NIL
END Render;


PROCEDURE FitZoom(F : Frame) : LONGINT;
(* the zoom that shows the whole page in F *)
VAR z : LONGINT;
BEGIN (* FitZoom *)
	z := MinZoom;
	WHILE (z < MaxZoom) & (((pageW + z - 1) DIV z > F.W) OR ((pageH + z - 1) DIV z > F.H)) DO INC(z) END; (* WHILE *)
	RETURN z
END FitZoom;


PROCEDURE Ensure(F : Frame) : BOOLEAN;
(* the file of F read, its page drawn *)
BEGIN (* Ensure *)
	IF (loaded # F.name) & ~Load(F.name) THEN RETURN FALSE END; (* IF *)
	IF totalpages <= 0 THEN RETURN FALSE END; (* IF *)
	IF F.page >= totalpages THEN F.page := totalpages - 1 END; (* IF *)
	IF F.page < 0 THEN F.page := 0 END; (* IF *)
	IF F.fit THEN F.zoom := FitZoom(F) END; (* IF *)
	IF (F.pict = NIL) OR (F.pictPage # F.page) OR (F.pictZoom # F.zoom) THEN Render(F) END; (* IF *)
	RETURN TRUE
END Ensure;


PROCEDURE Place(F : Frame);
(* a picture narrower or lower than F in its middle, else with no grey between its edges and those of F *)
VAR w, h : LONGINT;
BEGIN (* Place *)
	w := F.pict.width;	h := F.pict.height;
	IF w <= F.W THEN F.ox := (F.W - w) DIV 2
	ELSIF F.ox > 0 THEN F.ox := 0
	ELSIF F.ox < F.W - w THEN F.ox := F.W - w
	END; (* IF *)
	IF h <= F.H THEN F.oy := (F.H - h) DIV 2
	ELSIF F.oy > 0 THEN F.oy := 0
	ELSIF F.oy < F.H - h THEN F.oy := F.H - h
	END (* IF *)
END Place;


(* the name without its directory *)
PROCEDURE Base(name : ARRAY OF CHAR; VAR base : ARRAY OF CHAR);
VAR i, j : LONGINT;
BEGIN (* Base *)
	i := 0;	j := 0;
	WHILE name[i] # 0X DO
		IF name[i] = "/" THEN j := 0 ELSIF j < LEN(base) - 1 THEN base[j] := name[i];	INC(j) END; (* IF *)
		INC(i)
	END; (* WHILE *)
	base[j] := 0X
END Base;


PROCEDURE Title(F : Frame);
(* the name in the menu of the viewer of F followed by the page and the number of pages *)
VAR V : Viewers.Viewer;	T : Texts.Text;	R : Texts.Reader;	W : Texts.Writer;	ch : CHAR;	n : LONGINT;	base : ARRAY 256 OF CHAR;
BEGIN (* Title *)
	V := Viewers.This(F.X, F.Y);
	IF (V # NIL) & (V.dsc # NIL) & (V.dsc.next = F) & (V.dsc IS TextFrames.Frame) THEN
		T := V.dsc(TextFrames.Frame).text;	n := 0;
		Texts.OpenReader(R, T, 0);	Texts.Read(R, ch);
		WHILE ~R.eot & (ch # "|") DO INC(n);	Texts.Read(R, ch) END; (* WHILE *)
		IF ~R.eot THEN
			Base(F.name, base);	Texts.OpenWriter(W);	Texts.WriteString(W, base);	Texts.WriteString(W, "  ");
			Texts.WriteInt(W, F.page + 1, 1);	Texts.Write(W, "/");	Texts.WriteInt(W, totalpages, 1);	Texts.Write(W, " ");
			Texts.Replace(T, 0, n, W.buf)
		END (* IF *)
	END (* IF *)
END Title;


PROCEDURE Restore(F : Frame);
VAR x, y, w, h : LONGINT;
BEGIN (* Restore *)
	IF (F.W > 0) & (F.H > 0) THEN
		Oberon.RemoveMarks(F.X, F.Y, F.W, F.H);
		Display.SetClip(F.X, F.Y, F.W, F.H);
		IF Ensure(F) THEN
			Place(F);
			x := F.X + F.ox;	y := F.Y + F.oy;	w := F.pict.width;	h := F.pict.height;
			Display.ReplConst(12, F.X, F.Y, x - F.X, F.H, Display.replace);
			Display.ReplConst(12, x + w, F.Y, F.X + F.W - x - w, F.H, Display.replace);
			Display.ReplConst(12, x, F.Y, w, y - F.Y, Display.replace);
			Display.ReplConst(12, x, y + h, w, F.Y + F.H - y - h, Display.replace);
			Pictures.DisplayBlock(F.pict, 0, 0, SHORT(w), SHORT(h), SHORT(x), SHORT(y), Display.replace);
			IF (F.titlePage # F.page) OR (F.titleCount # totalpages) THEN
				F.titlePage := F.page;	F.titleCount := totalpages;	Title(F)
			END (* IF *)
		ELSE Display.ReplConst(12, F.X, F.Y, F.W, F.H, Display.replace)
		END; (* IF *)
		Display.ResetClip
	END (* IF *)
END Restore;


PROCEDURE Go(F : Frame; n : LONGINT; top : BOOLEAN);
(* to page n, its top or its bottom *)
BEGIN (* Go *)
	IF n >= totalpages THEN n := totalpages - 1 END; (* IF *)
	IF n < 0 THEN n := 0 END; (* IF *)
	IF n # F.page THEN
		F.page := n;
		IF top THEN F.oy := MIN(LONGINT) DIV 2 ELSE F.oy := MAX(LONGINT) DIV 2 END (* IF *)
	END (* IF *)
END Go;


PROCEDURE Zoom(F : Frame; z : LONGINT);
(* to zoom z, the point in the middle of F staying there *)
VAR cx, cy, h : LONGINT;
BEGIN (* Zoom *)
	IF z < MinZoom THEN z := MinZoom ELSIF z > MaxZoom THEN z := MaxZoom END; (* IF *)
	IF z # F.zoom THEN
		cx := (F.W DIV 2 - F.ox) * F.zoom;	cy := (F.oy + F.pict.height - F.H DIV 2) * F.zoom;
		F.zoom := z;	F.fit := FALSE;	h := (pageH + z - 1) DIV z;
		F.ox := F.W DIV 2 - cx DIV z;	F.oy := F.H DIV 2 - h + cy DIV z
	END (* IF *)
END Zoom;


PROCEDURE Key(F : Frame; ch : CHAR);
VAR V : Viewers.Viewer;
BEGIN (* Key *)
	IF (ch = "r") OR (ch = "R") THEN loaded := "";	F.pictPage := -1	(* read the file again *)
	ELSIF (ch = "q") OR (ch = "Q") THEN
		V := Viewers.This(F.X, F.Y);
		IF (V # NIL) & (V.dsc # NIL) & (V.dsc.next = F) THEN Viewers.Close(V) END; (* IF *)
		RETURN
	END; (* IF *)
	IF ~Ensure(F) THEN Restore(F);	RETURN END; (* IF *)
	CASE ch OF
		"n", 0A3X : Go(F, F.page + 1, TRUE)	(* next page, page down *)
		| "p", 0A2X : Go(F, F.page - 1, TRUE)	(* previous page, page up *)
		| "N" : Go(F, F.page + 5, TRUE)
		| "P" : Go(F, F.page - 5, TRUE)
		| 0A8X : Go(F, 0, TRUE)	(* home *)
		| 0A9X : Go(F, totalpages - 1, TRUE)	(* end *)
		| " " : IF F.oy < 0 THEN INC(F.oy, F.H * 9 DIV 10) ELSE Go(F, F.page + 1, TRUE) END (* IF *)
		| 7FX, 08X : IF F.oy + F.pict.height > F.H THEN DEC(F.oy, F.H * 9 DIV 10) ELSE Go(F, F.page - 1, FALSE) END (* IF *)
		| "+", "=" : Zoom(F, F.zoom - 1)
		| "-" : Zoom(F, F.zoom + 1)
		| "f", "F" : F.fit := TRUE
		| "k", 0C1X : DEC(F.oy, Step)
		| "j", 0C2X : INC(F.oy, Step)
		| "h", 0C4X : INC(F.ox, Step)
		| "l", 0C3X : DEC(F.ox, Step)
	ELSE
	END; (* CASE *)
	Restore(F)
END Key;


PROCEDURE Track(F : Frame; keys : SET; x, y : INTEGER);
(* left: the keys go to F; middle: the page follows the mouse *)
VAR x0, y0 : INTEGER;	ox, oy : LONGINT;
BEGIN (* Track *)
	IF 2 IN keys THEN
		Oberon.Defocus;	F.focus := TRUE;
		REPEAT Input.Mouse(keys, x, y);	Oberon.DrawCursor(Oberon.Mouse, Oberon.Arrow, x, y) UNTIL keys = {}
	ELSIF (1 IN keys) & Ensure(F) THEN
		x0 := x;	y0 := y;	ox := F.ox;	oy := F.oy;
		REPEAT
			Input.Mouse(keys, x, y);
			IF (F.ox # ox + x - x0) OR (F.oy # oy + y - y0) THEN F.ox := ox + x - x0;	F.oy := oy + y - y0;	Restore(F) END; (* IF *)
			Oberon.DrawCursor(Oberon.Mouse, Oberon.Arrow, x, y)
		UNTIL keys = {}
	ELSIF keys # {} THEN
		REPEAT Input.Mouse(keys, x, y);	Oberon.DrawCursor(Oberon.Mouse, Oberon.Arrow, x, y) UNTIL keys = {}
	ELSE Oberon.DrawCursor(Oberon.Mouse, Oberon.Arrow, x, y)
	END (* IF *)
END Track;


PROCEDURE Handle*(F : Objects.Object; VAR M : Objects.ObjMsg);
VAR G : Frame;
BEGIN (* Handle *)
	WITH F : Frame DO
		IF M IS Oberon.InputMsg THEN
			WITH M : Oberon.InputMsg DO
				IF M.id = Oberon.track THEN Track(F, M.keys, M.X, M.Y);	M.res := 0
				ELSIF (M.id = Oberon.consume) & F.focus THEN Key(F, M.ch);	M.res := 0
				END (* IF *)
			END
		ELSIF M IS Oberon.ControlMsg THEN
			WITH M : Oberon.ControlMsg DO
				IF (M.id = Oberon.defocus) OR (M.id = Oberon.neutralize) THEN F.focus := FALSE END (* IF *)
			END
		ELSIF M IS Display.ModifyMsg THEN
			WITH M : Display.ModifyMsg DO
				IF M.F = F THEN F.X := M.X;	F.Y := M.Y;	F.W := M.W;	F.H := M.H;	Restore(F) END (* IF *)
			END
		ELSIF M IS Display.DisplayMsg THEN
			WITH M : Display.DisplayMsg DO
				IF (M.device = Display.screen) & ((M.F = NIL) OR (M.F = F)) THEN Restore(F) END (* IF *)
			END
		ELSIF M IS Objects.CopyMsg THEN
			WITH M : Objects.CopyMsg DO
				NEW(G);	G.handle := F.handle;	G.name := F.name;	G.page := F.page;	G.zoom := F.zoom;	G.fit := F.fit;
				G.ox := F.ox;	G.oy := F.oy;	G.titlePage := -1;	M.obj := G
			END
		END (* IF *)
	END
END Handle;


PROCEDURE This() : Frame;
(* the frame of the viewer of the command, else of the marked viewer *)
VAR V : Viewers.Viewer;
BEGIN (* This *)
	V := Oberon.Par.vwr;
	IF (V = NIL) OR (V.dsc = NIL) OR (V.dsc.next = NIL) OR ~(V.dsc.next IS Frame) THEN V := Oberon.MarkedViewer() END; (* IF *)
	IF (V # NIL) & (V.dsc # NIL) & (V.dsc.next # NIL) & (V.dsc.next IS Frame) THEN RETURN V.dsc.next(Frame)
	ELSE RETURN NIL
	END (* IF *)
END This;


(** the number of pages of the DVI file name, -1 if it cannot be read **)
PROCEDURE Pages*(name : ARRAY OF CHAR) : LONGINT;
BEGIN (* Pages *)
	IF (loaded # name) & ~Load(name) THEN RETURN -1 END; (* IF *)
	RETURN totalpages
END Pages;


(** page (from 0) of the DVI file name as a picture, zoom pixels at 600 dpi in one of the picture each way
	(2 to 15), with the greys of the palette; NIL for a file that cannot be read or a page it does not have **)
PROCEDURE Page*(name : ARRAY OF CHAR; page, zoom : LONGINT) : Pictures.Picture;
VAR F : Frame;
BEGIN (* Page *)
	IF (loaded # name) & ~Load(name) OR (page < 0) OR (page >= totalpages) THEN RETURN NIL END; (* IF *)
	IF zoom < MinZoom THEN zoom := MinZoom ELSIF zoom > MaxZoom THEN zoom := MaxZoom END; (* IF *)
	NEW(F);	COPY(name, F.name);	F.page := page;	F.zoom := zoom;	Render(F);
	RETURN F.pict
END Page;


(** TeXView.Open name: a viewer of the DVI file name (.dvi added to a name without one) or of the selection (^) **)
PROCEDURE Open*;
VAR R : Texts.Reader;	T : Texts.Text;	beg, end, time, i : LONGINT;	dot, q : BOOLEAN;	ch : CHAR;
	name : ARRAY 256 OF CHAR;	F : Frame;	V : Viewers.Viewer;	X, Y, DX : INTEGER;	base : ARRAY 256 OF CHAR;
BEGIN (* Open *)
	Texts.OpenReader(R, Oberon.Par.text, Oberon.Par.pos);	Texts.Read(R, ch);	(* a name of up to 255 characters: the
		scanner cuts at 63 *)
	WHILE ~R.eot & ((ch = " ") OR (ch = 9X)) DO Texts.Read(R, ch) END; (* WHILE *)
	IF ch = "^" THEN
		Oberon.GetSelection(T, beg, end, time);
		IF time >= 0 THEN
			Texts.OpenReader(R, T, beg);	Texts.Read(R, ch);
			WHILE ~R.eot & (ch <= " ") DO Texts.Read(R, ch) END (* WHILE *)
		END (* IF *)
	END; (* IF *)
	q := ch = 22X;
	IF q THEN Texts.Read(R, ch) END; (* IF *)
	i := 0;
	WHILE ~R.eot & (i < LEN(name) - 1) & (q & (ch # 22X) & (ch # 0DX) & (ch # 0AX) OR ~q & (ch > " ") & (ch # "~")) DO
		name[i] := ch;	INC(i);	Texts.Read(R, ch)
	END; (* WHILE *)
	name[i] := 0X;
	IF (name[0] # 0X) & (name[0] # "^") THEN
		i := 0;	dot := FALSE;
		WHILE name[i] # 0X DO
			IF name[i] = "." THEN dot := TRUE ELSIF name[i] = "/" THEN dot := FALSE END; (* IF *)
			INC(i)
		END; (* WHILE *)
		IF ~dot & (i < LEN(name) - 4) THEN name[i] := ".";	name[i+1] := "d";	name[i+2] := "v";	name[i+3] := "i";	name[i+4] := 0X END; (* IF *)
		IF Load(name) THEN
			NEW(F);	F.handle := Handle;	COPY(name, F.name);	F.page := 0;	F.fit := TRUE;	F.focus := FALSE;
			F.ox := 0;	F.oy := MIN(LONGINT) DIV 2;	F.pictPage := -1;	F.titlePage := -1;
			IF Oberon.Par.vwr # NIL THEN DX := Oberon.Par.vwr.X ELSE DX := Oberon.Mouse.X END; (* IF *)
			Oberon.AllocateUserViewer(DX, X, Y);
			Base(name, base);
			V := MenuViewers.New(TextFrames.NewMenu(base, Menu), F, TextFrames.menuH, X, Y)
		END (* IF *)
	ELSE Out.String("usage: TeXView.Open name.dvi (or ^ for the selection)");	Out.Ln
	END (* IF *)
END Open;


(** TeXView.View: as Open, the name of Edward's viewer **)
PROCEDURE View*;
BEGIN (* View *)
	Open
END View;


(** TeXView.Next, Prev, Reload: in the menu of a viewer of TeXView, or for the marked viewer **)
PROCEDURE Next*;
VAR F : Frame;
BEGIN (* Next *)
	F := This();	IF F # NIL THEN Key(F, "n") END (* IF *)
END Next;


PROCEDURE Prev*;
VAR F : Frame;
BEGIN (* Prev *)
	F := This();	IF F # NIL THEN Key(F, "p") END (* IF *)
END Prev;


PROCEDURE Reload*;
VAR F : Frame;
BEGIN (* Reload *)
	F := This();	IF F # NIL THEN Key(F, "r") END (* IF *)
END Reload;


BEGIN (* TeXView *)
	TPK.Init();	toOut := FALSE;	loaded := ""
END TeXView.
