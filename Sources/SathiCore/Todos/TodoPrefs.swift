import Foundation

package struct TodoPrefs: Codable, Equatable, Sendable {
    package var isOn: Bool = false
    package var hiddenListIDs: Set<String> = []
    package var askWhenDue: Bool = true
    package var newListAccountID: String?
    package var order: [String: [String]] = [:]
    package var allView: TodoAllView = .board
    package var sideHidden: Bool = false
    package var listOrder: [String] = []
    package var boardColumns: TodoBoardColumnChoice = .auto
    package var boardLayouts: [String: [[String]]] = [:]
    package var tags: [String: [String]] = [:]
    package var tagColors: [String: String] = [:]

    package init(
        isOn: Bool = false,
        hiddenListIDs: Set<String> = [],
        askWhenDue: Bool = true,
        newListAccountID: String? = nil
    ) {
        self.isOn = isOn
        self.hiddenListIDs = hiddenListIDs
        self.askWhenDue = askWhenDue
        self.newListAccountID = newListAccountID
    }

    private enum CodingKeys: String, CodingKey {
        case isOn, hiddenListIDs, askWhenDue, newListAccountID, order, allView, sideHidden, listOrder, boardColumns, boardLayouts, tags, tagColors
    }

    package init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = TodoPrefs()
        isOn = c.lenient(.isOn, or: d.isOn)
        hiddenListIDs = c.lenientSet(.hiddenListIDs, or: d.hiddenListIDs)
        askWhenDue = c.lenient(.askWhenDue, or: d.askWhenDue)
        newListAccountID = try? c.decodeIfPresent(String.self, forKey: .newListAccountID)
        order = c.lenient(.order, or: d.order)
        allView = (try? c.known(.allView, or: d.allView)) ?? d.allView
        sideHidden = c.lenient(.sideHidden, or: d.sideHidden)
        listOrder = c.lenient(.listOrder, or: d.listOrder)
        boardColumns = (try? c.known(.boardColumns, or: d.boardColumns)) ?? d.boardColumns
        boardLayouts = c.lenient(.boardLayouts, or: d.boardLayouts)
        tags = c.lenientMap(.tags, or: d.tags)
        tagColors = c.lenientMap(.tagColors, or: d.tagColors)
    }
}
