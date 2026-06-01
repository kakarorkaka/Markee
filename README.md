# Markee

> 极简 macOS Markdown 阅读 / 编辑器，原生 SwiftUI 打造。

## 截图

```
┌──────────────────────────────────────────────────────────┐
│ ◯ ◯ ◯  📄 README.md ●     [预览] [源码] [分屏]          │
├────────────┬─────────────────────────────────────────────┤
│ 大纲       │                                             │
│            │   # 欢迎使用 Markee                         │
│ ▸ 欢迎     │                                             │
│   ▸ 功能   │   开始你的 Markdown 之旅 ✨                 │
│   ▸ 快捷键 │                                             │
│   ▸ 代码   │   ## 功能特性                               │
│            │                                             │
│            │   - 极简界面,聚焦阅读                       │
│            │   - 三视图切换…                             │
└────────────┴─────────────────────────────────────────────┘
```

## 系统要求

- macOS **14.0** Sonoma 或更高
- Xcode **15.0** 或更高
- Apple Silicon 或 Intel

## 快速开始

```bash
unzip Markee.zip
cd Markee
open Markee.xcodeproj
```

在 Xcode 里点 ▶️ Run（`⌘R`）即可。**首次运行可能要等 30s 索引代码。**

## 功能

| 功能 | 说明 |
|------|------|
| 三视图切换 | 预览（渲染）/ 源码（Markdown）/ 分屏（左右对照）|
| TOC 大纲 | 左侧自动从 `# / ## / ###` 提取，点击跳转 |
| 编辑保存 | 直接编辑，`⌘S` 保存，自动版本管理 |
| 拖拽打开 | 把 `.md` 文件拖到 Dock 图标 |
| Finder 关联 | 右键 → 打开方式 → Markee |
| 多窗口 | 一个文件一个窗口 |
| 深色模式 | 自动跟随系统 |
| 字体 | SF Pro 文字，SF Mono 代码 |

## 快捷键

| 操作 | 快捷键 |
|------|--------|
| 新建 | `⌘N` |
| 打开 | `⌘O` |
| 保存 | `⌘S` |
| 关闭 | `⌘W` |
| 预览模式 | `⌘1` |
| 源码模式 | `⌘2` |
| 分屏模式 | `⌘3` |
| 切换大纲 | `⌘\` |
| 查找 | `⌘F`（在源码模式下） |

## 项目结构

```
Markee/
├── Markee.xcodeproj/
└── Markee/
    ├── Sources/
    │   ├── MarkeeApp.swift            # @main 入口 + DocumentGroup
    │   ├── MarkdownDocument.swift     # FileDocument 协议
    │   ├── ContentView.swift          # 主视图（NavigationSplitView）
    │   ├── MarkdownPreview.swift      # 预览渲染
    │   ├── MarkdownBlockParser.swift  # Markdown 块级解析
    │   ├── MarkdownEditor.swift       # NSTextView 包装的源码编辑器
    │   ├── TOCParser.swift            # 大纲解析
    │   ├── TOCSidebar.swift           # 大纲侧栏 UI
    │   └── MarkeeCommands.swift       # 菜单 + 快捷键
    ├── Assets.xcassets/               # 图标 + 主题色
    ├── Info.plist                     # .md 文件类型关联
    └── Markee.entitlements            # 沙盒权限
```

## 设计选择

- **原生 `AttributedString` 行内解析**：粗体/斜体/链接/行内代码免费，不引第三方库
- **块级手写解析**：标题 / 段落 / 代码块 / 引用 / 列表 / 表格 / 分隔线 —— 简单可靠
- **`NSTextView` 写源码视图**：SwiftUI 的 `TextEditor` 在 macOS 字体控制有限
- **`DocumentGroup` 架构**：自动获得 macOS 文档应用的全套行为（Finder 双击 / 最近文件 / 自动保存 / 版本 / 多窗口）
- **单文件单窗口**：Mac 习惯，不做"主框架 + 文件列表"那种 Windows 风格

## 自定义

### 改主题色

`Markee/Assets.xcassets/AccentColor.colorset/Contents.json` —— 默认是腾讯蓝 `#0052D9`，改 RGB 即可。

### 改 Bundle ID

打开工程 → 选 Markee Target → Signing & Capabilities → Team / Bundle Identifier。
默认 `com.example.Markee`，发布前请改成你自己的。

### 加 App 图标

把 1024×1024 PNG 拖进 `Assets.xcassets/AppIcon.appiconset/`，Xcode 会自动生成各尺寸。

## 已知限制

- Markdown 解析是简化版，不支持脚注 / 任务列表 `- [x]` / 数学公式（按需可加）
- 编辑器无语法高亮（按需可加 `TextKit 2` 着色）
- 不支持图片预览（`![alt](url)` 暂只显示 alt 文本，按需可加 `AsyncImage`）

## 后续扩展点

- ☐ 任务列表 `- [ ]` / `- [x]`
- ☐ 行内图片渲染（`AsyncImage`）
- ☐ 数学公式（`MathJax` via `WKWebView`）
- ☐ 编辑器语法高亮
- ☐ Mermaid 图表（`WKWebView`）
- ☐ 导出 PDF（系统 `⌘P` 已经能用）
- ☐ 编辑/预览滚动同步

## License

MIT
