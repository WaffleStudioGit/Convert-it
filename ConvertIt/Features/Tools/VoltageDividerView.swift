import SwiftUI
import ConvertCore

struct VoltageDividerView: View {
    @State private var vin = "12"
    @State private var r1 = "10000"
    @State private var r2 = "10000"

    private var result: VoltageDividerResult? {
        guard let v = Double(vin), let a = Double(r1), let b = Double(r2), a >= 0, b >= 0 else { return nil }
        return VoltageDivider.output(vin: v, r1: a, r2: b)
    }

    var body: some View {
        Form {
            Section("Inputs") {
                field("Vin (V)", $vin)
                field("R1 (Ω) top", $r1)
                field("R2 (Ω) to ground", $r2)
            }
            Section("Output") {
                if let result {
                    LabeledContent("Vout", value: String(format: "%.6g V", result.vout))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Ratio R2/(R1+R2)", value: String(format: "%.4g", result.ratio))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter valid Vin, R1, and R2")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("Vout = Vin × R2 / (R1 + R2)")
                    .font(.caption)
                    .foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Voltage Divider")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func field(_ title: String, _ text: Binding<String>) -> some View {
        TextField(title, text: text)
            .keyboardType(.decimalPad)
            .listRowBackground(CIColor.elevated)
    }
}
