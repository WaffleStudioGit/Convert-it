import XCTest
@testable import ConvertCore

final class UnitsTests: XCTestCase {
    func testLengthMetersToFeet() throws {
        let ft = try UnitConverter.convert(1, from: "m", to: "ft", category: .length)
        XCTAssertEqual(ft, 1 / 0.3048, accuracy: 1e-9)
    }

    func testTemperature() throws {
        XCTAssertEqual(try UnitConverter.convertTemperature(0, from: "C", to: "F"), 32, accuracy: 1e-9)
        XCTAssertEqual(try UnitConverter.convertTemperature(212, from: "F", to: "C"), 100, accuracy: 1e-9)
        XCTAssertEqual(try UnitConverter.convertTemperature(0, from: "C", to: "K"), 273.15, accuracy: 1e-9)
    }

    func testData() throws {
        let kib = try UnitConverter.convert(1024, from: "B", to: "KiB", category: .data)
        XCTAssertEqual(kib, 1, accuracy: 1e-12)
    }
}
