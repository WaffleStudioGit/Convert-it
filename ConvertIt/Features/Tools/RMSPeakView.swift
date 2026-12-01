import SwiftUI
import ConvertCore

struct RMSPeakView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case fromPeak = "From peak"
        case fromRMS = "From RMS"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .fromPeak
    @State private var kind: WaveformKind = .sine
    @State private var value = "10"

    private var result: RMSPeakResult? {
        guard let x = Double(value) else { return nil }
        return mode == .fromPeak ? RMSPeak.fromPeak(x, kind: kind) : RMSPeak.fromRMS(x, kind: kind)
    }

    var body: some View {
        Form {
            Section {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(CIColor.elevated)
                Picker("Waveform", selection: $kind) {
                    Text("Sine").tag(WaveformKind.sine)
                    Text("Square").tag(WaveformKind.square)
                    Text("Triangle").tag(WaveformKind.triangle)
                }
                .listRowBackground(CIColor.elevated)
            }
            Section(mode == .fromPeak ? "Peak (V)" : "RMS (V)") {
                TextField("Value", text: $value).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("Converted") {
                if let result {
                    LabeledContent("RMS", value: String(format: "%.6g", result.rms)).listRowBackground(CIColor.elevated)
                    LabeledContent("Peak", value: String(format: "%.6g", result.peak)).listRowBackground(CIColor.elevated)
                    LabeledContent("Peak-to-peak", value: String(format: "%.6g", result.peakToPeak)).listRowBackground(CIColor.elevated)
                    LabeledContent("|Average|", value: String(format: "%.6g", result.averageAbs)).listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter a positive value").foregroundStyle(CIColor.secondary).listRowBackground(CIColor.elevated)
                }
            }
        }
        .toolChrome("RMS / Peak")
    }
}
