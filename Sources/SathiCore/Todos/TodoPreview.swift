import Foundation

package struct TodoPreview: Equatable, Sendable {
    package let note: String?
    package let link: URL?
    package let linkLabel: String?

    package static func of(_ todo: Todo) -> TodoPreview {
        let parts = scanned(todo.notes)
        let text = parts.compactMap { part -> String? in
            if case let .text(s) = part { return s }
            return nil
        }
        let note = text.joined(separator: " ").split(whereSeparator: \.isWhitespace).joined(separator: " ")
        let link = todo.isDone ? nil : chip(todo, notes: parts)
        return TodoPreview(note: note.isEmpty ? nil : note, link: link, linkLabel: link.map(host))
    }

    private static func scanned(_ notes: String) -> [TodoTitlePart] {
        let head = notes.prefix(Limits.todoNoteScanMax)
        var parts = TodoTitlePart.parts(of: String(head))
        guard head.endIndex < notes.endIndex, !notes[head.endIndex].isWhitespace else { return parts }
        if case .link = parts.last { parts.removeLast() }
        return parts
    }

    private static func chip(_ todo: Todo, notes: [TodoTitlePart]) -> URL? {
        let found = webLink(todo.url) ?? links(notes).lazy.compactMap(webLink).first
        guard let found, !links(TodoTitlePart.parts(of: todo.title)).contains(found) else { return nil }
        return found
    }

    package static func webLink(_ url: URL?) -> URL? {
        guard let url, TodoTitlePart.isWeb(url), !(url.host ?? "").isEmpty else { return nil }
        return url
    }

    private static func links(_ parts: [TodoTitlePart]) -> [URL] {
        parts.compactMap { part in
            if case let .link(_, url) = part { return url }
            return nil
        }
    }

    package static func host(_ url: URL) -> String {
        let host = url.host ?? ""
        return host.lowercased().hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}
