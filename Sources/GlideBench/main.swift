import Foundation
import GlideCore

// GlideBench â€” deterministic benchmark harness for GlideCore.
// Run with: swift run -c release GlideBench

let frameInterval = 1.0 / 120.0

func nsNow() -> UInt64 {
    DispatchTime.now().uptimeNanoseconds
}

func fmt(_ value: Double, _ decimals: Int = 2) -> String {
    String(format: "%.\(decimals)f", value)
}

// MARK: - 1. Ingest throughput

func benchmarkIngest() {
    let iterations = 1_000_000
    let clock = ManualClock()
    let engine = ScrollEngine(feel: .default, clock: clock, frameInterval: frameInterval)

    let start = nsNow()
    for i in 0..<iterations {
        clock.advance(0.0001)
        _ = engine.ingest(ScrollSample(axis1: (i % 2 == 0) ? 12 : -4, timestamp: clock.now))
    }
    let elapsed = Double(nsNow() - start) / 1e9
    let nsPerOp = elapsed / Double(iterations) * 1e9

    print("INGEST THROUGHPUT")
    print("  events: \(iterations)  elapsed: \(fmt(elapsed, 3))s  rate: \(fmt(Double(iterations) / elapsed / 1e6)) M events/s  (\(fmt(nsPerOp, 0)) ns/op)")
    print("")
}

// MARK: - 2. Realistic wheel stream

struct StreamResult {
    var frames = 0
    var zeroDeltaFrames = 0
    var emitted = 0.0
    var input = 0.0
    var deviceFps = 0.0
}

/// Simulates `tickRate` wheel ticks per second for `duration` seconds, each carrying
/// `delta` points, against a 120 Hz frame clock. Records what a real mouse triggers.
func simulateStream(feel: Feel, tickRate: Double, delta: Double, duration: Double) -> StreamResult {
    let clock = ManualClock()
    let engine = ScrollEngine(feel: feel, clock: clock, frameInterval: frameInterval)

    var result = StreamResult()
    var nextInput = 0.0
    let inputInterval = 1.0 / tickRate

    while clock.now < duration {
        clock.advance(frameInterval)

        if clock.now >= nextInput {
            if engine.ingest(ScrollSample(axis1: delta, timestamp: clock.now)) {
                result.input += delta
            }
            nextInput += inputInterval
        }

        if let frame = engine.tick() {
            result.frames += 1
            if frame.axis1 == 0 {
                result.zeroDeltaFrames += 1
            } else {
                result.emitted += Double(frame.axis1)
            }
        }
    }

    result.deviceFps = Double(result.frames) / duration
    return result
}

func benchmarkStreams() {
    let presets: [(String, Feel)] = [
        ("default", .default),
        ("snappy", Feel(speed: 1.0, acceleration: 0.4, inertia: 0.25, response: 0.9)),
        ("floaty", Feel(speed: 1.0, acceleration: 0.6, inertia: 0.85, response: 0.35)),
    ]

    print("STREAM SIMULATION  (2.0 s, 60 wheel ticks/s, 120 pt per tick, 120 Hz frames)")
    print("  preset     frames   zero-delta   emitted/input     gain%   (acceleration gain over raw input)")
    for (name, feel) in presets {
        let r = simulateStream(feel: feel, tickRate: 60, delta: 120, duration: 2.0)
        let gain = r.input > 0 ? (r.emitted - r.input) / r.input * 100 : 0
        print("  \(name.padding(toLength: 10, withPad: " ", startingAt: 0)) \(r.frames)       \(r.zeroDeltaFrames)           \(fmt(r.emitted, 1))/\(fmt(r.input, 1))       \(fmt(gain, 2))%")
    }
    print("")

    print("HIGH-RATE INPUT  (default feel)")
    for (label, rate, delta) in [("60 Hz device", 60.0, 120.0), ("1000 Hz gaming wheel", 1000.0, 7.2)] {
        let r = simulateStream(feel: .default, tickRate: rate, delta: delta, duration: 2.0)
        let gain = r.input > 0 ? (r.emitted - r.input) / r.input * 100 : 0
        print("  \(label): frames \(r.frames)  emitted/input \(fmt(r.emitted, 1))/\(fmt(r.input, 1))  gain \(fmt(gain, 2))%  device fps \(fmt(r.deviceFps, 1))")
    }
    print("")
}

// MARK: - 3. Latency to 95% of a single tick

func measureLatency(feel: Feel, delta: Double) -> (timeTo95: Double, totalTime: Double, frames: Int) {
    let clock = ManualClock()
    let engine = ScrollEngine(feel: feel, clock: clock, frameInterval: frameInterval)
    engine.ingest(ScrollSample(axis1: delta, timestamp: 0))

    var emitted = 0.0
    var time95 = 0.0
    var total = 0.0
    var frames = 0
    var hit95 = false
    var lastNonZero = 0.0

    for _ in 0..<2000 {
        clock.advance(frameInterval)
        guard let frame = engine.tick() else {
            if engine.isIdle { break }
            continue
        }
        frames += 1
        if frame.axis1 != 0 {
            emitted += Double(frame.axis1)
            lastNonZero = clock.now
        }
        if !hit95 && emitted >= 0.95 * delta {
            hit95 = true
            time95 = clock.now
        }
        if frame.phase == .ended {
            break
        }
    }
    total = lastNonZero
    return (time95, total, frames)
}

func benchmarkLatency() {
    print("SINGLE GESTURE RESPONSE  (one 120 pt tick, 120 Hz frames)")
    print("  preset     time-to-95%   last motion   frames")
    let presets: [(String, Feel)] = [
        ("default", .default),
        ("snappy", Feel(speed: 1.0, acceleration: 0.4, inertia: 0.25, response: 0.9)),
        ("floaty", Feel(speed: 1.0, acceleration: 0.6, inertia: 0.85, response: 0.35)),
    ]
    for (name, feel) in presets {
        let r = measureLatency(feel: feel, delta: 120)
        print("  \(name.padding(toLength: 10, withPad: " ", startingAt: 0)) \(fmt(r.timeTo95 * 1000, 1)) ms      \(fmt(r.totalTime * 1000, 1)) ms     \(r.frames)")
    }
    print("")
}

// MARK: - 4. Sub-pixel fidelity

func benchmarkSubPixel() {
    let clock = ManualClock()
    let engine = ScrollEngine(feel: .default, clock: clock, frameInterval: frameInterval)
    var expected = 0.0
    var emitted = 0.0

    for _ in 0..<200 {
        clock.advance(0.004)
        engine.ingest(ScrollSample(axis1: 0.7, timestamp: clock.now))
        expected += 0.7
        for _ in 0..<40 {
            clock.advance(frameInterval)
            if let f = engine.tick() {
                emitted += Double(f.axis1)
            }
        }
    }
    print("SUB-PIXEL FIDELITY  (200 gestures Ã— 0.7 pt)")
    print("  expected: \(fmt(expected, 1))  emitted: \(fmt(emitted, 1))  delta: \(fmt(emitted - expected, 2))")
    print("")
}

// MARK: - Run

print("GlideBench â€” GlideCore deterministic benchmarks")
print("================================================")
benchmarkIngest()
benchmarkStreams()
benchmarkLatency()
benchmarkSubPixel()
