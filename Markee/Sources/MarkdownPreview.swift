//
//  MarkdownPreview.swift
//  Markee — 预览渲染
//
//  策略:逐块渲染,对每块用合适的样式。
//  - 标题:大字号粗体 + 锚点 (用于 TOC 跳转)
//  - 段落:AttributedString(markdown:) 解析行内 (粗体/斜体/链接/行内代码)
//  - 代码块:等宽字体 + 浅色背景
//  - 列表:缩进 + 项目符号
//  - 引用:左竖线
//  - 表格:简单网格
//  - 分隔线
//

import SwiftUI

struct MarkdownPreview: View {
    let text: String
    @Binding var scrollTarget: String?

    private var blocks: [MarkdownBlock] {
        MarkdownBlockParser.parse(text)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(blocks) { block in
                        BlockView(block: block)
                            .id(block.anchorId ?? block.id.uuidString)
                    }
                }
                .padding(.horizontal, 48)
                .padding(.vertical, 32)
                .frame(maxWidth: 820, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .background(Color(NSColor.textBackgroundColor))
            .onChange(of: scrollTarget) { _, newValue in
                if let target = newValue {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        proxy.scrollTo(target, anchor: .top)
                    }
                }
            }
        }
    }
}

// MARK: - 单块视图分发

private struct BlockView: View {
    let block: MarkdownBlock

    var body: some View {
        switch block.kind {
        case .heading(let level, let text):
            Text(inline(text))
                .font(headingFont(level))
                .fontWeight(level <= 2 ? .bold : .semibold)
                .padding(.top, level == 1 ? 8 : 4)

        case .paragraph(let text):
            Text(inline(text))
                .font(.system(size: 14))
                .lineSpacing(4)
                .textSelection(.enabled)

        case .codeBlock(let lang, let code):
            VStack(alignment: .leading, spacing: 0) {
                if let lang, !lang.isEmpty {
                    Text(lang)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                }
                Text(code)
                    .font(.system(size: 13, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
            }
            .background(Color(NSColor.windowBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(Color.secondary.opacity(0.15), lineWidth: 1)
            )

        case .blockquote(let text):
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.accentColor.opacity(0.4))
                    .frame(width: 3)
                Text(inline(text))
                    .font(.system(size: 14))
                    .italic()
                    .foregroundStyle(.secondary)
                    .padding(.leading, 12)
                    .padding(.vertical, 4)
            }

        case .list(let items, let ordered):
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    HStack(alignment: .top, spacing: 8) {
                        Text(ordered ? "\(idx + 1)." : "•")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 18, alignment: .trailing)
                        Text(inline(item))
                            .font(.system(size: 14))
                            .lineSpacing(3)
                    }
                }
            }

        case .horizontalRule:
            Rectangle()
                .fill(Color.secondary.opacity(0.2))
                .frame(height: 1)
                .padding(.vertical, 8)

        case .table(let header, let rows):
            tableView(header: header, rows: rows)
        }
    }

    /// 行内 Markdown 解析 (粗体/斜体/链接/行内代码)
    private func inline(_ s: String) -> AttributedString {
        do {
            var attr = try AttributedString(
                markdown: s,
                options: AttributedString.MarkdownParsingOptions(
                    interpretedSyntax: .inlineOnlyPreservingWhitespace
                )
            )
            // 行内代码 ` ` 加背景 (AttributedString 默认不上色)
            for run in attr.runs where run.inlinePresentationIntent?.contains(.code) == true {
                attr[run.range].font = .system(size: 13, design: .monospaced)
                attr[run.range].backgroundColor = Color(NSColor.windowBackgroundColor)
            }
            return attr
        } catch {
            return AttributedString(s)
        }
    }

    private func headingFont(_ level: Int) -> Font {
        switch level {
        case 1: return .system(size: 28)
        case 2: return .system(size: 22)
        case 3: return .system(size: 18)
        case 4: return .system(size: 16)
        case 5: return .system(size: 14)
        default: return .system(size: 13)
        }
    }

    @ViewBuilder
    private func tableView(header: [String], rows: [[String]]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // 表头
            HStack(spacing: 0) {
                ForEach(Array(header.enumerated()), id: \.offset) { _, cell in
                    Text(inline(cell))
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                }
            }
            .background(Color(NSColor.windowBackgroundColor))
            Divider()
            // 行
            ForEach(Array(rows.enumerated()), id: \.offset) { idx, row in
                HStack(spacing: 0) {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                        Text(inline(cell))
                            .font(.system(size: 13))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                    }
                }
                if idx < rows.count - 1 {
                    Divider().opacity(0.5)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(Color.secondary.opacity(0.2), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}
