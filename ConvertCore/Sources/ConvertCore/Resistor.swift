import Foundation

public enum BandColor: String, CaseIterable, Identifiable, Sendable {
    case black, brown, red, orange, yellow, green, blue, violet, grey, white, gold, silver

    public var id: String { rawValue }

    public var displayName: String { rawValue.capitalized }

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
        case .gold, .silver: return nil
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
        default: return nil
        }
    }

    public var tempCoeffPpm: Double? {
        switch self {
        case .black: return 250
        case .brown: return 100
        case .red: return 50
        case .orange: return 15
        case .yellow: return 25
        case .blue: return 10
        case .violet: return 5
        case .grey: return 1
        default: return nil
        }
    }

    public static func parse(_ name: String) -> BandColor? {
        let key = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if key == "gray" { return .grey }
        return BandColor(rawValue: key)
    }
}

public struct ResistorValue: Hashable, Sendable {
    public var ohms: Double
    public var tolerancePercent: Double?
    public var tempCoeffPpm: Double?
    public var bandCount: Int

    public init(ohms: Double, tolerancePercent: Double? = nil, tempCoeffPpm: Double? = nil, bandCount: Int = 4) {
        self.ohms = ohms
        self.tolerancePercent = tolerancePercent
        self.tempCoeffPpm = tempCoeffPpm
        self.bandCount = bandCount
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

public enum ResistorError: Error, LocalizedError, Sendable {
    case invalidBandCount
    case invalidBands

    public var errorDescription: String? {
        switch self {
        case .invalidBandCount: return "Resistors need 3–6 bands"
        case .invalidBands: return "Invalid band combination"
        }
    }
}

public enum ResistorCalculator {
    public static func fromBands(_ bands: [BandColor]) throws -> ResistorValue {
        switch bands.count {
        case 3:
            return try decode(digits: Array(bands[0...1]), multiplier: bands[2], tolerance: nil, temp: nil, count: 3)
        case 4:
            return try decode(digits: Array(bands[0...1]), multiplier: bands[2], tolerance: bands[3], temp: nil, count: 4)
        case 5:
            return try decode(digits: Array(bands[0...2]), multiplier: bands[3], tolerance: bands[4], temp: nil, count: 5)
        case 6:
            return try decode(digits: Array(bands[0...2]), multiplier: bands[3], tolerance: bands[4], temp: bands[5], count: 6)
        default:
            throw ResistorError.invalidBandCount
        }
    }

    public static func toBands(
        ohms: Double,
        tolerancePercent: Double = 5,
        preferFiveBand: Bool = false
    ) throws -> BandEncoding {
        guard ohms > 0, ohms.isFinite else { throw ResistorError.invalidBands }

        let useFive = preferFiveBand || ohms < 10
        if useFive {
            return try encodeFiveBand(ohms: ohms, tolerance: tolerancePercent)
        }
        return try encodeFourBand(ohms: ohms, tolerance: tolerancePercent)
    }

    public static func series(_ ohms: [Double]) -> Double {
        ohms.reduce(0, +)
    }

    public static func parallel(_ ohms: [Double]) -> Double {
        let inv = ohms.reduce(0.0) { partial, r in
            guard r != 0 else { return partial }
            return partial + 1 / r
        }
        guard inv != 0 else { return .infinity }
        return 1 / inv
    }

    public static func formatOhms(_ ohms: Double) -> String {
        let absv = abs(ohms)
        if absv >= 1e9 { return String(format: "%.3g GΩ", ohms / 1e9) }
        if absv >= 1e6 { return String(format: "%.3g MΩ", ohms / 1e6) }
        if absv >= 1e3 { return String(format: "%.3g kΩ", ohms / 1e3) }
        if absv >= 1 { return String(format: "%.3g Ω", ohms) }
        if absv >= 1e-3 { return String(format: "%.3g mΩ", ohms * 1e3) }
        return String(format: "%.6g Ω", ohms)
    }

    public static func format(_ value: ResistorValue) -> String {
        var parts = [formatOhms(value.ohms)]
        if let t = value.tolerancePercent {
            parts.append(String(format: "±%g%%", t))
        }
        if let ppm = value.tempCoeffPpm {
            parts.append(String(format: "%.0f ppm/°C", ppm))
        }
        return parts.joined(separator: " ")
    }

    // MARK: - Private

    private static func decode(
        digits: [BandColor],
        multiplier: BandColor,
        tolerance: BandColor?,
        temp: BandColor?,
        count: Int
    ) throws -> ResistorValue {
        var significand = 0
        for d in digits {
            guard let digit = d.digit else { throw ResistorError.invalidBands }
            significand = significand * 10 + digit
        }
        guard let mult = multiplier.multiplier else { throw ResistorError.invalidBands }
        let ohms = Double(significand) * mult
        let tol = tolerance?.tolerancePercent
        let ppm = temp?.tempCoeffPpm
        return ResistorValue(ohms: ohms, tolerancePercent: tol, tempCoeffPpm: ppm, bandCount: count)
    }

    private static func toleranceColor(_ percent: Double) -> BandColor {
        let map: [(Double, BandColor)] = [
            (0.05, .grey), (0.1, .violet), (0.25, .blue), (0.5, .green),
            (1, .brown), (2, .red), (5, .gold), (10, .silver)
        ]
        return map.min(by: { abs($0.0 - percent) < abs($1.0 - percent) })?.1 ?? .gold
    }

    private static func multiplierColor(_ exponent: Int) throws -> BandColor {
        switch exponent {
        case 0: return .black
        case 1: return .brown
        case 2: return .red
        case 3: return .orange
        case 4: return .yellow
        case 5: return .green
        case 6: return .blue
        case 7: return .violet
        case 8: return .grey
        case 9: return .white
        case -1: return .gold
        case -2: return .silver
        default: throw ResistorError.invalidBands
        }
    }

    private static func encodeFourBand(ohms: Double, tolerance: Double) throws -> BandEncoding {
        let exp = floor(log10(ohms)) - 1
        let scaled = ohms / pow(10, exp)
        var sig = Int((scaled * 10).rounded() / 10)
        // 10–99 significand
        var significand = Int(scaled.rounded())
        var exponent = Int(exp)
        if significand >= 100 {
            significand = 10
            exponent += 1
        }
        if significand < 10 {
            significand = max(10, significand)
        }
        _ = sig
        let d1 = significand / 10
        let d2 = significand % 10
        guard let c1 = digitColor(d1), let c2 = digitColor(d2) else { throw ResistorError.invalidBands }
        let mult = try multiplierColor(exponent)
        let tol = toleranceColor(tolerance)
        let bands = [c1, c2, mult, tol]
        let value = try fromBands(bands)
        return BandEncoding(bands: bands, value: value)
    }

    private static func encodeFiveBand(ohms: Double, tolerance: Double) throws -> BandEncoding {
        let exp = floor(log10(ohms)) - 2
        var significand = Int((ohms / pow(10, exp)).rounded())
        var exponent = Int(exp)
        if significand >= 1000 {
            significand = 100
            exponent += 1
        }
        let d1 = significand / 100
        let d2 = (significand / 10) % 10
        let d3 = significand % 10
        guard let c1 = digitColor(d1), let c2 = digitColor(d2), let c3 = digitColor(d3) else {
            throw ResistorError.invalidBands
        }
        let mult = try multiplierColor(exponent)
        let tol = toleranceColor(tolerance)
        let bands = [c1, c2, c3, mult, tol]
        let value = try fromBands(bands)
        return BandEncoding(bands: bands, value: value)
    }

    private static func digitColor(_ d: Int) -> BandColor? {
        BandColor.allCases.first { $0.digit == d }
    }
}
