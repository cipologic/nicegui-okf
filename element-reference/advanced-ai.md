---
type: reference
title: "元素参考：高级 / 专用"
description: "scene、leaflet、interactive_image、joystick、keyboard、xterm 等。"
owner: "lotusroot"
tags: [element, advanced]
timestamp: 2026-12-22T00:00:00Z
---

# 元素参考：高级 / 专用

| 元素 | 描述 |
|------|------|
| `ui.scene()` | 交互式 3D（Three.js） |
| `ui.scene_view(scene)` | 现有 `ui.scene` 的第二相机 |
| `ui.leaflet()` | 交互式地图（Leaflet.js） |
| `ui.interactive_image()` | 带 SVG 覆盖层的图像 |
| `ui.joystick()` | 虚拟摇杆 |
| `ui.keyboard(on_key)` | 全局键盘监听器 |
| `ui.xterm()` | 终端模拟器 |
| `ui.anywidget(widget)` | 嵌入 anywidget |
| `ui.timer(interval, cb)` | 重复/一次性定时器 |
| `ui.fullscreen()` | 编程全屏控制（自 2.11.0 起） |
| `ui.parallax(source)` | 视差图像头（Quasar QParallax） |
| `ui.dark_mode()` | 深色模式切换 |
| `ui.colors(primary, ...)` | 主题颜色和自定义命名颜色 |
| `ui.query(selector)` | 为任意 DOM 元素设置样式 |

### 相关
- [图表与可视化](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/charts-ai.md)
- [样式 API](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/styling-ai.md)