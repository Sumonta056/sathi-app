import SathiCore
import SwiftUI

struct TodoTagSwatches: View {
    let selection: String
    let id: String
    let pick: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.todoTagSwatchGap) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: UIMetrics.todoTagSwatchGap) {
                    ForEach(row, id: \.self) { swatch($0) }
                }
            }
        }
    }

    private var rows: [[Int]] {
        let all = Array(Limits.todoListColors.indices)
        return stride(from: 0, to: all.count, by: UIMetrics.todoSwatchColumns).map {
            Array(all[$0 ..< min($0 + UIMetrics.todoSwatchColumns, all.count)])
        }
    }

    private func swatch(_ i: Int) -> some View {
        let hex = Limits.todoListColors[i]
        let on = hex.caseInsensitiveCompare(selection) == .orderedSame
        return Button { pick(hex) } label: {
            Circle()
                .fill(Night.todoList(hex))
                .overlay { if on { Circle().strokeBorder(Night.text, lineWidth: UIMetrics.todoTagSwatchRing) } }
                .frame(width: UIMetrics.todoTagSwatch, height: UIMetrics.todoTagSwatch)
                .contentShape(Circle())
                .accessibilityIdentifier("\(id).\(i)")
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: hex))
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
