import SwiftUI
import ConvertCore

struct FrequencyPeriodView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case fToT = "f → T"
        case tToF = "T → f"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .fToT
    @State private var input = "1000"

    private var outputLines: [(String, String)] {
        guard let x = Double(input), x > 0 else { return [] }
        switch mode {
        case .fToT:
            let t = FrequencyPeriod.period(fromFrequencyHz: x) ?? 0
            let wl = FrequencyPeriod.wavelengthMeters(frequencyHz: x) ?? 0
            return [
                ("Period", String(format: "%.6g s", t)),
                ("Wavelength (c)", String(format: "%.6g m", wl))
            ]
        case .tToF:
            let f = FrequencyPeriod.frequency(fromPeriodSeconds: x) ?? 0
            let wl = FrequencyPeriod.wavelengthMeters(frequencyHz: f) ?? 0
            return [
                ("Frequency", String(format: "%.6g Hz", f)),
                ("Wavelength (c)", String(format: "%.6g m", wl))
            ]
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
            Section(mode == .fToT ? "Frequency (Hz)" : "Period (s)") {
                TextField("Value", text: $input)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
            }
            Section("Result") {
                if outputLines.isEmpty {
                    Text("Enter a positive value")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                } else {
                    ForEach(outputLines, id: \.0) { row in
                        LabeledContent(row.0, value: row.1)
                            .listRowBackground(CIColor.elevated)
                    }
                }
            }
            Section {
                Text("T = 1/f · λ = c/f (c = 299 792 458 m/s)")
                    .font(.caption)
                    .foregroundStyle(CIColor.tertiary)
                    .listRowBackground(CIColor.elevated)
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Frequency")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
