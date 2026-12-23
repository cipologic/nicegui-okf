---
type: pattern
title: "二次开发实战：异步数据加载"
description: "NiceGUI 页面构建默认 3 秒超时；先渲染骨架，再用 background_tasks.create() 异步填充数据。"
owner: "lotusroot"
tags: [spakit, async, pattern]
timestamp: 2026-12-23T00:00:00Z
---

# 二次开发实战：异步数据加载（避免阻塞与 3 秒超时）

NiceGUI 页面构建默认有 3 秒超时保护。若子页面需要查询数据库或外部接口，应先渲染骨架，再用 `background_tasks.create()` 异步填充：

```python
import asyncio
from nicegui import background_tasks, ui
from nicegui.page_arguments import PageArguments
from spakit.subpage_base import SubPageBase


class AsyncReportPage(SubPageBase):
    def build(self, args: PageArguments) -> None:
        container = ui.column().classes('w-full gap-2')
        with container:
            ui.spinner(size='lg')
            ui.label('正在加载报表数据...').classes('text-grey-7')

        async def load_data() -> None:
            await asyncio.sleep(1.0)  # 替换为真实 await httpx / run.io_bound
            container.clear()
            with container:
                ui.label('月度营收汇总：¥1,280,000').classes('text-h6')

        background_tasks.create(load_data(), name='load-report', context=ui.context.client)
```

### 相关
- [子页面契约 SubPageBase](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-base-ai.md)
- [NiceGUI 后台任务](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/background-tasks-ai.md)
- [NiceGUI 阻塞代码](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/blocking-code-ai.md)
- [NiceGUI 响应超时](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/mental-models/response-timeout-ai.md)