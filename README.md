a4-panorama-sheet
=================

高密度 A4 横版全景速查图 Agent Skill。

将复杂技术原理、源码架构、论文/书籍章节、面试冲刺或技术方案，
压缩重构为物理锁定 A4 横版 (297mm x 210mm) 的瑞士工程风全景参考图。
一次产出三份无外部依赖的本地文件：自包含 HTML、可直接打印的矢量 PDF、
以及用于像素级验收的 260 DPI 高清 PNG。


示例预览 (EXAMPLE)
------------------

![Linux 高并发网络栈与 TCP 调优全景图示例](examples/example.png)

示例文件位于仓库的 examples/ 目录：

    examples/example.html    自包含源码（单文件，零外部依赖）
    examples/example.pdf     A4 横版矢量 PDF（841.92 x 594.96 pts）
    examples/example.png     260 DPI 高清预览图


核心特性 (FEATURES)
-------------------

  1. A4 横版物理锁死
     通过 @page { size: A4 landscape; margin: 0; } 与固定 297mm x 210mm
     容器精确控页，支持单页（4 列）或一张 A4 纸正反双面打印（2 页 8 列），
     严防分页漂移与空白尾页。

  2. 瑞士工程参考风
     纯白纸底 (#ffffff) + 克制工程蓝黑 (#1e3a5f) + 暗铁锈红警示 (#9a3412)，
     黑白与彩色激光打印机均具备高对比度与锐利字迹。

  3. 内嵌矢量 SVG + 底部三线表
     每列由顶层 SVG 架构/机理图、中段定量公式与判据卡片、底部贴底齐平
     工程三线表组成；通过 minmax(0, ...) 与列级溢出防线避免表格撞列。

  4. Chrome Headless 矢量导出 + 强制像素视觉验收
     自带 scripts/render-a4-panorama.sh（兼容 macOS 与 Linux），直接调用
     Chrome/Chromium Headless 导出矢量 PDF，经 pdfinfo 校验精确页数与
     物理尺寸，再用 pdftoppm 渲染 260 DPI PNG 供 Agent 逐页肉眼查错。


适用场景 (USE CASES)
--------------------

  - 范式 A：硬核技术书 / 论文 / 源码深学（1 页 4 列）
    按“底层约束 -> 核心架构演进 -> 关键瓶颈治理 -> 分布式部署拍板”
    压缩整本技术书或系统内核知识。

  - 范式 B：技术面试 / 认证考前 / 岗位实战速记（2 页双面 8 列）
    正面梳理主干链路、SOP 与高压止血动作；反面沉淀差异化专题、工具链
    对照与开场口播，一张纸正反打印随身复习。

  - 范式 C：技术方案评审 / 重大故障复盘 One-Pager（1 页 4 列）
    一页讲清背景痛点、备选方案权衡、目标架构防线、风险红线与排期。


目录结构 (LAYOUT)
-----------------

    a4-panorama-sheet-skill/
    ├── SKILL.md                             Skill 主指令与 5 步工作流
    ├── references/
    │   ├── content-patterns.md              三类跨领域内容编排范式
    │   └── design-system-and-layout.md      色彩、字号与防溢出排版规范
    ├── resources/
    │   └── template-a4-landscape.html       纯净可复用 A4 横版 HTML 骨架
    ├── scripts/
    │   └── render-a4-panorama.sh            PDF 导出、页数校验与 PNG 渲染脚本
    └── examples/
        ├── example.html                     Linux 网络栈与 TCP 调优示例源码
        ├── example.pdf                      渲染产物：矢量 PDF
        └── example.png                      渲染产物：260 DPI 预览图


前置依赖 (REQUIREMENTS)
-----------------------

需要本机已安装 Chrome / Chromium 及 poppler 工具链（pdfinfo / pdftoppm）。

macOS (Homebrew):

    brew install --cask google-chrome
    brew install poppler

Debian / Ubuntu:

    sudo apt-get update
    sudo apt-get install -y chromium poppler-utils

RHEL / Fedora:

    sudo dnf install -y chromium poppler-utils

若 Chrome 位于非标准路径，运行时可通过环境变量指定：

    CHROME_BIN=/path/to/chrome bash ./scripts/render-a4-panorama.sh file.html 1


安装方式 (INSTALLATION)
-----------------------

本仓库根目录即为标准 Agent Skill 结构，可直接克隆到对应客户端的 skills 目录：

  通用目录 (~/.agents/skills/):

    git clone https://github.com/WyattJia/a4-panorama-sheet-skill.git \
      ~/.agents/skills/a4-panorama-sheet

  Antigravity (~/.gemini/config/skills/):

    git clone https://github.com/WyattJia/a4-panorama-sheet-skill.git \
      ~/.gemini/config/skills/a4-panorama-sheet

  Claude Code (~/.claude/skills/):

    git clone https://github.com/WyattJia/a4-panorama-sheet-skill.git \
      ~/.claude/skills/a4-panorama-sheet

  Codex (~/.codex/skills/):

    git clone https://github.com/WyattJia/a4-panorama-sheet-skill.git \
      ~/.codex/skills/a4-panorama-sheet

也可先克隆至 ~/.agents/skills/a4-panorama-sheet，再按需软链到各工具目录：

    ln -s ~/.agents/skills/a4-panorama-sheet ~/.gemini/config/skills/a4-panorama-sheet
    ln -s ~/.agents/skills/a4-panorama-sheet ~/.claude/skills/a4-panorama-sheet
    ln -s ~/.agents/skills/a4-panorama-sheet ~/.codex/skills/a4-panorama-sheet


触发示例 (EXAMPLE PROMPTS)
--------------------------

安装完成后，在对话中直接描述主题与页数需求即可触发：

    1) 帮我把《DDIA》第 5-9 章分布式数据核心原理做成一张单页 A4 横版全景图，
       导出 PDF 和高清 PNG 方便打印。

    2) 结合这份源码目录，生成一份 Kubernetes Pod 生命周期与排障的 A4 打印版速查图。

    3) 把 Redis 高可用与性能调优整理成一张正反两面打印的 A4 面试速记大图（2 页 8 列）。

手动渲染与校验命令：

    bash ./scripts/render-a4-panorama.sh path/to/sheet.html 1
    bash ./scripts/render-a4-panorama.sh path/to/duplex.html 2

打印建议：纸张 A4 · 横向 (Landscape) · 边距无 (None) · 勾选背景图形。


ENGLISH OVERVIEW & QUICKSTART
=============================

a4-panorama-sheet is an Agent Skill that distills complex technical topics,
books, codebases, interview prep, or architecture proposals into ultra-dense,
print-ready A4 landscape cheatsheets (297mm x 210mm, 1-page 4-column or
2-page duplex 8-column).

It enforces a Swiss engineering visual style (white background, monochrome
laser-printer friendly), inline vector SVG diagrams, bottom-aligned 3-line
reference tables, headless Chrome vector PDF export, pdfinfo dimension checks,
and mandatory 260 DPI PNG visual inspection to guarantee zero text overflow.

Quickstart:

    git clone https://github.com/WyattJia/a4-panorama-sheet-skill.git \
      ~/.agents/skills/a4-panorama-sheet

Prerequisites: Google Chrome or Chromium, plus poppler (pdfinfo & pdftoppm).
See SKILL.md for the full 5-step workflow and references/ for layout rules.


LICENSE
-------

MIT License. See LICENSE for details.
