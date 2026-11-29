import Foundation

public struct OhmsLawResult: Hashable, Sendable {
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

public enum OhmsLawError: Error, LocalizedError, Sendable {
    case insufficientInputs
    case inconsistent

    public var errorDescription: String? {
        switch self {
        case .insufficientInputs: return "Provide any two of V, I, or R"
        case .inconsistent: return "Inputs are inconsistent"
        }
    }
}

public enum OhmsLaw {
    /// Solve from any two of V, I, R. Power is derived when possible.
    public static func solve(volts: Double? = nil, amps: Double? = nil, ohms: Double? = nil) throws -> OhmsLawResult {
        var v = volts
        var i = amps
        var r = ohms

        let provided = [v, i, r].compactMap { $0 }.count
        guard provided >= 2 else { throw OhmsLawError.insufficientInputs }

        if let vv = v, let ii = i, r == nil {
            r = vv / ii
        } else if let vv = v, let rr = r, i == nil {
            i = vv / rr
        } else if let ii = i, let rr = r, v == nil {
            v = ii * rr
        }

        var p: Double?
        if let vv = v, let ii = i {
            p = vv * ii
        } else if let ii = i, let rr = r {
            p = ii * ii * rr
        } else if let vv = v, let rr = r {
            p = vv * vv / rr
        }

        return OhmsLawResult(volts: v, amps: i, ohms: r, watts: p)
    }
}

public struct LedResistorResult: Hashable, Sendable {
    public var resistorOhms: Double
    public var powerWatts: Double
    public var currentAmps: Double

    public init(resistorOhms: Double, powerWatts: Double, currentAmps: Double) {
        self.resistorOhms = resistorOhms
        self.powerWatts = powerWatts
        self.currentAmps = currentAmps
    }
}

public enum LedHelper {
    /// Series resistor for an LED: R = (Vsupply − Vf) / If
    public static func calculate(
        supplyVolts: Double,
        forwardVolts: Double,
        forwardCurrentAmps: Double
    ) -> LedResistorResult {
        let drop = max(0, supplyVolts - forwardVolts)
        let r = forwardCurrentAmps > 0 ? drop / forwardCurrentAmps : .infinity
        let p = forwardCurrentAmps * drop
        return LedResistorResult(resistorOhms: r, powerWatts: p, currentAmps: forwardCurrentAmps)
    }
}

public enum Percentage {
    public static func of(_ percent: Double, of value: Double) -> Double {
        value * percent / 100
    }

    public static func whatPercent(part: Double, whole: Double) -> Double {
        guard whole != 0 else { return .nan }
        return part / whole * 100
    }

    public static func change(from: Double, to: Double) -> Double {
        guard from != 0 else { return .nan }
        return (to - from) / from * 100
    }

    public static func increase(_ value: Double, byPercent percent: Double) -> Double {
        value * (1 + percent / 100)
    }

    public static func decrease(_ value: Double, byPercent percent: Double) -> Double {
        value * (1 - percent / 100)
    }
}

public struct ScientificConstant: Hashable, Identifiable, Sendable {
    public let id: String
    public let symbol: String
    public let name: String
    public let value: Double
    public let unit: String

    public init(symbol: String, name: String, value: Double, unit: String) {
        self.id = symbol
        self.symbol = symbol
        self.name = name
        self.value = value
        self.unit = unit
    }
}

public enum ConstantsCatalog {
    public static let all: [ScientificConstant] = [
        ScientificConstant(symbol: "c", name: "Speed of light", value: 299_792_458, unit: "m/s"),
        ScientificConstant(symbol: "g", name: "Standard gravity", value: 9.80665, unit: "m/s²"),
        ScientificConstant(symbol: "G", name: "Gravitational constant", value: 6.67430e-11, unit: "m³/(kg·s²)"),
        ScientificConstant(symbol: "h", name: "Planck constant", value: 6.62607015e-34, unit: "J·s"),
        ScientificConstant(symbol: "e", name: "Elementary charge", value: 1.602176634e-19, unit: "C"),
        ScientificConstant(symbol: "me", name: "Electron mass", value: 9.1093837015e-31, unit: "kg"),
        ScientificConstant(symbol: "mp", name: "Proton mass", value: 1.67262192369e-27, unit: "kg"),
        ScientificConstant(symbol: "NA", name: "Avogadro constant", value: 6.02214076e23, unit: "1/mol"),
        ScientificConstant(symbol: "R", name: "Gas constant", value: 8.314462618, unit: "J/(mol·K)"),
        ScientificConstant(symbol: "k", name: "Boltzmann constant", value: 1.380649e-23, unit: "J/K"),
        ScientificConstant(symbol: "ε0", name: "Vacuum permittivity", value: 8.8541878128e-12, unit: "F/m"),
        ScientificConstant(symbol: "μ0", name: "Vacuum permeability", value: 1.25663706212e-6, unit: "N/A²"),
        ScientificConstant(symbol: "π", name: "Pi", value: Double.pi, unit: ""),
        ScientificConstant(symbol: "eₙ", name: "Euler's number", value: 2.718281828459045, unit: "")
    ]

    public static func find(_ query: String) -> ScientificConstant? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return all.first {
            $0.symbol.lowercased() == q
                || $0.name.lowercased().contains(q)
                || $0.id.lowercased() == q
        }
    }
}
