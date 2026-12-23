---
type: reference
title: "显示元素"
description: "label、markdown、code、codemirror、image、icon 等显示元素。"
owner: "lotusroot"
tags: [display, api]
timestamp: 2026-12-22T00:00:00Z
---

# 显示元素

```python
ui.label('Hello World')
ui.markdown('**Bold** and *italic*')
ui.markdown('```mermaid\ngraph TD; A-->B\n```',
            extras=['fenced-code-blocks', 'tables', 'mermaid'])  # `extras` 会替换默认的 ['fenced-code-blocks', 'tables']
ui.markdown.default_extras = ['fenced-code-blocks', 'tables', 'mermaid']  # 更改所有 ui.markdown 的默认值（自 3.14 起）
ui.markdown('snake_case_name', extras={'tables': None, 'middle-word-em': False})  # name → option 映射（自 4.2 起）
                                        # 用于带选项的 extras，如 'link-patterns'、'header-ids'、'html-classes'
ui.code('print("hello")', language='python')
editor = ui.codemirror('def f():\n    return 42', language='Python')  # 可编辑代码编辑器
editor.line_anchors = {'a': 2}          # 行锚点（自 3.16 起）：稳定的 {id: line} 引用，随编辑跟随行；
                                        # 读回当前定位；on_anchor_change= 在跟踪位置移动时触发
editor.decorations = [                  # 装饰（自 3.17 起）：在不改变文本的情况下样式化、隐藏或注释文本
    {'kind': 'mark', 'from': 4, 'to': 5, 'class': 'bg-yellow-200'},        # 样式化字符范围
    {'kind': 'line', 'line': 2, 'class': 'bg-red-100'},                    # 样式化整行（1 索引）
    {'kind': 'replace', 'from': 13, 'to': 22, 'text': '…'},                 # 隐藏范围，或显示 `text`（block=True 折叠行）
    {'kind': 'widget', 'position': 0, 'text': '# hint', 'side': -1},       # 在位置插入文本（side：-1 前，1 后）
]                                       # from/to/position 是 editor.value 中的 Python str 索引；`class` 接受 Tailwind
                                        # 或自定义 CSS；原地列表编辑也会同步；读回返回声明的规格
                                        # （位置不跟踪像行锚点）；decoration_html=True
                                        # 将 `text` 渲染为净化 HTML；`attributes` 原始应用——绝不要传不可信输入
editor.reveal_line(42)                  # 滚动 1 索引行到视图（自 3.18 起）
editor.on_focus_change(lambda e: ...)   # 编辑器信号（自 3.18 起）：e.focused
editor.on_viewport_change(lambda e: ...)  # e.from_line / e.to_line，首末可见行（节流到 100 ms）
editor.on_geometry_change(lambda e: ...)  # e.width / e.height / e.content_height（节流到 100 ms）
                                        # 三者也可作为构造器 kwargs；信号仅在存在监听器时计算
editor.on_selection_change(lambda e: ...)  # 自 4.1 起：e.ranges（每个光标一个），e.main_index，e.main；
                                        # 每个 range 有 anchor/head 和 from_/to/empty 作为 editor.value 中的 str 索引，
                                        # 所以 value[r.from_:r.to] 是选中文本；节流到 50 ms，也可作构造器 kwarg
ui.image('/path/to/image.png')          # 或 URL 或 base64；命名现有本地文件的字符串会作为该文件提供，
                                        # 所以验证不可信输入（ui.audio、ui.video、ui.download 同理）
ui.audio('/path/to/audio.mp3')
ui.video('/path/to/video.mp4')
ui.icon('thumb_up', size='2rem', color='green')   # Material Design 图标
ui.avatar('JD', color='blue')           # 首字母或图像
ui.badge('3', color='red')
ui.chip('Tag', icon='label', color='primary')
ui.separator()
ui.space()                              # 弹性间隔（flex: 1）
ui.spinner(size='lg', color='primary')
ui.skeleton(type='rect', height='2rem')
ui.circular_progress(value=0.4, min=0, max=1, size='xl', color='primary')
ui.linear_progress(value=0.4, show_value=True)
ui.link('Click here', target='https://example.com')
ui.link_target('section-1')             # 页内锚点，与 ui.link(target='#section-1') 配对
ui.html('<b>raw</b> HTML')             # 谨慎使用
ui.element('div').classes('grid grid-cols-3 gap-2')  # 任意标签的通用逃生口
with ui.timeline():                                  # 活动流
    ui.timeline_entry('Did the thing', title='Step 1', subtitle='10:00')
ui.chat_message('Hello!', name='Alice', stamp='now', avatar='...')
ui.log(max_lines=100)                  # 实时更新日志显示
```

### 相关
- [元素参考：文本与媒体](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/element-reference/text-media-ai.md)