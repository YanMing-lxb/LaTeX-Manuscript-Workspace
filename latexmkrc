## latexmk 备用配置（主构建走 pytexmk，本文件仅在直接调用 latexmk 时生效）

# PDF 生成模式：5 = xelatex
$pdf_mode = 5;

# 仅当 bib 文件存在时运行 bibtex/biber；bib 存在时清空 bbl
$bibtex_use = 1.5;

# 编译结束不自动打开预览
$preview_mode = 0;
$view = "pdf";
