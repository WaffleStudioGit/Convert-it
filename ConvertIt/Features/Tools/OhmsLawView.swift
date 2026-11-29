import SwiftUI
import ConvertCore

struct OhmsLawView: View {
    @State private var volts = ""
    @State private var amps = ""
    @State private var ohms = ""
    @State private var result: OhmsLawResult?
    @State private var errorText: String?

    var body: some View {
        Form {
            Section("Enter any two") {
                field("Volts (V)", text: $volts)
                field("Amps (A)", text: $amps)
                field("Ohms (Ω)", text: $ohms)
                Button("Solve") { solve() }
            }

            if let result {
                Section("Result") {
                    row("Voltage", result.volts.map { String(format: "%.6g V", $0) })
                    row("Current", result.amps.map { String(format: "%.6g A", $0) })
                    row("Resistance", result.ohms.map { String(format: "%.6g Ω", $0) })
                    row("Power", result.watts.map { String(format: "%.6g W", $0) })
                }
            }

            if let errorText {
                Section {
                    Text(errorText).foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Ohm’s Law")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .keyboardType(.decimalPad)
    }

    private func row(_ title: String, _ value: String?) -> some View {
        LabeledContent(title, value: value ?? "—")
    }

    private func solve() {
        errorText = nil
        do {
            result = try OhmsLaw.solve(
                volts: Double(volts),
                amps: Double(amps),
                ohms: Double(ohms)
            )
        } catch {
            result = nil
            errorText = error.localizedDescription
        }
    }
}
