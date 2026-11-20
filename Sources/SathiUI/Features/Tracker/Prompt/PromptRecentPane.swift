import SathiCore
import SwiftUI

struct PromptRecentPane: View {
    @ObservedObject var model: ActivityPromptModel
    let state: TrackerPromptState

    var body: some View {
        let rows = items
        VStack(alignment: .leading, spacing: UIMetrics.promptPaneGap) {
            head
            if model.recentSearching { count(rows.count) }
            ScrollView(.vertical) {
                LazyVStack(alignment: .leading, spacing: UIMetrics.promptPaneGap) {
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, item in
                        PromptRecentCard(item: item, index: index, filled: model.draft.text == item.text) { pick(item) }
                    }
                    if model.recentSearching, rows.isEmpty { noMatch }
                }
            }
            .scrollIndicators(.never)
            .accessibilityIdentifier("prompt.recentList")
        }
        .padding(UIMetrics.promptPanePadding)
        .frame(width: UIMetrics.promptPaneWidth, alignment: .topLeading)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Night.promptPane)
    }

    private var items: [PromptRecentItem] {
        let event = state.runningEvent
            .flatMap { RecentSearch.matches(model.recentQuery, text: $0.title, category: nil) ? $0 : nil }
            .map { PromptRecentItem(event: $0, calendar: state.calendar) }
        let recents = model.recentSearching ? model.recentMatches : Array(state.recents.prefix(Limits.recentMax))
        return (event.map { [$0] } ?? []) + recents.map { PromptRecentItem(recent: $0, categories: state.categories) }
    }

    private func pick(_ item: PromptRecentItem) {
        switch item.source {
        case let .recent(recent): model.fill(recent)
        case let .event(event): model.fill(event)
        }
    }

    private var head: some View {
        HStack(spacing: UIMetrics.promptTagGap) {
            Text(verbatim: Copywriter.activityPromptRecentLabel)
                .font(Typography.tracker(UIMetrics.promptTagFont, .bold))
                .tracking(UIMetrics.promptTagTracking)
                .foregroundStyle(Night.label)
            PromptRecentSearch(model: model) { if let first = items.first { pick(first) } }
        }
        .padding(UIMetrics.promptPaneHeadPadding)
    }

    private func count(_ n: Int) -> some View {
        Text(verbatim: Copywriter.activityPromptMatches(n))
            .font(Typography.tracker(UIMetrics.promptTagFont, .medium))
            .foregroundStyle(Night.faint)
            .padding(.horizontal, UIMetrics.promptPaneHeadPadding.leading)
            .accessibilityIdentifier("prompt.recentCount")
    }

    private var noMatch: some View {
        VStack(spacing: UIMetrics.promptNoMatchGap) {
            Text(verbatim: Copywriter.activityPromptNoMatch)
                .font(Typography.tracker(UIMetrics.promptNoMatchFont, .semibold))
                .foregroundStyle(Night.text)
            Text(verbatim: Copywriter.activityPromptNoMatchDetail)
                .font(Typography.tracker(UIMetrics.promptCardDetailFont, .medium))
                .foregroundStyle(Night.faint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, UIMetrics.promptNoMatchPadding)
        .accessibilityIdentifier("prompt.recentNoMatch")
    }
}
