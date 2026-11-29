import SwiftUI
import ConvertCore

struct ResistorView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case colorsToOhms = "Bands → Ω"
        case ohmsToColors = "Ω → Bands"
        case network = "Series / Parallel"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .colorsToOhms
    @State private var bandCount = 4
    @State private var bands: [BandColor] = [.brown, .black, .red, .gold]
    @State private var editingBand: Int?
    @State private var ohmsText = "4.7k"
    @State private var tolerance = 5.0
    @State private var preferFiveBand = false
    @State private var networkMode = 0
    @State private var networkValues: [String] = ["100", "220", "330"]
    @State private var newNetworkValue = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Mode", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)

                    switch mode {
                    case .colorsToOhms: colorsToOhmsSection
                    case .ohmsToColors: ohmsToColorsSection
                    case .network: networkSection
                    }
                }
                .padding(.vertical, 12)
            }
            .background(CIColor.grouped)
            .navigationTitle("Resistor")
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onChange(of: bandCount) { _, newValue in resizeBands(to: newValue) }
            .sheet(item: bandEditItem) { item in
                bandPickerSheet(index: item.id)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .preferredColorScheme(.dark)
            }
        }
    }

    private var bandEditItem: Binding<IdentifiedIndex?> {
        Binding(
            get: { editingBand.map(IdentifiedIndex.init) },
            set: { editingBand = $0?.id }
        )
    }

    // MARK: - Bands → Ω

    private var colorsToOhmsSection: some View {
        VStack(spacing: 14) {
            resultHero

            ResistorBodyView(bands: bands, selectedIndex: editingBand) { index in
                editingBand = index
            }

            Text("Tap a band to change its color")
                .font(.caption)
                .foregroundStyle(CIColor.tertiary)

            Picker("Bands", selection: $bandCount) {
                Text("4-band").tag(4)
                Text("5-band").tag(5)
                Text("6-band").tag(6)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)

            bandSummaryRow
                .padding(.horizontal, 16)
        }
    }

    private var resultHero: some View {
        Group {
            if let value = try? ResistorCalculator.fromBands(bands) {
                VStack(spacing: 4) {
                    Text(ResistorCalculator.format(value))
                        .font(.system(size: 34, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(CIColor.primary)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .textSelection(.enabled)
                    if let tol = value.tolerancePercent {
                        let lo = value.ohms * (1 - tol / 100)
                        let hi = value.ohms * (1 + tol / 100)
                        Text("\(ResistorCalculator.formatOhms(lo)) – \(ResistorCalculator.formatOhms(hi))")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(CIColor.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
            } else {
                Text("Invalid band combination")
                    .foregroundStyle(CIColor.danger)
            }
        }
    }

    private var bandSummaryRow: some View {
        HStack(spacing: 8) {
            ForEach(bands.indices, id: \.self) { index in
                Button {
                    editingBand = index
                } label: {
                    VStack(spacing: 6) {
                        BandSwatch(color: bands[index], size: 26, selected: editingBand == index)
                        Text(shortBandLabel(index))
                            .font(.caption2)
                            .foregroundStyle(CIColor.tertiary)
                            .lineLimit(1)
                        Text(bands[index].displayName)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(CIColor.secondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(CIColor.elevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Ω → Bands

    private var ohmsToColorsSection: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Resistance")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(CIColor.secondary)
                TextField("e.g. 4.7k or 4700", text: $ohmsText)
                    .keyboardType(.numbersAndPunctuation)
                    .font(AppTheme.resultFont)
                    .foregroundStyle(CIColor.primary)
                Picker("Tolerance", selection: $tolerance) {
                    Text("±1%").tag(1.0)
                    Text("±2%").tag(2.0)
                    Text("±5%").tag(5.0)
                    Text("±10%").tag(10.0)
                }
                .pickerStyle(.segmented)
                Toggle("Prefer 5-band", isOn: $preferFiveBand)
                    .tint(CIColor.accent)
            }
            .padding(16)
            .cardBackground()
            .padding(.horizontal, 16)

            if let encoding = encoded {
                ResistorBodyView(bands: encoding.bands)
                Text(ResistorCalculator.format(encoding.value))
                    .font(AppTheme.resultFont)
                    .monospacedDigit()
                    .foregroundStyle(CIColor.primary)
                    .textSelection(.enabled)
                HStack(spacing: 8) {
                    ForEach(Array(encoding.bands.enumerated()), id: \.offset) { _, band in
                        VStack(spacing: 6) {
                            BandSwatch(color: band, size: 24)
                            Text(band.displayName)
                                .font(.caption2)
                                .foregroundStyle(CIColor.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 16)
                if let parsed = parseOhmsInput(), abs(parsed - encoding.value.ohms) / parsed > 0.02 {
                    Text("Nearest encoding — input wasn’t an exact match.")
                        .font(.caption)
                        .foregroundStyle(CIColor.tertiary)
                }
            } else {
                Text("Enter a positive resistance (supports k / M suffixes).")
                    .font(.subheadline)
                    .foregroundStyle(CIColor.secondary)
                    .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Series / Parallel

    private var networkSection: some View {
        VStack(spacing: 14) {
            Picker("Network", selection: $networkMode) {
                Text("Series").tag(0)
                Text("Parallel").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)

            VStack(spacing: 8) {
                ForEach(networkValues.indices, id: \.self) { index in
                    HStack {
                        Text("R\(index + 1)")
                            .foregroundStyle(CIColor.secondary)
                            .frame(width: 28, alignment: .leading)
                        TextField("Ω", text: $networkValues[index])
                            .keyboardType(.decimalPad)
                            .font(.body.monospacedDigit())
                        Text("Ω")
                            .foregroundStyle(CIColor.tertiary)
                        Button(role: .destructive) {
                            networkValues.remove(at: index)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .foregroundStyle(CIColor.danger)
                        }
                        .disabled(networkValues.count <= 1)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(CIColor.elevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                HStack {
                    TextField("Add Ω", text: $newNetworkValue)
                        .keyboardType(.decimalPad)
                    Button("Add") {
                        let trimmed = newNetworkValue.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        networkValues.append(trimmed)
                        newNetworkValue = ""
                    }
                    .foregroundStyle(CIColor.accent)
                    .disabled(newNetworkValue.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(CIColor.fill.opacity(0.5), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.horizontal, 16)

            let values = networkValues.compactMap { Double($0) }.filter { $0 > 0 }
            VStack(alignment: .leading, spacing: 6) {
                if values.isEmpty {
                    Text("Add at least one resistance")
                        .foregroundStyle(CIColor.secondary)
                } else {
                    let result = networkMode == 0
                        ? ResistorCalculator.series(values)
                        : ResistorCalculator.parallel(values)
                    Text(ResistorCalculator.formatOhms(result))
                        .font(AppTheme.resultFont)
                        .monospacedDigit()
                        .foregroundStyle(CIColor.primary)
                        .textSelection(.enabled)
                    Text(networkMode == 0
                         ? "Series: R = R1 + R2 + …"
                         : "Parallel: 1/R = 1/R1 + 1/R2 + …")
                        .font(.caption)
                        .foregroundStyle(CIColor.tertiary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .cardBackground()
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Sheet

    private func bandPickerSheet(index: Int) -> some View {
        NavigationStack {
            ScrollView {
                ColorSwatchGrid(
                    colors: allowedColors(for: index),
                    selected: bands[index]
                ) { color in
                    bands[index] = color
                    editingBand = nil
                }
                .padding(.top, 8)
            }
            .background(CIColor.grouped)
            .navigationTitle(bandLabel(index))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { editingBand = nil }
                        .foregroundStyle(CIColor.accent)
                }
            }
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Helpers

    private var encoded: BandEncoding? {
        guard let ohms = parseOhmsInput() else { return nil }
        return try? ResistorCalculator.toBands(
            ohms: ohms,
            tolerancePercent: tolerance,
            preferFiveBand: preferFiveBand
        )
    }

    private func parseOhmsInput() -> Double? {
        var s = ohmsText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        s = s.replacingOccurrences(of: ",", with: ".")
        var mult = 1.0
        if s.hasSuffix("m") && !s.hasSuffix("mm") {
            // mega if capital M handled below; trailing m as milli is rare for resistors — treat M/k
        }
        if s.hasSuffix("meg") {
            mult = 1e6
            s = String(s.dropLast(3))
        } else if s.hasSuffix("m") {
            mult = 1e6
            s = String(s.dropLast())
        } else if s.hasSuffix("k") {
            mult = 1e3
            s = String(s.dropLast())
        }
        guard let v = Double(s), v > 0 else { return nil }
        return v * mult
    }

    private func bandLabel(_ index: Int) -> String {
        switch bands.count {
        case 4: return ["1st digit", "2nd digit", "Multiplier", "Tolerance"][index]
        case 5: return ["1st digit", "2nd digit", "3rd digit", "Multiplier", "Tolerance"][index]
        case 6: return ["1st digit", "2nd digit", "3rd digit", "Multiplier", "Tolerance", "Temp. coeff."][index]
        default: return "Band \(index + 1)"
        }
    }

    private func shortBandLabel(_ index: Int) -> String {
        switch bands.count {
        case 4: return ["D1", "D2", "×", "Tol"][index]
        case 5: return ["D1", "D2", "D3", "×", "Tol"][index]
        case 6: return ["D1", "D2", "D3", "×", "Tol", "ppm"][index]
        default: return "B\(index + 1)"
        }
    }

    private func allowedColors(for index: Int) -> [BandColor] {
        let isMultiplier: Bool = {
            switch bands.count {
            case 4: return index == 2
            case 5, 6: return index == 3
            default: return false
            }
        }()
        let isTolerance: Bool = {
            switch bands.count {
            case 4: return index == 3
            case 5, 6: return index == 4
            default: return false
            }
        }()
        let isTemp = bands.count == 6 && index == 5

        if isMultiplier { return BandColor.allCases }
        if isTolerance { return [.brown, .red, .green, .blue, .violet, .grey, .gold, .silver] }
        if isTemp { return [.black, .brown, .red, .orange, .yellow, .blue, .violet, .grey] }
        return BandColor.allCases.filter { $0.digit != nil }
    }

    private func resizeBands(to count: Int) {
        guard bands.count != count else { return }
        switch count {
        case 5: bands = [.brown, .black, .black, .brown, .brown]
        case 6: bands = [.brown, .black, .black, .brown, .brown, .brown]
        default: bands = [.brown, .black, .red, .gold]
        }
    }
}

private struct IdentifiedIndex: Identifiable {
    let id: Int
}

#Preview {
    ResistorView()
        .preferredColorScheme(.dark)
}
