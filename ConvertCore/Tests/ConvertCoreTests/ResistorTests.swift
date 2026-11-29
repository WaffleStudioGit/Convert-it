import XCTest
@testable import ConvertCore

final class ResistorTests: XCTestCase {
    func testFourBandDecode() throws {
        // Brown Black Red Gold = 1 0 ×100 ±5% = 1kΩ
        let value = try ResistorCalculator.fromBands([.brown, .black, .red, .gold])
        XCTAssertEqual(value.ohms, 1000, accuracy: 1e-9)
        XCTAssertEqual(value.tolerancePercent, 5)
    }

    func testFiveBandDecode() throws {
        // Brown Black Black Brown Brown = 100 ×10 ±1% = 1kΩ
        let value = try ResistorCalculator.fromBands([.brown, .black, .black, .brown, .brown])
        XCTAssertEqual(value.ohms, 1000, accuracy: 1e-9)
        XCTAssertEqual(value.tolerancePercent, 1)
    }

    func testSeriesParallel() {
        XCTAssertEqual(ResistorCalculator.series([100, 200, 300]), 600)
        XCTAssertEqual(ResistorCalculator.parallel([100, 100]), 50, accuracy: 1e-9)
    }

    func testRoundTripFourBand() throws {
        let encoded = try ResistorCalculator.toBands(ohms: 4700, tolerancePercent: 5)
        XCTAssertEqual(encoded.value.ohms, 4700, accuracy: 1)
    }
}
