# LaTeX 期刊论文工作区模板

<p align="left">
  <img alt="LaTeX" src="https://img.shields.io/badge/LaTeX-XeLaTeX%20%7C%20PdfLaTeX%20%7C%20LuaLaTeX-008080?logo=latex&logoColor=white" />
  <img alt="Class" src="https://img.shields.io/badge/Base%20Class-elsarticle-2563EB" />
  <img alt="Build" src="https://img.shields.io/badge/Build-PyTeXMK-10B981" />
  <img alt="License" src="https://img.shields.io/badge/License-MIT-6B7280" />
</p>

面向期刊论文全生命周期（**初稿撰写 → 首次投稿 → 多轮返修 → 再提交归档**）的可复用 LaTeX 工作区模板。默认基于 `elsarticle` 类（可按目标期刊替换），将**中英文同构正文、多轮审稿回复信、多轮投稿信、双语补充材料、独立 Highlights** 以及**返修方法论与构建配置**整合在同一仓库中，替换占位内容即可开工。

> **导航**：[快速开始](#快速开始) · [目录结构](#目录结构) · [核心约定](#核心约定) · [替换清单](#替换清单) · [配套文档](#配套文档)

---

## 核心特性

- **中英文同构正文**：`manuscript-en.tex`（英文默认入口）与 `manuscript-zh.tex`（中文核对稿）共用 `Pictures/`、`References.bib` 与分节骨架，术语表通过 `nomencl` 自动生成。
- **单开关双版本输出**：正文改动统一用 `\chg{...}` 包裹，补引文献登记在 `Section/BibliographyRevision.tex`；切换 `\revmarktrue` / `\revmarkfalse` 即可由同一套源码输出**蓝色标记稿**与**无标记干净稿**。
- **对称的多轮返修架构**：`Cover/` 与 `Review/` 均采用「`common/` 公共层 + `Revision_1/`、`Revision_2/` 轮次目录」结构，固定联系信息集中维护，随轮次变化的标题、作者、稿号独立隔离。
- **正文 `.aux` 自动联动**：审稿回复信通过 `\ManuscriptSource{../../Auxiliary/manuscript-en}` 自动读取正文节号、页码与图表编号，并支持转载图表单处维护（`Tables/`）。
- **分类清晰的外围交付件**：补充材料（`Supplement/`，中英文双版、预设 `S1` 编号体系）与独立亮点（`Highlights/`）各自独立成目录，与主稿隔离且共用图片和文献库。
- **开箱即用的构建与工作流**：内置 7 个子项目 `.pytexmkrc` 配置、VS Code 构建任务（`.vscode/tasks.json`）、`latexmkrc` 备用配置，以及覆盖初投、返修、审查与归档的完整文档。

---

## 目录结构

```text
.
├── manuscript-en.tex              英文稿入口（XeLaTeX，默认入口）
├── manuscript-zh.tex              中文稿入口（XeLaTeX + ctex）
├── References.bib                 参考文献库（示例占位条目）
├── Pictures/                      正文与外围件共用的图片（TikZ/pgfplots 示例图）
├── Section/
│   ├── en/                        01–05 英文分节 + Nomenclature
│   ├── zh/                        同构中文分节 + Nomenclature
│   └── BibliographyRevision.tex   返修补引自动标蓝清单
├── Cover/                         投稿信（LuaLaTeX，按轮次分目录）
│   ├── common/                    共享类文件（JLU-Letter.cls）、发件人信息与信纸素材
│   ├── Initial/                   首次投稿信（Cover_Letter.tex）
│   ├── Revision_1/                一轮返修投稿信（Cover_Letter_Revised.tex）
│   └── Revision_2/                二轮返修投稿信示例（Cover_Letter_Revised.tex）
├── Review/                        审稿回复信（PdfLaTeX，按轮次分目录，仅英文）
│   ├── common/                    共享类文件（review-response.cls）与固定期刊/通讯信息
│   ├── Revision_1/                一轮回复信（Response_to_reviewers.tex、Section/、Tables/）
│   └── Revision_2/                二轮回复信示例（Response_to_reviewers.tex、Section/）
├── Supplement/                    补充材料（S1 / Fig. S1 / Table S1 / Eq. (S1) 编号体系）
│   ├── supplement-en.tex          英文补充材料（PdfLaTeX）
│   └── supplement-cn.tex          中文补充材料（XeLaTeX + ctex）
├── Highlights/                    独立投稿 Highlights（单页，3–5 条 ≤ 85 字符）
│   └── Highlights.tex
├── docs/                          工作流程、修改经验、审查规范与返修标记手册
├── .vscode/                       VS Code 构建任务与 LTeX 词典
├── .pytexmkrc                     PyTeXMK 根配置（含七个子项目声明）
├── AGENTS.md                      项目协作指南与构建规范
└── latexmkrc                      latexmk 备用配置
```

---

## 快速开始

### 1. 环境依赖

- **TeX 发行版**：TeX Live 或 MiKTeX（需包含 `elsarticle`、`nomencl`、`tcolorbox`、`pgfplots`、`siunitx`、`ctex` 等常用宏包）。
- **构建与校验工具**：[PyTeXMK](https://pypi.org/project/pytexmk/)（主构建与投稿打包）、[demarkify](https://pypi.org/project/demarkify/)（提交前不可见字符检查）。

### 2. 常用构建命令

每个子目录均配有独立 `.pytexmkrc`，进入目录后直接执行 `pytexmk` 即可（VS Code 用户也可直接使用 `Ctrl+Shift+B` 调用 `.vscode/tasks.json` 中的对应任务）：

| 目标文档 | 工作目录 | 命令 | 引擎 | 输出 PDF |
| --- | --- | --- | --- | --- |
| 英文正文 | 仓库根目录 | `pytexmk` | XeLaTeX | `Build/manuscript-en.pdf` |
| 中文正文 | 仓库根目录 | `pytexmk manuscript-zh.tex` | XeLaTeX | `Build/manuscript-zh.pdf` |
| 初投稿信 | `Cover/Initial/` | `pytexmk` | LuaLaTeX | `Cover/Initial/Build/Cover_Letter.pdf` |
| 返修投稿信 | `Cover/Revision_1/` 或 `Revision_2/` | `pytexmk` | LuaLaTeX | 同级 `Build/Cover_Letter_Revised.pdf` |
| 审稿回复信 | `Review/Revision_1/` 或 `Revision_2/` | `pytexmk` | PdfLaTeX | 同级 `Build/Response_to_reviewers.pdf` |
| 英文补充材料 | `Supplement/` | `pytexmk` | PdfLaTeX | `Supplement/Build/supplement-en.pdf` |
| 中文补充材料 | `Supplement/` | `pytexmk supplement-cn.tex` | XeLaTeX | `Supplement/Build/supplement-cn.pdf` |
| 独立 Highlights | `Highlights/` | `pytexmk` | PdfLaTeX | `Highlights/Build/Highlights.pdf` |

**投稿源包打包**（先构建最新英文正文，再按期刊要求选择打包模式）：

```powershell
pytexmk manuscript-en.tex -sp      # 保留目录结构打包 → Submission/
pytexmk manuscript-en.tex -sp em   # Editorial Manager 平铺 ZIP + 上传指南
```

---

## 核心约定

### 1. 正文标记与双版本分流

- **初投阶段**保持 `\revmarkfalse`；**返修阶段**用 `\chg{...}` 标记本轮新增与改写，开启 `\revmarktrue` 输出蓝色标记稿（`RGB(0,80,180)`），切回 `\revmarkfalse` 即得同源干净稿。
- 返修新增的参考文献只需把 BibTeX key 登记到 `Section/BibliographyRevision.tex`，标记模式下自动标蓝。
- 术语表由 `nomencl` 管理，编译时自动调用 `makeindex`；图题字号在导言区统一设定，新增插图无需逐张微调。

### 2. 审稿回复信与正文 `.aux` 联动

- 返修时**先编译英文正文**生成 `Auxiliary/manuscript-en.aux`，再进入 `Review/Revision_<N>/` 编译回复信。
- 排版环境：逐条意见用 `reviewitem`，无编号总评/问卷用 `reviewcomment`，答复用 `response`，修改稿原文摘录用 `manuscript`（与正文 `\chg{}` 同色，支持多段与空行），转载正文图表用 `manuscriptfloat` 配合 `RepTab` / `RepFig`。
- 位置联动：`\ManuscriptLocation[Sec.~3.1, page~3]{sec_setup}{tab_results}` 与 `\ManuscriptLocationRange` 自动从正文 `.aux` 读取节号、页码和图表号（默认只印数字，避免跨文件链接随归档失效）；开启联动时缺失标签会主动报警，关闭联动后方括号中的手填值才生效。
- 目录与书签：每个正式 `\section` 自动起页，首页包含两个固定标题与自动目录，PDF 书签为两级（评审块 → 逐条意见）。

### 3. 公共信息与轮次独立信息的边界

为避免二轮返修修改标题、作者或稿号时误改已冻结的旧轮文件，模板严格区分“公共固定层”与“轮次独立层”：

| 目录 | 公共层（`common/`，跨轮次固定） | 轮次文件（`Initial/`、`Revision_N/`，按轮独立） |
| --- | --- | --- |
| `Cover/` | `author-info.tex`（发件人姓名、单位、地址、邮箱、电话、URL）、`JLU-Letter.cls`、信纸素材 | 编辑称谓、期刊名、论文标题、稿号、提交日期与信件正文 |
| `Review/` | `manuscript-info.tex`（`\journal`、`\corresponding`、`\email`）、`review-response.cls` | 信件标题（`\lettertitle`）、论文标题（`\title`）、作者（`\author`）、稿号（`\doi`）与各轮审稿意见/答复 |

---

## 替换清单

从本模板派生新论文仓库时，按以下清单逐项替换占位内容：

| 类别 | 位置 | 替换内容 |
| --- | --- | --- |
| **正文** | `manuscript-en.tex`、`manuscript-zh.tex` | 标题、作者、单位、摘要、亮点、关键词及 PDF 元数据（`hypersetup`） |
| **正文** | `Section/en\|zh/01–05-*.tex`、`Nomenclature.tex` | 逐节正文与符号表；小节骨架按论文实际调整，中英文保持一一对应 |
| **图文** | `Pictures/*.pdf`、`References.bib`、`Section/BibliographyRevision.tex` | 替换为真实插图、文献库与返修补引清单 |
| **回复信** | `Review/common/manuscript-info.tex` | 期刊名、通讯作者姓名与邮箱 |
| **回复信** | `Review/Revision_*/Response_to_reviewers.tex` | 各轮独立的 `\lettertitle`、`\title`、`\author` 与 `\doi` |
| **回复信** | `Review/Revision_*/Section/*`、`Tables/*` | 各轮审稿人意见、逐条答复、问卷题项与多处转载的表 |
| **投稿信** | `Cover/common/author-info.tex` | 发件人姓名、单位、地址、邮箱、电话与 URL |
| **投稿信** | `Cover/*/*.tex` | 编辑、期刊、论文标题、稿号、日期与信件正文 |
| **外围件** | `Supplement/supplement-en\|cn.tex` | 补充材料标题、公式推导与补充图表（不需要时可删除该目录） |
| **外围件** | `Highlights/Highlights.tex` | 独立上传用的 3–5 条 Highlights，数值与正文一致且每条 ≤ 85 字符 |
| **文档** | `docs/*.md` | 修改经验、审查规范与标记流程，可按团队习惯微调 |

---

## 配套文档

| 文档 | 用途 |
| --- | --- |
| [项目协作指南](AGENTS.md) | 阶段规则、入口索引、分级构建与合并收尾检查约定 |
| [初投与返修工作流程](docs/初投与返修工作流程.md) | 初稿封版、多轮返修、新增 `Revision_N` 清单与 GitHub Release 归档 |
| [论文修改经验沉淀](docs/论文修改经验沉淀.md) | 正文结构打磨、术语统一、数据核对与双语同步经验 |
| [审稿回复信与返修稿审查规范](docs/审稿回复信与返修稿审查规范.md) | 意见拆解、表达风控、摘录核对与最终提交外围件自查表 |
| [返修标记工作经验与流程](docs/返修标记工作经验与流程.md) | `\chg{}` 标记、`\manuscript` 摘录、`.aux` 联动与转载图表编号细则 |

---

## 注意事项

- **手写签名隐私保护**：`Cover/common/Pictures/` 仅附带信纸背景与校徽素材，不含签名图。需要手写签名时，将本地 `signature.pdf` 放入该目录（已被 `.gitignore` 精确忽略，不会入库）并取消 `\signature` 中对应行的注释。
- **旧轮回复信冻结原则**：多轮回复信共用根目录 `Auxiliary/manuscript-en.aux`。进入下一轮修改正文后，请勿在当前工作树直接重编已提交的旧轮回复信；如需重建旧轮，从对应送审 tag（如 `submitted-r1`）检出构建。
- **占位数据说明**：模板中的示例图、表格与数值均为形态占位，不代表任何已发表研究结果。

## License

本项目采用 [MIT License](LICENSE) 开源。
