import XCTest
@testable import ConvertCore

final class UnitConversionTests: XCTestCase {
    func testLengthMetersToFeet() throws {
        let ft = try UnitConverter.convert(1, from: "m", to: "ft", category: .length)
        XCTAssertEqual(ft, 1 / 0.3048, accuracy: 1e-9)
    }

    func testMassKgToPounds() throws {
        let lb = try UnitConverter.convert(1, from: "kg", to: "lb", category: .mass)
        XCTAssertEqual(lb, 1 / 0.45359237, accuracy: 1e-9)
    }

    func testTemperatureRoundTrip() throws {
        let f = try UnitConverter.convert(100, from: "C", to: "F", category: .temperature)
        XCTAssertEqual(f, 212, accuracy: 1e-9)
        let c = try UnitConverter.convert(f, from: "F", to: "C", category: .temperature)
        XCTAssertEqual(c, 100, accuracy: 1e-9)
        let k = try UnitConverter.convert(0, from: "C", to: "K", category: .temperature)
        XCTAssertEqual(k, 273.15, accuracy: 1e-9)
    }

    func testVolumeLitersToGallons() throws {
        let gal = try UnitConverter.convert(3.785411784, from: "L", to: "gal", category: .volume)
        XCTAssertEqual(gal, 1, accuracy: 1e-9)
    }

    func testAreaHectaresToAcres() throws {
        let ac = try UnitConverter.convert(1, from: "ha", to: "ac", category: .area)
        XCTAssertEqual(ac, 10_000 / 4_046.8564224, accuracy: 1e-9)
    }

    func testTimeHoursToSeconds() throws {
        let s = try UnitConverter.convert(2, from: "h", to: "s", category: .time)
        XCTAssertEqual(s, 7_200, accuracy: 1e-9)
    }

    func testSpeedMphToMetersPerSecond() throws {
        let ms = try UnitConverter.convert(60, from: "mph", to: "m_s", category: .speed)
        XCTAssertEqual(ms, 60 * 0.44704, accuracy: 1e-9)
    }

    func testDataMiBToBytes() throws {
        let bytes = try UnitConverter.convert(1, from: "MiB", to: "B", category: .data)
        XCTAssertEqual(bytes, 1_048_576, accuracy: 1e-6)
    }

    func testAngleRadiansToDegrees() throws {
        let deg = try UnitConverter.convert(.pi, from: "rad", to: "deg", category: .angle)
        XCTAssertEqual(deg, 180, accuracy: 1e-9)
    }

    func testEnergyKWhToJoules() throws {
        let j = try UnitConverter.convert(1, from: "kWh", to: "J", category: .energy)
        XCTAssertEqual(j, 3_600_000, accuracy: 1e-6)
    }

    func testPressureAtmToPa() throws {
        let pa = try UnitConverter.convert(1, from: "atm", to: "Pa", category: .pressure)
        XCTAssertEqual(pa, 101_325, accuracy: 1e-6)
    }

    func testUnknownUnitThrows() {
        XCTAssertThrowsError(
            try UnitConverter.convert(1, from: "nope", to: "m", category: .length)
        ) { error in
            XCTAssertEqual(error as? UnitConversionError, .unknownUnit("nope"))
        }
    }

    func testFindUnitByName() {
        let u = UnitConverter.findUnit(in: .length, idOrName: "Feet")
        XCTAssertEqual(u?.id, "ft")
    }

    func testAllCategoriesHaveUnits() {
        for cat in UnitCategory.allCases {
            XCTAssertFalse(UnitConverter.units(for: cat).isEmpty, cat.rawValue)
        }
    }
}
