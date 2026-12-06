import SathiCore
import SwiftUI

struct PromptRunningCard: View {
    let card: PromptCard
    let screen: ActivityPromptScreen
    let state: TrackerPromptState
    let commands: PromptCommands

    private var color: Color { Night.reason(screen.reason) }
    private var showsReturn: Bool { commands.entersKeep && !commands.model.searchEditing }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: UIMetrics.promptNowCardRadius, style: .continuous)
        VStack(spacing: 0) {
            HStack(spacing: UIMetrics.promptNowCardGap) {
                tagChip
                VStack(alignment: .leading, spacing: UIMetrics.promptNowCardTitleGap) {
                    Text(verbatim: card.text)
                        .font(Typography.tracker(UIMetrics.promptNowCardTitleFont, .heavy))
                        .foregroundStyle(Night.text)
                        .lineLimit(1)
                    detailLine
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let keep = screen.keep, commands.model.goingAway(on: screen) == nil { keepButton(keep) }
            }
            .padding(UIMetrics.promptNowCardPadding)
            if let progress = card.progress { bar(progress) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(color.opacity(UIMetrics.promptNowCardFill)))
        .clipShape(shape)
        .overlay(shape.strokeBorder(color.opacity(UIMetrics.promptNowCardBorderOpacity), lineWidth: UIMetrics.promptNowCardBorder))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("prompt.card")
    }

    private var tagChip: some View {
        Text(verbatim: card.tag)
            .font(Typography.tracker(UIMetrics.promptNowCardChipFont, .black))
            .tracking(UIMetrics.promptNowCardChipTracking)
            .foregroundStyle(color)
            .lineLimit(1)
            .padding(UIMetrics.promptNowCardChipPadding)
            .background(RoundedRectangle(cornerRadius: UIMetrics.promptNowCardChipRadius).fill(color.opacity(UIMetrics.promptNowCardChipFill)))
            .fixedSize()
    }

    private var detailLine: some View {
        HStack(spacing: UIMetrics.promptNowCardDetailGap) {
            if let category = card.category {
                if let hex = state.categories.first(where: { $0.name == category })?.colorHex {
                    Circle().fill(Color(hex: hex)).frame(width: UIMetrics.promptNowCardDot, height: UIMetrics.promptNowCardDot)
                }
                Text(verbatim: category).foregroundStyle(Night.chipText)
            }
            if card.category != nil, !card.detail.isEmpty { Text(verbatim: Copywriter.activityPromptDot) }
            if !card.detail.isEmpty { Text(verbatim: card.detail).layoutPriority(1) }
        }
        .lineLimit(1)
        .font(Typography.tracker(UIMetrics.promptNowCardDetailFont, .semibold))
        .foregroundStyle(Night.promptSecondary)
    }

    private func bar(_ progress: Double) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(color.opacity(UIMetrics.promptRunTrack))
                Rectangle().fill(color).frame(width: geo.size.width * progress)
            }
        }
        .frame(height: UIMetrics.promptNowCardBar)
        .accessibilityHidden(true)
    }

    private func keepButton(_ keep: PromptKeep) -> some View {
        let shape = RoundedRectangle(cornerRadius: UIMetrics.promptNowCardButtonRadius, style: .continuous)
        return Button(action: commands.keep) {
            HStack(spacing: UIMetrics.promptBackKeyGap) {
                Text(verbatim: keep.label).lineLimit(1)
                if showsReturn { returnBadge }
            }
            .font(Typography.tracker(UIMetrics.promptNowCardButtonFont, .heavy))
            .foregroundStyle(Night.onAccent)
            .padding(.horizontal, UIMetrics.promptNowCardButtonPadding)
            .frame(height: UIMetrics.promptNowCardButtonHeight)
            .background(shape.fill(color))
            .contentShape(shape)
            .accessibilityIdentifier("prompt.keep")
        }
        .buttonStyle(TrackerPressStyle())
        .accessibilityLabel(keep.spokenLabel)
        .fixedSize()
        .modifier(commands.keepKey)
    }
}

private extension PromptRunningCard {
    var returnBadge: some View {
        Text(verbatim: Copywriter.activityPromptReturnKey)
            .font(Typography.tracker(UIMetrics.promptBackKeyFont, .heavy))
            .padding(UIMetrics.promptBackKeyPadding)
            .background(RoundedRectangle(cornerRadius: UIMetrics.promptBackKeyRadius).fill(Night.onAccent.opacity(UIMetrics.promptBackKeyFill)))
    }
}

struct PromptOrSwitch: View {
    var body: some View {
        HStack(spacing: UIMetrics.promptOrGap) {
            Night.promptCardLine.frame(height: UIMetrics.promptBorder)
            Text(verbatim: Copywriter.activityPromptOrSwitch)
                .font(Typography.tracker(UIMetrics.promptNoteFont, .semibold))
                .foregroundStyle(Night.promptSecondary)
                .fixedSize()
            Night.promptCardLine.frame(height: UIMetrics.promptBorder)
        }
    }
}
