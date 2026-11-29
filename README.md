# tex

TeX for [polpo](https://github.com/polpo-system/polpo): Edward Muller's Oberon TeX, a translation of
Donald Knuth's TeX 3.14159 to Oberon made for Native Oberon in 1999 and 2000, with plain TeX, LaTeX 2e
and the metrics of the fonts they use. It typesets in the console and in the desktop, on all of
polpo's machines, and writes DVI files.

```
portia.Install tex
```

## Using it

```
TeX.TeX file      typesets file.tex with plain TeX into file.dvi, the log into file.log
TeX.LaTeX file    the same with LaTeX 2e
TeX.Help          what the commands do
```

From a Linux shell, `loksh TeX.LaTeX paper` typesets `paper.tex` in the current directory; in the
shell of loksh it is `TeX.LaTeX paper`, and in the desktop a middle click on `TeX.LaTeX paper ~`.
TeX reads the document from the current directory and writes the DVI file, the log and the other
files it makes (`.aux`, `.toc`) there. LaTeX needs a second run when it says that labels may have
changed. `TeX.LaTeX small2e` and `TeX.LaTeX sample2e` typeset the two sample documents of LaTeX,
which are in `share/tex/`; `tools/TeX.Tool` has them to click, and a small document to write.

A document can be named by its path, as `TeX.LaTeX papers/paper` or
`TeX.LaTeX /home/me/papers/paper` (up to 255 characters). TeX looks for a file in the current
directory, then on the search path of polpo (the root, `share/`, `tools/`, `fonts/`), then in the
directory of the document named in the command, then in `share/tex/`, where this package keeps the
formats, the classes and packages of LaTeX and the font metrics. So a document finds the files it
reads with `\input` or `\include` next to it, wherever it is; the DVI file, the log and the `.aux`
file go into the current directory, as with other TeX systems.

On a terminal TeX stops after an error and asks: Enter goes on, X stops, H explains the error,
I inserts what you type next. In the desktop, or with the input of loksh from a file, nobody can
answer, so TeX goes on as in `\nonstopmode`; the messages are in `System.Log` and in the log file.
A document that is not there is named before TeX starts. A fatal error during a run, such as a file
that `\input` cannot find in nonstop mode, ends it with TRAP 99 after the DVI file and the log are
written.

The package tex-desktop shows the DVI files in the desktop (see below). To print them, or to
make PDF files, use the programs of another system (dvips, dvipdfmx).

## The viewer

```
portia.Install tex-desktop
```

```
TeXView.Open file      shows file.dvi in a viewer, the whole first page
TeXView.Next, Prev     in the menu of the viewer: the next page, the page before
TeXView.Reload         reads the file again, after TeX wrote it anew
```

A left click on the page sends the keys to the viewer: n and p go to the next page and the page
before, + and - go closer and further, f shows the whole page again, the arrows (or h, j, k, l)
move the page, Space goes further down and on to the next page, r reads the file again, q closes the
viewer. With the middle button held, the page follows the mouse. `tools/TeXView.Tool` lists all the
keys.

The viewer draws the characters from their bitmaps at 600 dpi (PK files), which the package
tex-fonts installs in `share/tex/pk/`; the screen shows them smaller, in shades of grey. It is
Edward Muller's viewer of 1999 (`TeXView`, `TeXViewPK`, `TeXViewAdmin` of `DVI.Arc` in
Contrib/TeX/WorkInProgress), which took over the whole screen for its 800 by 600 pixels; on polpo
it shows its pages in viewers of the desktop.
## What is in it

- `plain.fmt`: plain TeX 3.14159 with the hyphenation patterns of American English (babel 3.6h).
- `lplain.fmt`: LaTeX 2e of 1996/12/01, patch level 1.
- The classes article, report, book, letter, proc, slides and minimal with their options, the font
  definitions and encodings of standard LaTeX, latex209.def for documents of LaTeX 2.09, and the
  packages that common documents use: amsmath, amssymb, array, tabularx, longtable, multicol,
  verbatim, alltt, calc, ifthen, enumerate, theorem, fancyhdr, graphics, graphicx, color, url,
  latexsym, makeidx and others.
- small2e.tex and sample2e.tex, the sample documents of LaTeX.
- The metrics (TFM files) of Computer Modern, of the LaTeX symbol, line and circle fonts, of the
  AMS symbol fonts and of the Euler fonts.

These files come from teTeX of 1998 and 1999, as the archives of ETH Oberon have them; the text
files are Oberon texts, which TeX reads as they are.

## Limits

- This is TeX 3.14159 of 1995. TeX Live has TeX 3.141592653, which since 2008 adds up the glue of
  a line before it rounds it: where spaces stretch or shrink, its DVI files can put words 1 sp
  (65536 sp are a point) away from where this TeX puts them. In the documents compared, all else
  agreed.
- The LaTeX format is older (1996/12/01) than the classes and packages (1998): multicol and slides
  warn that they want a newer one, and go on.
- TeX cannot make formats yet: the procedures that write them are empty.
- The archives in Contrib/TeX of ETH Oberon have much more of teTeX: all its packages, the EC fonts,
  the languages of babel, the fonts as bitmaps, the manuals. Only what the documents above need is
  here.

## Changes for polpo

The first commits are the files as they came out of the archives (`TeXBeta236Src.Arc` and the
Base and Fonts archives of Contrib/TeX), then the sources as plain text. The changes after them:

- the messages go through Out, so TeX runs in the console without the desktop;
- the format files are read by arithmetic, on machines of either byte order;
- procedures are declared before their first use, as the compilers other than the x86 one want;
- glue is computed in double precision, as in TeX Live, so every machine writes the same DVI file;
- negative halves are rounded away from zero, as Pascal does;
- after a fatal error the DVI file and the log are finished, and a run that ends normally after
  errors no longer stops with a trap;
- TeX asks on the terminal of the console, and runs in nonstop mode without one;
- TeX's own files are found in `share/tex/`, new files are made in the current directory, and file
  names may have 255 characters;
- `TeX.Help`, and `TeX.TeX` chooses plain TeX also after `TeX.LaTeX`;
- the name in the command may have 255 characters (the scanner of Oberon cut it at 63), and the files a
  document reads are also looked for in its directory;
- a document that is not there is named before TeX starts, without the fatal error and the trap;
- two debug messages of the author no longer appear on the terminal;
- hlistout sets its goto at the start of each pass, as the other loops of the port do: an old value
  made it read past the memory of TeX after the characters of a box.

The viewer came out of `DVI.Arc` the same way. Its changes:

- the pages are drawn into pictures, which viewers of the desktop show; keys and the mouse as above;
- the fonts are found in `share/tex/pk/` and `share/tex/`; a font without its PK file is left out
  with a message, and one without its metrics no longer stops the viewer;
- each font has room for 256 characters (the widths of one font went over those of the next), the
  characters move by their widths in the metrics (they moved by the width of their bitmaps), and the
  characters of set1 to set4 and put1 to put4, bitmaps stored without packing, and fonts used at
  other sizes are drawn;
- the log, which it wrote over the log of TeX, is gone; its errors go to Out.

## Tests

`test/TeXTest.Mod` typesets the documents of `test/` (plain TeX, LaTeX 2e with the packages above,
LaTeX 2.09, an error in nonstop mode) and compares the DVI files with the ones made on x86 (`.ref`),
all but the date in their first bytes. `portia.Install /t tex` runs it.

`doc/report.tex` is the report of the author on his port (University of Stellenbosch, 1999). It uses
`a4paper.sty`, which is not here: without that option it typesets with `TeX.LaTeX`.

## License

The Oberon sources carry the license of ETH Oberon (`LICENSE.ETH`); they are a translation of TeX,
which Donald Knuth wrote and placed under his own terms. The files of LaTeX are under the LaTeX
Project Public License, as each of them says; plain TeX, Computer Modern and the other fonts are
under the terms of their authors. The files written for polpo (`tools/`, `test/`, this README) are
under the GNU General Public License, version 3 (`LICENSE`).
