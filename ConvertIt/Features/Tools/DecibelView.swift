import SwiftUI
import ConvertCore

struct DecibelView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case ratioToDb = "Ratio → dB"
        case dbToRatio = "dB → Ratio"
        var id: String { rawValue }
    }

    private enum Kind: String, CaseIterable, Identifiable {
        case voltage = "Voltage (20 log)"
        case power = "Power (10 log)"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .ratioToDb
    @State private var kind: Kind = .voltage
    @State private var input = "10"

    private var output: String {
        guard let x = Double(input) else { return "—" }
        switch mode {
        case .ratioToDb:
            let db = kind == .voltage ? Decibel.voltageGainDb(ratio: x) : Decibel.powerGainDb(ratio: x)
            return db.map { String(format: "%.6g dB", $0) } ?? "—"
        case .dbToRatio:
            let r = kind == .voltage ? Decibel.voltageRatio(fromDb: x) : Decibel.powerRatio(fromDb: x)
            return String(format: "%.6g×", r)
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
                Picker("Type", selection: $kind) {
                    ForEach(Kind.allCases) { Text($0.rawValue).tag($0) }
                }
                .listRowBackground(CIColor.elevated)
            }
            Section(mode == .ratioToDb ? "Linear ratio" : "Decibels") {
                TextField(mode == .ratioToDb ? "Ratio" : "dB", text: $input)
                    .keyboardType(.numbersAndPunctuation)
                    .listRowBackground(CIColor.elevated)
            }
            Section("Result") {
                Text(output)
                    .font(AppTheme.resultFont)
                    .foregroundStyle(CIColor.primary)
                    .textSelection(.enabled)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Decibel Gain")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
