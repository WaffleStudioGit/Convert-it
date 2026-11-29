import SwiftUI

struct ToolsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Circuits") {
                    NavigationLink {
                        OhmsLawView()
                    } label: {
                        ToolRow(
                            title: "Ohm’s Law",
                            subtitle: "Solve V, I, R, and power",
                            systemImage: "bolt.fill"
                        )
                    }
                    .listRowBackground(CIColor.elevated)

                    NavigationLink {
                        LedResistorView()
                    } label: {
                        ToolRow(
                            title: "LED Resistor",
                            subtitle: "Series resistor from Vs, Vf, If",
                            systemImage: "lightbulb.fill"
                        )
                    }
                    .listRowBackground(CIColor.elevated)
                }

                Section("Math") {
                    NavigationLink {
                        PercentageView()
                    } label: {
                        ToolRow(
                            title: "Percentage",
                            subtitle: "Of, change, increase",
                            systemImage: "percent"
                        )
                    }
                    .listRowBackground(CIColor.elevated)
                }

                Section("Reference") {
                    NavigationLink {
                        ConstantsView()
                    } label: {
                        ToolRow(
                            title: "Constants",
                            subtitle: "Searchable physical constants",
                            systemImage: "function"
                        )
                    }
                    .listRowBackground(CIColor.elevated)
                }
            }
            .gruvboxFormChrome()
            .navigationTitle("Tools")
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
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
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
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
