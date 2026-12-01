import SwiftUI
import ConvertCore

struct OpAmpGainView: View {
    @State private var config: OpAmpConfig = .nonInverting
    @State private var rf = "9000"
    @State private var rg = "1000"

    private var gain: Double? {
        guard let a = Double(rf), let b = Double(rg) else { return nil }
        return OpAmpGain.gain(config: config, rFeedback: a, rGroundOrIn: b)
    }

    var body: some View {
        Form {
            Section {
                Picker("Topology", selection: $config) {
                    Text("Non-inverting").tag(OpAmpConfig.nonInverting)
                    Text("Inverting").tag(OpAmpConfig.inverting)
                }
                .pickerStyle(.segmented)
                .listRowBackground(CIColor.elevated)
            }
            Section("Resistors") {
                TextField("Rf (Ω)", text: $rf).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField(config == .nonInverting ? "Rg (Ω)" : "Rin (Ω)", text: $rg)
                    .keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("Gain") {
                if let gain {
                    LabeledContent("Av", value: String(format: "%.6g", gain))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("|Av| dB", value: String(format: "%.4g dB", 20 * log10(abs(gain))))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive resistors").foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text(config == .nonInverting ? "Av = 1 + Rf/Rg" : "Av = −Rf/Rin")
                    .font(.caption).foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .toolChrome("Op-Amp Gain")
    }
}
