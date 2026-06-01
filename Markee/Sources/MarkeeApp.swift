//
//  MarkeeApp.swift
//  Markee — 极简 macOS Markdown 阅读/编辑器
//
//  原生 SwiftUI + DocumentGroup 架构。
//  自动获得：Finder 双击打开、最近文件、自动保存、版本管理、多窗口、⌘S。
//

import SwiftUI

@main
struct MarkeeApp: App {

    var body: some Scene {

        // DocumentGroup 是 macOS 文档应用的标准容器。
        // 自带 ⌘N / ⌘O / ⌘S / 最近文件 / Finder 双击打开。
        DocumentGroup(newDocument: MarkdownDocument()) { file in
            ContentView(document: file.$document)
                // 让窗口标题栏融入内容（毛玻璃效果）
                .frame(minWidth: 720, minHeight: 480)
        }
        .commands {
            // 替换 SwiftUI 默认菜单项,加自定义快捷键
            MarkeeCommands()
        }
        .windowToolbarStyle(.unified(showsTitle: true))
    }
}
