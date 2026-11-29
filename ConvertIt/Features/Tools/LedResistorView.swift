import SwiftUI
import ConvertCore

struct LedResistorView: View {
    @State private var supply = "5"
    @State private var forward = "2.0"
    @State private var currentMA = "20"

    private var result: LedResistorResult? {
        guard let vs = Double(supply),
              let vf = Double(forward),
              let ma = Double(currentMA),
              ma > 0 else { return nil }
        return LedHelper.calculate(
            supplyVolts: vs,
            forwardVolts: vf,
            forwardCurrentAmps: ma / 1000
        )
    }

    var body: some View {
        Form {
            Section("LED circuit") {
                TextField("Supply voltage (V)", text: $supply)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                TextField("LED forward voltage (V)", text: $forward)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                TextField("Forward current (mA)", text: $currentMA)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
            }

            Section("Series resistor") {
                if let result {
                    LabeledContent("Resistance", value: ResistorCalculator.formatOhms(result.resistorOhms))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Power", value: String(format: "%.3g W", result.powerWatts))
                        .listRowBackground(CIColor.elevated)
                    Text("Choose the next standard value at or above this resistance, and a resistor rated for at least twice the dissipation.")
                        .font(.footnote)
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter valid supply, forward voltage, and current.")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("LED Resistor")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
