import Foundation

public enum UnitCategory: String, CaseIterable, Sendable, Codable, Identifiable {
    case length
    case mass
    case temperature
    case volume
    case area
    case time
    case speed
    case data
    case angle
    case energy
    case pressure

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .length: return "Length"
        case .mass: return "Mass"
        case .temperature: return "Temperature"
        case .volume: return "Volume"
        case .area: return "Area"
        case .time: return "Time"
        case .speed: return "Speed"
        case .data: return "Data"
        case .angle: return "Angle"
        case .energy: return "Energy"
        case .pressure: return "Pressure"
        }
    }
}

public struct UnitDefinition: Hashable, Sendable, Identifiable {
    public let id: String
    public let name: String
    /// Factor to convert a value in this unit into the category base unit.
    /// Unused for temperature (handled via affine transform).
    public let toBase: Double

    public init(id: String, name: String, toBase: Double) {
        self.id = id
        self.name = name
        self.toBase = toBase
    }
}

public enum UnitConversionError: Error, Equatable, Sendable, LocalizedError {
    case unknownUnit(String)
    case categoryMismatch

    public var errorDescription: String? {
        switch self {
        case .unknownUnit(let id): return "Unknown unit: \(id)"
        case .categoryMismatch: return "Units belong to different categories"
        }
    }
}

public enum UnitConverter {
    public static func units(for category: UnitCategory) -> [UnitDefinition] {
        switch category {
        case .length:
            return [
                .init(id: "m", name: "Meters", toBase: 1),
                .init(id: "km", name: "Kilometers", toBase: 1_000),
                .init(id: "cm", name: "Centimeters", toBase: 0.01),
                .init(id: "mm", name: "Millimeters", toBase: 0.001),
                .init(id: "mi", name: "Miles", toBase: 1_609.344),
                .init(id: "yd", name: "Yards", toBase: 0.9144),
                .init(id: "ft", name: "Feet", toBase: 0.3048),
                .init(id: "in", name: "Inches", toBase: 0.0254),
                .init(id: "nmi", name: "Nautical Miles", toBase: 1_852),
            ]
        case .mass:
            return [
                .init(id: "kg", name: "Kilograms", toBase: 1),
                .init(id: "g", name: "Grams", toBase: 0.001),
                .init(id: "mg", name: "Milligrams", toBase: 0.000001),
                .init(id: "lb", name: "Pounds", toBase: 0.45359237),
                .init(id: "oz", name: "Ounces", toBase: 0.028349523125),
                .init(id: "t", name: "Metric Tons", toBase: 1_000),
                .init(id: "st", name: "Stones", toBase: 6.35029318),
            ]
        case .temperature:
            // toBase unused; convert via kelvin bridge.
            return [
                .init(id: "C", name: "Celsius", toBase: 1),
                .init(id: "F", name: "Fahrenheit", toBase: 1),
                .init(id: "K", name: "Kelvin", toBase: 1),
            ]
        case .volume:
            return [
                .init(id: "L", name: "Liters", toBase: 1),
                .init(id: "mL", name: "Milliliters", toBase: 0.001),
                .init(id: "m3", name: "Cubic Meters", toBase: 1_000),
                .init(id: "gal", name: "US Gallons", toBase: 3.785411784),
                .init(id: "qt", name: "US Quarts", toBase: 0.946352946),
                .init(id: "pt", name: "US Pints", toBase: 0.473176473),
                .init(id: "cup", name: "US Cups", toBase: 0.2365882365),
                .init(id: "fl_oz", name: "US Fluid Ounces", toBase: 0.0295735295625),
                .init(id: "tbsp", name: "Tablespoons", toBase: 0.01478676478125),
                .init(id: "tsp", name: "Teaspoons", toBase: 0.00492892159375),
            ]
        case .area:
            return [
                .init(id: "m2", name: "Square Meters", toBase: 1),
                .init(id: "km2", name: "Square Kilometers", toBase: 1_000_000),
                .init(id: "cm2", name: "Square Centimeters", toBase: 0.0001),
                .init(id: "ha", name: "Hectares", toBase: 10_000),
                .init(id: "ac", name: "Acres", toBase: 4_046.8564224),
                .init(id: "ft2", name: "Square Feet", toBase: 0.09290304),
                .init(id: "in2", name: "Square Inches", toBase: 0.00064516),
                .init(id: "mi2", name: "Square Miles", toBase: 2_589_988.110336),
            ]
        case .time:
            return [
                .init(id: "s", name: "Seconds", toBase: 1),
                .init(id: "ms", name: "Milliseconds", toBase: 0.001),
                .init(id: "min", name: "Minutes", toBase: 60),
                .init(id: "h", name: "Hours", toBase: 3_600),
                .init(id: "d", name: "Days", toBase: 86_400),
                .init(id: "wk", name: "Weeks", toBase: 604_800),
                .init(id: "yr", name: "Years (365d)", toBase: 31_536_000),
            ]
        case .speed:
            return [
                .init(id: "m_s", name: "Meters/Second", toBase: 1),
                .init(id: "km_h", name: "Kilometers/Hour", toBase: 1 / 3.6),
                .init(id: "mph", name: "Miles/Hour", toBase: 0.44704),
                .init(id: "kn", name: "Knots", toBase: 0.514444),
                .init(id: "ft_s", name: "Feet/Second", toBase: 0.3048),
            ]
        case .data:
            // Binary (IEC) scaling relative to byte.
            return [
                .init(id: "B", name: "Bytes", toBase: 1),
                .init(id: "KB", name: "Kilobytes (10³)", toBase: 1_000),
                .init(id: "MB", name: "Megabytes (10⁶)", toBase: 1_000_000),
                .init(id: "GB", name: "Gigabytes (10⁹)", toBase: 1_000_000_000),
                .init(id: "TB", name: "Terabytes (10¹²)", toBase: 1_000_000_000_000),
                .init(id: "KiB", name: "Kibibytes (2¹⁰)", toBase: 1_024),
                .init(id: "MiB", name: "Mebibytes (2²⁰)", toBase: 1_048_576),
                .init(id: "GiB", name: "Gibibytes (2³⁰)", toBase: 1_073_741_824),
                .init(id: "bit", name: "Bits", toBase: 0.125),
            ]
        case .angle:
            return [
                .init(id: "deg", name: "Degrees", toBase: 1),
                .init(id: "rad", name: "Radians", toBase: 180 / .pi),
                .init(id: "grad", name: "Gradians", toBase: 0.9),
                .init(id: "arcmin", name: "Arcminutes", toBase: 1 / 60.0),
                .init(id: "arcsec", name: "Arcseconds", toBase: 1 / 3_600.0),
            ]
        case .energy:
            return [
                .init(id: "J", name: "Joules", toBase: 1),
                .init(id: "kJ", name: "Kilojoules", toBase: 1_000),
                .init(id: "cal", name: "Calories", toBase: 4.184),
                .init(id: "kcal", name: "Kilocalories", toBase: 4_184),
                .init(id: "Wh", name: "Watt-hours", toBase: 3_600),
                .init(id: "kWh", name: "Kilowatt-hours", toBase: 3_600_000),
                .init(id: "eV", name: "Electronvolts", toBase: 1.602176634e-19),
            ]
        case .pressure:
            return [
                .init(id: "Pa", name: "Pascals", toBase: 1),
                .init(id: "kPa", name: "Kilopascals", toBase: 1_000),
                .init(id: "bar", name: "Bar", toBase: 100_000),
                .init(id: "atm", name: "Atmospheres", toBase: 101_325),
                .init(id: "psi", name: "PSI", toBase: 6_894.757293168),
                .init(id: "mmHg", name: "mmHg", toBase: 133.322387415),
                .init(id: "Torr", name: "Torr", toBase: 133.322368421),
            ]
        }
    }

    public static func findUnit(in category: UnitCategory, idOrName: String) -> UnitDefinition? {
        let key = idOrName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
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
        guard let from = findUnit(in: category, idOrName: fromId) else {
            throw UnitConversionError.unknownUnit(fromId)
        }
        guard let to = findUnit(in: category, idOrName: toId) else {
            throw UnitConversionError.unknownUnit(toId)
        }
        let base = value * from.toBase
        return base / to.toBase
    }

    public static func convertTemperature(
        _ value: Double,
        from fromId: String,
        to toId: String
    ) throws -> Double {
        let from = normalizeTempId(fromId)
        let to = normalizeTempId(toId)
        guard ["c", "f", "k"].contains(from) else { throw UnitConversionError.unknownUnit(fromId) }
        guard ["c", "f", "k"].contains(to) else { throw UnitConversionError.unknownUnit(toId) }

        let kelvin: Double
        switch from {
        case "c": kelvin = value + 273.15
        case "f": kelvin = (value - 32) * 5 / 9 + 273.15
        default: kelvin = value
        }

        switch to {
        case "c": return kelvin - 273.15
        case "f": return (kelvin - 273.15) * 9 / 5 + 32
        default: return kelvin
        }
    }

    private static func normalizeTempId(_ id: String) -> String {
        let key = id.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch key {
        case "c", "celsius", "°c": return "c"
        case "f", "fahrenheit", "°f": return "f"
        case "k", "kelvin": return "k"
        default: return key
        }
    }
}
