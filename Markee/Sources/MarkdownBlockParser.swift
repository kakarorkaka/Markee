//
//  MarkdownBlockParser.swift
//  Markee
//
//  极简块级解析:把 Markdown 文本切成一系列块。
//  行内格式由 AttributedString(markdown:) 处理,这里只管块级。
//

import Foundation

enum MarkdownBlockKind {
    case heading(level: Int, text: String)
    case paragraph(String)
    case codeBlock(lang: String?, code: String)
    case blockquote(String)
    case list(items: [String], ordered: Bool)
    case horizontalRule
    case table(header: [String], rows: [[String]])
}

struct MarkdownBlock: Identifiable {
    let id = UUID()
    let kind: MarkdownBlockKind
    let anchorId: String?     // 用于 TOC 跳转,只有标题块有
}

enum MarkdownBlockParser {

    static func parse(_ text: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        var slugCount: [String: Int] = [:]

        let lines = text.components(separatedBy: "\n")
        var i = 0

        while i < lines.count {
            let line = lines[i]
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // 1. 代码块
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                let fence = String(trimmed.prefix(3))
                let lang = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                var code: [String] = []
                i += 1
                while i < lines.count {
                    let l = lines[i].trimmingCharacters(in: .whitespaces)
                    if l.hasPrefix(fence) { i += 1; break }
                    code.append(lines[i])
                    i += 1
                }
                blocks.append(.init(
                    kind: .codeBlock(lang: lang.isEmpty ? nil : lang, code: code.joined(separator: "\n")),
                    anchorId: nil
                ))
                continue
            }

            // 2. 标题
            if trimmed.hasPrefix("#") {
                var level = 0
                for ch in trimmed { if ch == "#" { level += 1 } else { break } }
                if level >= 1, level <= 6 {
                    let titleStart = trimmed.index(trimmed.startIndex, offsetBy: level)
                    if titleStart < trimmed.endIndex, trimmed[titleStart] == " " {
                        let title = String(trimmed[trimmed.index(after: titleStart)...])
                            .trimmingCharacters(in: .whitespaces)
                        var slug = slugify(title)
                        if let n = slugCount[slug] {
                            slugCount[slug] = n + 1
                            slug = "\(slug)-\(n + 1)"
                        } else {
                            slugCount[slug] = 1
                        }
                        blocks.append(.init(
                            kind: .heading(level: level, text: title),
                            anchorId: slug
                        ))
                        i += 1
                        continue
                    }
                }
            }

            // 3. 分隔线
            if trimmed == "---" || trimmed == "***" || trimmed == "___" {
                blocks.append(.init(kind: .horizontalRule, anchorId: nil))
                i += 1
                continue
            }

            // 4. 引用块 (连续 > 行)
            if trimmed.hasPrefix("> ") || trimmed == ">" {
                var quote: [String] = []
                while i < lines.count {
                    let l = lines[i].trimmingCharacters(in: .whitespaces)
                    if l.hasPrefix("> ") {
                        quote.append(String(l.dropFirst(2)))
                    } else if l == ">" {
                        quote.append("")
                    } else { break }
                    i += 1
                }
                blocks.append(.init(kind: .blockquote(quote.joined(separator: "\n")), anchorId: nil))
                continue
            }

            // 5. 表格 (检测 |...| + 下一行 |---|)
            if trimmed.contains("|"), i + 1 < lines.count {
                let next = lines[i + 1].trimmingCharacters(in: .whitespaces)
                if next.contains("|"), next.replacingOccurrences(of: " ", with: "")
                    .allSatisfy({ "|-:".contains($0) }) {
                    let header = splitTableRow(trimmed)
                    var rows: [[String]] = []
                    i += 2
                    while i < lines.count {
                        let l = lines[i].trimmingCharacters(in: .whitespaces)
                        guard l.contains("|"), !l.isEmpty else { break }
                        rows.append(splitTableRow(l))
                        i += 1
                    }
                    blocks.append(.init(kind: .table(header: header, rows: rows), anchorId: nil))
                    continue
                }
            }

            // 6. 列表 (无序 - / * / +,有序 1. )
            if let _ = unorderedListMarker(trimmed) {
                var items: [String] = []
                while i < lines.count {
                    let l = lines[i].trimmingCharacters(in: .whitespaces)
                    if let marker = unorderedListMarker(l) {
                        items.append(String(l.dropFirst(marker.count)).trimmingCharacters(in: .whitespaces))
                        i += 1
                    } else { break }
                }
                blocks.append(.init(kind: .list(items: items, ordered: false), anchorId: nil))
                continue
            }
            if isOrderedListItem(trimmed) {
                var items: [String] = []
                while i < lines.count {
                    let l = lines[i].trimmingCharacters(in: .whitespaces)
                    if isOrderedListItem(l) {
                        if let dotIdx = l.firstIndex(of: ".") {
                            items.append(String(l[l.index(after: dotIdx)...]).trimmingCharacters(in: .whitespaces))
                        }
                        i += 1
                    } else { break }
                }
                blocks.append(.init(kind: .list(items: items, ordered: true), anchorId: nil))
                continue
            }

            // 7. 段落 (连续非空行)
            if trimmed.isEmpty {
                i += 1
                continue
            }
            var para: [String] = []
            while i < lines.count {
                let l = lines[i].trimmingCharacters(in: .whitespaces)
                if l.isEmpty { break }
                if l.hasPrefix("#") || l.hasPrefix("```") || l.hasPrefix("> ")
                    || l == "---" || l == "***"
                    || unorderedListMarker(l) != nil || isOrderedListItem(l) {
                    break
                }
                para.append(lines[i])
                i += 1
            }
            if !para.isEmpty {
                blocks.append(.init(kind: .paragraph(para.joined(separator: " ")), anchorId: nil))
            }
        }

        return blocks
    }

    // MARK: - Helpers

    private static func unorderedListMarker(_ s: String) -> String? {
        for marker in ["- ", "* ", "+ "] {
            if s.hasPrefix(marker) { return marker }
        }
        return nil
    }

    private static func isOrderedListItem(_ s: String) -> Bool {
        guard let dotIdx = s.firstIndex(of: ".") else { return false }
        let prefix = s[s.startIndex..<dotIdx]
        guard !prefix.isEmpty, prefix.allSatisfy(\.isNumber) else { return false }
        let after = s.index(after: dotIdx)
        return after < s.endIndex && s[after] == " "
    }

    private static func splitTableRow(_ s: String) -> [String] {
        var trimmed = s
        if trimmed.hasPrefix("|") { trimmed.removeFirst() }
        if trimmed.hasSuffix("|") { trimmed.removeLast() }
        return trimmed.components(separatedBy: "|")
            .map { $0.trimmingCharacters(in: .whitespaces) }
    }

    private static func slugify(_ s: String) -> String {
        var out = ""
        for ch in s.lowercased() {
            if ch.isLetter || ch.isNumber { out.append(ch) }
            else if ch.isWhitespace || ch == "-" || ch == "_" { out.append("-") }
        }
        while out.contains("--") {
            out = out.replacingOccurrences(of: "--", with: "-")
        }
        return out.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}
