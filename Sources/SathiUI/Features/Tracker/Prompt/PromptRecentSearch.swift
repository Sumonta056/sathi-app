import SathiCore
import SwiftUI

struct PromptRecentSearch: View {
    @ObservedObject var model: ActivityPromptModel
    let onSubmit: () -> Void
    @State private var editing = false
    @FocusState private var focused: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: UIMetrics.promptSearchRadius, style: .continuous)
        HStack(spacing: UIMetrics.promptSearchGap) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: UIMetrics.promptSearchIcon, weight: .semibold))
                .foregroundStyle(Night.faint)
            if editing { field } else { resting }
            if !model.recentQuery.isEmpty { clear }
        }
        .padding(.horizontal, UIMetrics.promptSearchPadding)
        .frame(height: UIMetrics.promptSearchHeight)
        .background(shape.fill(Night.promptBox))
        .overlay(shape.strokeBorder(editing ? Night.tracker : Night.promptBoxLine, lineWidth: UIMetrics.promptBorder))
        .contentShape(shape)
        .onTapGesture { editing = true }
        .accessibilityIdentifier("prompt.recentSearch")
    }

    private var font: Font { Typography.tracker(UIMetrics.promptTimeFont, .medium) }

    private var resting: some View {
        Text(verbatim: model.recentQuery.isEmpty ? Copywriter.activityPromptSearch : model.recentQuery)
            .font(font)
            .foregroundStyle(model.recentQuery.isEmpty ? Night.faint : Night.text)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(Copywriter.activityPromptSearch)
            .accessibilityValue(model.recentQuery)
    }

    private var field: some View {
        TextField(Copywriter.activityPromptSearch, text: $model.recentQuery)
            .textFieldStyle(.plain)
            .font(font)
            .foregroundStyle(Night.text)
            .modifier(QuickTextLimit(text: $model.recentQuery, limit: Limits.activityTextMax))
            .focused($focused)
            .onAppear { focused = true }
            .onSubmit(onSubmit)
            .onExitCommand {
                model.recentQuery = ""
                focused = false
            }
            .onChange(of: focused) { now in
                model.searchEditing = now
                if !now { editing = false }
            }
    }

    private var clear: some View {
        Button { model.recentQuery = "" } label: {
            Image(systemName: "xmark")
                .font(.system(size: UIMetrics.promptSearchClearIcon, weight: .bold))
                .foregroundStyle(Night.promptSecondary)
                .frame(width: UIMetrics.promptSearchClear, height: UIMetrics.promptSearchClear)
                .background(Circle().fill(Night.promptBoxLine))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Copywriter.activityPromptClearSearch)
        .accessibilityIdentifier("prompt.recentClear")
    }
}
