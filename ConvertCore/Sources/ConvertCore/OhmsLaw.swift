import Foundation

public struct OhmsLawValues: Hashable, Sendable, Codable {
    public var volts: Double?
    public var amps: Double?
    public var ohms: Double?
    public var watts: Double?

    public init(volts: Double? = nil, amps: Double? = nil, ohms: Double? = nil, watts: Double? = nil) {
        self.volts = volts
        self.amps = amps
        self.ohms = ohms
        self.watts = watts
    }
}

public enum OhmsLawError: Error, Equatable, Sendable, LocalizedError {
    case insufficientInputs
    case inconsistentInputs
    case divisionByZero

    public var errorDescription: String? {
        switch self {
        case .insufficientInputs: return "Need at least two of V, I, R (or power pairings)"
        case .inconsistentInputs: return "Provided values are inconsistent with Ohm's law"
        case .divisionByZero: return "Cannot divide by zero"
        }
    }
}

public enum OhmsLaw {
    /// Solves for missing V, I, R, and P given any valid pair (or more).
    /// Uses V = IR and P = VI (equivalently P = I²R / V²/R).
    public static func solve(
        volts: Double? = nil,
        amps: Double? = nil,
        ohms: Double? = nil,
        watts: Double? = nil,
        tolerance: Double = 1e-9
    ) throws -> OhmsLawValues {
        var v = volts
        var i = amps
        var r = ohms
        var p = watts

        // Derive from electrical pairs first.
        for _ in 0..<4 {
            if v == nil, let ii = i, let rr = r { v = ii * rr }
            if i == nil, let vv = v, let rr = r {
                guard rr != 0 else { throw OhmsLawError.divisionByZero }
                i = vv / rr
            }
            if r == nil, let vv = v, let ii = i {
                guard ii != 0 else { throw OhmsLawError.divisionByZero }
                r = vv / ii
            }
            if p == nil, let vv = v, let ii = i { p = vv * ii }
            if p == nil, let ii = i, let rr = r { p = ii * ii * rr }
            if p == nil, let vv = v, let rr = r {
                guard rr != 0 else { throw OhmsLawError.divisionByZero }
                p = vv * vv / rr
            }
            if v == nil, let pp = p, let ii = i {
                guard ii != 0 else { throw OhmsLawError.divisionByZero }
                v = pp / ii
            }
            if i == nil, let pp = p, let vv = v {
                guard vv != 0 else { throw OhmsLawError.divisionByZero }
                i = pp / vv
            }
            if r == nil, let pp = p, let ii = i {
                guard ii != 0 else { throw OhmsLawError.divisionByZero }
                r = pp / (ii * ii)
            }
            if r == nil, let pp = p, let vv = v {
                guard pp != 0 else { throw OhmsLawError.divisionByZero }
                r = (vv * vv) / pp
            }
            if v == nil, let pp = p, let rr = r, pp >= 0, rr >= 0 {
                v = (pp * rr).squareRoot()
            }
            if i == nil, let pp = p, let rr = r {
                guard rr != 0 else { throw OhmsLawError.divisionByZero }
                i = (pp / rr).squareRoot()
            }
        }

        let knownCount = [volts, amps, ohms, watts].compactMap { $0 }.count
        guard knownCount >= 2 else { throw OhmsLawError.insufficientInputs }
        guard v != nil || i != nil || r != nil || p != nil else {
            throw OhmsLawError.insufficientInputs
        }

        // Consistency check when originals were provided.
        if let vv = volts, let ii = amps, let rr = ohms {
            let expected = ii * rr
            if abs(expected - vv) > tolerance * max(1, abs(vv)) {
                throw OhmsLawError.inconsistentInputs
            }
        }

        return OhmsLawValues(volts: v, amps: i, ohms: r, watts: p)
    }
}

/// Series LED current-limiting resistor helper.
public struct LEDResistorResult: Hashable, Sendable, Codable {
    public var resistorOhms: Double
    public var powerWatts: Double
    public var currentAmps: Double

    public init(resistorOhms: Double, powerWatts: Double, currentAmps: Double) {
        self.resistorOhms = resistorOhms
        self.powerWatts = powerWatts
        self.currentAmps = currentAmps
    }
}

public enum LEDHelper {
    /// R = (Vsupply − Vf) / If. Power dissipated in the resistor = I²R.
    public static func seriesResistor(
        supplyVolts: Double,
        forwardVolts: Double,
        forwardCurrentAmps: Double
    ) throws -> LEDResistorResult {
        guard forwardCurrentAmps > 0 else { throw OhmsLawError.divisionByZero }
        let drop = supplyVolts - forwardVolts
        guard drop > 0 else { throw OhmsLawError.inconsistentInputs }
        let r = drop / forwardCurrentAmps
        let p = forwardCurrentAmps * forwardCurrentAmps * r
        return LEDResistorResult(
            resistorOhms: r,
            powerWatts: p,
            currentAmps: forwardCurrentAmps
        )
    }
}
