import SwiftUI
import ConvertCore

struct WheatstoneView: View {
    @State private var vin = "5"
    @State private var r1 = "1000"
    @State private var r2 = "1000"
    @State private var r3 = "1000"
    @State private var rx = "1000"

    private var result: WheatstoneResult? {
        guard let v = Double(vin), let a = Double(r1), let b = Double(r2),
              let c = Double(r3), let x = Double(rx) else { return nil }
        return Wheatstone.calculate(vin: v, r1: a, r2: b, r3: c, rx: x)
    }

    var body: some View {
        Form {
            Section("Bridge") {
                field("Vin (V)", $vin)
                field("R1 (Ω)", $r1)
                field("R2 (Ω)", $r2)
                field("R3 (Ω)", $r3)
                field("Rx (Ω)", $rx)
            }
            Section("Result") {
                if let result {
                    LabeledContent("Vout", value: String(format: "%.6g V", result.vout))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Rx for balance", value: String(format: "%.6g Ω", result.balancedRx))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive values").foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("Balance when Rx = R3·(R2/R1). Vout = Vin·(Rx/(R3+Rx) − R2/(R1+R2)).")
                    .font(.caption).foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .toolChrome("Wheatstone Bridge")
    }

    private func field(_ title: String, _ text: Binding<String>) -> some View {
        TextField(title, text: text).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
    }
}
