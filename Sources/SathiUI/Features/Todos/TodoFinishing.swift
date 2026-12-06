import SwiftUI

enum TodoFinishPhase {
    case checked
    case leaving
}

@MainActor
final class TodoFinishing: ObservableObject {
    @Published private(set) var phases: [String: TodoFinishPhase] = [:]
    private var written: Set<String> = []
    private var tasks: [String: Task<Void, Never>] = [:]
    private let wait: (TimeInterval) async -> Void
    private let animate: (Animation, () -> Void) -> Void
    private var write: (String) -> Void

    static let leaveAnimation = Animation.easeIn(duration: UIMetrics.todoFoldSeconds)

    init(
        wait: @escaping (TimeInterval) async -> Void = TodoFinishing.sleep,
        animate: @escaping (Animation, () -> Void) -> Void = { withAnimation($0, $1) },
        write: @escaping (String) -> Void
    ) {
        self.wait = wait
        self.animate = animate
        self.write = write
    }

    nonisolated static func sleep(_ delay: TimeInterval) async {
        try? await Task.sleep(for: .seconds(delay))
    }

    func bind(_ write: @escaping (String) -> Void) {
        self.write = write
    }

    func phase(_ id: String) -> TodoFinishPhase? {
        phases[id]
    }

    func tick(_ id: String) {
        switch phases[id] {
        case .checked:
            tasks[id]?.cancel()
            tasks[id] = nil
            phases[id] = nil
        case .leaving:
            return
        case nil:
            phases[id] = .checked
            tasks[id] = Task { [weak self, wait] in
                await wait(UIMetrics.todoHoldSeconds)
                guard !Task.isCancelled, let self else { return }
                leave(id)
                await wait(UIMetrics.todoFoldSeconds + UIMetrics.todoWriteGapSeconds)
                guard !Task.isCancelled else { return }
                commit(id)
            }
        }
    }

    func flush() {
        for id in Array(phases.keys) {
            flush(id)
        }
    }

    func flush(_ id: String) {
        guard phases[id] != nil, !written.contains(id) else { return }
        commit(id)
    }

    func settle(open: Set<String>) {
        for id in written where !open.contains(id) {
            phases[id] = nil
            written.remove(id)
        }
    }

    func fail(_ id: String) {
        guard written.remove(id) != nil else { return }
        animate(Self.leaveAnimation) { phases[id] = nil }
    }

    func resolve(_ id: String, failed: Bool, open: Set<String>) {
        guard failed || open.contains(id) else { return }
        fail(id)
    }

    private func commit(_ id: String) {
        tasks[id]?.cancel()
        tasks[id] = nil
        written.insert(id)
        leave(id)
        write(id)
    }

    private func leave(_ id: String) {
        guard phases[id] != .leaving else { return }
        animate(Self.leaveAnimation) { phases[id] = .leaving }
    }
}
