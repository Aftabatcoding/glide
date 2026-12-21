import XCTest
@testable import GlideCore

private final class MockSink: TriggerSink {
    var fired: [ActionID] = []
    var beginDragCount = 0
    var endDragCount = 0
    var lastContext: TriggerContext?

    func fire(_ action: ActionID, context: TriggerContext) {
        fired.append(action)
        lastContext = context
    }

    func beginDrag() { beginDragCount += 1 }
    func endDrag() { endDragCount += 1 }
}

final class TriggerFSMTests: XCTestCase {

    private let context = TriggerContext(bundleID: "com.example.app")

    private func makeFSM(_ bindings: [Binding], sink: MockSink, clock: ManualClock) -> TriggerFSM {
        TriggerFSM(bindings: bindings, sink: sink, clock: clock)
    }

    func testNoBindingsPassesThrough() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM([], sink: sink, clock: clock)
        let swallowed = fsm.handle(
            ButtonEvent(button: .middle, isDown: true, timestamp: 0),
            context: context
        )
        XCTAssertFalse(swallowed)
        XCTAssertTrue(sink.fired.isEmpty)
    }

    func testClickFiresAction() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM(
            [Binding(button: .middle, trigger: .click, action: .keystroke("cmd+t"))],
            sink: sink,
            clock: clock
        )

        XCTAssertTrue(fsm.handle(ButtonEvent(button: .middle, isDown: true, timestamp: 0), context: context))
        XCTAssertTrue(fsm.handle(ButtonEvent(button: .middle, isDown: false, timestamp: 0.08), context: context))

        XCTAssertEqual(sink.fired, [.keystroke("cmd+t")])
    }

    func testLongPressWinsOverClick() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM([
            Binding(button: .middle, trigger: .click, action: .keystroke("a")),
            Binding(button: .middle, trigger: .longPress, action: .keystroke("b")),
        ], sink: sink, clock: clock)

        fsm.handle(ButtonEvent(button: .middle, isDown: true, timestamp: 0), context: context)
        fsm.handle(ButtonEvent(button: .middle, isDown: false, timestamp: 0.9), context: context)

        XCTAssertEqual(sink.fired, [.keystroke("b")])
    }

    func testDoubleClickFiresOnSecondClick() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM([
            Binding(button: .middle, trigger: .click, action: .keystroke("a")),
            Binding(button: .middle, trigger: .doubleClick, action: .keystroke("b")),
        ], sink: sink, clock: clock)

        fsm.handle(ButtonEvent(button: .middle, isDown: true, timestamp: 0), context: context)
        fsm.handle(ButtonEvent(button: .middle, isDown: false, timestamp: 0.05), context: context)
        fsm.handle(ButtonEvent(button: .middle, isDown: true, timestamp: 0.10), context: context)
        fsm.handle(ButtonEvent(button: .middle, isDown: false, timestamp: 0.15), context: context)

        XCTAssertEqual(sink.fired, [.keystroke("a"), .keystroke("b")])
    }

    func testDragStartsAndEnds() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM(
            [Binding(button: .middle, trigger: .clickDrag, action: .none)],
            sink: sink,
            clock: clock
        )

        fsm.handle(
            ButtonEvent(button: .middle, isDown: true, location: Point(x: 0, y: 0), timestamp: 0),
            context: context
        )
        clock.advance(0.5)
        fsm.handleMove(to: Point(x: 0, y: 40), context: context)
        XCTAssertEqual(sink.beginDragCount, 1)

        clock.advance(0.2)
        fsm.handle(
            ButtonEvent(button: .middle, isDown: false, location: Point(x: 0, y: 40), timestamp: clock.now),
            context: context
        )
        XCTAssertEqual(sink.endDragCount, 1)
        XCTAssertTrue(sink.fired.isEmpty)
    }

    func testHoldMoveFiresOnceAndSuppressesClick() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM([
            Binding(button: .middle, trigger: .click, action: .keystroke("click")),
            Binding(button: .middle, trigger: .holdMoveDown, action: .systemAction("missionControl")),
        ], sink: sink, clock: clock)

        fsm.handle(
            ButtonEvent(button: .middle, isDown: true, location: Point(x: 0, y: 0), timestamp: 0),
            context: context
        )
        fsm.handleMove(to: Point(x: 0, y: 60), context: context)
        fsm.handleMove(to: Point(x: 0, y: 120), context: context)
        fsm.handle(
            ButtonEvent(button: .middle, isDown: false, location: Point(x: 0, y: 120), timestamp: 0.3),
            context: context
        )

        XCTAssertEqual(sink.fired, [.systemAction("missionControl")])
    }

    func testCancelAllEndsDrag() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM(
            [Binding(button: .middle, trigger: .clickDrag, action: .none)],
            sink: sink,
            clock: clock
        )

        fsm.handle(
            ButtonEvent(button: .middle, isDown: true, location: Point(x: 0, y: 0), timestamp: 0),
            context: context
        )
        clock.advance(0.5)
        fsm.handleMove(to: Point(x: 0, y: 40), context: context)
        fsm.cancelAll()

        XCTAssertEqual(sink.endDragCount, 1)
        XCTAssertTrue(fsm.heldButtons.isEmpty)
    }

    func testContextCarriesBundleID() {
        let sink = MockSink()
        let clock = ManualClock()
        let fsm = makeFSM(
            [Binding(button: .back, trigger: .click, action: .keystroke("cmd+[") )],
            sink: sink,
            clock: clock
        )

        fsm.handle(ButtonEvent(button: .back, isDown: true, timestamp: 0), context: context)
        fsm.handle(ButtonEvent(button: .back, isDown: false, timestamp: 0.05), context: context)

        XCTAssertEqual(sink.lastContext?.bundleID, "com.example.app")
    }
}
