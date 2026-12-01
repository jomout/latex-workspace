$pdf_mode = 1; # 1: pdfLaTeX, 4: LuaLaTeX, 5: XeLaTeX
$out_dir = 'build';

my $flags = '-interaction=nonstopmode -halt-on-error -file-line-error -synctex=1 -no-shell-escape';
$pdflatex = "pdflatex $flags %O %S";
$lualatex = "lualatex $flags %O %S";
$xelatex = "xelatex $flags %O %S";
