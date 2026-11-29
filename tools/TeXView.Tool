TeXView.Tool: the DVI viewer of Oberon TeX, Edward Muller's, in a viewer of the desktop

TeXView.Open file ~      shows file.dvi, the whole first page (.dvi is added to a name without one;
                         a path works too, TeXView.Open papers/paper ~)
TeXView.Open ^           the same for the selected name
TeXView.Next             in the menu of the viewer: the next page
TeXView.Prev             the page before
TeXView.Reload           reads the file again, after TeX wrote it anew

A left click on the page sends the keys to the viewer:
  n, Page Down       next page            p, Page Up         page before
  N, P               5 pages on, back     Home, End          first page, last page
  Space              further down, at the bottom the next page
  Backspace          further up, at the top the page before
  + and -            closer and further   f                  the whole page again
  arrows, h j k l    move the page        r                  read the file again
  q                  close the viewer
With the middle button held, the page follows the mouse.

The fonts are drawn from their 600 dpi bitmaps (PK files) in share/tex/pk/, which the package
tex-fonts installs, or in the current directory. A font without its PK file is left out and
named in System.Log.

To try it, typeset the small document of TeX.Tool and show it:
  TeX.LaTeX paper ~
  TeXView.Open paper ~
