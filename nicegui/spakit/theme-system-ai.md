---
type: reference
title: "主题系统扩展方法"
description: "spakit 主题的四层结构，以及新增主题的三步流程。"
owner: "lotusroot"
tags: [spakit, theme, styling]
timestamp: 2026-12-23T00:00:00Z
---

# 主题系统扩展方法

spakit 将主题拆解为四层，按依赖顺序生效：

1. `static/css/themes.css`：定义亮色（`html[theme="..."]`）与暗色（`body.body--dark`）CSS 变量。
2. `static/css/tailwind_override.css`：通过 `@theme inline` 映射 `sys-*` 工具类。
3. `app.colors()`（在 `theme_manager.py` 中）：将 Quasar JS 组件（Dialog、Loading 等）映射到 CSS 变量。
4. `*.default_props()` 与 `quasar_override.css`：统一密度与边框风格，同时克制使用 `!important`，保留组件级 `.classes()` / `.props()` 的覆写空间。

## 新增主题只需 3 步（以 `ocean` 为例）

1. 在 `theme_manager.py` 的 `ThemeName = Literal['default', 'materialize', 'ocean']` 中增加名称。
2. 在 `static/css/themes.css` 中添加 `html[theme='ocean'], html[data-theme='ocean'] { --primary: #0ea5e9; ... }` 变量块。
3. 在创建 `SPAHeader` 时传入 `available_themes=['materialize', 'default', 'ocean']` 即可在顶栏下拉框中实时切换。

### 相关
- [顶栏结构 SPAHeader](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/spa-header-ai.md)
- [应用装配方法](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/assembly-ai.md)
- [NiceGUI 样式 API](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/styling-ai.md)