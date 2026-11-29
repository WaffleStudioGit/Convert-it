import XCTest
@testable import ConvertCore

final class ResistorTests: XCTestCase {
    func testFourBandDecode() throws {
        // Brown Black Red Gold → 10 * 100 = 1kΩ ±5%
        let value = try ResistorCalculator.fromBands([.brown, .black, .red, .gold])
        XCTAssertEqual(value.ohms, 1_000, accuracy: 1e-9)
        XCTAssertEqual(value.tolerancePercent, 5)
        XCTAssertEqual(value.bandCount, 4)
    }

    func testFiveBandDecode() throws {
        // Brown Black Black Brown Brown → 100 * 10 = 1kΩ ±1%
        let value = try ResistorCalculator.fromBands([.brown, .black, .black, .brown, .brown])
        XCTAssertEqual(value.ohms, 1_000, accuracy: 1e-9)
        XCTAssertEqual(value.tolerancePercent, 1)
        XCTAssertEqual(value.bandCount, 5)
    }

    func testThreeBandDecode() throws {
        let value = try ResistorCalculator.fromBands([.yellow, .violet, .orange])
        XCTAssertEqual(value.ohms, 47_000, accuracy: 1e-9)
        XCTAssertEqual(value.tolerancePercent, 20)
    }

    func testGoldMultiplier() throws {
        // Brown Black Gold → 10 * 0.1 = 1Ω
        let value = try ResistorCalculator.fromBands([.brown, .black, .gold])
        XCTAssertEqual(value.ohms, 1, accuracy: 1e-9)
    }

    func testEncodeFourBand() throws {
        let enc = try ResistorCalculator.toBands(ohms: 4_700, tolerancePercent: 5)
        XCTAssertEqual(enc.bands.count, 4)
        let decoded = try ResistorCalculator.fromBands(enc.bands)
        XCTAssertEqual(decoded.ohms, 4_700, accuracy: 1e-6)
        XCTAssertEqual(decoded.tolerancePercent, 5)
    }

    func testEncodeFiveBand() throws {
        let enc = try ResistorCalculator.toBands(ohms: 12_300, tolerancePercent: 1, preferFiveBand: true)
        XCTAssertEqual(enc.bands.count, 5)
        let decoded = try ResistorCalculator.fromBands(enc.bands)
        XCTAssertEqual(decoded.ohms, 12_300, accuracy: 1.0)
    }

    func testSeriesParallel() {
        XCTAssertEqual(ResistorCalculator.series([100, 220, 330]), 650, accuracy: 1e-9)
        let p = ResistorCalculator.parallel([100, 100])
        XCTAssertEqual(p!, 50, accuracy: 1e-9)
        XCTAssertNil(ResistorCalculator.parallel([100, 0]))
        XCTAssertNil(ResistorCalculator.parallel([]))
    }

    func testFormatOhms() {
        XCTAssertTrue(ResistorCalculator.formatOhms(1_500).contains("kΩ"))
        XCTAssertTrue(ResistorCalculator.formatOhms(2_200_000).contains("MΩ"))
    }

    func testParseColor() {
        XCTAssertEqual(BandColor.parse("Gray"), .grey)
        XCTAssertEqual(BandColor.parse("purple"), .violet)
        XCTAssertEqual(BandColor.parse("gold"), .gold)
    }

    func testInvalidBandCount() {
        XCTAssertThrowsError(try ResistorCalculator.fromBands([.brown, .black])) { error in
            XCTAssertEqual(error as? ResistorError, .invalidBandCount(2))
        }
    }

    func testInvalidDigitBand() {
        XCTAssertThrowsError(try ResistorCalculator.fromBands([.gold, .black, .red, .gold]))
    }
}
