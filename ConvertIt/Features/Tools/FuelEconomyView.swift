import SwiftUI
import ConvertCore

struct FuelEconomyView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case lToMpg = "L/100km → MPG"
        case mpgToL = "MPG → L/100km"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .lToMpg
    @State private var input = "8"

    private var outputs: [(String, String)] {
        guard let x = Double(input), x > 0 else { return [] }
        switch mode {
        case .lToMpg:
            let mpg = FuelEconomy.mpg(fromLPer100km: x) ?? 0
            let kpl = FuelEconomy.kmPerLiter(fromLPer100km: x) ?? 0
            return [("MPG (US)", String(format: "%.4g", mpg)), ("km/L", String(format: "%.4g", kpl))]
        case .mpgToL:
            let l = FuelEconomy.lPer100km(fromMPG: x) ?? 0
            let kpl = FuelEconomy.kmPerLiter(fromLPer100km: l) ?? 0
            return [("L/100km", String(format: "%.4g", l)), ("km/L", String(format: "%.4g", kpl))]
        }
    }

    var body: some View {
        Form {
            Section {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(CIColor.elevated)
            }
            Section(mode == .lToMpg ? "L/100km" : "MPG") {
                TextField("Value", text: $input).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("Converted") {
                if outputs.isEmpty {
                    Text("Enter a positive value").foregroundStyle(CIColor.secondary).listRowBackground(CIColor.elevated)
                } else {
                    ForEach(outputs, id: \.0) { row in
                        LabeledContent(row.0, value: row.1).listRowBackground(CIColor.elevated)
                    }
                }
            }
        }
        .toolChrome("Fuel Economy")
    }
}
