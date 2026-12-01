import SwiftUI

struct ToolsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Circuits") {
                    toolLink("Ohm’s Law", "Solve V, I, R, and power", "bolt.fill") { OhmsLawView() }
                    toolLink("LED Resistor", "Series resistor from Vs, Vf, If", "lightbulb.fill") { LedResistorView() }
                    toolLink("LED String", "n LEDs in series → R", "lightbulb.2") { LEDStringView() }
                    toolLink("Voltage Divider", "Vin, R1, R2 → Vout", "slider.horizontal.3") { VoltageDividerView() }
                    toolLink("Current Divider", "Itotal, R1, R2 → I1, I2", "arrow.triangle.branch") { CurrentDividerView() }
                    toolLink("Resistor Network", "Quick series / parallel", "circle.grid.2x2") { ResistorNetworkView() }
                    toolLink("Wheatstone Bridge", "Vout and balance Rx", "circle.hexagongrid") { WheatstoneView() }
                    toolLink("Op-Amp Gain", "Inverting / non-inverting", "plus.forwardslash.minus") { OpAmpGainView() }
                    toolLink("Capacitor", "Code decode and reactance Xc", "memorychip") { CapacitorView() }
                    toolLink("Inductor", "XL = 2πfL", "waveform") { InductorView() }
                    toolLink("RC Time Constant", "τ, 3τ, 5τ", "timer") { RCTimeConstantView() }
                    toolLink("LC Resonance", "f₀ = 1/(2π√LC)", "antenna.radiowaves.left.and.right") { LCResonanceView() }
                    toolLink("RMS / Peak", "Sine, square, triangle", "chart.line.uptrend.xyaxis") { RMSPeakView() }
                    toolLink("PCB Trace Width", "IPC-2221 external approx.", "rectangle.split.3x1") { PCBTraceView() }
                    toolLink("Wire AWG", "Diameter, area, Ω/km", "line.3.horizontal") { WireAWGView() }
                    toolLink("Duty Cycle", "PWM high/low or f + %", "chart.bar.xaxis") { DutyCycleView() }
                    toolLink("Battery Runtime", "mAh ÷ mA → hours", "battery.100") { BatteryRuntimeView() }
                }

                Section("Math") {
                    toolLink("Percentage", "Of, change, increase", "percent") { PercentageView() }
                    toolLink("Decibel Gain", "Ratio ↔ dB (V or P)", "waveform.path") { DecibelView() }
                    toolLink("Frequency", "f ↔ T and wavelength", "metronome") { FrequencyPeriodView() }
                    toolLink("Number Base", "Bin · Oct · Dec · Hex", "number") { NumberBaseView() }
                    toolLink("RGB / Hex", "Color code conversion", "paintpalette") { RGBHexView() }
                    toolLink("Tip & Tax", "Bill totals with tip and tax", "dollarsign.circle") { TipTaxView() }
                }

                Section("Everyday") {
                    toolLink("BMI", "Metric or imperial", "figure.stand") { BMIView() }
                    toolLink("Fuel Economy", "L/100km ↔ MPG", "fuelpump") { FuelEconomyView() }
                    toolLink("Cooking Scale", "Scale recipe amounts", "fork.knife") { CookingScaleView() }
                }

                Section("Reference") {
                    toolLink("Constants", "Searchable physical constants", "function") { ConstantsView() }
                }
            }
            .gruvboxFormChrome()
            .navigationTitle("Tools")
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    @ViewBuilder
    private func toolLink<Dest: View>(
        _ title: String,
        _ subtitle: String,
        _ systemImage: String,
        @ViewBuilder destination: () -> Dest
    ) -> some View {
        NavigationLink(destination: destination) {
            ToolRow(title: title, subtitle: subtitle, systemImage: systemImage)
        }
        .listRowBackground(CIColor.elevated)
    }
}

struct ToolRow: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .foregroundStyle(CIColor.primary)
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(CIColor.secondary)
            }
        } icon: {
            Image(systemName: systemImage)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(CIColor.accent)
        }
    }
}

#Preview {
    ToolsView()
}
