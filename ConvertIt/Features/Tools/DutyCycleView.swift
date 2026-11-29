import SwiftUI
import ConvertCore

struct DutyCycleView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case times = "High / Low"
        case freq = "f + duty"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .freq
    @State private var high = "0.0002"
    @State private var low = "0.0008"
    @State private var frequency = "1000"
    @State private var duty = "20"

    private var result: DutyCycleResult? {
        switch mode {
        case .times:
            guard let h = Double(high), let l = Double(low) else { return nil }
            return DutyCycle.fromHighLow(highSeconds: h, lowSeconds: l)
        case .freq:
            guard let f = Double(frequency), let d = Double(duty) else { return nil }
            return DutyCycle.fromFrequency(dutyPercent: d, frequencyHz: f)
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
            if mode == .times {
                Section("Pulse times") {
                    field("High (s)", $high)
                    field("Low (s)", $low)
                }
            } else {
                Section("PWM") {
                    field("Frequency (Hz)", $frequency)
                    field("Duty (%)", $duty)
                }
            }
            Section("Result") {
                if let result {
                    LabeledContent("Duty", value: String(format: "%.4g%%", result.dutyPercent))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("High", value: String(format: "%.6g s", result.highTime))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Low", value: String(format: "%.6g s", result.lowTime))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Period", value: String(format: "%.6g s", result.period))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter valid inputs")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Duty Cycle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func field(_ title: String, _ text: Binding<String>) -> some View {
        TextField(title, text: text)
            .keyboardType(.decimalPad)
            .listRowBackground(CIColor.elevated)
    }
}
