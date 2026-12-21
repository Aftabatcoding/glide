import Foundation

/// Abstraction over time so the scroll engine can be driven deterministically in tests.
public protocol Clock: AnyObject {
    var now: TimeInterval { get }
}

/// Monotonic wall clock. `systemUptime` never jumps backwards and is unaffected by NTP.
public final class SystemClock: Clock {
    public init() {}
    public var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
}

/// Test clock. Advance it explicitly to replay a trace.
public final class ManualClock: Clock {
    public private(set) var time: TimeInterval

    public init(_ start: TimeInterval = 0) {
        self.time = start
    }

    public var now: TimeInterval { time }

    public func advance(_ dt: TimeInterval) {
        time += dt
    }
}
