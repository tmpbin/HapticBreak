import XCTest
@testable import HapticBreak

/// The stepping rules behind `NumberStepper` (the settings rows' replacement for the system `Stepper`):
/// one `step` per press, clamped to the range, and a half disabled exactly when it can't move.
final class NumberStepperTests: HBTestCase {

    func testStepsByTheStepSizeInBothDirections() {
        XCTAssertEqual(NumberStepper.stepped(20, direction: 1, step: 5, in: 10...120), 25)
        XCTAssertEqual(NumberStepper.stepped(20, direction: -1, step: 5, in: 10...120), 15)
        XCTAssertEqual(NumberStepper.stepped(6, direction: 1, step: 1, in: 1...10), 7)
    }

    func testClampsAtBothEnds() {
        XCTAssertEqual(NumberStepper.stepped(118, direction: 1, step: 5, in: 10...120), 120,
                       "a step that would overshoot lands on the end, not past it")
        XCTAssertEqual(NumberStepper.stepped(12, direction: -1, step: 5, in: 10...120), 10)
        XCTAssertEqual(NumberStepper.stepped(120, direction: 1, step: 5, in: 10...120), 120)
        XCTAssertEqual(NumberStepper.stepped(10, direction: -1, step: 5, in: 10...120), 10)
    }

    func testOffGridValueKeepsItsOffsetUntilClamped() {
        // A hand-edited / older preference needn't sit on the step grid; stepping moves it by the step
        // (like the system stepper) rather than snapping, and only the range ends clamp.
        XCTAssertEqual(NumberStepper.stepped(23, direction: 1, step: 5, in: 10...120), 28)
        XCTAssertEqual(NumberStepper.stepped(23, direction: -1, step: 5, in: 10...120), 18)
    }

    func testValueBeyondTheRangeIsPulledBackIn() {
        XCTAssertEqual(NumberStepper.stepped(500, direction: -1, step: 5, in: 10...120), 120,
                       "stepping down from a stale out-of-range value lands on the nearest end")
        XCTAssertEqual(NumberStepper.stepped(-4, direction: 1, step: 1, in: 0...30), 0)
    }

    func testCanStepDisablesTheHalfThatCannotMove() {
        let range = 0...60
        XCTAssertTrue(NumberStepper.canStep(30, direction: 1, in: range))
        XCTAssertTrue(NumberStepper.canStep(30, direction: -1, in: range))
        XCTAssertFalse(NumberStepper.canStep(60, direction: 1, in: range), "+ is dead at the upper end")
        XCTAssertTrue(NumberStepper.canStep(60, direction: -1, in: range))
        XCTAssertFalse(NumberStepper.canStep(0, direction: -1, in: range), "− is dead at the lower end")
        XCTAssertTrue(NumberStepper.canStep(0, direction: 1, in: range))
        // Stale value beyond the end: it can only come back, never go further out.
        XCTAssertFalse(NumberStepper.canStep(75, direction: 1, in: range))
        XCTAssertTrue(NumberStepper.canStep(75, direction: -1, in: range))
    }

    func testEverySettingsRangeIsWalkableEndToEnd() {
        // The six ranges the settings rows actually use: from the low end, repeated "+" must reach the
        // high end exactly (clamped) and then report it can't go further — no range is a dead end.
        let rows: [(ClosedRange<Int>, Int)] = [
            (0...30, 1), (10...120, 5), (1...10, 1), (1...30, 1), (15...600, 15), (0...60, 1),
        ]
        for (range, step) in rows {
            var value = range.lowerBound
            var presses = 0
            while NumberStepper.canStep(value, direction: 1, in: range) {
                value = NumberStepper.stepped(value, direction: 1, step: step, in: range)
                presses += 1
                XCTAssertLessThan(presses, 1000, "stepping must terminate for \(range)")
            }
            XCTAssertEqual(value, range.upperBound, "\(range) step \(step) ends on its upper bound")
        }
    }
}
