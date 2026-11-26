---
name: a4-panorama-sheet
description: >-
  Distills complex technical topics, books, codebases, system architectures,
  interview prep, or operational playbooks into ultra-dense, print-ready A4
  landscape panorama cheatsheets (1-page single-sided or 2-page duplex HTML +
  vector PDF + high-DPI PNG) using Swiss engineering reference typography,
  4-column grids, inline vector SVG diagrams, and bottom-aligned reference
  tables. Use whenever the user asks for an "A4 panorama", "one-page/two-page
  printable cheatsheet", "全景图", "A4打印版速查图", "一页纸/正反两面速记大图",
  or wants a high-information-density visual summary to study and print.
---

# A4 Panorama Sheet (高密度 A4 横版全景速查图)

将任意复杂知识体系（技术原理、源码架构、论文/书籍精读、面试冲刺、故障排障或业务方案）压缩重构为**物理锁定 A4 横版（297mm × 210mm）**的高密度工程参考全景图，输出 **自包含 HTML + 矢量 PDF + 260 DPI 高清 PNG**，刚好单页或一张 A4 纸正反双面直接打印学习。

## When to Use & Page Count Selection

- **单页 A4（1 页 · 4 列）**：适合聚焦型技术主题（如单个系统架构、一本书的核心章节、一类算法/性能瓶颈模型、一份专题复盘）。
- **双面 A4（2 页 · 8 列，1 张纸正反打印）**：适合广度较大的综合领域（如整场岗位面试速查、完整技术栈手册、全链路架构 + 实战避坑双面卡）。
- 默认不超过 2 页；严禁靠拉长页面或留白凑页数，信息必须通过结构化图、表、判据条高密度压缩。

## Workflow

### Step 1：提炼信息骨架（先定逻辑链，再写 HTML）

先根据主题选择内容模式（详见 [references/content-patterns.md](./references/content-patterns.md)）：
- **原理/架构深学型**：因果链拆解（物理/底层约束 → 核心数据结构/机制 → 瓶颈与优化 → 分布式/线上取舍）。
- **面试/考前速记型**：强实战导向（全局拓扑与口径 → 高频核心动作/类比秒懂 → 排障止血与红线 → 话术与防深挖边界）。
- **方案/调研一页纸型**：决策导向（现状问题 → 目标架构 → 方案权衡矩阵 → 落地风险与里程碑）。

在写代码前，明确每一列（01–04 或 01–08）的 3 个组成要素：
1. **顶层视觉锚点**：每页至少 3–4 个简洁精准的内嵌 `<svg>` 架构图、漏斗图、时序图或对比框图。
2. **中段核心干货**：精炼要点（粗体领衔）、公式/红线警示条（`.formula-strip` / `.warn`）、2×2 或 2×3 迷你对照卡（`.mini-card`）。
3. **底部三线速查表**：每列底部放置高密度工程三线表（`table.ref-table`，自动 `margin-top: auto` 贴底齐平）。

### Step 2：加载排版规范与纯净 HTML 模板

动笔前读取：
- 样式规范与防溢出铁律：[references/design-system-and-layout.md](./references/design-system-and-layout.md)
- 可直接复用的 A4 横版 HTML 骨架：[resources/template-a4-landscape.html](./resources/template-a4-landscape.html)

严格遵守视觉与排版铁律：
- **纯白工程风**：白底 `#ffffff` + 克制工程蓝黑 `#1e3a5f` + 暗铁锈红警示 `#9a3412`，保证黑白/彩色激光打印都极致清晰。
- **防撑宽铁律**：`.grid-4` 必须用 `minmax(0, ...)`，`.col` 必须设 `min-width: 0; overflow: hidden;`；表格表头和首列不死锁 `white-space: nowrap`，防止横向越界撞到相邻列。
- **SVG 文字安全边距**：SVG 内文字控制在 `5.8px–7.2px`，折行或精简字数确保任何字符距边框至少留 4px 呼吸空间，梯形内文字留足斜边内缩。
- **零外部依赖**：不使用外链字体、外链图片或 CDN 脚本，保证离线打开与打印 100% 稳定。

### Step 3：渲染矢量 PDF 与高清 PNG 并校验尺寸页数

将成品 HTML 写入目标路径后，运行本 Skill 自带脚本（位于当前 Skill 目录下的 `./scripts/render-a4-panorama.sh`）一键导出并校验：

```bash
bash ./scripts/render-a4-panorama.sh "<html_path>" "<expected_pages>"
```

若从其他工作目录调用，请传入本 Skill 安装目录下的相对或绝对路径（例如 `~/.agents/skills/a4-panorama-sheet/scripts/render-a4-panorama.sh`）。

脚本会自动完成：
1. 自动探测本机 Chrome / Chromium（支持 macOS 与 Linux，或通过 `CHROME_BIN` 环境变量指定），使用 Headless 模式（`--no-pdf-header-footer`）无损导出同目录同名 `.pdf`（绝不使用 Word/LibreOffice 中间格式）。
2. 调用 `pdfinfo` 校验**精确页数**（严格等于 `1` 或 `2`，零空白尾页）与 **A4 横版物理尺寸**（约 `841.9 × 595.0 pts`）。
3. 调用 `pdftoppm -png -r 260` 导出每页超清 PNG（单页输出 `<name>.png`，双页输出 `<name>-正面.png` 与 `<name>-反面.png`）。

### Step 4：强制像素级视觉验收（绝不可跳过）

**必须**使用图像查看工具（如 `read_file`）逐页肉眼检查生成的每一张 PNG，核对以下 5 项清单：
1. **无文字截断/裁切**：右侧第 04/08 列边缘与各列底部是否完整无被 `overflow: hidden` 吞字？
2. **无表格/元素重影**：三线表是否乖乖待在自己列内，未越界盖住隔壁列？
3. **无 SVG 文字溢出**：所有流程图、漏斗图、框图内的汉字和代码标签是否均在方框内部、不压线不重叠？
4. **视觉密度均衡**：4 列底部是否自然对齐？是否存在刺眼的大片空白或过度拥挤？
5. **内容准确度**：公式、术语、数字口径是否准确、无幻觉或未脱敏敏感信息？

若发现任何一处微小溢出或失衡，立即微调 HTML/SVG 字号或间距并重新运行渲染脚本与视觉检查，直至零瑕疵。

### Step 5：交付成果

向用户返回清晰的产物路径清单（HTML 源文件、可直接打印的 A4 PDF、高清 PNG 预览图），并附一行打印参数提示（纸张 A4 · 横向 · 边距无 · 勾选背景图形 · 单面或双面打印）。
