import Foundation

package struct TodoDoneMemory {
    private var entries: [String: (before: Todo, at: Date)] = [:]

    package init() {}

    package mutating func remember(_ before: Todo, at: Date) {
        entries[before.id] = (before, at)
    }

    package mutating func forget(_ id: String) {
        entries[id] = nil
    }

    package func apply(_ items: [Todo], now: Date) -> [Todo] {
        items.map { item in
            guard let e = entries[item.id], now < Self.expiry(e.at), item == e.before else { return item }
            var done = item
            done.isDone = true
            done.doneAt = e.at
            return done
        }
    }

    package var nextExpiry: Date? {
        entries.values.map { Self.expiry($0.at) }.min()
    }

    @discardableResult
    package mutating func prune(now: Date) -> Bool {
        let old = entries.count
        entries = entries.filter { now < Self.expiry($0.value.at) }
        return entries.count != old
    }

    private static func expiry(_ at: Date) -> Date {
        at.addingTimeInterval(Timing.todoStaleDoneSeconds)
    }
}
