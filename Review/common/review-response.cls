% An article class for author response to reviewer comment.
% Copyright (C) 2017 Martin Schroen
% Modifications Copyright (C) 2020 Kaishuo Zhang
% Modernization pass: 2026-09-17 (engine-aware fonts, fixed page geometry,
% unified comment box, simplified core commands).
% Revised 2026-10-19: fix microtype warning, remove duplicate package load.
% Revised 2026-11-27: figure/table floats (incl. starred variants) default
% centered and scriptsize; per-float \centering and manual font size are optional.
% Revised 2026-11-30: English-only letter; body split into Review/Section/ inputs.
% Class-internal cleanup: drop legacy reviewer/RC/AR commands and unused colors;
% rename excerpt/numbering commands; add RepFig/RepTab and reviewcomment wrappers.
% Revised 2026-12-01: each reviewer/questionnaire section is a top-level \section
% with hidden numbers and an automatic page break; front page carries two fixed
% headings, split journal/manuscript lines and a generated table of contents;
% comment bookmarks dropped to level 2 (section -> comment).
% Revised 2027-01-01: moved into Review/common/ to serve multi-round directories
% (Review/Revision_1/, Review/Revision_2/, ...) symmetrically with Cover/common/.
%
% This program is free software: you can redistribute it and/or modify
% it under the terms of the GNU General Public License as published by
% the Free Software Foundation, either version 3 of the License, or
% (at your option) any later version.
%
% This program is distributed in the hope that it will be useful,
% but WITHOUT ANY WARRANTY; without even the implied warranty of
% MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
% GNU General Public License for more details.
%
% You should have received a copy of the GNU General Public License
% along with this program.  If not, see <http://www.gnu.org/licenses/>.
\NeedsTeXFormat{LaTeX2e}[2020/10/01]
\ProvidesClass{review-response}[2026/12/01 Author response to reviewer comment class + 2-level bookmark]
% 纸型选项：本稿默认 Letter；通用示例可传 a4paper。正文 11pt，左右页边距约 22mm。
\DeclareOption{a4paper}{\def\rc@paper{a4paper}}
\DeclareOption{letterpaper}{\def\rc@paper{letterpaper}}
\ExecuteOptions{letterpaper}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax
\LoadClass[\rc@paper,11pt]{article}
\RequirePackage{iftex}
% ==================== 页面布局 ====================
% 页脚基线距正文底部 25mm，但底部留白仅 20mm，页脚会落到版心之外。
% 现令 footskip 小于 bottom，页脚稳定落在底部留白区内。
\RequirePackage[includeheadfoot, \rc@paper,
  left=22mm, right=22mm, top=20mm, bottom=20mm, headheight=12pt, footskip=12mm]{geometry}
% ==================== 字体与排版（引擎自适应） ====================
% pdfLaTeX 使用 Type1 的 newtx（Times 风格）；
% XeLaTeX / LuaLaTeX 使用 OpenType 的 TeX Gyre Termes（同为 Times 风格），
\RequirePackage{amsmath}
\RequirePackage{amssymb}
\ifPDFTeX
  \RequirePackage[T1]{fontenc}
  \RequirePackage{newtxtext, newtxmath}
\else
  \RequirePackage{fontspec}
  % 字体回退机制：优先 TeX Gyre Termes（Times 风格），缺失时依次尝试
  % Times New Roman、Liberation Serif，最终回退到 \setmainfont 默认字体，
  % 避免在未安装对应系统字体的机器上产生大量 fontspec 报错。
  \IfFontExistsTF{TeX Gyre Termes}
    {\setmainfont{TeX Gyre Termes}}
    {\IfFontExistsTF{Times New Roman}
       {\setmainfont{Times New Roman}}
       {\IfFontExistsTF{Liberation Serif}
          {\setmainfont{Liberation Serif}}
          {}}}
  % 数学字体：仅当 TeX Gyre Termes Math 可用时才启用 unicode-math，
  % 否则退回 LaTeX 默认数学字体，保证可编译。
  \IfFontExistsTF{TeX Gyre Termes Math}
    {\RequirePackage{unicode-math}\setmathfont{TeX Gyre Termes Math}}
    {}
\fi
% 单位：回复信正文中会用到 \qty、\num，在类文件中统一加载。
% 注意：cleveref 必须在 hyperref 之后加载，故其在文件末尾的 hyperref 之后引入。
\RequirePackage{siunitx}
\RequirePackage{needspace}
% microtype：现代版本可按引擎自动配置。XeTeX/LuaTeX 不支持 expansion for CJK，关闭。
\ifPDFTeX
    \RequirePackage[protrusion=true, expansion=true]{microtype}
    \typeout{<<<<< |使用 PdfLaTeX 进行编译| >>>>>}
\else
    \ifLuaTeX
        \RequirePackage[protrusion=true, expansion=false]{microtype}
        \typeout{<<<<< |使用 LuaLaTeX 进行编译| >>>>>}
    \else
        \ifXeTeX
            \RequirePackage[protrusion=true]{microtype}
            \typeout{<<<<< |使用 XeLaTeX 进行编译| >>>>>}
        \else
            \typeout{<<<<< |Please use one of PdfLaTex, LuaLaTeX, XeLaTeX for compilation| >>>>>}
            \errmessage{<<<<< |请使用 PdfLaTeX、LuaLaTeX、XeLaTeX 之一进行编译| >>>>>}
        \fi
    \fi
\fi
% ==================== 页眉页脚 ====================
\RequirePackage{fancyhdr}
\RequirePackage{lastpage}
\pagestyle{fancy}
\fancyhf{}
% 页眉取本页开始处的上下文（当前审稿人小节标题）；交界页由 \rc@headmark 标出两位审稿人。
\fancyhead[L]{\small\nouppercase{\rc@headmark}}
\renewcommand{\headrulewidth}{0.4pt}
\fancyfoot[C]{\small Page~\thepage\ of~\pageref{LastPage}}
% 首页使用简洁页脚：无页眉、无页眉线。
\fancypagestyle{plain}{%
  \fancyhf{}%
  \renewcommand{\headrulewidth}{0pt}%
  \fancyfoot[C]{\small Page~\thepage\ of~\pageref{LastPage}}%
}
% 节的页眉标记：只取标题文字，不带序号（章节号已置空）。
% article 的 \sectionmark/\subsectionmark 由 headings 页式安装，与 fancy 页式并存时
% 并不可靠，这里在类文件中显式给出，保证节标题一定进标记。
\renewcommand*{\sectionmark}[1]{\markboth{#1}{#1}}
\renewcommand*{\subsectionmark}[1]{\markright{#1}}
% 页眉反映“页首内容”：本页有自己的标记就用本页标记（每位审稿人另起一页，页首即新小节），
% 本页没有新标记则沿用页首在生效的标记。这样页眉与页面上半部分始终一致。
% 本机 LaTeX 采用新的页标记机制（\rightmark 由 \mark_use_first:nn 取值），
% 故页首标记要用同一机制的 top 通道，直接展开 \topmark 取不到文字。
% fancyhdr 会用 \protected@edef 预存页眉，故这里必须用 robust 命令，
% 让取值推迟到真正排印页眉的 shipout 时刻。
\def\rc@topright{\csname mark_use_top:nn\endcsname{page}{2e-right}}
\def\rc@firstright{\csname mark_use_first:nn\endcsname{page}{2e-right}}
\def\rc@headmark@impl{%
  \edef\rc@tTop{\rc@topright}%
  \edef\rc@tFirst{\rc@firstright}%
  \ifx\rc@tFirst\@empty
    \rc@tTop
  \else
    \rc@tFirst
  \fi}
\DeclareRobustCommand{\rc@headmark}{\rc@headmark@impl}
% ==================== 颜色与引用框 ====================
\RequirePackage{xcolor}
\RequirePackage{tcolorbox}
\tcbuselibrary{skins, breakable}
\definecolor{rc-blue}{RGB}{0,80,180}
% 回复文字颜色（整段红色答复为可选开关，默认关闭）
\definecolor{rc-response}{RGB}{180,0,0}
% 意见框：浅灰底、细灰边框、深色标题
\definecolor{rc-commentbg}{gray}{0.95}
\definecolor{rc-commentframe}{gray}{0.45}
% 意见框书签：每条意见在 PDF 书签栏占一个二级条目，挂在所属审稿人或问卷节下。
\newcounter{rccommentboxbookmark}
\newcommand{\rc@commentboxbookmark}[1]{%
  \stepcounter{rccommentboxbookmark}%
  \pdfbookmark[2]{#1}{bk:commentbox:\arabic{rccommentboxbookmark}}%
}
% ==================== 图形与表格 ====================
\RequirePackage{graphicx}
% 浮动体支持 [H] 就地排版，避免表/图与标题分页
\RequirePackage{float}

% 设置子图所需宏包
\RequirePackage{booktabs}
% 三线表
\RequirePackage{array}
% 设置表格单元宽度
\RequirePackage{makecell}
% 合并单元格设置
\RequirePackage{multirow}
% 表格行合并单元格设置
\RequirePackage{threeparttable}
\RequirePackage[labelfont={bf}]{caption}
\RequirePackage[caption=false,farskip=0pt,labelfont={bf}]{subfig}
% 题注字体加粗
% 浮动体默认居中、默认小五号字号：figure/table 及其带星号变体在环境开始时
% 自动执行 \centering\small，正文无需再写 \centering 或手动设置字号；
% 个别浮动体需要不同对齐或字号时，可在环境内部局部覆盖。
\RequirePackage{xpatch}
\xpatchcmd\@floatboxreset{\normalsize}{\centering\small}{}{}
\AtBeginEnvironment{tabular}{\small}
% 表格字体小五
\AtBeginEnvironment{tablenotes}{\footnotesize}

\captionsetup[table]{skip=10pt}
% 子图小标题带圆括号：(a) 总换热量
\captionsetup[subfigure]{subrefformat=simple,labelformat=parens,listofformat=subsimple}
\renewcommand{\arraystretch}{1.5}
% ==================== 章节样式 ====================
\RequirePackage{titlesec}
\titleformat{\section}{\normalfont\LARGE}{\makebox[0pt][r]{\bfseries\hspace{4mm}}}{0em}{\bfseries}
\titleformat{\subsection}{\normalfont\large}{\makebox[0pt][r]{\bfseries\hspace{4mm}}}{0em}{\bfseries}
\titlespacing{\subsection}{0em}{1em}{0.3em}
% 章节号不可见：标题、目录、页眉都不显示序号。
% 计数器照常递增（\refstepcounter 由 \@startsection 执行），
% 锚点另用 \theHsection 独立命名（在 hyperref 载入之后设置），避免空序号造成重复目标。
\renewcommand*{\thesection}{}
% 目录条目：左对齐、点线引导、页码右对齐；标题与页码都可点击。
\renewcommand*{\l@section}[2]{\@dottedtocline{1}{0pt}{0pt}{#1}{#2}}
% 首页目录不换页：\tableofcontents 内部的 \section* 也要经过下面同一个钩子。
\newif\ifrc@incontents
% 每个正式 \section 排印标题前先冲掉上一节待排材料，标题与锚点落在新页顶部。
% 空页上 \clearpage 不产生空白页。
\newcommand*{\rc@sectionbreak}{%
  \ifrc@incontents\else\clearpage\fi}
\AddToHook{cmd/section/before}{\rc@sectionbreak}
% 首页第二固定标题：按正式节的字号字重排一行，但不计章节、不进目录、不写书签、不起新页。
\newcommand*{\commentsheading}[1]{%
  \par\addvspace{1em}%
  {\normalfont\LARGE\bfseries #1\par}%
  \addvspace{0.4em}%
}
% 首页自动目录：只列一级章节，标题压缩成一行，保持首页密度；
% 目录自身不写 PDF 书签，使书签树只有“节 → 逐条意见”两层。
\newcommand*{\lettercontents}{%
  \begingroup
  \rc@incontentstrue
  \setcounter{tocdepth}{1}%
  \renewcommand*{\sectionmark}[1]{}%   目录标题不写页眉标记
  \titlespacing*{\section}{0pt}{0.8em}{0.2em}%
  \titleformat{\section}{\normalfont\normalsize\bfseries}{}{0em}{}%
  \renewcommand{\pdfbookmark}[3][]{}%
  \tableofcontents
  \endgroup
}
% ==================== 段落样式 ====================
\setlength{\parskip}{0.6\baselineskip}
\setlength{\parindent}{0pt}
% ==================== 引用环境 ====================
\tcolorboxenvironment{quote}{
  left=0.6em, right=0.6em, top=0.4em, bottom=0.4em,
  boxrule=0pt, frame hidden, colback=gray!5,
  left skip=0.4em, right skip=0.4em
}
% ==================== 核心回复命令 ====================
% 答复与摘录前后段距：同一组长度参数统一控制。
\newlength{\rc@respbefore}\setlength{\rc@respbefore}{4pt}
\newlength{\rc@respafter}\setlength{\rc@respafter}{4pt}
\newlength{\rc@manubefore}\setlength{\rc@manubefore}{6pt}
\newlength{\rc@manuafter}\setlength{\rc@manuafter}{12pt}
% 开场称呼行（加粗）；带星号时取消加粗。
\NewDocumentCommand{\greeting}{s +m}{%
  \par\IfBooleanTF{#1}{#2}{\textbf{#2}}\par}
% 开篇陈述段；段后横线与后续意见分隔；带星号时不画横线。
\NewDocumentCommand{\opening}{s +m}{%
  \par\IfBooleanTF{#1}{#2}{#2\par\vspace{10pt}\hrule}\par}
% 答复正文默认黑色，仅 “Response:” 标签加粗；整段红色答复为可选开关：
% 主文档导言区调用 \responsecolorred 启用，\responsecolordefault 恢复默认。
\newcommand{\rc@responsebodycolor}{black}
\newcommand{\responsecolorred}{\gdef\rc@responsebodycolor{rc-response}}
\newcommand{\responsecolordefault}{\gdef\rc@responsebodycolor{black}}
\NewDocumentCommand{\response}{s +m}{%
  \par\addvspace{\rc@respbefore}%
  \IfBooleanTF{#1}{%
    {\color{\rc@responsebodycolor}#2\par}%
  }{%
    % 标题与开头两行同页：空间不足时整块移到下一页，不留页末落单标题。
    \Needspace{4.5\baselineskip}%
    {\color{\rc@responsebodycolor}\large\bfseries Response:}\par\nobreak
    {\color{\rc@responsebodycolor}#2\par}%
  }%
  \addvspace{\rc@respafter}%
}
% 完整引述沿用修改稿原文；长参数允许连续多段及段间空行。
% 可选参数给出该段在修改稿中的页码，正文自动冠以 “Revised manuscript, ”
\newcommand{\rc@manuscriptstart}[1]{%
  \par\addvspace{\rc@manubefore}%
  \IfValueT{#1}{%
    \Needspace{4\baselineskip}{\color{rc-blue}\bfseries Revised manuscript, #1.}\par\nobreak\vspace{-\parskip}%
  }%
  \begingroup\color{rc-blue}%
}
\newcommand{\rc@manuscriptend}{%
  \par\endgroup
  \vspace{\rc@manuafter}\par
}
\NewDocumentCommand{\manuscript}{o +m}{%
  \rc@manuscriptstart{#1}#2\rc@manuscriptend
}
% Keep the locator and a single reproduced figure or table on the same page.
\NewDocumentEnvironment{manuscriptfloat}{o}
  {\par\noindent\begin{minipage}{\linewidth}\rc@manuscriptstart{#1}}
  {\rc@manuscriptend\end{minipage}\par}

% ==================== 标题元数据 ====================
\let\@journal\@empty
\let\@manuscriptid\@empty
\let\@lettertitle\@empty
\let\@corresponding\@empty
\let\@email\@empty
\newcommand{\journal}[1]{\gdef\@journal{#1}}
% 稿件编号：\manuscriptid 为正式入口；\doi 保留为兼容写法。
\newcommand{\manuscriptid}[1]{\gdef\@manuscriptid{#1}}
\newcommand{\doi}[1]{\gdef\@manuscriptid{#1}}
\newcommand{\lettertitle}[1]{\gdef\@lettertitle{#1}}
\newcommand{\corresponding}[1]{\gdef\@corresponding{#1}}
\newcommand{\email}[1]{\gdef\@email{#1}}
% 供开场段等正文处复用标题与期刊字段，避免下次投稿漏改。
\newcommand{\ManuscriptTitle}{\@title}
\newcommand{\ManuscriptJournal}{\@journal}
% 在图表环境内指定显示编号。计数器照常递增，以便重复转载时仍有不同的链接目标。
\newcommand*{\rc@replyfigurename}{Fig.}
% 转载实例计数器：只用来生成互不相同的 PDF 锚点。
\newcounter{rcfloatinstance}
% 显示的编号交给计数器的表示（\thefigure / \thetable），题注、标签与 \ref 因此天然一致；
% PDF 锚点另用实例计数器给出，多个转载实例不会互相覆盖。
% 辅助文件里留下的是取编号的命令本身（如 \ref* 或手填数字），排版时再取到实际值。
\newcommand*{\FigNum}[1]{%
  \stepcounter{rcfloatinstance}%
  \renewcommand*{\figurename}{\rc@replyfigurename}%
  \renewcommand*{\thefigure}{#1}%
  \renewcommand*{\theHfigure}{reply.fig.\arabic{rcfloatinstance}}%
  \setcounter{subfigure}{0}%
  \renewcommand*{\theHsubfigure}{reply.\arabic{rcfloatinstance}.\arabic{subfigure}}%
}
\newcommand*{\TabNum}[1]{%
  \stepcounter{rcfloatinstance}%
  \renewcommand*{\thetable}{#1}%
  \renewcommand*{\theHtable}{reply.tab.\arabic{rcfloatinstance}}%
}
% 大图续排：同一张图分两页排印时，续排段沿用图号、子图字母与色标，
% 只换 PDF 锚点，不重置子图计数器。题注在首段给全，续排段只写“续”标记。
\newcommand*{\FigNumContinue}[1]{%
  \stepcounter{rcfloatinstance}%
  \renewcommand*{\figurename}{\rc@replyfigurename}%
  \renewcommand*{\thefigure}{#1}%
  \renewcommand*{\theHfigure}{reply.fig.\arabic{rcfloatinstance}}%
  \renewcommand*{\theHsubfigure}{reply.\arabic{rcfloatinstance}.\arabic{subfigure}}%
}
% 转载图封装环境：就地浮动 [H]，内部调用编号命令并默认居中。
\NewDocumentEnvironment{RepFig}{m}
  {\begin{figure}[H]\FigNum{#1}\centering}
  {\end{figure}}
% 转载表封装环境：就地浮动 [H]，内部调用编号命令并默认居中。
\NewDocumentEnvironment{RepTab}{m}
  {\begin{table}[H]\TabNum{#1}\centering}
  {\end{table}}
% 大图续排段：同号、同子图字母，仅换锚点；题注由首段给全，这里只放“续”标记。
\NewDocumentEnvironment{RepFigContinue}{m}
  {\begin{figure}[H]\FigNumContinue{#1}\centering}
  {\end{figure}}
% ==================== 标题生成 ====================
% 左对齐段落式排版：期刊与稿件编号分行（期刊斜体），长题目自然换行，作者与通信信息紧随。
% 期刊或稿号字段为空时整行略过。
\renewcommand\maketitle{%
  \thispagestyle{plain}%
  \begin{flushleft}
  {\LARGE\bfseries\@lettertitle\par}
  \vspace{0.6em}
  \ifx\@journal\@empty\else{\itshape\@journal\par}\fi
  \ifx\@manuscriptid\@empty\else{Manuscript ID: \@manuscriptid\par}\fi
  \vspace{1.2em}
  {\Large\bfseries\@title\par}
  \vspace{0.6em}
  {\@author\par}
  \vspace{0.3em}
  {Corresponding Author: \@corresponding\ (\@email)\par}
  \end{flushleft}
  \par\vspace{1.6em}%
}
% ==================== 超链接（必须放在所有宏包最后） ====================
% xurl 扩展 URL 断行规则，使长 DOI / 链接可在字符间断行且保留可点击。
\RequirePackage{xurl}
\RequirePackage[pdfencoding=auto, colorlinks=true,
  linkcolor=rc-response, citecolor=rc-response, urlcolor=rc-response,
  breaklinks=true, pdfusetitle,
  bookmarks=true, bookmarksopen=true, bookmarksopenlevel=2, bookmarksnumbered=false,
  bookmarksdepth=2]{hyperref}
% 节的锚点名不依赖 \thesection（已置空），另起独立计数以免重复目标。
\renewcommand*{\theHsection}{section.\arabic{section}}
% cleveref 必须在 hyperref 之后加载（正文中会用到 \cref 引用图表公式）。
% capitalise 使引用名称首字母大写，nameinlink 将名称纳入超链接。
\RequirePackage[capitalise,nameinlink]{cleveref}
% xr-hyper 供可选的正文标签联动使用；未配置外部来源时不导入任何外部标签。
\RequirePackage{xr-hyper}
\RequirePackage{refcount}

% Cross-references to numbered reviewer comments.
\newcounter{reviewcomment}
\crefname{reviewcomment}{comment}{comments}
\Crefname{reviewcomment}{Comment}{Comments}
\newcommand{\rc@reviewcommentlabel}[1]{%
  \begingroup
  \def\thereviewcomment{#1}%
  \refstepcounter{reviewcomment}%
  \label{review-comment:#1}%
  \endgroup
}
% 审稿意见框：可选编号（用于交叉跳转）+ 必填标题，正文为环境内容。
% 用法：\begin{reviewcomment}[1-1]{The Reviewer's Comment 1-1} ... \end{reviewcomment}
% 无编号的总评：\begin{reviewcomment}{General Comment} ... \end{reviewcomment}
\newtcolorbox{reviewcomment}[2][]{%
  fonttitle=\bfseries,
  coltitle=black,
  colbacktitle=rc-commentbg,
  title={#2},
  title after break={#2\ (continued)},
  phantom={\rc@commentboxbookmark{#2}%
    \if\relax\detokenize{#1}\relax\else\rc@reviewcommentlabel{#1}\fi},
  colback=rc-commentbg,
  colframe=rc-commentframe,
  boxrule=0.6pt,
  arc=2pt,
  breakable
}

% ==================== 统一意见条目环境 ====================
% reviewitem：只用 ID 填写一次，标题由 ID 生成，特殊情况用可选参数覆盖。
% 同一 ID 驱动可见标题、书签、页眉标记与 review-comment:<ID> 跳转目标。
% 用法：\begin{reviewitem}{1-1} ... \end{reviewitem}
%       \begin{reviewitem}{1-1}[The Reviewer's Comment 1-1, restated] ... \end{reviewitem}
% 无编号总评：\begin{reviewitem}{}[General Comment] ... \end{reviewitem}
% 可选标题缺省时 xparse 传入 \NoValue，这里把它与空参数一并归到“按 ID 生成”。
% 只用 \ifx 判断、不做任何赋值，题目文字才能安全进入 PDF 书签字符串。
\let\rc@novalue\NoValue
\newcommand{\rc@reviewtitle}[2]{%
  \ifx\relax#2\relax
    \rc@reviewtitlea{#1}%
  \else
    \ifx\rc@novalue#2\rc@reviewtitlea{#1}\else #2\fi
  \fi}
\newcommand{\rc@reviewtitlea}[1]{%
  \ifx\relax#1\relax General Comment\else The Reviewer's Comment #1\fi}
\NewDocumentEnvironment{reviewitem}{m o}
  {\begin{reviewcomment}[#1]{\rc@reviewtitle{#1}{#2}}}
  {\end{reviewcomment}}
% 按 ID 跳转到对应意见条目。
\newcommand{\reviewref}[1]{\hyperref[review-comment:#1]{#1}}

% ==================== 可选：从正文读取编号与页码 ====================
% 用法：\ManuscriptSource{<正文 aux 基名>}。只读 aux，不建跨文件链接：
% 正文 PDF 的位置和文件名会随投稿、返修、归档反复变化，链接迟早失效，
% 而“第几节、第几页、第几号图表”这些位置信息必须可靠。
% 若要临时恢复可点的跨文件跳转，可用可选参数给 PDF：[<链接用 PDF>]{<aux 基名>}。
% 不配置 \ManuscriptSource 时，全部定位走手填值（可选参数），不会留 ??。
\let\@mssource\@empty
\let\@mspdf\@empty
\newif\ifrc@mslinks
\NewDocumentCommand{\ManuscriptSource}{o m}{%
  \gdef\@mssource{#2}%
  \IfValueT{#1}{\gdef\@mspdf{#1}\rc@mslinkstrue}}
\AtBeginDocument{%
  \ifx\@mssource\@empty\else
    \ifx\@mspdf\@empty
      \externaldocument[ms-]{\@mssource}%
    \else
      \externaldocument[ms-]{\@mssource}[\@mspdf]%
    \fi
    \IfFileExists{\@mssource.aux}{%
      \typeout{review-response: manuscript numbers from `\@mssource.aux' (modified \pdffilemoddate{\@mssource.aux})}%
    }{}%
  \fi}
% 缺标签或未启用联动且未给手填值时，日志点名缺哪个标签，正文印 ??。
\newcommand{\rc@msmissing}[1]{%
  \PackageWarning{review-response}{Manuscript label `ms-#1' unavailable (source: \@mssource)}??}
% 有标签就取数：给了 PDF 时带链接，未给时用 starred 版本只印数字。
\newcommand{\rc@msref}[1]{%
  \@ifundefined{r@ms-#1}{\rc@msmissing{#1}}%
    {\ifrc@mslinks\ref{ms-#1}\else\ref*{ms-#1}\fi}}
\newcommand{\rc@mspageref}[1]{%
  \@ifundefined{r@ms-#1}{\rc@msmissing{#1}}%
    {\ifrc@mslinks\pageref{ms-#1}\else\pageref*{ms-#1}\fi}}
% 取正文图表 / 公式编号；可选参数为未启用联动时的手填值。
\NewDocumentCommand{\ManuscriptNumber}{o m}{%
  \ifx\@mssource\@empty
    \IfValueTF{#1}{#1}{\rc@msmissing{#2}}%
  \else\rc@msref{#2}\fi}
% 纯编号（不带链接），供 \TabNum / \FigNum 在题注里排印编号：
% 题注编号里嵌链接会与外层题注锚点打架，故这里用 \ref* 只取文字。
\newcommand{\rc@msrefstar}[1]{%
  \@ifundefined{r@ms-#1}{\rc@msmissing{#1}}{\ref*{ms-#1}}}
\NewDocumentCommand{\ManuscriptNumberRaw}{o m}{%
  \ifx\@mssource\@empty
    \IfValueTF{#1}{#1}{0}%
  \else\rc@msrefstar{#2}\fi}
% 单页定位：章节标签 + 位置标签，输出 Sec. x, page y。
\NewDocumentCommand{\ManuscriptLocation}{o m m}{%
  \ifx\@mssource\@empty
    \IfValueTF{#1}{#1}{\rc@msmissing{#2}}%
  \else Sec.~\rc@msref{#2}, page~\rc@mspageref{#3}\fi}
% 跨页定位：章节标签 + 起止位置标签；同页自动退化为 Sec. x, page y，跨页输出 Sec. x, pages y--z。
\NewDocumentCommand{\ManuscriptLocationRange}{o m m m}{%
  \ifx\@mssource\@empty
    \IfValueTF{#1}{#1}{\rc@msmissing{#2}}%
  \else
    \edef\rc@mspage@a{\getpagerefnumber{ms-#3}}%
    \edef\rc@mspage@b{\getpagerefnumber{ms-#4}}%
    \ifx\rc@mspage@a\rc@mspage@b
      Sec.~\rc@msref{#2}, page~\rc@mspageref{#3}%
    \else
      Sec.~\rc@msref{#2}, pages~\rc@mspageref{#3}--\rc@mspageref{#4}%
    \fi
  \fi}

% Language-specific formatting for the reviewer response.
\newcommand{\EnglishReplyStyle}{%
  \renewcommand{\figurename}{Fig.}%
  \renewcommand{\tablename}{Table}%
}
