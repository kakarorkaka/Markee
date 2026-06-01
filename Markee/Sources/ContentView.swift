//
//  ContentView.swift
//  Markee — 主视图
//

import SwiftUI

/// 三视图模式
enum ViewMode: String, CaseIterable, Identifiable {
    case preview  // 渲染预览
    case source   // 源码 (Markdown 文本)
    case split    // 分屏左源码右预览

    var id: String { rawValue }
    var label: String {
        switch self {
        case .preview: return "预览"
        case .source:  return "源码"
        case .split:   return "分屏"
        }
    }
    var systemImage: String {
        switch self {
        case .preview: return "doc.richtext"
        case .source:  return "chevron.left.forwardslash.chevron.right"
        case .split:   return "rectangle.split.2x1"
        }
    }
}

struct ContentView: View {

    @Binding var document: MarkdownDocument

    /// 当前视图模式
    @State private var mode: ViewMode = .preview

    /// 是否显示 TOC 侧栏
    @State private var showTOC: Bool = true

    /// 当前选中的 TOC 锚点 (用于滚动跳转)
    @State private var scrollTarget: String? = nil

    /// 解析出的 TOC 大纲
    private var toc: [TOCItem] {
        TOCParser.parse(document.text)
    }

    var body: some View {
        NavigationSplitView(columnVisibility: showTOC ? .constant(.all) : .constant(.detailOnly)) {
            // ========== 左侧 TOC ==========
            TOCSidebar(items: toc, selection: $scrollTarget)
                .navigationSplitViewColumnWidth(min: 180, ideal: 220, max: 320)
        } detail: {
            // ========== 主内容区 ==========
            mainContent
                .toolbar {
                    toolbarContent
                }
        }
        .navigationSplitViewStyle(.balanced)
        // 接收菜单命令
        .focusedSceneValue(\.viewMode, $mode)
        .focusedSceneValue(\.showTOC, $showTOC)
    }

    // MARK: - 主内容
    @ViewBuilder
    private var mainContent: some View {
        switch mode {
        case .preview:
            MarkdownPreview(text: document.text, scrollTarget: $scrollTarget)
        case .source:
            MarkdownEditor(text: $document.text)
        case .split:
            HSplitView {
                MarkdownEditor(text: $document.text)
                    .frame(minWidth: 280)
                MarkdownPreview(text: document.text, scrollTarget: $scrollTarget)
                    .frame(minWidth: 280)
            }
        }
    }

    // MARK: - 工具栏
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigation) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showTOC.toggle()
                }
            } label: {
                Image(systemName: "sidebar.left")
            }
            .help("切换大纲 (⌘\\)")
        }

        ToolbarItem(placement: .principal) {
            Picker("", selection: $mode) {
                ForEach(ViewMode.allCases) { m in
                    Label(m.label, systemImage: m.systemImage).tag(m)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 220)
        }
    }
}

// MARK: - FocusedValue 桥接 (菜单命令 → 视图状态)

private struct ViewModeKey: FocusedValueKey {
    typealias Value = Binding<ViewMode>
}
private struct ShowTOCKey: FocusedValueKey {
    typealias Value = Binding<Bool>
}

extension FocusedValues {
    var viewMode: Binding<ViewMode>? {
        get { self[ViewModeKey.self] }
        set { self[ViewModeKey.self] = newValue }
    }
    var showTOC: Binding<Bool>? {
        get { self[ShowTOCKey.self] }
        set { self[ShowTOCKey.self] = newValue }
    }
}
