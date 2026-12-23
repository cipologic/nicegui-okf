---
type: reference
title: "元素参考：文本与媒体"
description: "label、markdown、html、code、codemirror、image、icon 等。"
owner: "lotusroot"
tags: [element, text, media]
timestamp: 2026-12-22T00:00:00Z
---

# 元素参考：文本与媒体

| 元素 | 描述 |
|------|------|
| `ui.label(text)` | 纯文本 |
| `ui.markdown(content)` | 带自动去缩进的 Markdown |
| `ui.html(content)` | 原始 HTML |
| `ui.code(content, language)` | 语法高亮代码块 |
| `ui.codemirror(value, language)` | 可编辑代码编辑器 |
| `ui.mermaid(content)` | Mermaid 图 |
| `ui.restructured_text(content)` | RST 内容 |
| `ui.image(source)` | 图像（路径、URL 或 base64） |
| `ui.interactive_image(source)` | 带点击/悬停事件的图像 |
| `ui.audio(source)` | 音频播放器 |
| `ui.video(source)` | 视频播放器 |
| `ui.icon(name)` | Material Design 图标 |
| `ui.avatar(text_or_icon)` | 头像（首字母或图标） |
| `ui.badge(text)` | 小徽章标签 |
| `ui.chip(text)` | Chip / 标签 |
| `ui.link(text, target)` | 超链接 |
| `ui.chat_message(text, name)` | 聊天气泡 |
| `ui.log(max_lines)` | 自动滚动日志 |
| `ui.link_target(name)` | 页内锚点（与 `ui.link(target='#name')` 配对） |
| `ui.timeline()` / `ui.timeline_entry(...)` | 活动流 / 时间线 |
| `ui.circular_progress(value)` | 圆形进度指示器 |
| `ui.linear_progress(value)` | 线性进度条 |

### 相关
- [显示元素](https://raw.githubusercontent.com/cipologic/nicegui-okf/main/display-elements-ai.md)
