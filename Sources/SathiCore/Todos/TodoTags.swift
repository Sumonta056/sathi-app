import Foundation

package enum TodoTags {
    package static func clean(_ raw: String) -> String? {
        var text = raw.trimmingCharacters(in: CharacterSet.whitespaces.union(.newlines))
        while text.hasPrefix("#") {
            text.removeFirst()
        }
        let words = text.split(whereSeparator: { $0.isWhitespace })
        let cut = String(words.joined(separator: "-").prefix(Limits.todoTagNameMax))
        let joined = cut.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return joined.isEmpty ? nil : joined
    }

    package static func key(_ name: String) -> String { name.lowercased() }

    package static func adding(_ name: String, to tags: [String]) -> [String] {
        guard let clean = clean(name), !tags.contains(where: { key($0) == key(clean) }) else { return tags }
        return tags + [clean]
    }

    package static func cleaned(_ tags: [String]) -> [String] {
        tags.reduce(into: []) { out, tag in out = adding(tag, to: out) }
    }

    package static func all(in map: [String: [String]]) -> [String] {
        let names = map.keys.sorted().flatMap { map[$0] ?? [] }
        return cleaned(names).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    package static func split(_ tags: [String], max: Int) -> (shown: [String], more: Int) {
        let count = Swift.max(0, max)
        return (Array(tags.prefix(count)), Swift.max(0, tags.count - count))
    }

    package static func isPalette(_ hex: String) -> Bool {
        Limits.todoListColors.contains { $0.caseInsensitiveCompare(hex) == .orderedSame }
    }

    package static func color(of name: String, in colors: [String: String]) -> String {
        if let hex = colors[key(name)], isPalette(hex) { return hex }
        return Limits.todoListColors.last ?? ""
    }
}
