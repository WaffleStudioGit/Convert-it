import SwiftUI
import ConvertCore

struct CapacitorView: View {
    @State private var code = "104"
    @State private var frequency = "1000"

    private var decoded: CapacitorDecode? {
        try? CapacitorMath.decodeCode(code)
    }

    private var reactance: Double? {
        guard let c = decoded, let f = Double(frequency) else { return nil }
        return CapacitorMath.reactance(farads: c.farads, frequencyHz: f)
    }

    var body: some View {
        Form {
            Section("Ceramic code") {
                TextField("Code (e.g. 104, 472, 4R7)", text: $code)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .listRowBackground(CIColor.elevated)
                if let decoded {
                    LabeledContent("Capacitance", value: CapacitorMath.formatFarads(decoded.farads))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Unrecognized code")
                        .foregroundStyle(CIColor.danger)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section("Reactance") {
                TextField("Frequency (Hz)", text: $frequency)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                if let xc = reactance {
                    LabeledContent("Xc", value: String(format: "%.6g Ω", xc))
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("Xc = 1 / (2πfC). Code 104 = 10 × 10⁴ pF = 100 nF.")
                    .font(.caption)
                    .foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Capacitor")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
