---
type: guideline
title: "项目结构（推荐）"
description: "推荐目录布局与关键规则。"
owner: "lotusroot"
tags: [project-structure, conventions]
timestamp: 2026-12-22T00:00:00Z
---

# 项目结构（推荐）

```
my_app/
├── main.py           # ui.run() 入口点，顶层共享 UI
├── pages/
│   ├── dashboard.py  # @ui.page('/dashboard') def dashboard(): ...
│   └── settings.py
├── components/       # 可复用 @ui.refreshable 函数或类
│   └── navbar.py
└── models/           # 纯 Python 数据类 / 状态对象
    └── state.py
```

**项目结构关键规则：**

- 尽量保持文件在 200–300 行以下；文件变得臃肿时重构（适用于应用代码，不适用于 NiceGUI 库内部）
- `@ui.page` 函数是自由函数或静态方法（不是实例方法）
- 将高层/有趣的代码放在文件顶部；辅助函数放在其使用下方
- 每个页面都使用的共享 UI（头部、导航）放在模块级或共享 `@ui.refreshable` 中

### 相关
- [多页面应用模式](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/multi-page-pattern-ai.md)

