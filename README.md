# LaTeX 期刊论文工作区模板

从 *Energy*（elsarticle）稿件工作区抽出的可复用模板：中英文双稿 + 审稿回复信 + 首投与返修投稿信 +
方法论文档 + 构建配置。保留骨架标题、示例公式、示例图表与示例回复，替换内容即可开工。

## 目录结构

```
.
├── manuscript-en.tex        英文稿入口（XeLaTeX，默认入口）
├── manuscript-zh.tex        中文稿入口（ctex + XeLaTeX）
├── References.bib           参考文献库（两条占位条目）
├── Pictures/                正文图片（四张 TikZ/pgfplots 示例图）
├── Section/
│   ├── en/                  01–05 分节 + Nomenclature（英文）
│   ├── zh/                  同构中文分部
│   └── BibliographyRevision.tex  返修补引标蓝清单
├── Review/                  审稿回复信（PdfLaTeX）
│   ├── Response_to_reviewers.tex
│   ├── review-response.cls  回复信类文件
│   ├── Section/             01-opening … 05-questionnaire
│   ├── Tables/              多处转载的表，单处维护
│   └── Example/example.tex  类文件的最小用法示例
├── Cover/
│   ├── common/            共享类文件与信纸素材
│   ├── Initial/           首次投稿信
│   └── Revision/          返修投稿信
├── docs/                    修改经验、审查规范、返修标记流程
├── .vscode/                 编辑器任务与 ltex 词典
├── .pytexmkrc               pytexmk 配置（含三个子项目）
└── latexmkrc                latexmk 备用配置
```

## 快速开始

```powershell
pytexmk                      # 编译英文稿 → Build/manuscript-en.pdf
pytexmk manuscript-zh.tex    # 编译中文稿 → Build/manuscript-zh.pdf
cd Review; pytexmk           # 编译回复信 → Review/Build/Response_to_reviewers.pdf
cd Cover/Initial; pytexmk Cover_Letter.tex      # 投稿信（LuaLaTeX）
```

依赖：TeX Live 或 MiKTeX（含 `elsarticle`、`nomencl`、`tcolorbox`、`pgfplots`、`ctex`）、
[PyTeXMK](https://pypi.org/project/pytexmk/)、[demarkify](https://pypi.org/project/demarkify/)。

## 模板里已经约定好的做法

**正文**：`\revmarktrue` 打开蓝色修改标记，`\chg{}` 包住所有改动；术语表用 `nomencl`，编译时自动
跑 makeindex；图题字号由导言区脚本统一设定，新增图不用逐张调 `\fontsize`。

**回复信**：每个正式 section 由类文件自动起页，节号置空但保留计数，首页两个固定标题（标题页与
“Reviewers' Comments on the Manuscript”）加自动目录；PDF 书签两级（四个评审块 + 逐条意见）。
逐条意见用 `reviewitem`、答复用 `response`、修改稿摘录用 `manuscript`，转载图表用
`manuscriptfloat` + `RepTab`/`RepFig`。

**位置信息**：`\ManuscriptLocation[Sec.~3.1, page~3]{sec_setup}{tab_results}` 从正文 aux 读取节号、
页码与图表编号，只印数字、不建跨文件跳转——正文 PDF 会随投稿与归档换路径，链接必然失效，而编号
必须可靠。aux 不存在时退回方括号里的手填值。

**标记分流**：正文改动 `\chg{}`，回复信摘录 `\manuscript`，两者同色；返修补引的参考文献在
`Section/BibliographyRevision.tex` 的清单里登记后自动标蓝。定稿时 `\revmarkfalse` 一小时后清空。

## 替换清单

| 位置 | 替换内容 |
| --- | --- |
| `manuscript-en.tex`、`manuscript-zh.tex` | 标题、作者、单位、摘要、亮点、关键词 |
| `Section/en\|zh/01–05-*.tex` | 逐节正文；小节标题按论文实际调整，中英文保持一一对应 |
| `Pictures/*.pdf` | 换成真实插图；示例图仅示形态，不含真实数据 |
| `References.bib` + `Section/BibliographyRevision.tex` | 文献库与返修补引清单 |
| `Review/Section/02–05` | 三位审稿人的实际意见与答复；问卷题项按期刊表单替换 |
| `Review/Tables/*` | 需要多处转载的表 |
| `Cover/*/*.tex` | `\setname` 等用户信息与 `\setjournal` 等投稿信息 |
| `docs/*.md` | 修改经验、审查规范与标记流程，方法可迁移，按团队习惯改写 |

## 注意

- `Cover/common/Pictures/` 只附信纸素材，不含签名图：需要手写签名时自行放入
  `../common/Pictures/signature.pdf` 并取消 `\signature` 内那行注释。
- `Review/Example/` 是类文件的最小示例，与回复信正文相互独立，可随时删除。
- 示例图中的数值均为占位，不代表任何已发表结果。
