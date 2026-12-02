# 项目协作指南

本仓库是 *Energy*（elsarticle）双阶段论文工作区模板：中文稿、英文稿、审稿回复信与两封投稿信共用
一套图片、符号表与构建配置。以下约定适用于派生出的具体项目，路径保持相对仓库根目录。

## 入口与工作规范

| 工作内容 | 入口 |
| --- | --- |
| 中英文正文 | `manuscript-en.tex`、`manuscript-zh.tex`，对应 `Section/en/`、`Section/zh/`，共用 `Pictures/` 和 `References.bib` |
| 审稿回复 | `Review/Response_to_reviewers.tex`，正文按开场、三位审稿人逐条回复与评审问卷拆分在 `Review/Section/`，仅英文版 |
| 投稿信 | `Cover/Initial/Cover_Letter.tex`、`Cover/Revision/Cover_Letter_Revised.tex`（`JLU-Letter` 类，LuaLaTeX） |
| 方法与规范 | `docs/论文修改经验沉淀.md`、`docs/审稿回复信与返修稿审查规范.md`、`docs/返修标记工作经验与流程.md` |

- 返修前阅读 [论文修改经验](docs/论文修改经验沉淀.md)。撰写、修改或逐条审查审稿回复时使用
  [审查规范](docs/审稿回复信与返修稿审查规范.md)，以最新返修稿为基准，未经明确要求沿用现有数值。
- 正文统一使用 `\chg{}` 标记修改（`\revmarktrue`）。回复信摘录用同色的 `\manuscript`，允许连续
  多段及空行。具体操作见 [返修标记流程](docs/返修标记工作经验与流程.md)。
- 实质修改同步中英文正文，并核对相关回复。保留原始测量文件、手工维护的图表数据和 `.vsz`。
  保留源文件编码、换行和工作区已有改动。
- 回复信中的“第几节、第几页、第几号图表”取自正文 aux（`\ManuscriptSource`），只印数字、不建
  跨文件链接：正文 PDF 的位置随投稿与归档变化，编号与页码必须可靠。正文标签不存在时退回方括号
  里的手填值，不会静默印错。

## 构建与交付

| 工作目录 | 命令 | 日志 | 输出 |
| --- | --- | --- | --- |
| 仓库根目录 | `pytexmk manuscript-en.tex`（或直接 `pytexmk`） | `Auxiliary/manuscript-en.log` | `Build/manuscript-en.pdf` |
| 仓库根目录 | `pytexmk manuscript-zh.tex` | `Auxiliary/manuscript-zh.log` | `Build/manuscript-zh.pdf` |
| `Review/` | `pytexmk Response_to_reviewers.tex`（或直接 `pytexmk`） | `Review/Auxiliary/Response_to_reviewers.log` | `Review/Build/Response_to_reviewers.pdf` |
| `Cover/Initial/`、`Cover/Revision/` | `pytexmk Cover_Letter.tex`、`pytexmk Cover_Letter_Revised.tex` | 同级 `Auxiliary/` | 同级 `Build/` |
| `Review/` | `mkdir Example\Build` 后 `pdflatex -output-directory=Example\Build Example\example.tex`（跑两遍） | `Review/Example/Build/` | `Review/Example/Build/example.pdf` |

- 返修正文时按入口配置编译中英文稿与回复信。核对本次构建日志中的 TeX 错误和未定义引用，并渲染
  检查受影响的 PDF 页面。
- 回复信中的转载表在 `Review/Tables/` 里只维护一份（`\TabExampleConditions`、`\TabExampleCases`），
  答复处按需排印并各自给本地标签。
- 每次操作完成后，对本轮新增或修改的文本文件运行 `demarkify --check <文件>`。确认命中为意外字符后
  用 `demarkify --write --preserve-newlines --unicode-form none <文件>` 清理，再复查扫描结果和差异。
  保留有语义的 Unicode 字符。
- 开工和交付前检查 `git status --short`；构建产物在 `Build/`、`Auxiliary/` 等忽略目录内，不纳入版本库。
  核对差异范围，报告实际完成的验证和待确认项。

## 从模板派生新项目

1. 复制整个目录，改目录名（不要留在 `LaTeX-Manuscript-Workspace` 模板目录里改）。
2. 替换标题、作者、单位、摘要、亮点、关键词（`manuscript-en.tex`、`manuscript-zh.tex` 导言区与 `\begin{frontmatter}`），
   以及 `Cover/*/*.tex` 导言区的 User / Submission Info。
3. 逐节把 `Section/en|zh/01–05-*.tex` 的占位文字换成正文；小节骨架标题可按需增删，但保持中英文同步。
4. 替换 `Pictures/` 下的示例图，删除不再使用的旧图；`References.bib` 换成真实文献，
   返修补引的条目登记到 `Section/BibliographyRevision.tex` 的清单。
5. 首次返修时把 `Review/Response_to_reviewers.tex` 导言区的 `\ManuscriptSource` 取消注释，并先编译
   一次正文以生成 aux。
