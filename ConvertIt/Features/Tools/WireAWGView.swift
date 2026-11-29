import SwiftUI
import ConvertCore

struct WireAWGView: View {
    @State private var gauge = 24

    private var info: AWGInfo? { WireAWG.info(gauge: gauge) }

    var body: some View {
        Form {
            Section("Gauge") {
                Picker("AWG", selection: $gauge) {
                    ForEach(WireAWG.commonGauges, id: \.self) { g in
                        Text("AWG \(g)").tag(g)
                    }
                }
                .listRowBackground(CIColor.elevated)
            }
            if let info {
                Section("Solid copper @ 20 °C") {
                    LabeledContent("Diameter", value: String(format: "%.4g mm", info.diameterMm))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Area", value: String(format: "%.4g mm²", info.areaMm2))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Resistance", value: String(format: "%.4g Ω/km", info.ohmsPerKm))
                        .listRowBackground(CIColor.elevated)
                    LabeledContent("Ω / 1000 ft", value: String(format: "%.4g", info.ohmsPerKm * 0.3048))
                        .listRowBackground(CIColor.elevated)
                }
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Wire AWG")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
