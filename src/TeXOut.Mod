(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

MODULE TeXOut;	(* based on Out *)

(* polpo: through Out, so the messages go to the terminal in the console and to System.Log in the desktop;
	Terminal and ReadChar give TeX the terminal of the console for its questions *)

IMPORT Out, Linux0, termios, SYSTEM;

(** Write character. *)
PROCEDURE Char* (ch: CHAR);
BEGIN Out.Char(ch)
END Char;

(** Write a string. *)
PROCEDURE String* (str: ARRAY OF CHAR);
BEGIN Out.String(str)
END String;

(** Write the integer i in n field positions. *)
PROCEDURE Int* (i, n: LONGINT);
BEGIN Out.Int(i, n)
END Int;

(** Write the real x in n field positions. *)
PROCEDURE Real* (x: REAL; n: INTEGER);
BEGIN Out.Real(x, n)
END Real;

(** Write the longreal x in n field positions. *)
PROCEDURE LongReal* (x: LONGREAL; n: INTEGER);
BEGIN Out.LongReal(x, n)
END LongReal;

(** Write a carriage return (CR or end-of-line). *)
PROCEDURE Ln*;
BEGIN Out.Ln
END Ln;

(** TRUE when the output goes to the terminal and the standard input is one, so that TeX can ask *)
PROCEDURE Terminal* (): BOOLEAN;
VAR t: termios.Termios;
BEGIN RETURN (Out.writer = NIL) & (termios.Get(0, t) = 0)
END Terminal;

(** Read a character from the standard input; FALSE at its end *)
PROCEDURE ReadChar* (VAR ch: CHAR): BOOLEAN;
BEGIN RETURN Linux0.Read0(0, SYSTEM.ADR(ch), 1) = 1
END ReadChar;

END TeXOut.
