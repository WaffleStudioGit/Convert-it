import SwiftUI
import ConvertCore

struct InductorView: View {
    @State private var henriesText = "0.001"
    @State private var frequency = "1000"

    private var henries: Double? { Double(henriesText) }
    private var reactance: Double? {
        guard let l = henries, let f = Double(frequency) else { return nil }
        return InductorMath.reactance(henries: l, frequencyHz: f)
    }

    var body: some View {
        Form {
            Section("Inductor") {
                TextField("Inductance (H)", text: $henriesText)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                if let henries {
                    LabeledContent("Formatted", value: InductorMath.formatHenries(henries))
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section("Reactance") {
                TextField("Frequency (Hz)", text: $frequency)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                if let xl = reactance {
                    LabeledContent("XL", value: String(format: "%.6g Ω", xl))
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("XL = 2πfL. Example: 1 mH = 0.001 H.")
                    .font(.caption)
                    .foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Inductor")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
