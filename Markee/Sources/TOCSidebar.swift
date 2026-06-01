//
//  TOCSidebar.swift
//  Markee — 左侧大纲
//

import SwiftUI

struct TOCSidebar: View {
    let items: [TOCItem]
    @Binding var selection: String?

    var body: some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView(
                    "暂无大纲",
                    systemImage: "list.bullet.indent",
                    description: Text("文档没有标题。\n用 # / ## / ### 创建标题。")
                )
            } else {
                List(items, selection: $selection) { item in
                    HStack(spacing: 0) {
                        // 缩进:每级 12pt
                        ForEach(0..<(item.level - 1), id: \.self) { _ in
                            Color.clear.frame(width: 12)
                        }
                        Text(item.title)
                            .font(fontForLevel(item.level))
                            .foregroundStyle(item.level == 1 ? .primary : .secondary)
                            .lineLimit(2)
                            .truncationMode(.tail)
                    }
                    .tag(item.id)
                    .padding(.vertical, 1)
                }
                .listStyle(.sidebar)
            }
        }
        .navigationTitle("大纲")
    }

    private func fontForLevel(_ level: Int) -> Font {
        switch level {
        case 1:  return .system(size: 13, weight: .semibold)
        case 2:  return .system(size: 12, weight: .medium)
        default: return .system(size: 12, weight: .regular)
        }
    }
}
