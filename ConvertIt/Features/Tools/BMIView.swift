import SwiftUI
import ConvertCore

struct BMIView: View {
    private enum Unit: String, CaseIterable, Identifiable {
        case metric = "Metric"
        case imperial = "Imperial"
        var id: String { rawValue }
    }

    @State private var unit: Unit = .metric
    @State private var weight = "70"
    @State private var height = "175"

    private var result: BMIResult? {
        guard let w = Double(weight), let h = Double(height) else { return nil }
        switch unit {
        case .metric: return BMI.calculate(weightKg: w, heightM: h / 100)
        case .imperial: return BMI.fromImperial(weightLb: w, heightIn: h)
        }
    }

    var body: some View {
        Form {
            Section {
                Picker("Units", selection: $unit) {
                    ForEach(Unit.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(CIColor.elevated)
            }
            Section("Body") {
                TextField(unit == .metric ? "Weight (kg)" : "Weight (lb)", text: $weight)
                    .keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField(unit == .metric ? "Height (cm)" : "Height (in)", text: $height)
                    .keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("BMI") {
                if let result {
                    LabeledContent("BMI", value: String(format: "%.2f", result.bmi))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Category", value: result.category)
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive weight and height").foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
        }
        .toolChrome("BMI")
    }
}
