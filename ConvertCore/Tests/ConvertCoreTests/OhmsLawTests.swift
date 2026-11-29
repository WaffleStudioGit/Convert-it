import XCTest
@testable import ConvertCore

final class OhmsLawTests: XCTestCase {
    func testSolveFromVI() throws {
        let r = try OhmsLaw.solve(volts: 12, amps: 0.02)
        XCTAssertEqual(r.ohms!, 600, accuracy: 1e-9)
        XCTAssertEqual(r.watts!, 0.24, accuracy: 1e-9)
    }

    func testSolveFromVR() throws {
        let r = try OhmsLaw.solve(volts: 5, ohms: 220)
        XCTAssertEqual(r.amps!, 5 / 220, accuracy: 1e-12)
        XCTAssertEqual(r.watts!, 5 * 5 / 220, accuracy: 1e-12)
    }

    func testSolveFromIR() throws {
        let r = try OhmsLaw.solve(amps: 0.01, ohms: 330)
        XCTAssertEqual(r.volts!, 3.3, accuracy: 1e-9)
    }

    func testSolveFromPowerAndCurrent() throws {
        let r = try OhmsLaw.solve(amps: 2, watts: 10)
        XCTAssertEqual(r.volts!, 5, accuracy: 1e-9)
        XCTAssertEqual(r.ohms!, 2.5, accuracy: 1e-9)
    }

    func testInsufficientInputs() {
        XCTAssertThrowsError(try OhmsLaw.solve(volts: 5)) { error in
            XCTAssertEqual(error as? OhmsLawError, .insufficientInputs)
        }
    }

    func testInconsistentInputs() {
        XCTAssertThrowsError(try OhmsLaw.solve(volts: 10, amps: 1, ohms: 5)) { error in
            XCTAssertEqual(error as? OhmsLawError, .inconsistentInputs)
        }
    }

    func testLEDSeriesResistor() throws {
        let led = try LEDHelper.seriesResistor(
            supplyVolts: 5,
            forwardVolts: 2,
            forwardCurrentAmps: 0.02
        )
        XCTAssertEqual(led.resistorOhms, 150, accuracy: 1e-9)
        XCTAssertEqual(led.powerWatts, 0.06, accuracy: 1e-9)
    }

    func testLEDInvalidDrop() {
        XCTAssertThrowsError(
            try LEDHelper.seriesResistor(supplyVolts: 2, forwardVolts: 3, forwardCurrentAmps: 0.02)
        )
    }
}
