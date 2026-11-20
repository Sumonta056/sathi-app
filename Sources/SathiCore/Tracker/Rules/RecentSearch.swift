import Foundation

package enum RecentSearch {
    package static func matches(_ query: String, text: String, category: String?) -> Bool {
        guard !isBlank(query) else { return true }
        let needle = query.trimmingCharacters(in: blanks)
        return [text, category ?? ""].contains { $0.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
    }

    package static func isBlank(_ query: String) -> Bool {
        query.trimmingCharacters(in: blanks).isEmpty
    }

    private static let blanks = CharacterSet.whitespaces.union(.newlines)

    package static func filter(_ query: String, in pool: [RecentActivity]) -> [RecentActivity] {
        pool.filter { matches(query, text: $0.text, category: $0.category) }
    }
}
