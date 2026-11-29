import Foundation

public enum BandColor: String, CaseIterable, Sendable, Codable, Identifiable {
    case black, brown, red, orange, yellow, green, blue, violet, grey, white
    case gold, silver
    case none

    public var id: String { rawValue }

    public var displayName: String {
        rawValue.prefix(1).uppercased() + rawValue.dropFirst()
    }

    /// Digit value for significant-figure / multiplier bands. `nil` for gold/silver/none on digit bands.
    public var digit: Int? {
        switch self {
        case .black: return 0
        case .brown: return 1
        case .red: return 2
        case .orange: return 3
        case .yellow: return 4
        case .green: return 5
        case .blue: return 6
        case .violet: return 7
        case .grey: return 8
        case .white: return 9
        case .gold, .silver, .none: return nil
        }
    }

    public var multiplier: Double? {
        switch self {
        case .black: return 1
        case .brown: return 10
        case .red: return 100
        case .orange: return 1_000
        case .yellow: return 10_000
        case .green: return 100_000
        case .blue: return 1_000_000
        case .violet: return 10_000_000
        case .grey: return 100_000_000
        case .white: return 1_000_000_000
        case .gold: return 0.1
        case .silver: return 0.01
        case .none: return nil
        }
    }

    public var tolerancePercent: Double? {
        switch self {
        case .brown: return 1
        case .red: return 2
        case .green: return 0.5
        case .blue: return 0.25
        case .violet: return 0.1
        case .grey: return 0.05
        case .gold: return 5
        case .silver: return 10
        case .none: return 20
        default: return nil
        }
    }

    public static func parse(_ name: String) -> BandColor? {
        let key = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch key {
        case "black", "blk": return .black
        case "brown", "brn": return .brown
        case "red": return .red
        case "orange", "org": return .orange
        case "yellow", "yel": return .yellow
        case "green", "grn": return .green
        case "blue", "blu": return .blue
        case "violet", "purple", "pur": return .violet
        case "grey", "gray": return .grey
        case "white", "wht": return .white
        case "gold": return .gold
        case "silver", "slv": return .silver
        case "none", "absent", "": return BandColor.none
        default: return BandColor(rawValue: key)
        }
    }
}

public struct ResistorValue: Hashable, Sendable, Codable {
    public var ohms: Double
    public var tolerancePercent: Double?
    public var bandCount: Int

    public init(ohms: Double, tolerancePercent: Double? = nil, bandCount: Int = 4) {
        self.ohms = ohms
        self.tolerancePercent = tolerancePercent
        self.bandCount = bandCount
    }

    public var formattedOhms: String {
        ResistorCalculator.formatOhms(ohms)
    }
}

public struct BandEncoding: Hashable, Sendable {
    public var bands: [BandColor]
    public var value: ResistorValue

    public init(bands: [BandColor], value: ResistorValue) {
        self.bands = bands
        self.value = value
    }
}

public enum ResistorError: Error, Equatable, Sendable, LocalizedError {
    case invalidBandCount(Int)
    case invalidDigitBand(BandColor)
    case invalidMultiplier(BandColor)
    case nonPositiveResistance

    public var errorDescription: String? {
        switch self {
        case .invalidBandCount(let n): return "Unsupported band count: \(n)"
        case .invalidDigitBand(let c): return "Invalid digit band: \(c.displayName)"
        case .invalidMultiplier(let c): return "Invalid multiplier band: \(c.displayName)"
        case .nonPositiveResistance: return "Resistance must be positive"
        }
    }
}

public enum ResistorCalculator {
    /// Decode 3–5 color bands (3 = no tolerance / ±20%, 4 = standard, 5 = precision).
    public static func fromBands(_ bands: [BandColor]) throws -> ResistorValue {
        switch bands.count {
        case 3:
            let sig = try digits([bands[0], bands[1]])
            let mult = try multiplier(bands[2])
            return ResistorValue(ohms: Double(sig) * mult, tolerancePercent: 20, bandCount: 3)
        case 4:
            let sig = try digits([bands[0], bands[1]])
            let mult = try multiplier(bands[2])
            let tol = bands[3].tolerancePercent
            return ResistorValue(ohms: Double(sig) * mult, tolerancePercent: tol, bandCount: 4)
        case 5:
            let sig = try digits([bands[0], bands[1], bands[2]])
            let mult = try multiplier(bands[3])
            let tol = bands[4].tolerancePercent
            return ResistorValue(ohms: Double(sig) * mult, tolerancePercent: tol, bandCount: 5)
        default:
            throw ResistorError.invalidBandCount(bands.count)
        }
    }

    /// Encode ohms into preferred 4-band or 5-band colors.
    public static func toBands(
        ohms: Double,
        tolerancePercent: Double = 5,
        preferFiveBand: Bool = false
    ) throws -> BandEncoding {
        guard ohms > 0 else { throw ResistorError.nonPositiveResistance }

        let digitCount = preferFiveBand ? 3 : 2
        let (sig, multColor) = try significandAndMultiplier(ohms: ohms, digitCount: digitCount)
        let digitColors = try digitColors(sig, count: digitCount)
        let tolColor = closestToleranceColor(tolerancePercent) ?? .gold
        let bands = digitColors + [multColor, tolColor]
        let value = ResistorValue(
            ohms: Double(sig) * (multColor.multiplier ?? 1),
            tolerancePercent: tolColor.tolerancePercent,
            bandCount: bands.count
        )
        return BandEncoding(bands: bands, value: value)
    }

    public static func series(_ ohms: [Double]) -> Double {
        ohms.reduce(0, +)
    }

    public static func parallel(_ ohms: [Double]) -> Double? {
        guard !ohms.isEmpty, ohms.allSatisfy({ $0 > 0 }) else { return nil }
        let inv = ohms.reduce(0.0) { $0 + 1.0 / $1 }
        guard inv != 0 else { return nil }
        return 1.0 / inv
    }

    public static func formatOhms(_ ohms: Double) -> String {
        let abs = Swift.abs(ohms)
        if abs >= 1_000_000_000 {
            return String(format: "%g GΩ", ohms / 1_000_000_000)
        }
        if abs >= 1_000_000 {
            return String(format: "%g MΩ", ohms / 1_000_000)
        }
        if abs >= 1_000 {
            return String(format: "%g kΩ", ohms / 1_000)
        }
        if abs >= 1 {
            return String(format: "%g Ω", ohms)
        }
        return String(format: "%g Ω", ohms)
    }

    public static func format(_ value: ResistorValue) -> String {
        var s = formatOhms(value.ohms)
        if let tol = value.tolerancePercent {
            s += String(format: " ± %g%%", tol)
        }
        return s
    }

    // MARK: - Internals

    private static func digits(_ colors: [BandColor]) throws -> Int {
        var value = 0
        for color in colors {
            guard let d = color.digit else { throw ResistorError.invalidDigitBand(color) }
            value = value * 10 + d
        }
        return value
    }

    private static func multiplier(_ color: BandColor) throws -> Double {
        guard let m = color.multiplier else { throw ResistorError.invalidMultiplier(color) }
        return m
    }

    private static func digitColors(_ significand: Int, count: Int) throws -> [BandColor] {
        let digits = String(significand)
        guard digits.count == count, !digits.contains(where: { !$0.isNumber }) else {
            throw ResistorError.nonPositiveResistance
        }
        return try digits.map { ch in
            let d = Int(String(ch))!
            guard let color = BandColor.allCases.first(where: { $0.digit == d }) else {
                throw ResistorError.invalidDigitBand(.none)
            }
            return color
        }
    }

    private static func significandAndMultiplier(
        ohms: Double,
        digitCount: Int
    ) throws -> (significand: Int, multiplier: BandColor) {
        // Find multiplier so significand has exactly digitCount digits (rounded).
        let multipliers: [(BandColor, Double)] = [
            (.silver, 0.01), (.gold, 0.1),
            (.black, 1), (.brown, 10), (.red, 100), (.orange, 1_000),
            (.yellow, 10_000), (.green, 100_000), (.blue, 1_000_000),
            (.violet, 10_000_000), (.grey, 100_000_000), (.white, 1_000_000_000),
        ]

        let minSig = Int(pow(10.0, Double(digitCount - 1)))
        let maxSig = Int(pow(10.0, Double(digitCount))) - 1

        var best: (sig: Int, color: BandColor, err: Double)?
        for (color, mult) in multipliers {
            let raw = ohms / mult
            let rounded = Int((raw).rounded())
            guard rounded >= minSig && rounded <= maxSig else { continue }
            let encoded = Double(rounded) * mult
            let err = abs(encoded - ohms) / ohms
            if best == nil || err < best!.err {
                best = (rounded, color, err)
            }
        }

        // Fallback: scientific scaling into digit window.
        if best == nil {
            var exp = floor(log10(ohms)) - Double(digitCount - 1)
            var sig = Int((ohms / pow(10.0, exp)).rounded())
            if sig > maxSig {
                sig = minSig
                exp += 1
            }
            let multValue = pow(10.0, exp)
            if let color = multipliers.first(where: { abs($0.1 - multValue) < 1e-12 })?.0 {
                return (sig, color)
            }
            throw ResistorError.nonPositiveResistance
        }
        return (best!.sig, best!.color)
    }

    private static func closestToleranceColor(_ percent: Double) -> BandColor? {
        let options: [(BandColor, Double)] = [
            (.brown, 1), (.red, 2), (.green, 0.5), (.blue, 0.25),
            (.violet, 0.1), (.grey, 0.05), (.gold, 5), (.silver, 10), (.none, 20),
        ]
        return options.min(by: { abs($0.1 - percent) < abs($1.1 - percent) })?.0
    }
}
