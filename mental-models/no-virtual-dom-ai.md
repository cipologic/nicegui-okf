---
type: concept
title: "没有虚拟 DOM——理解\"重建\"的代价"
description: "NiceGUI 没有虚拟 DOM diff；删除重建元素会丢失焦点、滚动位置和客户端状态。"
owner: "lotusroot"
tags: [mental-model, dom, refreshable]
timestamp: 2026-12-22T00:00:00Z
---

# 没有虚拟 DOM——理解"重建"的代价

React 等框架会 diff 虚拟 DOM，只修补变化的部分。NiceGUI 没有这种 diff。当你删除并重建元素时，NiceGUI 会真正销毁客户端的 Vue 组件并创建新组件。这意味着：

- 重建子树会丢失焦点、滚动位置、动画状态和任何客户端状态。
- 对需要更新的部分使用 `@ui.refreshable`——它安全地处理清空和重建。
- 对于简单的值变更，通过绑定或 `.set_text()` / `.set_value()` **原地**更新，而不是重建元素。

```python
# 错误：每次数据变化都销毁并重建
def show_count():
    container.clear()
    ui.label(f'Count: {count}')

# 正确：原地更新现有元素
label = ui.label('Count: 0')
# 然后：label.set_text(f'Count: {count}') 或 bind_text_from
```

### 相关
- [可刷新 UI](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/refreshable-ai.md)
- [绑定系统](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/bindings-ai.md)