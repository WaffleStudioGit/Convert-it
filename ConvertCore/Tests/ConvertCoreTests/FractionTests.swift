import XCTest
@testable import ConvertCore

final class FractionTests: XCTestCase {
    func testSimplifiesOnInit() {
        XCTAssertEqual(Fraction(2, 4), Fraction(1, 2))
        XCTAssertEqual(Fraction(-6, 9), Fraction(-2, 3))
        XCTAssertEqual(Fraction(3, -9), Fraction(-1, 3))
    }

    func testArithmetic() {
        XCTAssertEqual(Fraction(1, 2) + Fraction(1, 3), Fraction(5, 6))
        XCTAssertEqual(Fraction(3, 4) - Fraction(1, 2), Fraction(1, 4))
        XCTAssertEqual(Fraction(2, 3) * Fraction(3, 4), Fraction(1, 2))
        XCTAssertEqual(Fraction(1, 2) / Fraction(1, 4), Fraction(2))
        XCTAssertEqual(-Fraction(1, 2), Fraction(-1, 2))
    }

    func testMixedNumbers() {
        let mixed = Fraction.fromMixed(whole: 1, numerator: 1, denominator: 2)
        XCTAssertEqual(mixed, Fraction(3, 2))
        XCTAssertEqual(mixed.mixedDescription, "1 1/2")

        let neg = Fraction.fromMixed(whole: -2, numerator: 1, denominator: 3)
        XCTAssertEqual(neg, Fraction(-7, 3))
        XCTAssertEqual(neg.mixed.whole, -2)
        XCTAssertEqual(neg.mixed.fraction, Fraction(1, 3))
        XCTAssertEqual(neg.mixedDescription, "-2 1/3")
    }

    func testParse() throws {
        XCTAssertEqual(try Fraction.parse("3/4"), Fraction(3, 4))
        XCTAssertEqual(try Fraction.parse("1 1/2"), Fraction(3, 2))
        XCTAssertEqual(try Fraction.parse("-2"), Fraction(-2))
        XCTAssertEqual(try Fraction.parse("-2 3/4"), Fraction(-11, 4))
        XCTAssertEqual(try Fraction.parse("  5/10 "), Fraction(1, 2))
    }

    func testParseErrors() {
        XCTAssertThrowsError(try Fraction.parse("")) { error in
            XCTAssertEqual(error as? FractionError, .empty)
        }
        XCTAssertThrowsError(try Fraction.parse("abc"))
        XCTAssertThrowsError(try Fraction.parse("1/0"))
    }

    func testComparison() {
        XCTAssertTrue(Fraction(1, 3) < Fraction(1, 2))
        XCTAssertFalse(Fraction(3, 4) < Fraction(1, 2))
    }

    func testDoubleValue() {
        XCTAssertEqual(Fraction(1, 2).doubleValue, 0.5, accuracy: 1e-12)
        XCTAssertTrue(Fraction(4).isInteger)
        XCTAssertFalse(Fraction(1, 3).isInteger)
    }
}
