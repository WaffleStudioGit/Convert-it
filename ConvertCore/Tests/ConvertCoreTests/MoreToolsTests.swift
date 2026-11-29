import XCTest
@testable import ConvertCore

final class MoreToolsTests: XCTestCase {
    func testVoltageDivider() {
        let r = VoltageDivider.output(vin: 10, r1: 1_000, r2: 1_000)!
        XCTAssertEqual(r.vout, 5, accuracy: 1e-9)
    }

    func testCapacitorCode() throws {
        let c = try CapacitorMath.decodeCode("104")
        XCTAssertEqual(c.farads, 100e-9, accuracy: 1e-15)
        let xc = CapacitorMath.reactance(farads: 100e-9, frequencyHz: 1_000)!
        XCTAssertEqual(xc, 1 / (2 * .pi * 1_000 * 100e-9), accuracy: 1e-6)
    }

    func testAWG() {
        let a = WireAWG.info(gauge: 24)!
        XCTAssertGreaterThan(a.diameterMm, 0.4)
        XCTAssertLessThan(a.diameterMm, 0.6)
    }

    func testDecibel() {
        XCTAssertEqual(Decibel.voltageGainDb(ratio: 10)!, 20, accuracy: 1e-9)
        XCTAssertEqual(Decibel.voltageRatio(fromDb: 6), pow(10, 0.3), accuracy: 1e-9)
    }

    func testNumberBase() {
        XCTAssertEqual(NumberBaseConverter.parse("FF", base: .hex), 255)
        XCTAssertEqual(NumberBaseConverter.format(255, base: .binary), "11111111")
    }

    func testTipTax() {
        let r = TipTax.calculate(subtotal: 100, taxPercent: 10, tipPercent: 20, tipOnTax: false)
        XCTAssertEqual(r.tax, 10, accuracy: 1e-9)
        XCTAssertEqual(r.tip, 20, accuracy: 1e-9)
        XCTAssertEqual(r.total, 130, accuracy: 1e-9)
    }
}
