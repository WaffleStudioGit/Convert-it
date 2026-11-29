import Foundation

// MARK: - Voltage divider

public struct VoltageDividerResult: Hashable, Sendable {
    public var vout: Double
    public var ratio: Double

    public init(vout: Double, ratio: Double) {
        self.vout = vout
        self.ratio = ratio
    }
}

public enum VoltageDivider {
    /// Classic divider: Vout = Vin × R2 / (R1 + R2) (R1 from Vin to mid, R2 to ground).
    public static func output(vin: Double, r1: Double, r2: Double) -> VoltageDividerResult? {
        let sum = r1 + r2
        guard sum != 0 else { return nil }
        let ratio = r2 / sum
        return VoltageDividerResult(vout: vin * ratio, ratio: ratio)
    }
}

// MARK: - Capacitor

public struct CapacitorDecode: Hashable, Sendable {
    public var farads: Double
    public var code: String

    public init(farads: Double, code: String) {
        self.farads = farads
        self.code = code
    }
}

public enum CapacitorMath {
    /// Decode EIA ceramic codes like `104` → 100 nF, `472` → 4.7 nF. Optional letter tolerance ignored.
    public static func decodeCode(_ raw: String) throws -> CapacitorDecode {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let digits = String(s.prefix(while: { $0.isNumber || $0 == "R" }))
        guard !digits.isEmpty else { throw CapacitorError.invalidCode }

        let picofarads: Double
        if digits.contains("R") {
            // e.g. 4R7 → 4.7 pF
            let parts = digits.split(separator: "R", omittingEmptySubsequences: false)
            guard parts.count == 2,
                  let a = Double(parts[0].isEmpty ? "0" : String(parts[0])),
                  let b = Double(parts[1].isEmpty ? "0" : String(parts[1])) else {
                throw CapacitorError.invalidCode
            }
            picofarads = a + b / pow(10, Double(parts[1].count))
        } else if digits.count == 1 || digits.count == 2 {
            guard let v = Double(digits) else { throw CapacitorError.invalidCode }
            picofarads = v
        } else {
            guard let significand = Double(digits.dropLast()),
                  let expDigit = Int(String(digits.last!)) else {
                throw CapacitorError.invalidCode
            }
            picofarads = significand * pow(10, Double(expDigit))
        }

        return CapacitorDecode(farads: picofarads * 1e-12, code: digits)
    }

    public static func reactance(farads: Double, frequencyHz: Double) -> Double? {
        guard farads > 0, frequencyHz > 0 else { return nil }
        return 1 / (2 * Double.pi * frequencyHz * farads)
    }

    public static func formatFarads(_ f: Double) -> String {
        let absv = abs(f)
        if absv >= 1e-3 { return String(format: "%.4g mF", f * 1e3) }
        if absv >= 1e-6 { return String(format: "%.4g µF", f * 1e6) }
        if absv >= 1e-9 { return String(format: "%.4g nF", f * 1e9) }
        return String(format: "%.4g pF", f * 1e12)
    }
}

public enum CapacitorError: Error, LocalizedError, Sendable {
    case invalidCode
    public var errorDescription: String? { "Invalid capacitor code" }
}

// MARK: - AWG wire

public struct AWGInfo: Hashable, Identifiable, Sendable {
    public var gauge: Int
    public var diameterMm: Double
    public var areaMm2: Double
    /// Ω / km for solid copper at 20 °C (approx).
    public var ohmsPerKm: Double

    public var id: Int { gauge }
}

public enum WireAWG {
    /// AWG 0–40 solid copper diameter (mm) ≈ 0.127 × 92^((36−n)/39)
    public static func info(gauge: Int) -> AWGInfo? {
        guard (0...40).contains(gauge) else { return nil }
        let diameterInches = 0.005 * pow(92, (36.0 - Double(gauge)) / 39.0)
        let diameterMm = diameterInches * 25.4
        let areaMm2 = Double.pi * pow(diameterMm / 2, 2)
        // Copper resistivity 1.724e-8 Ω·m → Ω/km = rho / area_m2 * 1000
        let areaM2 = areaMm2 * 1e-6
        let ohmsPerKm = (1.724e-8 / areaM2) * 1000
        return AWGInfo(gauge: gauge, diameterMm: diameterMm, areaMm2: areaMm2, ohmsPerKm: ohmsPerKm)
    }

    public static let commonGauges = Array(0...40)
}

// MARK: - Decibel

public enum Decibel {
    public static func voltageGainDb(ratio: Double) -> Double? {
        guard ratio > 0 else { return nil }
        return 20 * log10(ratio)
    }

    public static func powerGainDb(ratio: Double) -> Double? {
        guard ratio > 0 else { return nil }
        return 10 * log10(ratio)
    }

    public static func voltageRatio(fromDb db: Double) -> Double {
        pow(10, db / 20)
    }

    public static func powerRatio(fromDb db: Double) -> Double {
        pow(10, db / 10)
    }
}

// MARK: - Number bases

public enum NumberBase: Int, CaseIterable, Identifiable, Sendable {
    case binary = 2
    case octal = 8
    case decimal = 10
    case hex = 16

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .binary: return "Binary"
        case .octal: return "Octal"
        case .decimal: return "Decimal"
        case .hex: return "Hex"
        }
    }
}

public enum NumberBaseConverter {
    public static func parse(_ text: String, base: NumberBase) -> UInt64? {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "_", with: "")
        guard !cleaned.isEmpty else { return nil }
        return UInt64(cleaned, radix: base.rawValue)
    }

    public static func format(_ value: UInt64, base: NumberBase) -> String {
        String(value, radix: base.rawValue, uppercase: true)
    }
}

// MARK: - Tip & tax

public struct TipTaxResult: Hashable, Sendable {
    public var subtotal: Double
    public var tax: Double
    public var tip: Double
    public var total: Double

    public init(subtotal: Double, tax: Double, tip: Double, total: Double) {
        self.subtotal = subtotal
        self.tax = tax
        self.tip = tip
        self.total = total
    }
}

public enum TipTax {
    /// Tip on (subtotal + tax) when tipOnTax is true; otherwise tip on subtotal only.
    public static func calculate(
        subtotal: Double,
        taxPercent: Double,
        tipPercent: Double,
        tipOnTax: Bool
    ) -> TipTaxResult {
        let tax = subtotal * taxPercent / 100
        let tipBase = tipOnTax ? subtotal + tax : subtotal
        let tip = tipBase * tipPercent / 100
        return TipTaxResult(subtotal: subtotal, tax: tax, tip: tip, total: subtotal + tax + tip)
    }
}
