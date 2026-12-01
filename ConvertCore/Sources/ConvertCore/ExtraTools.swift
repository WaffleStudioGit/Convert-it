import Foundation

// MARK: - RC time constant

public struct RCTimeResult: Hashable, Sendable {
    public var tau: Double
    public var t63: Double
    public var t95: Double
    public var t99: Double

    public init(tau: Double) {
        self.tau = tau
        self.t63 = tau
        self.t95 = 3 * tau
        self.t99 = 5 * tau
    }
}

public enum RCTimeConstant {
    public static func calculate(ohms: Double, farads: Double) -> RCTimeResult? {
        guard ohms > 0, farads > 0 else { return nil }
        return RCTimeResult(tau: ohms * farads)
    }
}

// MARK: - LC resonance

public enum LCResonance {
    public static func frequencyHz(henries: Double, farads: Double) -> Double? {
        guard henries > 0, farads > 0 else { return nil }
        return 1 / (2 * Double.pi * sqrt(henries * farads))
    }

    public static func periodSeconds(henries: Double, farads: Double) -> Double? {
        guard let f = frequencyHz(henries: henries, farads: farads) else { return nil }
        return 1 / f
    }
}

// MARK: - Op-amp gain

public enum OpAmpConfig: String, CaseIterable, Sendable {
    case nonInverting
    case inverting
}

public enum OpAmpGain {
    /// Non-inverting: 1 + Rf/Rg. Inverting: −Rf/Rin (magnitude Rf/Rin).
    public static func gain(config: OpAmpConfig, rFeedback: Double, rGroundOrIn: Double) -> Double? {
        guard rFeedback > 0, rGroundOrIn > 0 else { return nil }
        switch config {
        case .nonInverting: return 1 + rFeedback / rGroundOrIn
        case .inverting: return -(rFeedback / rGroundOrIn)
        }
    }
}

// MARK: - Wheatstone bridge

public struct WheatstoneResult: Hashable, Sendable {
    public var vout: Double
    public var balancedRx: Double

    public init(vout: Double, balancedRx: Double) {
        self.vout = vout
        self.balancedRx = balancedRx
    }
}

public enum Wheatstone {
    /// Classic bridge: R1/R2 vs R3/Rx. Vout = Vin × (Rx/(R3+Rx) − R2/(R1+R2)).
    public static func calculate(vin: Double, r1: Double, r2: Double, r3: Double, rx: Double) -> WheatstoneResult? {
        guard vin != 0, r1 > 0, r2 > 0, r3 > 0, rx > 0 else { return nil }
        let left = r2 / (r1 + r2)
        let right = rx / (r3 + rx)
        let vout = vin * (right - left)
        let balanced = r3 * (r2 / r1)
        return WheatstoneResult(vout: vout, balancedRx: balanced)
    }
}

// MARK: - RMS / peak

public enum WaveformKind: String, CaseIterable, Sendable {
    case sine
    case square
    case triangle
}

public struct RMSPeakResult: Hashable, Sendable {
    public var rms: Double
    public var peak: Double
    public var peakToPeak: Double
    public var averageAbs: Double

    public init(rms: Double, peak: Double, peakToPeak: Double, averageAbs: Double) {
        self.rms = rms
        self.peak = peak
        self.peakToPeak = peakToPeak
        self.averageAbs = averageAbs
    }
}

public enum RMSPeak {
    public static func fromPeak(_ peak: Double, kind: WaveformKind) -> RMSPeakResult? {
        guard peak > 0 else { return nil }
        let rms: Double
        let avg: Double
        switch kind {
        case .sine:
            rms = peak / sqrt(2)
            avg = peak * 2 / Double.pi
        case .square:
            rms = peak
            avg = peak
        case .triangle:
            rms = peak / sqrt(3)
            avg = peak / 2
        }
        return RMSPeakResult(rms: rms, peak: peak, peakToPeak: 2 * peak, averageAbs: avg)
    }

    public static func fromRMS(_ rms: Double, kind: WaveformKind) -> RMSPeakResult? {
        guard rms > 0 else { return nil }
        let peak: Double
        switch kind {
        case .sine: peak = rms * sqrt(2)
        case .square: peak = rms
        case .triangle: peak = rms * sqrt(3)
        }
        return fromPeak(peak, kind: kind)
    }
}

// MARK: - Quick resistor network

public enum ResistorNetworkQuick {
    public static func series(_ values: [Double]) -> Double? {
        let v = values.filter { $0 > 0 }
        guard !v.isEmpty else { return nil }
        return v.reduce(0, +)
    }

    public static func parallel(_ values: [Double]) -> Double? {
        let v = values.filter { $0 > 0 }
        guard !v.isEmpty else { return nil }
        let inv = v.reduce(0.0) { $0 + 1 / $1 }
        guard inv != 0 else { return nil }
        return 1 / inv
    }
}

// MARK: - PCB trace width (IPC-2221 approx, external, 10°C rise)

public struct TraceWidthResult: Hashable, Sendable {
    public var widthMils: Double
    public var widthMm: Double

    public init(widthMils: Double) {
        self.widthMils = widthMils
        self.widthMm = widthMils * 0.0254
    }
}

public enum PCBTraceWidth {
    /// IPC-2221 external conductor: I = k · ΔT^0.44 · A^0.725, k≈0.048 for external.
    /// Solve for cross-section A (mil²) then width = A / thickness_mils.
    public static func widthMils(currentAmps: Double, thicknessOz: Double, tempRiseC: Double = 10) -> TraceWidthResult? {
        guard currentAmps > 0, thicknessOz > 0, tempRiseC > 0 else { return nil }
        let k = 0.048
        let area = pow(currentAmps / (k * pow(tempRiseC, 0.44)), 1 / 0.725)
        let thicknessMils = thicknessOz * 1.378  // 1 oz ≈ 1.378 mil copper
        let width = area / thicknessMils
        return TraceWidthResult(widthMils: width)
    }
}

// MARK: - RGB / Hex

public struct RGBColor: Hashable, Sendable {
    public var r: Int
    public var g: Int
    public var b: Int

    public init(r: Int, g: Int, b: Int) {
        self.r = min(255, max(0, r))
        self.g = min(255, max(0, g))
        self.b = min(255, max(0, b))
    }

    public var hex: String {
        String(format: "#%02X%02X%02X", r, g, b)
    }
}

public enum RGBHex {
    public static func fromHex(_ raw: String) -> RGBColor? {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let v = UInt32(s, radix: 16) else { return nil }
        return RGBColor(
            r: Int((v >> 16) & 0xFF),
            g: Int((v >> 8) & 0xFF),
            b: Int(v & 0xFF)
        )
    }

    public static func toHex(r: Int, g: Int, b: Int) -> String {
        RGBColor(r: r, g: g, b: b).hex
    }
}

// MARK: - BMI

public struct BMIResult: Hashable, Sendable {
    public var bmi: Double
    public var category: String

    public init(bmi: Double, category: String) {
        self.bmi = bmi
        self.category = category
    }
}

public enum BMI {
    public static func calculate(weightKg: Double, heightM: Double) -> BMIResult? {
        guard weightKg > 0, heightM > 0 else { return nil }
        let bmi = weightKg / (heightM * heightM)
        let category: String
        switch bmi {
        case ..<18.5: category = "Underweight"
        case ..<25: category = "Normal"
        case ..<30: category = "Overweight"
        default: category = "Obese"
        }
        return BMIResult(bmi: bmi, category: category)
    }

    public static func fromImperial(weightLb: Double, heightIn: Double) -> BMIResult? {
        guard weightLb > 0, heightIn > 0 else { return nil }
        return calculate(weightKg: weightLb * 0.45359237, heightM: heightIn * 0.0254)
    }
}

// MARK: - Fuel economy

public enum FuelEconomy {
    public static func mpg(fromLPer100km l: Double) -> Double? {
        guard l > 0 else { return nil }
        return 235.214583 / l
    }

    public static func lPer100km(fromMPG mpg: Double) -> Double? {
        guard mpg > 0 else { return nil }
        return 235.214583 / mpg
    }

    public static func kmPerLiter(fromLPer100km l: Double) -> Double? {
        guard l > 0 else { return nil }
        return 100 / l
    }
}

// MARK: - Cooking scale

public enum CookingScale {
    /// Scale ingredient amount by newServings / originalServings.
    public static func scale(amount: Double, originalServings: Double, newServings: Double) -> Double? {
        guard amount >= 0, originalServings > 0, newServings > 0 else { return nil }
        return amount * (newServings / originalServings)
    }
}

// MARK: - LED series string (multi-LED)

public struct LEDStringResult: Hashable, Sendable {
    public var resistorOhms: Double
    public var powerWatts: Double

    public init(resistorOhms: Double, powerWatts: Double) {
        self.resistorOhms = resistorOhms
        self.powerWatts = powerWatts
    }
}

public enum LEDString {
    /// Several LEDs in series: R = (Vs − n·Vf) / If
    public static func seriesResistor(
        supplyVolts: Double,
        ledCount: Int,
        forwardVolts: Double,
        forwardCurrentAmps: Double
    ) -> LEDStringResult? {
        guard ledCount > 0, forwardCurrentAmps > 0 else { return nil }
        let drop = supplyVolts - Double(ledCount) * forwardVolts
        guard drop > 0 else { return nil }
        let r = drop / forwardCurrentAmps
        return LEDStringResult(resistorOhms: r, powerWatts: drop * forwardCurrentAmps)
    }
}
