MODULE TeXTest;  (** loksh TeXTest.Run: TeX and LaTeX on the documents zq*.tex, their DVI files against
  those made on x86 (zq*.ref), all but the comment of the preamble, which has the date *)

IMPORT Oberon0, Texts0, Files, Out;

VAR checks, fails: LONGINT;

PROCEDURE Check(what: ARRAY OF CHAR; ok: BOOLEAN);
BEGIN
  INC(checks);
  IF ~ok THEN INC(fails); Out.String("FAIL "); Out.String(what); Out.Ln END
END Check;

(* cmd (TeX.TeX or TeX.LaTeX) on the document name *)
PROCEDURE Typeset(cmd, name: ARRAY OF CHAR);
VAR par: Oberon0.ParList; W: Texts0.Writer; res: INTEGER;
BEGIN
  Texts0.OpenWriter(W); Texts0.WriteString(W, name); Texts0.WriteString(W, " ~");
  NEW(par); NEW(par.text); Texts0.Open(par.text, ""); Texts0.Append(par.text, W.buf); par.pos := 0;
  Oberon0.Call(cmd, par, FALSE, res)
END Typeset;

(* name with the extension ext *)
PROCEDURE Named(name, ext: ARRAY OF CHAR; VAR s: ARRAY OF CHAR);
VAR i, j: LONGINT;
BEGIN
  i := 0; WHILE name[i] # 0X DO s[i] := name[i]; INC(i) END;
  j := 0; WHILE ext[j] # 0X DO s[i] := ext[j]; INC(i); INC(j) END;
  s[i] := 0X
END Named;

(* name.dvi has the bytes of name.ref, but the comment of the preamble: its length is at 14, it starts at 15 *)
PROCEDURE Same(name: ARRAY OF CHAR): BOOLEAN;
VAR f, g: Files.File; R, S: Files.Rider; a, b: CHAR; i, k, n: LONGINT; dvi, ref: ARRAY 64 OF CHAR;
BEGIN
  Named(name, ".dvi", dvi); Named(name, ".ref", ref);
  f := Files.Old(dvi); g := Files.Old(ref);
  IF (f = NIL) OR (g = NIL) THEN RETURN FALSE END;
  n := Files.Length(f);
  IF n # Files.Length(g) THEN RETURN FALSE END;
  Files.Set(R, f, 14); Files.Read(R, a); k := ORD(a);
  Files.Set(R, f, 0); Files.Set(S, g, 0); i := 0;
  WHILE i < n DO
    Files.Read(R, a); Files.Read(S, b);
    IF (a # b) & ((i < 15) OR (i >= 15 + k)) THEN RETURN FALSE END;
    INC(i)
  END;
  RETURN TRUE
END Same;

PROCEDURE Run*;
BEGIN
  checks := 0; fails := 0;
  Typeset("TeX.TeX", "zqplain");
  Check("plain TeX: paragraphs, mathematics, fonts, a file with a long name", Same("zqplain"));
  Check("the log", Files.Old("zqplain.log") # NIL);
  Typeset("TeX.LaTeX", "zqlatex"); Typeset("TeX.LaTeX", "zqlatex");
  Check("LaTeX 2e, two runs for the references", Same("zqlatex"));
  Typeset("TeX.LaTeX", "zqold");
  Check("LaTeX 2.09 compatibility", Same("zqold"));
  Typeset("TeX.TeX", "zqerror");
  Check("an error in nonstop mode, the page still written", Same("zqerror"));
  Out.String("TeXTest: "); Out.Int(checks, 0); Out.String(" checks, "); Out.Int(fails, 0); Out.String(" failed"); Out.Ln
END Run;

END TeXTest.
