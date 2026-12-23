---
type: reference
title: "元素标记（测试与查询）"
description: "用 .mark() 标记元素用于测试，使用 ElementFilter 查询。"
owner: "lotusroot"
tags: [testing, markers]
timestamp: 2026-12-22T00:00:00Z
---

# 元素标记（测试与查询）

使用 `.mark()` 标记元素用于测试，以及 `ElementFilter`：

```python
# 标记元素
ui.button('Submit').mark('submit-btn')
ui.input('Email').mark('email-input')
ui.label().mark('result-label')

# 测试中（User fixture）：
async def test_form(user: User):
    await user.open('/')
    await user.type('test@example.com', marker='email-input')
    await user.click('submit-btn')
    await user.should_see(marker='result-label')

# 应用代码中的 ElementFilter（用于减少全局变量）：
from nicegui.element_filter import ElementFilter
labels = ElementFilter(marker='result-label')
for label in labels:
    label.set_text('Updated')
```

### 相关
- [测试](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/testing-ai.md)