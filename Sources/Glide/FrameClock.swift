import CoreVideo
import Foundation
import os

/// Display-synchronised frame clock.
///
/// Primary path: `CVDisplayLink`, which fires exactly once per display refresh —
/// 60 Hz on an external monitor, 120 Hz on a ProMotion MacBook. When idle the
/// callback returns immediately and never hops to the main queue, so a parked
/// Glide costs no main-thread time.
///
/// Fallback: a main-queue `DispatchSourceTimer` (used if no display link can be
/// created, e.g. headless CI runners).
final class FrameClock {

    private let interval: TimeInterval
    private let onTick: () -> Void

    private var link: CVDisplayLink?
    private var timer: DispatchSourceTimer?

    /// Written on the main thread, read on the display-link thread.
    private let isActive = OSAllocatedUnfairLock(initialState: false)

    init(interval: TimeInterval = 1.0 / 120.0, onTick: @escaping () -> Void) {
        self.interval = interval
        self.onTick = onTick
    }

    deinit {
        stop()
    }

    /// Called when the engine becomes busy; when it goes idle the clock's
    /// callback becomes a cheap flag read instead of a main-queue hop.
    func setActive(_ value: Bool) {
        isActive.withLock { $0 = value }
    }

    fileprivate func activeValue() -> Bool {
        isActive.withLock { $0 }
    }

    func start() {
        guard link == nil, timer == nil else { return }

        var created: CVDisplayLink?
        let status = CVDisplayLinkCreateWithActiveCGDisplays(&created)

        guard status == kCVReturnSuccess, let created = created else {
            startTimerFallback()
            return
        }

        let userInfo = Unmanaged.passUnretained(self).toOpaque()
        CVDisplayLinkSetOutputCallback(created, { _, _, _, _, _, userInfo in
            guard let userInfo else { return kCVReturnSuccess }
            let clock = Unmanaged<FrameClock>.fromOpaque(userInfo).takeUnretainedValue()
            guard clock.activeValue() else { return kCVReturnSuccess }
            // Never touch the engine off the main thread: hop once.
            DispatchQueue.main.async {
                clock.onTick()
            }
            return kCVReturnSuccess
        }, userInfo)

        CVDisplayLinkStart(created)
        link = created
    }

    func stop() {
        if let link = link {
            CVDisplayLinkStop(link)
        }
        link = nil
        timer?.cancel()
        timer = nil
    }

    private func startTimerFallback() {
        let source = DispatchSource.makeTimerSource(queue: .main)
        source.schedule(deadline: .now(), repeating: interval, leeway: .nanoseconds(500_000))
        source.setEventHandler { [weak self] in
            guard let self, self.activeValue() else { return }
            self.onTick()
        }
        source.resume()
        timer = source
    }
}
