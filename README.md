# THU Meeting (LaTeX / Beamer)

该目录提供一个基于 LaTeX Beamer 的「组会 PPT」模板，目标是尽量复刻 `thu_meeting` 里 PowerPoint 模板的**背景与布局**（清华紫顶栏、灰/紫分段横线、右上角标识、封面大紫色块等）。

## 目录结构

- `assets/`：模板所需图片资源（从 `thu_meeting/templates/template_research.pptx` 中提取并裁切）
- `beamerthemeTHUMeeting.sty`：主题入口
- `beamercolorthemeTHUMeeting.sty`：配色
- `beamerfontthemeTHUMeeting.sty`：字号/字体风格（不强制指定系统字体）
- `beamerouterthemeTHUMeeting.sty`：页眉（顶栏）与页脚
- `beamerinnerthemeTHUMeeting.sty`：封面/致谢页等内部布局
- `meeting_example.tex`：示例（可直接复制改名作为每次组会的源文件）
- `build.sh`：编译脚本（优先 `latexmk`/`xelatex`，否则自动使用 `tectonic`）
- `export_pptx.sh`：导出 PPTX（默认使用 **SVG 矢量 + PNG 回退**，不依赖 Python）
- `pptx_base.pptx`：导出 PPTX 用的基础骨架文件（用于提供 master/layout/theme 等必需部件）

## 使用方式

1) 复制示例：

```bash
cp meeting_example.tex meeting_YYYY-MM-DD.tex
```

2) 编辑 `meeting_YYYY-MM-DD.tex`（标题、作者、日期、各页内容）。

3) 编译：

```bash
./build.sh meeting_YYYY-MM-DD.tex
```

如果你本机安装了 TeX Live（XeLaTeX），也可以手动编译：

```bash
latexmk -xelatex -interaction=nonstopmode -halt-on-error meeting_YYYY-MM-DD.tex
```

## 导出 PPTX（不依赖 Python）

有时需要发给不方便看 PDF 的同学/老师，或者在一些必须用 PPTX 的场景做展示，可以把 PDF **打包成 PPTX**：

```bash
./export_pptx.sh meeting_YYYY-MM-DD.tex
```

也可以直接从已有 PDF 导出：

```bash
./export_pptx.sh build/meeting_YYYY-MM-DD.pdf dist/meeting_YYYY-MM-DD.pptx
```

说明：

- 默认模式为 **vector**：每页 PDF 同时导出
  - `SVG`（矢量，放大不糊，PowerPoint 支持时优先显示）
  - `PNG`（回退，用于不支持 SVG 的软件）
- 该 PPTX 仍然是「每页一张图」的结构，**不是**真正的“可编辑文字框”。但在 PowerPoint 里通常可以对 SVG **转换为形状/取消组合**，得到一定的编辑性。

环境变量：

- `THU_MEETING_PPTX_MODE=vector`（默认）：SVG 矢量 + PNG 回退（推荐）
- `THU_MEETING_PPTX_MODE=raster`：只嵌入 PNG（更兼容/更简单，但放大可能变糊）
- `THU_MEETING_PDF_DPI=200`：PNG 回退的 DPI（仅影响回退 PNG；值越大越清晰、文件越大）

```bash
THU_MEETING_PDF_DPI=300 ./export_pptx.sh meeting_YYYY-MM-DD.tex
THU_MEETING_PPTX_MODE=raster ./export_pptx.sh meeting_YYYY-MM-DD.tex
```

## 字体说明

`thu_meeting` 的 PPTX 里你在脚本中统一设置了 `Microsoft YaHei`。LaTeX 端由于不同机器字体环境不一致，示例里做了「能找到就用、否则 fallback」的处理：

- 优先：`Microsoft YaHei`
- 其次：`Noto Sans CJK SC`
- 再其次：`Source Han Sans SC`
- 最后：`FandolHei`（TeX 常见中文黑体 fallback）

你也可以按需在 `meeting_YYYY-MM-DD.tex` 里自行改成你系统可用的字体。

## 主题小技巧

- 普通内容页：用 `\\begin{frame}{标题} ... \\end{frame}` 即可，主题会自动绘制顶栏并放置标题与右上角标识。
- 长标题：会自动缩小到单行以避免溢出顶栏（仍建议尽量写短标题，保证可读性）。
- 封面：建议用

```tex
\\begin{frame}[plain]
  \\titlepage
\\end{frame}
```

- 尾页 / 致谢：可直接复用封面布局：

```tex
\\begin{frame}[plain]
  \\THUMeetingPlainPage{Thanks}{\\insertdate}
\\end{frame}
```

## 更新 Logo / 资源提取

如果你后续更新了 `thu_meeting/templates/template_research.pptx`，想让 TeX 版同步更新 Logo，可以在本目录运行：

```bash
./extract_assets.sh ../thu_meeting/templates/template_research.pptx assets
```
