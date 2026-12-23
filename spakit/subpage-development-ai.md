---
type: pattern
title: "二次开发实战：子页面与抽屉联动"
description: "继承 SubPageBase 编写常规子页面，按需重写 4 个 @ui.refreshable_method 插槽实现左右抽屉随页面自动切换内容。"
owner: "lotusroot"
tags: [spakit, subpage, pattern]
timestamp: 2026-12-23T00:00:00Z
---

# 二次开发实战：子页面与抽屉联动

每个子页面继承 `SubPageBase`，实现 `build(self, args: PageArguments)`。按需重写 4 个 `@ui.refreshable_method` 插槽即可让左右抽屉随页面自动切换内容：

```python
from typing import Optional
from nicegui import ui
from nicegui.page_arguments import PageArguments

from spakit.spa_state import get_spa_state
from spakit.subpage_base import SubPageBase


class OrderDetailPage(SubPageBase):
    async def on_enter(self, args: Optional[PageArguments] = None) -> bool:
        # 路由进入守卫：例如检查订单 ID 是否合法
        order_id = args.path_parameters.get('id') if args else None
        return bool(order_id)

    def build(self, args: PageArguments) -> None:
        order_id = args.path_parameters.get('id', 'N/A')
        spa_state = get_spa_state()
        with ui.card().classes('w-full p-4 gap-2'):
            ui.label(f'订单详情 #{order_id}').classes('text-h5')
            ui.button(
                '展开右侧操作记录',
                icon='history',
                on_click=lambda: spa_state.current_right_drawer.toggle_drawer(),
            )

    @ui.refreshable_method
    def left_drawer_header_toolbar(self, args: Optional[PageArguments] = None) -> None:
        ui.button(icon='refresh', on_click=lambda: ui.notify('刷新订单列表')).props('flat round dense')

    @ui.refreshable_method
    def right_drawer_content(self, args: Optional[PageArguments] = None) -> None:
        with ui.column().classes('gap-2'):
            ui.label('操作审计日志').classes('text-subtitle1 font-bold')
            ui.label('10:00 创建订单').classes('text-sm text-grey-7')
```

### 技巧

- `args.path_parameters` 获取动态路径参数（如 `/orders/{id}` 中的 `id`）。
- 切换页面时，`SubpagesManager` 会自动刷新左抽屉 3 个插槽和右抽屉内容插槽，并默认收起右抽屉，无需业务代码手动清理。

### 相关
- [子页面契约 SubPageBase](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/subpage-base-ai.md)
- [异步数据加载](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/async-data-loading-ai.md)
- [Header/Footer 与子页面联动机制](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/spakit/linkage-mechanism-ai.md)
- [NiceGUI 可刷新 UI](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/refreshable-ai.md)