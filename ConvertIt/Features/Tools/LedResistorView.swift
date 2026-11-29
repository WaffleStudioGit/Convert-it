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
                TextField("LED forward voltage (V)", text: $forward)
                    .keyboardType(.decimalPad)
                TextField("Forward current (mA)", text: $currentMA)
                    .keyboardType(.decimalPad)
            }

            Section("Series resistor") {
                if let result {
                    LabeledContent("Resistance", value: ResistorCalculator.formatOhms(result.resistorOhms))
                    LabeledContent("Power", value: String(format: "%.3g W", result.powerWatts))
                    Text("Choose the next standard value at or above this resistance, and a resistor rated for at least twice the dissipation.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Enter valid supply, forward voltage, and current.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("LED Resistor")
        .navigationBarTitleDisplayMode(.inline)
    }
}
