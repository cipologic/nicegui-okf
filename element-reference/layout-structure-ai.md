---
type: reference
title: "元素参考：布局与结构"
description: "row、column、grid、card、drawer、button_group 等。"
owner: "lotusroot"
tags: [element, layout]
timestamp: 2026-12-22T00:00:00Z
---

# 元素参考：布局与结构

| 元素 | 描述 |
|------|------|
| `ui.row()` | 水平 flex 行 |
| `ui.column()` | 垂直 flex 列 |
| `ui.grid(columns)` | CSS grid |
| `ui.card()` | 卡片容器 |
| `ui.card_section()` | 卡片区段 |
| `ui.card_actions()` | 卡片操作栏 |
| `ui.expansion(label)` | 可折叠区段 |
| `ui.scroll_area()` | 可滚动容器 |
| `ui.splitter()` | 可调整分割窗格 |
| `ui.separator()` | 水平分隔线 |
| `ui.space()` | 弹性间隔 |
| `ui.header()` | 页面头部 |
| `ui.footer()` | 页面底部 |
| `ui.left_drawer()` | 左侧边栏抽屉 |
| `ui.right_drawer()` | 右侧边栏抽屉 |
| `ui.drawer(side)` | 带 `side='left'` / `'right'` 的侧边栏抽屉（上面两个的基础） |
| `ui.page_sticky(position)` | 固定位置覆盖层 |
| `ui.page_scroller()` | 滚动到顶部按钮 |
| `ui.teleport(to)` | 将子元素渲染到不同 DOM 位置 |
| `ui.list()` + `ui.item()` + `ui.item_section()` + `ui.item_label()` | Quasar QList / QItem |
| `ui.button_group()` | 相关按钮组（Quasar QBtnGroup） |
| `ui.dropdown_button(text)` | 带菜单的分割/下拉按钮 |
| `ui.slide_item(text)` | 可滑动列表项（移动端模式） |
| `ui.element(tag)` | 任意 HTML 标签的通用逃生口 |
| `ui.keep_alive()` | Vue `<keep-alive>` 包装器——跨可见性变化保留子状态 |
| `ui.skip_link(text, target=el)` | 键盘"跳到内容"无障碍链接（WCAG 2.4.1） |

### 相关
- [布局元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/layout-elements-ai.md)
