import XCTest
@testable import GlideCore

final class ScrollEngineTests: XCTestCase {

    private let frame = 1.0 / 120.0

    private func makeEngine(
        feel: Feel = Feel(speed: 1, acceleration: 0, inertia: 0.5, response: 0.6)
    ) -> (ScrollEngine, ManualClock) {
        let clock = ManualClock()
        let engine = ScrollEngine(feel: feel, clock: clock, frameInterval: frame)
        return (engine, clock)
    }

    /// Drive the frame clock until the engine goes idle, collecting frames.
    private func drain(
        _ engine: ScrollEngine,
        _ clock: ManualClock,
        maxFrames: Int = 1200
    ) -> [ScrollFrame] {
        var frames: [ScrollFrame] = []
        for _ in 0..<maxFrames {
            clock.advance(frame)
            if let f = engine.tick() {
                frames.append(f)
            }
            if engine.isIdle && !frames.isEmpty {
                break
            }
        }
        return frames
    }

    func testStartsIdle() {
        let (engine, _) = makeEngine()
        XCTAssertTrue(engine.isIdle)
        XCTAssertNil(engine.tick())
    }

    func testSingleTickProducesBeganThenChangedThenEnded() {
        let (engine, clock) = makeEngine()
        XCTAssertTrue(engine.ingest(ScrollSample(axis1: 120, timestamp: 0)))

        let frames = drain(engine, clock)
        XCTAssertGreaterThan(frames.count, 2)
        XCTAssertEqual(frames.first?.phase, .began)
        XCTAssertEqual(frames.last?.phase, .ended)
        XCTAssertTrue(frames.dropFirst().dropLast().allSatisfy { $0.phase == .changed })
    }

    func testTotalDistanceMatchesInput() {
        let (engine, clock) = makeEngine()
        XCTAssertTrue(engine.ingest(ScrollSample(axis1: 500, timestamp: 0)))

        let frames = drain(engine, clock)
        let total = frames.reduce(Int32(0)) { $0 + $1.axis1 }
        XCTAssertEqual(Double(total), 500, accuracy: 3)
    }

    func testNoSubPixelDriftAcrossManySmallTicks() {
        let (engine, clock) = makeEngine()
        var expected = 0.0
        var emitted: [ScrollFrame] = []
        for _ in 0..<200 {
            clock.advance(0.004)
            engine.ingest(ScrollSample(axis1: 0.7, timestamp: clock.now))
            expected += 0.7
            emitted.append(contentsOf: drain(engine, clock, maxFrames: 20))
        }
        emitted.append(contentsOf: drain(engine, clock))
        let total = emitted.reduce(Int32(0)) { $0 + $1.axis1 }
        XCTAssertEqual(Double(total), expected, accuracy: 4)
    }

    func testReversalStopsImmediately() {
        let (engine, clock) = makeEngine()
        engine.ingest(ScrollSample(axis1: 300, timestamp: 0))
        // Let it build velocity.
        for _ in 0..<6 {
            clock.advance(frame)
            _ = engine.tick()
        }
        // Reverse: the engine must not keep gliding in the old direction.
        engine.ingest(ScrollSample(axis1: -300, timestamp: clock.now))
        XCTAssertTrue(engine.ingest(ScrollSample(axis1: -10, timestamp: clock.now)))
    }

    func testContinuousInputPassesThroughByDefault() {
        let (engine, _) = makeEngine()
        let swallowed = engine.ingest(
            ScrollSample(axis1: 10, timestamp: 0, isContinuous: true)
        )
        XCTAssertFalse(swallowed)
    }

    func testContinuousInputTransformedWhenEnabled() {
        let (engine, _) = makeEngine()
        engine.transformContinuousInput = true
        let swallowed = engine.ingest(
            ScrollSample(axis1: 10, timestamp: 0, isContinuous: true)
        )
        XCTAssertTrue(swallowed)
    }

    func testZeroDeltaIsNotSwallowed() {
        let (engine, _) = makeEngine()
        XCTAssertFalse(engine.ingest(ScrollSample(axis1: 0, timestamp: 0)))
    }

    func testSingleFrameDeltaCannotExceedRemainingDistance() {
        let (engine, clock) = makeEngine()
        engine.ingest(ScrollSample(axis1: 100, timestamp: 0))
        clock.advance(frame)
        let emitted = engine.tick()
        XCTAssertNotNil(emitted)
        XCTAssertLessThanOrEqual(abs(Double(emitted?.axis1 ?? 0)), 100)
        XCTAssertGreaterThan(emitted?.axis1 ?? 0, 0)
    }

    func testTinyTickSettlesWithoutEmittingOrStayingActive() {
        let (engine, clock) = makeEngine()
        engine.ingest(ScrollSample(axis1: 0.2, timestamp: 0))
        for _ in 0..<600 {
            clock.advance(frame)
            _ = engine.tick()
        }
        XCTAssertTrue(engine.isIdle)
    }

    func testNaturalDirectionInvertsSign() {
        let natural = Feel(speed: 1, acceleration: 0, inertia: 0.5, response: 0.6, direction: .natural)
        let (engine, clock) = makeEngine(feel: natural)
        engine.ingest(ScrollSample(axis1: 100, timestamp: 0))
        let frames = drain(engine, clock)
        let total = frames.reduce(Int32(0)) { $0 + $1.axis1 }
        XCTAssertEqual(Double(total), -100, accuracy: 3)
    }

    func testResetReturnsToIdle() {
        let (engine, clock) = makeEngine()
        engine.ingest(ScrollSample(axis1: 100, timestamp: 0))
        clock.advance(frame)
        _ = engine.tick()
        engine.reset()
        XCTAssertTrue(engine.isIdle)
        XCTAssertNil(engine.tick())
    }
}
