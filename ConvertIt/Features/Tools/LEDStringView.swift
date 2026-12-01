import SwiftUI
import ConvertCore

struct LEDStringView: View {
    @State private var supply = "12"
    @State private var count = "3"
    @State private var vf = "2.0"
    @State private var ma = "20"

    private var result: LEDStringResult? {
        guard let vs = Double(supply), let n = Int(count), let v = Double(vf), let i = Double(ma) else { return nil }
        return LEDString.seriesResistor(
            supplyVolts: vs,
            ledCount: n,
            forwardVolts: v,
            forwardCurrentAmps: i / 1000
        )
    }

    var body: some View {
        Form {
            Section("Series LED string") {
                TextField("Supply (V)", text: $supply).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField("LED count", text: $count).keyboardType(.numberPad).listRowBackground(CIColor.elevated)
                TextField("Vf each (V)", text: $vf).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField("If (mA)", text: $ma).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("Series resistor") {
                if let result {
                    LabeledContent("R", value: ResistorCalculator.formatOhms(result.resistorOhms))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Power", value: String(format: "%.3g W", result.powerWatts))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Need Vs > n·Vf and positive current")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("R = (Vs − n·Vf) / If — distinct from the single-LED helper.")
                    .font(.caption).foregroundStyle(CIColor.tertiary).listRowBackground(CIColor.elevated)
            }
        }
        .toolChrome("LED String")
    }
}
