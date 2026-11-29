import XCTest
@testable import ConvertCore

final class FractionTests: XCTestCase {
    func testSimplifies() {
        XCTAssertEqual(Fraction(2, 4), Fraction(1, 2))
        XCTAssertEqual(Fraction(-2, 4), Fraction(-1, 2))
        XCTAssertEqual(Fraction(2, -4), Fraction(-1, 2))
    }

    func testArithmetic() {
        XCTAssertEqual(Fraction(1, 2) + Fraction(1, 3), Fraction(5, 6))
        XCTAssertEqual(Fraction(3, 4) - Fraction(1, 2), Fraction(1, 4))
        XCTAssertEqual(Fraction(2, 3) * Fraction(3, 4), Fraction(1, 2))
        XCTAssertEqual(Fraction(1, 2) / Fraction(1, 4), Fraction(2))
    }

    func testParseMixed() throws {
        XCTAssertEqual(try Fraction.parse("1 1/2"), Fraction(3, 2))
        XCTAssertEqual(try Fraction.parse("-2 1/4"), Fraction(-9, 4))
        XCTAssertEqual(try Fraction.parse("3/4"), Fraction(3, 4))
        XCTAssertEqual(try Fraction.parse("5"), Fraction(5))
    }

    func testMixedDescription() {
        XCTAssertEqual(Fraction(7, 3).mixedDescription, "2 1/3")
        XCTAssertEqual(Fraction(-7, 3).mixedDescription, "-2 1/3")
        XCTAssertEqual(Fraction(1, 2).mixedDescription, "1/2")
    }
}
