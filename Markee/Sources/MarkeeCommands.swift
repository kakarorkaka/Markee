//
//  MarkeeCommands.swift
//  Markee — 菜单 + 快捷键
//

import SwiftUI

struct MarkeeCommands: Commands {

    @FocusedBinding(\.viewMode) private var viewMode: ViewMode?
    @FocusedBinding(\.showTOC)  private var showTOC: Bool?

    var body: some Commands {

        // 替换默认 "View" 菜单中的内容
        CommandGroup(before: .toolbar) {
            Button("预览模式") { viewMode = .preview }
                .keyboardShortcut("1", modifiers: .command)
                .disabled(viewMode == nil)
            Button("源码模式") { viewMode = .source }
                .keyboardShortcut("2", modifiers: .command)
                .disabled(viewMode == nil)
            Button("分屏模式") { viewMode = .split }
                .keyboardShortcut("3", modifiers: .command)
                .disabled(viewMode == nil)
            Divider()
            Button((showTOC ?? true) ? "隐藏大纲" : "显示大纲") {
                showTOC?.toggle()
            }
            .keyboardShortcut("\\", modifiers: .command)
            .disabled(showTOC == nil)
            Divider()
        }

        // 帮助菜单
        CommandGroup(replacing: .help) {
            Link("Markdown 语法参考",
                 destination: URL(string: "https://www.markdownguide.org/basic-syntax/")!)
        }
    }
}
