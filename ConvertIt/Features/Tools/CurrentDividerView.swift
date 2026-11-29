import SwiftUI
import ConvertCore

struct CurrentDividerView: View {
    @State private var total = "1"
    @State private var r1 = "100"
    @State private var r2 = "100"

    private var result: CurrentDividerResult? {
        guard let i = Double(total), let a = Double(r1), let b = Double(r2), a > 0, b > 0 else { return nil }
        return CurrentDivider.split(totalAmps: i, r1: a, r2: b)
    }

    var body: some View {
        Form {
            Section("Inputs") {
                field("Itotal (A)", $total)
                field("R1 (Ω)", $r1)
                field("R2 (Ω)", $r2)
            }
            Section("Branch currents") {
                if let result {
                    LabeledContent("I1 through R1", value: String(format: "%.6g A", result.i1))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("I2 through R2", value: String(format: "%.6g A", result.i2))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive Itotal, R1, and R2")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("I1 = Itotal × R2/(R1+R2) · I2 = Itotal × R1/(R1+R2)")
                    .font(.caption)
                    .foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Current Divider")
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
