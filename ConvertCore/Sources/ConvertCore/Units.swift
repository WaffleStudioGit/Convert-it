import Foundation

public enum UnitCategory: String, CaseIterable, Identifiable, Sendable {
    case length = "Length"
    case mass = "Mass"
    case temperature = "Temperature"
    case volume = "Volume"
    case area = "Area"
    case time = "Time"
    case speed = "Speed"
    case data = "Data"
    case angle = "Angle"
    case energy = "Energy"
    case pressure = "Pressure"

    public var id: String { rawValue }

    public var systemImage: String {
        switch self {
        case .length: return "ruler"
        case .mass: return "scalemass"
        case .temperature: return "thermometer"
        case .volume: return "drop"
        case .area: return "square.dashed"
        case .time: return "clock"
        case .speed: return "gauge.with.dots.needle.67percent"
        case .data: return "externaldrive"
        case .angle: return "angle"
        case .energy: return "bolt"
        case .pressure: return "barometer"
        }
    }
}

public struct UnitDef: Hashable, Identifiable, Sendable {
    public let id: String
    public let name: String
    /// Multiply value in this unit to reach the category base unit (linear units).
    public let toBase: Double

    public init(id: String, name: String, toBase: Double) {
        self.id = id
        self.name = name
        self.toBase = toBase
    }
}

public enum UnitConversionError: Error, LocalizedError, Sendable {
    case unknownUnit(String)
    case incompatible

    public var errorDescription: String? {
        switch self {
        case .unknownUnit(let id): return "Unknown unit: \(id)"
        case .incompatible: return "Incompatible units"
        }
    }
}

public enum UnitConverter {
    public static func units(for category: UnitCategory) -> [UnitDef] {
        switch category {
        case .length:
            return [
                UnitDef(id: "m", name: "Meters", toBase: 1),
                UnitDef(id: "km", name: "Kilometers", toBase: 1000),
                UnitDef(id: "cm", name: "Centimeters", toBase: 0.01),
                UnitDef(id: "mm", name: "Millimeters", toBase: 0.001),
                UnitDef(id: "in", name: "Inches", toBase: 0.0254),
                UnitDef(id: "ft", name: "Feet", toBase: 0.3048),
                UnitDef(id: "yd", name: "Yards", toBase: 0.9144),
                UnitDef(id: "mi", name: "Miles", toBase: 1609.344)
            ]
        case .mass:
            return [
                UnitDef(id: "kg", name: "Kilograms", toBase: 1),
                UnitDef(id: "g", name: "Grams", toBase: 0.001),
                UnitDef(id: "mg", name: "Milligrams", toBase: 1e-6),
                UnitDef(id: "lb", name: "Pounds", toBase: 0.45359237),
                UnitDef(id: "oz", name: "Ounces", toBase: 0.028349523125),
                UnitDef(id: "t", name: "Metric Tons", toBase: 1000)
            ]
        case .temperature:
            // Affine; toBase unused for conversion math.
            return [
                UnitDef(id: "C", name: "Celsius", toBase: 1),
                UnitDef(id: "F", name: "Fahrenheit", toBase: 1),
                UnitDef(id: "K", name: "Kelvin", toBase: 1)
            ]
        case .volume:
            return [
                UnitDef(id: "L", name: "Liters", toBase: 1),
                UnitDef(id: "mL", name: "Milliliters", toBase: 0.001),
                UnitDef(id: "m3", name: "Cubic Meters", toBase: 1000),
                UnitDef(id: "gal", name: "US Gallons", toBase: 3.785411784),
                UnitDef(id: "qt", name: "US Quarts", toBase: 0.946352946),
                UnitDef(id: "pt", name: "US Pints", toBase: 0.473176473),
                UnitDef(id: "cup", name: "US Cups", toBase: 0.2365882365),
                UnitDef(id: "fl_oz", name: "US Fluid Ounces", toBase: 0.0295735295625)
            ]
        case .area:
            return [
                UnitDef(id: "m2", name: "Square Meters", toBase: 1),
                UnitDef(id: "km2", name: "Square Kilometers", toBase: 1e6),
                UnitDef(id: "cm2", name: "Square Centimeters", toBase: 1e-4),
                UnitDef(id: "ft2", name: "Square Feet", toBase: 0.09290304),
                UnitDef(id: "in2", name: "Square Inches", toBase: 0.00064516),
                UnitDef(id: "ac", name: "Acres", toBase: 4046.8564224),
                UnitDef(id: "ha", name: "Hectares", toBase: 10000)
            ]
        case .time:
            return [
                UnitDef(id: "s", name: "Seconds", toBase: 1),
                UnitDef(id: "ms", name: "Milliseconds", toBase: 0.001),
                UnitDef(id: "min", name: "Minutes", toBase: 60),
                UnitDef(id: "h", name: "Hours", toBase: 3600),
                UnitDef(id: "d", name: "Days", toBase: 86400),
                UnitDef(id: "wk", name: "Weeks", toBase: 604800)
            ]
        case .speed:
            return [
                UnitDef(id: "m_s", name: "Meters/Second", toBase: 1),
                UnitDef(id: "km_h", name: "Kilometers/Hour", toBase: 1 / 3.6),
                UnitDef(id: "mph", name: "Miles/Hour", toBase: 0.44704),
                UnitDef(id: "kn", name: "Knots", toBase: 0.514444),
                UnitDef(id: "ft_s", name: "Feet/Second", toBase: 0.3048)
            ]
        case .data:
            // Binary (IEC) style base = byte
            return [
                UnitDef(id: "B", name: "Bytes", toBase: 1),
                UnitDef(id: "KB", name: "Kilobytes (10³)", toBase: 1e3),
                UnitDef(id: "MB", name: "Megabytes (10⁶)", toBase: 1e6),
                UnitDef(id: "GB", name: "Gigabytes (10⁹)", toBase: 1e9),
                UnitDef(id: "TB", name: "Terabytes (10¹²)", toBase: 1e12),
                UnitDef(id: "KiB", name: "Kibibytes (2¹⁰)", toBase: 1024),
                UnitDef(id: "MiB", name: "Mebibytes (2²⁰)", toBase: 1_048_576),
                UnitDef(id: "GiB", name: "Gibibytes (2³⁰)", toBase: 1_073_741_824)
            ]
        case .angle:
            return [
                UnitDef(id: "deg", name: "Degrees", toBase: 1),
                UnitDef(id: "rad", name: "Radians", toBase: 180 / .pi),
                UnitDef(id: "grad", name: "Gradians", toBase: 0.9),
                UnitDef(id: "arcmin", name: "Arcminutes", toBase: 1 / 60.0),
                UnitDef(id: "arcsec", name: "Arcseconds", toBase: 1 / 3600.0)
            ]
        case .energy:
            return [
                UnitDef(id: "J", name: "Joules", toBase: 1),
                UnitDef(id: "kJ", name: "Kilojoules", toBase: 1000),
                UnitDef(id: "cal", name: "Calories", toBase: 4.184),
                UnitDef(id: "kcal", name: "Kilocalories", toBase: 4184),
                UnitDef(id: "Wh", name: "Watt-hours", toBase: 3600),
                UnitDef(id: "kWh", name: "Kilowatt-hours", toBase: 3.6e6),
                UnitDef(id: "eV", name: "Electronvolts", toBase: 1.602176634e-19)
            ]
        case .pressure:
            return [
                UnitDef(id: "Pa", name: "Pascals", toBase: 1),
                UnitDef(id: "kPa", name: "Kilopascals", toBase: 1000),
                UnitDef(id: "bar", name: "Bar", toBase: 1e5),
                UnitDef(id: "atm", name: "Atmospheres", toBase: 101325),
                UnitDef(id: "psi", name: "PSI", toBase: 6894.757293168),
                UnitDef(id: "mmHg", name: "mmHg", toBase: 133.322387415)
            ]
        }
    }

    public static func findUnit(in category: UnitCategory, id: String) -> UnitDef? {
        let key = id.lowercased()
        return units(for: category).first {
            $0.id.lowercased() == key || $0.name.lowercased() == key
        }
    }

    public static func convert(
        _ value: Double,
        from fromId: String,
        to toId: String,
        category: UnitCategory
    ) throws -> Double {
        if category == .temperature {
            return try convertTemperature(value, from: fromId, to: toId)
        }
        guard let from = findUnit(in: category, id: fromId) else {
            throw UnitConversionError.unknownUnit(fromId)
        }
        guard let to = findUnit(in: category, id: toId) else {
            throw UnitConversionError.unknownUnit(toId)
        }
        let base = value * from.toBase
        return base / to.toBase
    }

    public static func convertTemperature(_ value: Double, from: String, to: String) throws -> Double {
        let f = from.uppercased()
        let t = to.uppercased()
        let celsius: Double
        switch f {
        case "C": celsius = value
        case "F": celsius = (value - 32) * 5 / 9
        case "K": celsius = value - 273.15
        default: throw UnitConversionError.unknownUnit(from)
        }
        switch t {
        case "C": return celsius
        case "F": return celsius * 9 / 5 + 32
        case "K": return celsius + 273.15
        default: throw UnitConversionError.unknownUnit(to)
        }
    }

    public static func format(_ value: Double) -> String {
        if value == 0 { return "0" }
        let absv = abs(value)
        if absv >= 1e6 || absv < 1e-4 {
            return String(format: "%.6g", value)
        }
        var formatted = String(format: "%.8f", value)
        while formatted.contains(".") && (formatted.hasSuffix("0") || formatted.hasSuffix(".")) {
            formatted.removeLast()
            if formatted.hasSuffix(".") {
                formatted.removeLast()
                break
            }
        }
        return formatted
    }
}
