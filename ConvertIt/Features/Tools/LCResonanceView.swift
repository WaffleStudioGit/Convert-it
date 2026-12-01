import SwiftUI
import ConvertCore

struct LCResonanceView: View {
    @State private var l = "0.001"
    @State private var c = "0.000001"

    private var frequency: Double? {
        guard let henries = Double(l), let farads = Double(c) else { return nil }
        return LCResonance.frequencyHz(henries: henries, farads: farads)
    }

    var body: some View {
        Form {
            Section("LC") {
                TextField("L (H)", text: $l).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField("C (F)", text: $c).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("Resonance") {
                if let f = frequency {
                    LabeledContent("f₀", value: String(format: "%.6g Hz", f))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Period", value: String(format: "%.6g s", 1 / f))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive L and C").foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("f₀ = 1 / (2π√(LC))")
                    .font(.caption).foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .toolChrome("LC Resonance")
    }
}
