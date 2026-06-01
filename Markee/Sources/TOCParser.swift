//
//  TOCParser.swift
//  Markee
//
//  从 Markdown 文本提取标题大纲。简单可靠,正则即可。
//  跳过代码围栏 ``` ``` 内的 # 行。
//

import Foundation

struct TOCItem: Identifiable, Hashable {
    let id: String          // anchor id (slug)
    let title: String       // 标题文本
    let level: Int          // 1...6
    let lineIndex: Int      // 在源码中的行号 (0-based)
}

enum TOCParser {

    /// 解析文本为 TOC 列表
    static func parse(_ text: String) -> [TOCItem] {
        var items: [TOCItem] = []
        var inFence = false
        var slugCount: [String: Int] = [:]

        let lines = text.components(separatedBy: "\n")
        for (idx, raw) in lines.enumerated() {
            let line = raw.trimmingCharacters(in: .whitespaces)

            // 处理代码围栏
            if line.hasPrefix("```") || line.hasPrefix("~~~") {
                inFence.toggle()
                continue
            }
            if inFence { continue }

            // ATX 标题: # ~ ######
            guard line.hasPrefix("#") else { continue }
            var level = 0
            for ch in line {
                if ch == "#" { level += 1 } else { break }
            }
            guard level >= 1, level <= 6 else { continue }
            let titleStart = line.index(line.startIndex, offsetBy: level)
            guard titleStart < line.endIndex,
                  line[titleStart] == " " else { continue }
            let title = String(line[line.index(after: titleStart)...])
                .trimmingCharacters(in: .whitespaces)
            guard !title.isEmpty else { continue }

            // 生成 slug
            var slug = slugify(title)
            if let n = slugCount[slug] {
                slugCount[slug] = n + 1
                slug = "\(slug)-\(n + 1)"
            } else {
                slugCount[slug] = 1
            }

            items.append(TOCItem(id: slug, title: title, level: level, lineIndex: idx))
        }

        return items
    }

    /// 简单 slug:小写、空格转 -、去标点
    private static func slugify(_ s: String) -> String {
        let lowered = s.lowercased()
        var out = ""
        for ch in lowered {
            if ch.isLetter || ch.isNumber {
                out.append(ch)
            } else if ch.isWhitespace || ch == "-" || ch == "_" {
                out.append("-")
            }
            // 其他符号丢弃
        }
        // 折叠连续 -
        while out.contains("--") {
            out = out.replacingOccurrences(of: "--", with: "-")
        }
        return out.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}
