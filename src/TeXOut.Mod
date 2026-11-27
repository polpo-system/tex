(* ETH Oberon, Copyright 2000 ETH Z…rich Institut f…r Computersysteme, ETH Zentrum, CH-8092 Z…rich.
Refer to the general ETH Oberon System license contract available at: http://www.oberon.ethz.ch/ *)

MODULE TeXOut;	(* based on Out *)

(* polpo: through Out, so the messages go to the terminal in the console and to System.Log in the desktop *)

IMPORT Out;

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

END TeXOut.
