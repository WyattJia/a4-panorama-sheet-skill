# 瑞士工程制图排版规范与防溢出铁律

## 1. 色彩与字体系统（黑白/彩色激光打印双友好）

```css
:root {
  --paper: #ffffff;
  --desk: #e5e7eb;
  --ink: #111827;          /* 主文字深炭黑 */
  --ink-2: #374151;        /* 正文深灰 */
  --ink-3: #6b7280;        /* 辅助注记中灰 */
  --rule: #cbd5e1;         /* 列分割线 */
  --rule-light: #e2e8f0;   /* 卡片边框与表内细线 */
  --tint: #f8fafc;         /* 图框与小卡片极浅底 */
  --tint-strong: #f1f5f9;  /* 表头与普通判据条底 */
  --accent: #1e3a5f;       /* 唯一克制主色：工程蓝黑 */
  --accent-soft: #eff6ff;  /* 重点蓝框极浅底 */
  --warn: #9a3412;         /* 瓶颈/红线警示色：暗铁锈红 */
  --warn-soft: #fff7ed;    /* 警示框极浅底 */
  --ok: #166534;           /* 正向验收/推荐态深绿 */
  --ok-soft: #f0fdf4;      /* 正向框极浅底 */
  --font-sans: -apple-system, "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", "Noto Sans CJK SC", "WenQuanYi Micro Hei", sans-serif;
  --font-mono: "SF Mono", "Menlo", "Consolas", "Liberation Mono", monospace;
}
```

## 2. 物理尺寸与多页精确分页

- `@page { size: A4 landscape; margin: 0; }`
- 每页容器 `.sheet` 物理锁死：`width: 297mm; height: 210mm; padding: 7.2mm 8.5mm 6.5mm 8.5mm; overflow: hidden;`
- 除去页眉（~12mm）、页脚（~8mm）和上下边距（~14mm），中间 4 列网格可用净高约 **176mm（~665px）**，净宽约 **280mm（~1058px）**，单列净宽约 **250px**。
- 双页打印时，`.sheet` 在 `@media print` 下设置 `page-break-after: always; break-after: page;`，最后一个 `.sheet:last-child` 必须设为 `page-break-after: avoid; break-after: avoid;` 防止吐出空白第 3 页！

## 3. 四大实战防踩坑铁律（血泪经验）

1. **Grid 列防撑破**：
   - 必须写 `grid-template-columns: minmax(0, 1.02fr) minmax(0, 1.06fr) minmax(0, 1.00fr) minmax(0, 0.98fr);`（严禁裸写 `1fr` 而不套 `minmax(0, ...)`）。
   - 每列 `.col` 必须同时加 `min-width: 0; overflow: hidden;`，确保任何长英文或代码不会撑宽整列挤掉第 4 列。
2. **三线表防越界重影**：
   - `table.ref-table` 宽度设 `100%`，`th` 与 `td:first-child` **严禁**无脑加 `white-space: nowrap`（两列长表头一旦设 nowrap 会直接向右突破列宽撞到隔壁列！），统一允许自然折行并配 `word-break: break-word;`。
   - 多列表格可按内容给第一列显式 `style="width:26%"` 等比例分配。
3. **内嵌 SVG 文字安全预算**：
   - 推荐标准单列 SVG `viewBox="0 0 248 H"`（高度 H 控制在 `65–135` 之间）。
   - 汉字按 `font-size="6.0"` 计算，单字宽约 6px，`240px` 框内最多安全容纳 **34 个汉字**（留左右边距）；若是漏斗梯形下层，每缩进 15px 需相应减少 5 个汉字。
   - 尽量用 `<rect>` + `<line>`/`<path>` + `<polygon>` + `<text text-anchor="middle">` 绘制极简干净的工程矢量图，不放复杂阴影或模糊滤镜。
4. **字号与行高黄金区间**：
   - 页面大标题 `16px` / 副标题 `8.6px`
   - 列标题 `10px`（配 `.col-num` `8px` 反白方块编号 `01`–`08`）
   - 块标题 `8.9px`（右侧配 `7.2px` 等宽灰字 `.sub-label`）
   - 正文与列表 `8.0–8.2px`，行高 `1.42–1.46`（A4 打印后约 6.2pt，肉眼清晰易读且信息量惊人）
   - 迷你卡片正文 `7.4px` / 工程三线表 `7.3–7.5px` / 页脚 `7.2px`
