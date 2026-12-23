---
type: reference
title: "样式 API"
description: "classes、style、props 三个正交方法，ui.query 与颜色值。"
owner: "lotusroot"
tags: [styling, api]
timestamp: 2026-12-22T00:00:00Z
---

# 样式 API

每个元素暴露三个正交的样式方法，均返回 `Self`（可链式调用）：

### `.classes(add, *, remove, toggle, replace)`

应用 **Tailwind CSS** 或 **Quasar 工具类**。这是主要样式工具。

```python
ui.label('Hello').classes('text-xl font-bold text-red-500')
ui.card().classes('shadow-lg p-4 bg-grey-2')
element.classes(remove='bg-red-500')
element.classes(toggle='hidden')
```

### `.style(add, *, remove, replace)`

内联 CSS，**分号分隔字符串**。仅当没有 Tailwind/Quasar 类适用时使用。

```python
ui.label('Hi').style('font-size: 2rem; color: #333')
```

### `.props(add, *, remove)`

**Quasar 组件 props**，空格分隔的 `key` 或 `key=value` 对。布尔 prop 若未给值则为 `True`。

```python
ui.button('Send').props('unelevated rounded color=positive')
ui.input('Name').props('outlined dense clearable')
ui.table(...).props('flat bordered')
```

### `ui.query(selector)`

为任意 DOM 元素设置样式（如页面 body）：

```python
ui.query('body').classes('bg-grey-1')
ui.query('.nicegui-content').style('max-width: 960px; margin: auto')
```

### 颜色值

`color` 参数（button、badge、chip 等）按优先级接受：

1. Quasar 颜色名（`primary`、`secondary`、`positive`、`negative`、`warning`、`info`、`dark`、`grey-5` …）
2. Tailwind 颜色名（`red-500`、`blue-200` …）
3. CSS 颜色值（`#ff0000`、`rgb(255,0,0)`、`red`）

### 自定义颜色

为品牌或领域颜色，用 `ui.colors`（每页）或 `app.colors`（应用级）注册命名颜色，而非在内联样式中重复十六进制值。注册名随后像 Quasar 颜色名一样工作：在 `color` 参数、`color` 和 `text-color` props、以及 `text-<name>` 和 `bg-<name>` 类中。这些类是 `!important`，因此无需内联 `!important` 覆盖 Quasar。

```python
app.colors(brand='#187C61', warn_soft='#FDE68A')  # 下划线变连字符：warn-soft
ui.button('Save', color='brand')
ui.button('Details').props('flat text-color=brand')
ui.label('Hint').classes('bg-warn-soft')
```

### 相关
- [反模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/anti-patterns-ai.md)
- [布局元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/layout-elements-ai.md)