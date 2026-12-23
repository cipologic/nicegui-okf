---
type: rule
title: "要避免的反模式"
description: "常见错误做法与正确替代方案的对比。"
owner: "lotusroot"
tags: [anti-patterns, best-practices]
timestamp: 2026-12-22T00:00:00Z
---

# 反模式详解

本文件提供**代码级的"错误/正确"完整对照示例**。错误做法的精简汇总清单见[要避免的事项](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/what-to-avoid-ai.md)，正向写法规则见[编码标准](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/coding-standards-ai.md)。

```python
# 错误：用于样式的原始 JS
ui.run_javascript("document.querySelector('.my-class').style.color = 'red'")
# 正确：
ui.query('.my-class').style('color: red')

# 错误：asyncio.create_task() 或 asyncio.ensure_future()——裸任务引用
#      可能被 GC 取消，且异常被静默吞掉除非 await
asyncio.create_task(my_coro())
asyncio.ensure_future(my_coro())
# 正确：保留引用 + 将异常路由到 NiceGUI 异常处理器
background_tasks.create(my_coro())

# 错误：用于剪贴板的 run_javascript
await ui.run_javascript("navigator.clipboard.writeText('https://example.com')")
# 正确：
await ui.clipboard.write('https://example.com')

# 错误：用于样式化下载链接的原始 HTML
ui.html('<a href="/download" style="color: white; background: green; padding: 8px">Download</a>')
# 正确：带 tag=a 的 ui.button 渲染为带完整 Quasar 样式的 <a> 元素
ui.button('Download', icon='download') \
    .props('href=/download tag=a unelevated color=primary')

# 错误：异步处理器中的阻塞 I/O
async def on_click():
    data = requests.get(url).json()  # 阻塞事件循环！
# 正确：异步客户端……
async def on_click():
    async with httpx2.AsyncClient() as client:
        data = (await client.get(url)).json()
# ……或用线程包装阻塞调用
async def on_click():
    data = (await run.io_bound(requests.get, url)).json()

# 错误：每次变化都重建整个页面
@ui.page('/')
def index():
    ...  # 所有动态内容在这里，触发完整重载
# 正确：只对动态区段使用 @ui.refreshable

# 错误：为 Tailwind/Quasar 已提供的东西使用内联样式
ui.label('Big').style('font-size: 1.5rem; font-weight: bold')
# 正确：
ui.label('Big').classes('text-2xl font-bold')

# 错误：用 add_head_html 设置页面背景
ui.add_head_html('<style>body { background: #f0f0f0 }</style>')
# 正确：
ui.query('body').classes('bg-grey-2')

# 错误：向 .style() 传递 Quasar 特定值
ui.button().style('background-color: var(--q-primary)')
# 正确：让 NiceGUI 处理 Quasar 主题
ui.button(color='primary')

# 错误：通过 NICEGUI_* 环境变量配置 host/port——它们是 NiceGUI 内部的，
#      ui.run() 会覆盖它们并（自 3.17 起）记录警告；应用在 port= 上服务（默认 8080）
os.environ['NICEGUI_PORT'] = '8113'   # 或：NICEGUI_PORT=8113 python main.py
# 正确：读取你自己的变量并显式传入
ui.run(port=int(os.environ.get('PORT', 8080)))
```

### 相关
- [黄金法则](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/golden-rule-ai.md)
- [要避免的事项](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/what-to-avoid-ai.md)
- [编码标准](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/coding-standards-ai.md)