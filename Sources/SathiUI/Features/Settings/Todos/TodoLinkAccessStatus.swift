import SathiCore
import SwiftUI

struct TodoLinkAccessStatus: View {
    @EnvironmentObject var e: Engine

    var body: some View {
        let engine = e
        if engine.todoLinksReadable {
            HStack(spacing: UIMetrics.blockStatusSpacing) {
                Image(systemName: "checkmark")
                    .font(.system(size: UIMetrics.blockStatusIcon, weight: .heavy))
                Text(verbatim: Copywriter.todosSettingsLinksShown)
            }
            .font(Typography.chip)
            .foregroundStyle(Night.sprout)
            .accessibilityIdentifier("settings.todos.links.shown")
        } else {
            HStack(spacing: UIMetrics.sectionSpacing) {
                Text(verbatim: Copywriter.todosSettingsLinksNeedAccess)
                    .font(Typography.chip)
                    .foregroundStyle(Night.muted)
                Button { engine.openFullDiskSettings() } label: { Text(verbatim: Copywriter.todoOpenSettings) }
                    .buttonStyle(GhostButton(accent: Night.todo, height: UIMetrics.blockActionHeight))
                    .accessibilityIdentifier("settings.todos.links.open")
            }
        }
    }
}
