import SwiftUI
import ConvertCore

struct RCTimeConstantView: View {
    @State private var r = "10000"
    @State private var c = "0.000001"

    private var result: RCTimeResult? {
        guard let ohms = Double(r), let farads = Double(c) else { return nil }
        return RCTimeConstant.calculate(ohms: ohms, farads: farads)
    }

    var body: some View {
        Form {
            Section("RC") {
                field("R (Ω)", $r)
                field("C (F)", $c)
            }
            Section("Time constants") {
                if let result {
                    row("τ = RC", String(format: "%.6g s", result.tau))
                    row("~63% (1τ)", String(format: "%.6g s", result.t63))
                    row("~95% (3τ)", String(format: "%.6g s", result.t95))
                    row("~99% (5τ)", String(format: "%.6g s", result.t99))
                } else {
                    Text("Enter positive R and C").foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("τ = R·C. After 5τ the step response is within ~1%.")
                    .font(.caption).foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .toolChrome("RC Time Constant")
    }

    private func field(_ title: String, _ text: Binding<String>) -> some View {
        TextField(title, text: text).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
    }

    private func row(_ title: String, _ value: String) -> some View {
        LabeledContent(title, value: value).listRowBackground(CIColor.elevated)
    }
}
