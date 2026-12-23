---
type: reference
title: "输入元素"
description: "input、number、select、checkbox、slider 等输入元素用法。"
owner: "lotusroot"
tags: [input, api]
timestamp: 2026-12-22T00:00:00Z
---

# 输入元素

```python
ui.input('Name', value='Alice', on_change=handler)  # 清空后的 input 持有 ''（自 4.0 起），所以测试 `not value`；ui.number 和 ui.select 保留 None
ui.input('Password', password=True, password_toggle_button=True)
ui.textarea('Notes', rows=5)
ui.number('Age', min=0, max=120, step=1)
ui.number('Price', format='%.2f', precision=2)  # format 只改变显示（自 4.2 起）；precision 对值四舍五入
ui.select(['a', 'b', 'c'], value='a', on_change=handler)
ui.select({'Option A': 1, 'Option B': 2}, value=1)  # dict：label→value
ui.checkbox('Agree', value=False, on_change=handler)
ui.switch('Dark mode', value=False)
ui.radio(['Yes', 'No', 'Maybe'], value='Yes')
ui.toggle(['Left', 'Center', 'Right'], value='Left')
ui.slider(min=0, max=100, step=1, value=50)
ui.range(min=0, max=100, value={'min': 20, 'max': 80})
ui.knob(value=0.5, min=0, max=1, step=0.01)
ui.rating(max=5, value=3)
ui.color_input('Color', value='#ff0000')
ui.date(value='2024-01-01')              # 返回 ISO 字符串
ui.time(value='12:00')
ui.date_input('Birthday')               # 日期选择器 + 文本输入组合
ui.time_input('Time')
ui.upload(on_upload=handler, multiple=True,
          auto_upload=True, max_file_size=10_000_000, max_files=5, max_total_size=50_000_000)
ui.input_chips('Tags')                  # 基于 chip 的多值输入
```

### 相关
- [元素参考：输入](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/input-ai.md)
- [事件](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/events-ai.md)
