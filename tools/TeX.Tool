TeX.Tool: Oberon TeX, Edward Muller's TeX 3.14159 in Oberon, with plain TeX and LaTeX 2e

TeX.TeX file ~      typesets file.tex with plain TeX into file.dvi, the log into file.log
TeX.LaTeX file ~    the same with LaTeX 2e
TeX.Help            what the commands do

Plain TeX is the format of Donald Knuth, the author of TeX; LaTeX is a larger set of macros
on top of TeX (sections, references, lists, tables), which most documents use.

To try it, click these with the middle button. LaTeX's two sample documents are in
share/tex/; the DVI file, the log and the .aux file go into the current directory:
  TeX.LaTeX small2e ~       one page
  TeX.LaTeX sample2e ~      three pages on how to write in LaTeX
  TeXView.Open small2e ~    shows small2e.dvi (package tex-desktop)

A document of your own: open a new text, write it, store it (Edit.Store in its menu),
typeset it, show it:
  Edit.Open paper.tex ~
  TeX.LaTeX paper ~
  TeXView.Open paper ~
For example:
  \documentclass{article}
  \begin{document}
  \section{A start} Hello, $e^{i\pi} + 1 = 0$.
  \end{document}

A path works too: TeX.LaTeX papers/paper ~ reads papers/paper.tex, or with a path from /.
TeX looks for the document and the files it reads (\input, \include) in the current
directory, on the search path of polpo, in the directory of the document and in share/tex/,
and writes its files in the current directory (fs.Cd dir changes it). Its own files, the
formats, the classes and packages of LaTeX and the metrics of the fonts, are in share/tex/.

In the desktop TeX goes on after an error, as in \nonstopmode, and its messages go to
System.Log; the log file has them all. In the console, on a terminal, it asks after an error:
Enter goes on, X stops, H explains, I inserts what you type next.

In a Linux shell the same commands follow loksh:
  loksh TeX.LaTeX paper

LaTeX writes paper.aux for references and the table of contents: run it a second time when
it says that labels may have changed.
