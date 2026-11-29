import Foundation

/// Exact rational number stored in lowest terms.
public struct Fraction: Hashable, Sendable, Codable, CustomStringConvertible {
    public let numerator: Int64
    public let denominator: Int64

    public init(_ numerator: Int64, _ denominator: Int64 = 1) {
        precondition(denominator != 0, "Denominator cannot be zero")
        var n = numerator
        var d = denominator
        if d < 0 {
            n = -n
            d = -d
        }
        let g = Self.gcd(abs(n), d)
        self.numerator = n / g
        self.denominator = d / g
    }

    public static func fromMixed(whole: Int64, numerator: Int64, denominator: Int64) -> Fraction {
        precondition(denominator != 0, "Denominator cannot be zero")
        let negative = whole < 0 || (whole == 0 && numerator < 0)
        let w = abs(whole)
        let n = abs(numerator)
        let d = abs(denominator)
        var improper = w * d + n
        if negative { improper = -improper }
        return Fraction(improper, d)
    }

    /// Parses `"3/4"`, `"1 1/2"`, `"-2"`, or `"-2 3/4"`.
    public static func parse(_ text: String) throws -> Fraction {
        let s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { throw FractionError.empty }

        if let space = s.firstIndex(of: " ") {
            let wholeStr = String(s[..<space])
            let rest = s[s.index(after: space)...].trimmingCharacters(in: .whitespaces)
            guard let slash = rest.firstIndex(of: "/"),
                  let whole = Int64(wholeStr),
                  let n = Int64(rest[..<slash]),
                  let d = Int64(rest[rest.index(after: slash)...]),
                  d != 0 else {
                throw FractionError.invalid(s)
            }
            return fromMixed(whole: whole, numerator: n, denominator: d)
        }

        if let slash = s.firstIndex(of: "/") {
            guard let n = Int64(s[..<slash]),
                  let d = Int64(s[s.index(after: slash)...]),
                  d != 0 else {
                throw FractionError.invalid(s)
            }
            return Fraction(n, d)
        }

        guard let n = Int64(s) else { throw FractionError.invalid(s) }
        return Fraction(n)
    }

    public var isInteger: Bool { denominator == 1 }

    public var doubleValue: Double {
        Double(numerator) / Double(denominator)
    }

    /// Whole part plus non-negative proper fraction remainder.
    /// Negative values use a negative whole with a positive remainder (e.g. `-7/3` → `-2` + `1/3`).
    public var mixed: (whole: Int64, fraction: Fraction) {
        let whole = numerator / denominator
        var rem = numerator % denominator
        if numerator < 0 && rem != 0 {
            rem = abs(rem)
            return (whole, Fraction(rem, denominator))
        }
        return (whole, Fraction(abs(rem), denominator))
    }

    public var description: String {
        denominator == 1 ? "\(numerator)" : "\(numerator)/\(denominator)"
    }

    public var mixedDescription: String {
        if denominator == 1 { return "\(numerator)" }
        let (whole, frac) = mixed
        if whole == 0 {
            return numerator < 0 ? "-\(frac.description)" : frac.description
        }
        if frac.numerator == 0 { return "\(whole)" }
        return "\(whole) \(frac.description)"
    }

    public func simplified() -> Fraction { self }

    public static func + (lhs: Fraction, rhs: Fraction) -> Fraction {
        Fraction(
            lhs.numerator * rhs.denominator + rhs.numerator * lhs.denominator,
            lhs.denominator * rhs.denominator
        )
    }

    public static func - (lhs: Fraction, rhs: Fraction) -> Fraction {
        lhs + (-rhs)
    }

    public static func * (lhs: Fraction, rhs: Fraction) -> Fraction {
        Fraction(lhs.numerator * rhs.numerator, lhs.denominator * rhs.denominator)
    }

    public static func / (lhs: Fraction, rhs: Fraction) -> Fraction {
        precondition(rhs.numerator != 0, "Division by zero")
        return Fraction(lhs.numerator * rhs.denominator, lhs.denominator * rhs.numerator)
    }

    public static prefix func - (value: Fraction) -> Fraction {
        Fraction(-value.numerator, value.denominator)
    }

    public static func < (lhs: Fraction, rhs: Fraction) -> Bool {
        // Compare via integer cross-multiply using overflow-checked arithmetic where possible.
        let left = Decimal(lhs.numerator) * Decimal(rhs.denominator)
        let right = Decimal(rhs.numerator) * Decimal(lhs.denominator)
        return left < right
    }

    private static func gcd(_ a: Int64, _ b: Int64) -> Int64 {
        var x = a
        var y = b
        while y != 0 {
            let t = x % y
            x = y
            y = t
        }
        return x == 0 ? 1 : x
    }
}

public enum FractionError: Error, Equatable, Sendable, LocalizedError {
    case empty
    case invalid(String)

    public var errorDescription: String? {
        switch self {
        case .empty: return "Empty fraction"
        case .invalid(let s): return "Invalid fraction: \(s)"
        }
    }
}
