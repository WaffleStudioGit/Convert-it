import SwiftUI
import ConvertCore

struct PCBTraceView: View {
    @State private var current = "1"
    @State private var thickness = "1"
    @State private var rise = "10"

    private var result: TraceWidthResult? {
        guard let i = Double(current), let oz = Double(thickness), let dt = Double(rise) else { return nil }
        return PCBTraceWidth.widthMils(currentAmps: i, thicknessOz: oz, tempRiseC: dt)
    }

    var body: some View {
        Form {
            Section("IPC-2221 (external approx.)") {
                TextField("Current (A)", text: $current).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField("Copper (oz)", text: $thickness).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField("Temp rise (°C)", text: $rise).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("Min width") {
                if let result {
                    LabeledContent("Width", value: String(format: "%.3g mil", result.widthMils))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Width", value: String(format: "%.3g mm", result.widthMm))
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive values").foregroundStyle(CIColor.secondary).listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("External copper estimate. Verify with your fab’s IPC calculator for production.")
                    .font(.caption).foregroundStyle(CIColor.tertiary).listRowBackground(CIColor.elevated)
            }
        }
        .toolChrome("PCB Trace Width")
    }
}
