import XCTest
@testable import GlideCore

final class SpringTests: XCTestCase {

    func testConvergesToTarget() {
        var spring = Spring(stiffness: 200, damping: 2 * 200.0.squareRoot(), target: 100)
        for _ in 0..<2000 {
            spring.step(dt: 1.0 / 240.0)
        }
        XCTAssertTrue(spring.isSettled)
        XCTAssertEqual(spring.position, 100, accuracy: 0.5)
        XCTAssertEqual(spring.velocity, 0, accuracy: 1.0)
    }

    func testCriticallyDampedDoesNotOvershoot() {
        var spring = Spring(stiffness: 200, damping: 2 * 200.0.squareRoot(), target: 100)
        var maximum = 0.0
        for _ in 0..<2000 {
            spring.step(dt: 1.0 / 240.0)
            maximum = max(maximum, spring.position)
        }
        XCTAssertLessThanOrEqual(maximum, 100.5)
    }

    func testClampsLargeTimeStep() {
        let base = Spring(stiffness: 200, damping: 2 * 200.0.squareRoot(), target: 100)
        var clamped = base
        var huge = base
        clamped.step(dt: 0.05)
        huge.step(dt: 10.0)
        XCTAssertEqual(clamped.position, huge.position, accuracy: 0.0001)
        XCTAssertLessThan(abs(huge.position), 100)
    }

    func testHaltStopsDead() {
        var spring = Spring(stiffness: 200, damping: 2 * 200.0.squareRoot(), target: 100)
        spring.velocity = 500
        spring.halt()
        XCTAssertEqual(spring.velocity, 0)
        XCTAssertEqual(spring.target, spring.position)
    }

    func testZeroTimeStepIsNoOp() {
        var spring = Spring(stiffness: 200, damping: 20, target: 100)
        let before = spring.position
        spring.step(dt: 0)
        XCTAssertEqual(spring.position, before)
    }
}
