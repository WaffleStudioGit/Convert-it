import SwiftUI
import ConvertCore

struct BatteryRuntimeView: View {
    @State private var capacity = "2000"
    @State private var load = "100"

    private var hours: Double? {
        guard let c = Double(capacity), let l = Double(load) else { return nil }
        return BatteryRuntime.hours(capacityMah: c, loadMa: l)
    }

    var body: some View {
        Form {
            Section("Battery") {
                TextField("Capacity (mAh)", text: $capacity)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                TextField("Load (mA)", text: $load)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
            }
            Section("Runtime") {
                if let hours {
                    LabeledContent("Hours", value: String(format: "%.4g h", hours))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Days", value: String(format: "%.4g d", hours / 24))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive capacity and load")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("Ideal estimate: t = capacity / load. Real packs are shorter under heavy load.")
                    .font(.caption)
                    .foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Battery Runtime")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
