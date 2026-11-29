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
                    Spacer()
                    Text(format(constant))
                        .font(.body.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
                Text(constant.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if !constant.unit.isEmpty {
                    Text(constant.unit)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 2)
        }
        .searchable(text: $query, prompt: "Search constants")
        .navigationTitle("Constants")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func format(_ c: ScientificConstant) -> String {
        if abs(c.value) >= 1e5 || (abs(c.value) > 0 && abs(c.value) < 1e-3) {
            return String(format: "%.8g", c.value)
        }
        return UnitConverter.format(c.value)
    }
}
