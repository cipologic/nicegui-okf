---
type: reference
title: "测试"
description: "优先使用 User fixture；仅在需要 JS 或真实浏览器渲染时用 Screen fixture。"
owner: "lotusroot"
tags: [testing, user-fixture, screen-fixture]
timestamp: 2026-12-22T00:00:00Z
---

# 测试

优先使用 `User` fixture（无浏览器、快速、相同异步上下文）：

```python
async def test_counter(user: User) -> None:
    await user.open('/')
    await user.click('Increment')
    await user.should_see('Count: 1')
```

`user.should_see(...)`、`user.should_not_see(...)` 和 `user.find(...)` 总是搜索整个页面（包括头部、抽屉和底部）。它们匹配用户会读到的内容：文本、标签、占位符、选项标签，以及（自 3.18 起）输入框显示的值——`ui.number(value=42)` 被 `'42'` 找到，`ui.input`、`ui.textarea`、`ui.date_input` 等被其值找到，`ui.input_chips` 被每个 chip 找到。未显示为文本的值（滑块、复选框、隐藏进度值）故意不匹配。

当标记或内容在页面中重复时，用 `user.scope(...)` 将其限制到一个子树（自 3.16 起）：

```python
with user.scope(marker='left-card'):  # 与 user.find() 相同的过滤参数，必须精确匹配一个元素
    await user.should_see('Apple')
    user.find('Buy').click()
```

fixture 在每个测试前加载应用的主文件（`main_file` 选项，默认 `main.py`）。要加载无，留空（`[tool.pytest.ini_options]` 下的 `main_file = ""`）并在每个测试中注册所需页面，例如在测试函数内用 `@ui.page`。

仅在需要 JavaScript 或真实浏览器渲染时使用 `Screen` fixture：

```python
def test_chart(screen: Screen) -> None:
    screen.open('/')
    screen.should_contain('canvas')  # 图表已渲染
    screen.should_not_contain('Loading')  # 等待文本消失（自 4.0 起）；duration=0.5 还检查其保持消失
```

### 相关
- [元素标记](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-markers-ai.md)