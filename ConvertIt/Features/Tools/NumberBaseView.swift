import SwiftUI
import ConvertCore

struct NumberBaseView: View {
    @State private var fromBase: NumberBase = .decimal
    @State private var input = "255"

    private var value: UInt64? {
        NumberBaseConverter.parse(input, base: fromBase)
    }

    var body: some View {
        Form {
            Section("Input") {
                Picker("From base", selection: $fromBase) {
                    ForEach(NumberBase.allCases) { Text($0.title).tag($0) }
                }
                .listRowBackground(CIColor.elevated)
                TextField("Value", text: $input)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .listRowBackground(CIColor.elevated)
            }
            Section("Converted") {
                ForEach(NumberBase.allCases) { base in
                    LabeledContent(base.title) {
                        Text(value.map { NumberBaseConverter.format($0, base: base) } ?? "—")
                            .font(.body.monospaced())
                            .foregroundStyle(CIColor.highlight)
                            .textSelection(.enabled)
                    }
                    .listRowBackground(CIColor.elevated)
                }
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Number Base")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
