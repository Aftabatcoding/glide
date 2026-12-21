import Foundation

/// A high-resolution frame timer.
///
/// M0 uses a main-queue `DispatchSourceTimer` at 120 Hz. It is deliberately simple
/// and shares the main thread with the event tap. Replacing this with a
/// `CVDisplayLink` (or the per-display `CADisplayLink` on macOS 14+) is an M1 task;
/// do not change it without re-running the latency benchmark.
final class FrameClock {

    private var timer: DispatchSourceTimer?
    private let interval: TimeInterval
    private let onTick: () -> Void

    init(interval: TimeInterval = 1.0 / 120.0, onTick: @escaping () -> Void) {
        self.interval = interval
        self.onTick = onTick
    }

    func start() {
        guard timer == nil else { return }

        let source = DispatchSource.makeTimerSource(queue: .main)
        source.schedule(
            deadline: .now(),
            repeating: interval,
            leeway: .nanoseconds(500_000)
        )
        source.setEventHandler { [weak self] in
            self?.onTick()
        }
        source.resume()
        timer = source
    }

    func stop() {
        timer?.cancel()
        timer = nil
    }
}
