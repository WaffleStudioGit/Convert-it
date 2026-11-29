import SwiftUI
import ConvertCore

struct PercentageView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case percentOf = "% of"
        case whatPercent = "is what %"
        case change = "change"
        case adjust = "± %"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .percentOf
    @State private var a = "25"
    @State private var b = "200"

    private var output: String {
        guard let x = Double(a), let y = Double(b) else { return "—" }
        switch mode {
        case .percentOf:
            return UnitConverter.format(Percentage.of(x, of: y))
        case .whatPercent:
            return String(format: "%.6g%%", Percentage.whatPercent(part: x, whole: y))
        case .change:
            return String(format: "%.6g%%", Percentage.change(from: x, to: y))
        case .adjust:
            return UnitConverter.format(Percentage.increase(x, byPercent: y))
        }
    }

    var body: some View {
        Form {
            Section {
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section(inputsTitle) {
                TextField(firstLabel, text: $a)
                    .keyboardType(.decimalPad)
                TextField(secondLabel, text: $b)
                    .keyboardType(.decimalPad)
            }

            Section("Result") {
                Text(output)
                    .font(AppTheme.resultFont)
                    .textSelection(.enabled)
            }
        }
        .navigationTitle("Percentage")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var inputsTitle: String {
        switch mode {
        case .percentOf: return "What is A% of B?"
        case .whatPercent: return "A is what percent of B?"
        case .change: return "Percent change from A to B"
        case .adjust: return "Increase A by B%"
        }
    }

    private var firstLabel: String {
        switch mode {
        case .percentOf: return "Percent"
        case .whatPercent: return "Part"
        case .change: return "From"
        case .adjust: return "Value"
        }
    }

    private var secondLabel: String {
        switch mode {
        case .percentOf: return "Of value"
        case .whatPercent: return "Whole"
        case .change: return "To"
        case .adjust: return "Percent"
        }
    }
}
