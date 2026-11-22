import Foundation

extension Engine {
    func fillStopped(_ s: inout TrackerPromptState) {
        guard let r = trackerRuntime.endedByAway, let away = trackerRuntime.lastAway else { return }
        s.stoppedStart = trackerRuntime.endedMergedInto?.start ?? r.start
        s.stoppedEnd = away.cause.endsAtOnce
            ? away.start
            : AskTime.awayEnd(start: r.start, confirmedUntil: r.confirmedUntil, awayStart: away.start)
    }
}
