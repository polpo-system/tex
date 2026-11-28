MODULE TeXViewTest;  (** loksh TeXViewTest.Run: TeXView draws the pages of zqplain.ref and zqlatex.ref (DVI files
  of TeXTest) into pictures; needs the PK files of tex-fonts *)

IMPORT Pictures, Out, TeXView;

CONST Dark = 31479; Slack = 315;  (* pixels not white on page 1 of zqplain at zoom 4, as x86 draws it, and the difference allowed *)

VAR checks, fails: LONGINT;

PROCEDURE Check(what: ARRAY OF CHAR; ok: BOOLEAN);
BEGIN
  INC(checks);
  IF ~ok THEN INC(fails); Out.String("FAIL "); Out.String(what); Out.Ln END
END Check;

(* the pixels of P that are not white in the rows y0 <= y < y1 *)
PROCEDURE Count(P: Pictures.Picture; y0, y1: INTEGER): LONGINT;
VAR x, y: INTEGER; n: LONGINT;
BEGIN
  n := 0; y := y0;
  WHILE y < y1 DO
    x := 0;
    WHILE x < P.width DO
      IF Pictures.Get(P, x, y) # 0 THEN INC(n) END;
      INC(x)
    END;
    INC(y)
  END;
  RETURN n
END Count;

(* the longest run of pixels that are not white in a row of P *)
PROCEDURE LongestRun(P: Pictures.Picture): LONGINT;
VAR x, y: INTEGER; n, max: LONGINT;
BEGIN
  max := 0; y := 0;
  WHILE y < P.height DO
    n := 0; x := 0;
    WHILE x < P.width DO
      IF Pictures.Get(P, x, y) # 0 THEN INC(n); IF n > max THEN max := n END ELSE n := 0 END;
      INC(x)
    END;
    INC(y)
  END;
  RETURN max
END LongestRun;

PROCEDURE Run*;
VAR P: Pictures.Picture; n: LONGINT;
BEGIN
  checks := 0; fails := 0;
  Check("pages of zqplain", TeXView.Pages("zqplain.ref") = 1);
  Check("pages of zqlatex", TeXView.Pages("zqlatex.ref") = 2);
  Check("a file that is not there", TeXView.Pages("zq-not-there.dvi") = -1);
  Check("a file that is not a DVI file", TeXView.Page("zqplain.tex", 0, 4) = NIL);
  Check("a page the file does not have", TeXView.Page("zqplain.ref", 1, 4) = NIL);
  P := TeXView.Page("zqplain.ref", 0, 4);
  Check("page 1 of zqplain", P # NIL);
  IF P # NIL THEN
    Check("width: 8.5 inches", P.width = 1275);
    Check("height: the page and an inch above and below it", (P.height >= 1684) & (P.height <= 1686));
    Check("white above the text", Count(P, P.height - 120, P.height) = 0);
    n := Count(P, 0, P.height);
    Check("the characters", (n > Dark - Slack) & (n < Dark + Slack));
    Check("the rule above the footnote: 2 inches", (LongestRun(P) >= 296) & (LongestRun(P) <= 304))
  END;
  P := TeXView.Page("zqlatex.ref", 1, 15);
  Check("page 2 of zqlatex, small", (P # NIL) & (P.width = 340) & (Count(P, 0, P.height) > 100));
  Out.String("TeXViewTest: "); Out.Int(checks, 0); Out.String(" checks, "); Out.Int(fails, 0); Out.String(" failed"); Out.Ln
END Run;

END TeXViewTest.
