import SwiftUI
import ConvertCore

struct ConstantsView: View {
    @State private var query = ""

    private var filtered: [ScientificConstant] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return ConstantsCatalog.all }
        return ConstantsCatalog.all.filter {
            $0.name.localizedCaseInsensitiveContains(q)
                || $0.symbol.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        List(filtered) { constant in
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(constant.symbol)
                        .font(.headline.monospaced())
                        .foregroundStyle(CIColor.highlight)
                    Spacer()
                    Text(format(constant))
                        .font(.body.monospacedDigit())
                        .foregroundStyle(CIColor.secondary)
                        .textSelection(.enabled)
                }
                Text(constant.name)
                    .font(.subheadline)
                    .foregroundStyle(CIColor.secondary)
                if !constant.unit.isEmpty {
                    Text(constant.unit)
                        .font(.caption)
                        .foregroundStyle(CIColor.tertiary)
                }
            }
            .padding(.vertical, 2)
            .listRowBackground(CIColor.elevated)
        }
        .gruvboxFormChrome()
        .searchable(text: $query, prompt: "Search constants")
        .navigationTitle("Constants")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func format(_ c: ScientificConstant) -> String {
        if abs(c.value) >= 1e5 || (abs(c.value) > 0 && abs(c.value) < 1e-3) {
            return String(format: "%.8g", c.value)
        }
        return UnitConverter.format(c.value)
    }
}
