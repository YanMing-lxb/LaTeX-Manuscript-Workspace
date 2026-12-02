%
%  =======================================================================
%  ····Y88b···d88P················888b·····d888·d8b·······················
%  ·····Y88b·d88P·················8888b···d8888·Y8P·······················
%  ······Y88o88P··················88888b·d88888···························
%  ·······Y888P··8888b···88888b···888Y88888P888·888·88888b·····d88b·······
%  ········888······"88b·888·"88b·888·Y888P·888·888·888·"88b·d88P"88b·····
%  ········888···d888888·888··888·888··Y8P··888·888·888··888·888··888·····
%  ········888··888··888·888··888·888···"···888·888·888··888·Y88b·888·····
%  ········888··"Y888888·888··888·888·······888·888·888··888··"Y88888·····
%  ·······························································888·····
%  ··························································Y8b·d88P·····
%  ···························································"Y88P"······
%  =======================================================================
%
%  -----------------------------------------------------------------------
% Author       : 焱铭
% Date         : 2023-07-19 10:02:19 +0800
% LastEditTime : 2023-07-19 10:56:30 +0800
% Github       : https://github.com/YanMing-lxb/
% FilePath     : \JLU_cover_Letter_Template\JLU-Letter.cls
% Description  :
%  -----------------------------------------------------------------------
%

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{JLU-Letter}[2023/07/19 v1.1 Jilin University Letter Template]

\DeclareOption*{\PassOptionsToClass{\CurrentOption}{letter}}
\ProcessOptions
\LoadClass[letterpaper]{letter} % we always use letter paper

\RequirePackage{graphicx}
\RequirePackage{ifthen}
\RequirePackage{xcolor}
\definecolor{JLUtheme}{RGB}{20, 67, 153}
\RequirePackage{tikz, eso-pic, fancyhdr, lastpage, fontspec, enumitem}

\graphicspath{{../common/Pictures/}}

\newcommand{\subjectname}{Subject}
\newcommand{\@subject}{}
\newcommand{\subject}[1]{\renewcommand{\@subject}{\subjectname: #1}}

\newboolean{logofound}
\DeclareGraphicsExtensions{.pdf}
\IfFileExists{../common/Pictures/JLU-logo.pdf}
    {\setboolean{logofound}{true}}
    {\setboolean{logofound}{false}}

\setlength{\textwidth}{6.875in}
\setlength{\textheight}{7.0in}
\setlength{\topskip}{0.0in}
\setlength{\footskip}{1.0in}
\setlength{\oddsidemargin}{-0.25in}
\setlength{\evensidemargin}{-0.25in}
\setlength{\topmargin}{-0.875in}

\DeclareFixedFont{\ixcmrmn}{OT1}{cmr}{m}{n}{9}

\newsavebox{\departmenthead}
\newsavebox{\emptyfoot}

\sbox{\departmenthead}{
    \begin{tabular*}{\textwidth}
                    {@{}l@{\extracolsep{0.0in}}|@{\extracolsep{0.125in}}l@{}}

%LOGO
%
    \parbox{4.00in}
    {\raggedright
        \ifthenelse{\boolean{logofound}}
           {\includegraphics[width=0.54\textwidth]{../common/Pictures/JLU-logo.pdf}}
           {\parbox[c][2.0in][c]{4.0in}{\hfill}
            \ClassWarning{JLU-Letter}{JLU-logo.pdf COULD NOT BE FOUND!}}
    } &
%DEPARTMENT OR SCHOOL
%  This just sets the size of the box to the right of the logo, and the size of the vertical line.  The vertical line is set by the size of the first numerical argument of the \parbox command.
%
% The right-side address is now drawn via \drawrightaddress (TikZ overlay).
% This empty parbox preserves the tabular layout + vertical separator line.
    \parbox[c][1.8in][c]{2.225in}{{~}\\
}\\
    \end{tabular*}
}

\savebox{\emptyfoot}[\textwidth][c]{\ixcmrmn
    \hspace*{\textwidth}
}

% header and footer should be placed only on the first page
\renewcommand{\ps@firstpage}{
    \setlength{\headheight}{1.375in}
    \setlength{\headsep}{1.0in}
    \renewcommand{\@oddhead}{\usebox{\departmenthead}}
    \renewcommand{\@oddfoot}{}
    \renewcommand{\@evenhead}{}
    \renewcommand{\@evenfoot}{}
}

\renewcommand{\ps@empty}{
    \setlength{\headheight}{1.375in}
    \setlength{\headsep}{0.5in}
    \renewcommand{\@oddhead}{}
    \renewcommand{\@oddfoot}{\usebox{\emptyfoot}}
    \renewcommand{\@evenhead}{}
    \renewcommand{\@evenfoot}{\usebox{\emptyfoot}}
}

\providecommand{\@evenhead}{}
\providecommand{\@oddhead}{}
\providecommand{\@evenfoot}{}
\providecommand{\@oddfoot}{}

\pagestyle{fancy}
\setlength{\headheight}{15pt}
\fancyhf{}
\renewcommand{\headrulewidth}{0pt}
\renewcommand{\footrulewidth}{0pt}
\rhead{Page \thepage \hspace{1pt} of \pageref{LastPage}}

% we add the subject command to the opening
\renewcommand{\opening}[1]{\thispagestyle{firstpage}%
    \ifx\@empty\fromaddress
        %{\raggedleft\@date\par}%
    \else  % home address
        {\raggedleft
            \begin{tabular}{l@{}}\ignorespaces
            \fromaddress \\ *[1\parskip]%
            %\@date
            \end{tabular}\par
        }%
     \fi
     \vspace{-6\parskip}
     \@date \vspace{2\parskip}\\
     {\raggedright \toname \\ \toaddress \par}%
     \vspace{1\parskip}%
     \ifthenelse{\equal{\@subject}{}}{}{\@subject\par}
     \vspace{1\parskip}%
     #1\par\nobreak
}

% we push closing to the left
\renewcommand{\closing}[1]{\par\nobreak\vspace{\parskip}%
    \stopbreaks
    \noindent
    \parbox{0.4\textwidth}{\raggedright
    \ignorespaces #1\\[4\medskipamount]%
    \ifx\@empty\fromsig
        \fromname
    \else \fromsig
    \fi\strut}%
    \par
}

% Watermark command: \watermark{image-path}{opacity}
\newcommand{\watermark}[2]{\AddToShipoutPictureBG{
\parbox[b][\paperheight]{\paperwidth}{
\vfill%
\centering%
\begin{tikzpicture}
    \path (0,0) -- (\paperwidth,\paperheight);
    \node[opacity=#2] at (current page.center)
    {\includegraphics[width=0.55\textwidth]{#1}};
    \end{tikzpicture}
\vfill}}}

% Page coordinate system for TikZ: (page cs:x,y) where x,y in [-1,1]
\makeatletter
\def\parsecomma#1,#2\endparsecomma{\def\page@x{#1}\def\page@y{#2}}
\tikzdeclarecoordinatesystem{page}{
	\parsecomma#1\endparsecomma
	\pgfpointanchor{current page}{north east}
	\pgf@xc=\pgf@x%
	\pgf@yc=\pgf@y%
	\pgfpointanchor{current page}{south west}
	\pgf@xb=\pgf@x%
	\pgf@yb=\pgf@y%
	\pgfmathparse{(\pgf@xc-\pgf@xb)/2.*\page@x+(\pgf@xc+\pgf@xb)/2.}
	\expandafter\pgf@x\expandafter=\pgfmathresult pt
	\pgfmathparse{(\pgf@yc-\pgf@yb)/2.*\page@y+(\pgf@yc+\pgf@yb)/2.}
	\expandafter\pgf@y\expandafter=\pgfmathresult pt
}
\makeatother


% User information interfaces: setters + public accessors
\makeatletter

% Default empty values
\def\jlu@name{}
\def\jlu@affiliation{}
\def\jlu@address{}
\def\jlu@city{}
\def\jlu@zipcode{}
\def\jlu@email{}
\def\jlu@tel{}
\def\jlu@url{}
\def\jlu@chiefeditor{}
\def\jlu@journal{}
\def\jlu@papertitle{}

% 11 setter commands
\newcommand*{\setname}[1]{\def\jlu@name{#1}}
\newcommand*{\setaffiliation}[1]{\def\jlu@affiliation{#1}}
\newcommand*{\setaddress}[1]{\def\jlu@address{#1}}
\newcommand*{\setcity}[1]{\def\jlu@city{#1}}
\newcommand*{\setzipcode}[1]{\def\jlu@zipcode{#1}}
\newcommand*{\setemail}[1]{\def\jlu@email{#1}}
\newcommand*{\settel}[1]{\def\jlu@tel{#1}}
\newcommand*{\seturl}[1]{\def\jlu@url{#1}}
\newcommand*{\setchiefeditor}[1]{\def\jlu@chiefeditor{#1}}
\newcommand*{\setjournal}[1]{\def\jlu@journal{#1}}
\newcommand*{\setpapertitle}[1]{\def\jlu@papertitle{#1}}

% 11 public accessor commands
\newcommand*{\jluname}{\jlu@name}
\newcommand*{\jluaffiliation}{\jlu@affiliation}
\newcommand*{\jluaddress}{\jlu@address}
\newcommand*{\jlucity}{\jlu@city}
\newcommand*{\jluzipcode}{\jlu@zipcode}
\newcommand*{\jluemail}{\jlu@email}
\newcommand*{\jlutel}{\jlu@tel}
\newcommand*{\jluurl}{\jlu@url}
\newcommand*{\jluchiefeditor}{\jlu@chiefeditor}
\newcommand*{\jlujournal}{\jlu@journal}
\newcommand*{\jlupapertitle}{\jlu@papertitle}

% Draw the right-hand side address block on the header
\newcommand{\drawrightaddress}{%
	\begin{tikzpicture}[remember picture,overlay,every node/.style={anchor=center}]
	\node[text width=7cm,align=left] at (page cs:0.5,0.73){\small
		\textbf{\color{JLUtheme}\jlu@affiliation} \\
		\jlu@address{} \\
		\jlu@city{} \\
		\textbf{\color{JLUtheme}Zipcode}: \texttt{\jlu@zipcode} \\
		% \textbf{\color{JLUtheme}Tel}: \texttt{\jlu@tel} \\
		\textbf{\color{JLUtheme}E-mail:} \href{mailto:\jlu@email}{\texttt{\jlu@email}} \\
		\textbf{\color{JLUtheme}URL:} \url{\jlu@url}
	};
	\end{tikzpicture}
}

\makeatother
