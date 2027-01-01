# 项目协作指南

本仓库是面向期刊论文（默认基于 `elsarticle` 类，可按目标期刊替换）的双阶段 LaTeX 工作区模板：中文稿、英文稿、审稿回复信与各封投稿信共用一套图片、符号表与构建配置。以下约定适用于派生出的具体项目，路径保持相对仓库根目录。

## 先确定工作阶段

| 阶段 | 启动条件与基准 | 工作范围 |
| --- | --- | --- |
| 初稿与初投 | 新论文起稿，直到首次投稿确认 | 维护中英文正文、共享图表和文献、初投稿信及初投材料。使用 `\revmarkfalse`，新稿编辑直接写入正文。`Review/` 和返修投稿信的示例留到返修阶段处理。 |
| 返修与再提交 | 收到要求修订的决定信。以上一次实际送审的 Git tag 和系统 PDF 为本轮对比基准，以本轮拟提交英文稿为回复摘录和定位基准 | 同步修改中英文正文和关联材料，逐条回应编辑与审稿人，按本轮要求生成干净稿、有标记稿及回复信。各轮回复与返修投稿信分置 `Review/Revision_1/`、`Review/Revision_2/` 与 `Cover/Revision_1/`、`Cover/Revision_2/`（后续轮次按 `Revision_3/` 顺延），已提交的旧轮目录冻结保留。 |

完整操作顺序、封版条件和 GitHub Release 归档步骤见 [初投与返修工作流程](docs/初投与返修工作流程.md)。项目状态以实际投稿记录和决定信为准。

## 入口与工作规范

| 工作内容 | 入口 |
| --- | --- |
| 中英文正文 | `manuscript-en.tex`、`manuscript-zh.tex`，对应 `Section/en/`、`Section/zh/`，共用 `Pictures/` 和 `References.bib` |
| 审稿回复 | `Review/Revision_1/Response_to_reviewers.tex`、`Review/Revision_2/Response_to_reviewers.tex`，共用 `Review/common/`，正文拆分在各轮 `Section/`，仅英文版 |
| 投稿信 | `Cover/Initial/Cover_Letter.tex`、`Cover/Revision_1/Cover_Letter_Revised.tex`、`Cover/Revision_2/Cover_Letter_Revised.tex`（共用 `Cover/common/`，`JLU-Letter` 类，LuaLaTeX，可按机构替换） |
| 外围交付件 | `Supplement/supplement-en.tex`、`Supplement/supplement-cn.tex`（补充材料，预设 `S1` 编号体系，共用 `Pictures/` 与 `References.bib`）；`Highlights/Highlights.tex`（独立投稿 Highlights） |
| 方法与规范 | [初投与返修工作流程](docs/初投与返修工作流程.md)、[论文修改经验](docs/论文修改经验沉淀.md)、[审稿回复与返修审查](docs/审稿回复信与返修稿审查规范.md)、[返修标记流程](docs/返修标记工作经验与流程.md) |

- 两阶段正文写作、润色与数据核对按 [论文修改经验](docs/论文修改经验沉淀.md) 执行；返修逐条审查、表达风控与最终提交自查按 [审查规范](docs/审稿回复信与返修稿审查规范.md) 执行，以最新返修稿为基准，未经明确要求沿用现有数值，疑点单列并说明依据。
- 返修正文按本轮基准用 `\chg{}` 标记新增和改写。`\revmarktrue` 输出有色稿，`\revmarkfalse` 输出干净稿。回复信摘录用同色的 `\manuscript`（允许连续多段及空行），具体操作见 [返修标记流程](docs/返修标记工作经验与流程.md)。
- 实质修改同步中英文正文，并核对相关回复、补充材料与独立 Highlights 文件。保留原始数据文件、手工维护的图表数据与绘图工程文件；保留源文件编码、换行和工作区已有改动。
- 模板的回复信已启用 `\ManuscriptSource{../../Auxiliary/manuscript-en}`。先生成与回复引用版本对应的英文正文 `.aux`，核对日志和 PDF 的实际编号及页码。启用联动时缺失标签会报警，相关命令可能印 `??`；仅在关闭联动后，方括号中的手填值才生效。多轮返修共用同一份正文 `.aux`，进入下一轮后切勿在当前工作树重编已冻结的旧轮回复信；如需重建旧轮，须从对应送审 tag（如 `submitted-r1`）检出构建。
- 派生论文仓库默认使用项目获准的私有远端。每次成功提交用独立注释 tag 锁定源码，并用私有 Release 归档获准上传到远端的实际交付件。投稿包按系统本轮文件类别单独整理。保留旧 tag，后续轮次继续在同仓库提交。

## 构建与交付

| 工作目录 | 命令 | 日志 | 输出 |
| --- | --- | --- | --- |
| 仓库根目录 | `pytexmk manuscript-en.tex`（或直接 `pytexmk`） | `Auxiliary/manuscript-en.log` | `Build/manuscript-en.pdf` |
| 仓库根目录 | `pytexmk manuscript-zh.tex` | `Auxiliary/manuscript-zh.log` | `Build/manuscript-zh.pdf` |
| `Review/Revision_1/`、`Review/Revision_2/` | `pytexmk Response_to_reviewers.tex`（或直接 `pytexmk`） | 同级 `Auxiliary/` | 同级 `Build/` |
| `Cover/Initial/`、`Cover/Revision_1/`、`Cover/Revision_2/` | `pytexmk Cover_Letter.tex`、`pytexmk Cover_Letter_Revised.tex`（或直接 `pytexmk`） | 同级 `Auxiliary/` | 同级 `Build/` |
| `Supplement/` | `pytexmk`（英文）或 `pytexmk supplement-cn.tex`（中文） | 同级 `Auxiliary/` | 同级 `Build/` |
| `Highlights/` | `pytexmk Highlights.tex`（或直接 `pytexmk`） | 同级 `Auxiliary/` | 同级 `Build/` |

- **分级构建与核验**（避免日常小改重复全编和盲目看图）：
  - **日常迭代**（纯文字、局部措辞或单文件微调）：仅编译实际改动的入口；用命令行筛选本次 `.log` 中的关键错误（`^!|Error|Undefined|Multiply defined|\?\?`），零命中即通过，**不读全文日志，跳过 PDF 渲染看图**。
  - **版面/编号敏感改动或阶段性交付**（涉及公式、图表、表格、复杂 `\chg{}` 嵌套、编号/分页变动、双语同步、初投或返修封版前）：补齐受影响入口的编译与日志核查（初投编中英文稿和初投稿信；返修编中英文稿、回复信和返修投稿信，按本轮要求生成干净稿与有标记稿），仅精准渲染并目检发生变动的 PDF 页面。
- 先构建，再按需使用 `pytexmk manuscript-en.tex -sp` 打包；确认投稿系统需要平铺上传时用 `-sp em`。成品放在按轮次归档的 `Submission/` 子目录，按 [工作流程](docs/初投与返修工作流程.md) 核对包内依赖和系统预览。
- 回复信中的转载表在各轮 `Tables/` 里只维护一份（如 `Review/Revision_1/Tables/` 中的 `\TabExampleConditions`、`\TabExampleCases`），答复处按需排印并各自赋予本地标签。
- **合并收尾检查**：将日志关键字筛选、`demarkify --check <改动文件>` 与 `git status --short` 合并为单次命令执行。确认 `demarkify` 命中为意外字符后，用 `demarkify --write --preserve-newlines --unicode-form none <文件>` 清理再复查，保留有语义的 Unicode 字符。
- 开工和交付前核对 `git status --short`；构建产物在 `Build/`、`Auxiliary/` 等忽略目录内，不纳入版本库。汇报时写明实际完成的验证项（如已跳过 PDF 目检则如实说明）和待确认项。

## 从模板派生新项目

1. 优先从 GitHub 模板创建私有论文仓库；本地派生时从已提交的模板版本导出文件，再初始化独立仓库。开工先 `git remote -v` 确认 `origin` 指向论文仓库；需要跟踪模板更新时，把模板远端单独配置为 `upstream`，不要把模板远端当作论文提交远端。
2. 替换标题、作者、单位、摘要、亮点、关键词（`manuscript-en.tex`、`manuscript-zh.tex` 导言区与 `\begin{frontmatter}`），以及 `Cover/common/author-info.tex`、`Review/common/manuscript-info.tex` 的共用信息和各封信的 Submission Info。
3. 逐节把 `Section/en|zh/01–05-*.tex` 的占位文字换成正文；小节骨架标题可按需增删，但保持中英文同步。
4. 替换示例图和文献，保持初投干净稿模式（`\revmarkfalse`），清查正文、声明、投稿信和附件的占位内容。
5. 首次返修时核对回复信中的 `\ManuscriptSource` 路径。按实际意见调整审稿分节，并将本轮补引条目登记到 `Section/BibliographyRevision.tex`。
