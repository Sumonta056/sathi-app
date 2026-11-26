import Foundation

extension Copywriter {
    package static let todoTagsLabel = "Tags"
    package static let todoNewTag = "+ New tag"
    package static let todoTagPlaceholder = "Tag name"
    package static let todoTagHint = "↵ Add · Esc Close"
    package static let todoTagColorAction = "Change color"

    package static func todoTagMore(_ n: Int) -> String { "+\(n)" }

    package static func todoTagColorTitle(_ name: String) -> String { "Color of \u{201C}\(name)\u{201D}" }
}
