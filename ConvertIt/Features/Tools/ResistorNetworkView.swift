import SwiftUI
import ConvertCore

struct ResistorNetworkView: View {
    @State private var isParallel = true
    @State private var values = ["100", "220", "330"]
    @State private var draft = ""

    private var ohms: [Double] {
        values.compactMap { Double($0) }.filter { $0 > 0 }
    }

    private var result: Double? {
        isParallel ? ResistorNetworkQuick.parallel(ohms) : ResistorNetworkQuick.series(ohms)
    }

    var body: some View {
        Form {
            Section {
                Picker("Network", selection: $isParallel) {
                    Text("Parallel").tag(true)
                    Text("Series").tag(false)
                }
                .pickerStyle(.segmented)
                .listRowBackground(CIColor.elevated)
            }
            Section("Resistances (Ω)") {
                ForEach(values.indices, id: \.self) { i in
                    HStack {
                        TextField("R\(i + 1)", text: $values[i]).keyboardType(.decimalPad)
                        Button(role: .destructive) { values.remove(at: i) } label: {
                            Image(systemName: "minus.circle.fill").foregroundStyle(CIColor.danger)
                        }
                        .disabled(values.count <= 1)
                    }
                    .listRowBackground(CIColor.elevated)
                }
                HStack {
                    TextField("Add Ω", text: $draft).keyboardType(.decimalPad)
                    Button("Add") {
                        let t = draft.trimmingCharacters(in: .whitespaces)
                        guard !t.isEmpty else { return }
                        values.append(t)
                        draft = ""
                    }
                    .foregroundStyle(CIColor.accent)
                }
                .listRowBackground(CIColor.elevated)
            }
            Section("Equivalent") {
                if let result {
                    Text(ResistorCalculator.formatOhms(result))
                        .font(AppTheme.resultFont)
                        .foregroundStyle(CIColor.primary)
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Add positive values").foregroundStyle(CIColor.secondary).listRowBackground(CIColor.elevated)
                }
            }
        }
        .toolChrome("Resistor Network")
    }
}
