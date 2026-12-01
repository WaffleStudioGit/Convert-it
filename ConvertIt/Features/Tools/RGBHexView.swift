import SwiftUI
import ConvertCore

struct RGBHexView: View {
    @State private var hex = "#FE8019"
    @State private var r = "254"
    @State private var g = "128"
    @State private var b = "25"

    private var fromHex: RGBColor? { RGBHex.fromHex(hex) }

    var body: some View {
        Form {
            Section("Hex → RGB") {
                TextField("#RRGGBB", text: $hex)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .listRowBackground(CIColor.elevated)
                if let c = fromHex {
                    LabeledContent("R", value: "\(c.r)").listRowBackground(CIColor.elevated)
                    LabeledContent("G", value: "\(c.g)").listRowBackground(CIColor.elevated)
                    LabeledContent("B", value: "\(c.b)").listRowBackground(CIColor.elevated)
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(red: Double(c.r)/255, green: Double(c.g)/255, blue: Double(c.b)/255))
                        .frame(height: 36)
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Invalid hex").foregroundStyle(CIColor.danger).listRowBackground(CIColor.elevated)
                }
            }
            Section("RGB → Hex") {
                TextField("R (0–255)", text: $r).keyboardType(.numberPad).listRowBackground(CIColor.elevated)
                TextField("G (0–255)", text: $g).keyboardType(.numberPad).listRowBackground(CIColor.elevated)
                TextField("B (0–255)", text: $b).keyboardType(.numberPad).listRowBackground(CIColor.elevated)
                if let ri = Int(r), let gi = Int(g), let bi = Int(b) {
                    Text(RGBHex.toHex(r: ri, g: gi, b: bi))
                        .font(.body.monospaced())
                        .foregroundStyle(CIColor.highlight)
                        .textSelection(.enabled)
                        .listRowBackground(CIColor.elevated)
                }
            }
        }
        .toolChrome("RGB / Hex")
    }
}
