import SwiftUI
import ConvertCore

/// Dual-field unit converter inspired by Apple Calculator’s Convert mode.
struct ConvertView: View {
    @State private var category: UnitCategory = .length
    @State private var fromUnitId: String = "m"
    @State private var toUnitId: String = "ft"
    @State private var fromText: String = "1"
    @FocusState private var focusedField: Bool

    private var units: [UnitDef] { UnitConverter.units(for: category) }

    private var fromValue: Double? {
        Double(fromText.replacingOccurrences(of: ",", with: "."))
    }

    private var toText: String {
        guard let value = fromValue,
              let result = try? UnitConverter.convert(
                value, from: fromUnitId, to: toUnitId, category: category
              )
        else { return "—" }
        return UnitConverter.format(result)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    categoryPicker

                    VStack(spacing: 12) {
                        valueCard(
                            title: "From",
                            text: fromText,
                            unitId: $fromUnitId,
                            isPrimary: true,
                            readOnly: false
                        )

                        Button {
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                                swapUnits()
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                                .font(.body.weight(.semibold))
                                .frame(width: 44, height: 44)
                                .background(CIColor.fill, in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Swap units")

                        valueCard(
                            title: "To",
                            text: toText,
                            unitId: $toUnitId,
                            isPrimary: false,
                            readOnly: true
                        )
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 16)
            }
            .background(CIColor.grouped)
            .navigationTitle("Convert")
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onChange(of: category) { _, newValue in
                let list = UnitConverter.units(for: newValue)
                fromUnitId = list.first?.id ?? fromUnitId
                toUnitId = list.dropFirst().first?.id ?? list.first?.id ?? toUnitId
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = false }
                }
            }
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(UnitCategory.allCases) { cat in
                    Button {
                        category = cat
                    } label: {
                        Label(cat.rawValue, systemImage: cat.systemImage)
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                cat == category ? CIColor.accent.opacity(0.22) : CIColor.fill,
                                in: Capsule()
                            )
                            .foregroundStyle(cat == category ? CIColor.accent : CIColor.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
        .accessibilityLabel("Unit category")
    }

    private func valueCard(
        title: String,
        text: String,
        unitId: Binding<String>,
        isPrimary: Bool,
        readOnly: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(CIColor.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 12) {
                if readOnly {
                    Text(text)
                        .font(AppTheme.resultFont)
                        .foregroundStyle(isPrimary ? CIColor.primary : CIColor.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .minimumScaleFactor(0.4)
                        .lineLimit(1)
                        .textSelection(.enabled)
                        .contentTransition(.numericText())
                } else {
                    TextField("0", text: $fromText)
                        .font(AppTheme.resultFont)
                        .keyboardType(.decimalPad)
                        .focused($focusedField)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Picker(title, selection: unitId) {
                    ForEach(units) { unit in
                        Text("\(unit.id) — \(unit.name)").tag(unit.id)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
            }

            Text(units.first(where: { $0.id == unitId.wrappedValue })?.name ?? "")
                .font(.footnote)
                .foregroundStyle(CIColor.tertiary)
        }
        .padding(16)
        .cardBackground()
    }

    private func swapUnits() {
        let previousTo = toText
        swap(&fromUnitId, &toUnitId)
        if previousTo != "—" {
            fromText = previousTo
        }
    }
}

#Preview {
    ConvertView()
}
