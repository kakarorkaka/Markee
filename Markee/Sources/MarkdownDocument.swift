//
//  MarkdownDocument.swift
//  Markee
//
//  FileDocument 实现:读写 .md/.markdown/.mdown/.txt
//

import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let markdown = UTType(importedAs: "net.daringfireball.markdown")
}

struct MarkdownDocument: FileDocument {

    /// Document 实际持有的内容
    var text: String

    init(text: String = "# 欢迎使用 Markee\n\n开始你的 Markdown 之旅 ✨\n\n## 功能特性\n\n- 极简界面,聚焦阅读\n- 三视图切换: **预览** / **源码** / **分屏**\n- 左侧 TOC 大纲,点击跳转\n- 自动保存\n- 拖拽打开\n- 深色模式自动跟随\n\n## 快捷键\n\n| 操作 | 快捷键 |\n|------|--------|\n| 预览模式 | `⌘1` |\n| 源码模式 | `⌘2` |\n| 分屏模式 | `⌘3` |\n| 切换大纲 | `⌘\\\\` |\n| 新建 | `⌘N` |\n| 打开 | `⌘O` |\n| 保存 | `⌘S` |\n\n## 代码示例\n\n```swift\nstruct ContentView: View {\n    var body: some View {\n        Text(\"Hello, Markee!\")\n    }\n}\n```\n\n> 引用块也支持。\n\n---\n\nEnjoy! 🎉\n") {
        self.text = text
    }

    /// 支持读写的文件类型(自带 .md 关联)
    static var readableContentTypes: [UTType] {
        [.markdown, .plainText, UTType("net.daringfireball.markdown") ?? .plainText]
    }

    static var writableContentTypes: [UTType] {
        [.markdown, .plainText]
    }

    /// 从磁盘读取
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let string = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.text = string
    }

    /// 写到磁盘
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = text.data(using: .utf8) ?? Data()
        return FileWrapper(regularFileWithContents: data)
    }
}
