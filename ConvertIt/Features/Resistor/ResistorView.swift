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
    @State private var ohmsText = "1000"
    @State private var tolerance = 5.0
    @State private var preferFiveBand = false
    @State private var networkMode = 0 // 0 series 1 parallel
    @State private var networkInputs = "100, 220, 330"
    @State private var encodeError: String?
    @State private var decodeError: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Picker("Mode", selection: $mode) {
                        ForEach(Mode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    switch mode {
                    case .colorsToOhms:
                        colorsToOhmsSection
                    case .ohmsToColors:
                        ohmsToColorsSection
                    case .network:
                        networkSection
                    }
                }
                .padding(.vertical)
            }
            .background(CIColor.grouped)
            .navigationTitle("Resistor")
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onChange(of: bandCount) { _, newValue in
                resizeBands(to: newValue)
            }
        }
    }

    private var colorsToOhmsSection: some View {
        VStack(spacing: 16) {
            Picker("Bands", selection: $bandCount) {
                Text("4-band").tag(4)
                Text("5-band").tag(5)
                Text("6-band").tag(6)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            ResistorBodyView(bands: bands)
                .padding(.vertical, 8)

            ForEach(bands.indices, id: \.self) { index in
                bandPicker(index: index)
            }
            .padding(.horizontal)

            resultCard {
                if let value = try? ResistorCalculator.fromBands(bands) {
                    Text(ResistorCalculator.format(value))
                        .font(AppTheme.resultFont)
                        .monospacedDigit()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                    if let tol = value.tolerancePercent {
                        let lo = value.ohms * (1 - tol / 100)
                        let hi = value.ohms * (1 + tol / 100)
                        Text("\(ResistorCalculator.formatOhms(lo)) – \(ResistorCalculator.formatOhms(hi))")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(CIColor.secondary)
                    }
                    Text("\(bands.count)-band")
                        .font(.footnote)
                        .foregroundStyle(CIColor.tertiary)
                } else {
                    Text(decodeError ?? "Invalid bands")
                        .foregroundStyle(CIColor.danger)
                }
            }
        }
    }

    private var ohmsToColorsSection: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Resistance (Ω)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("Ohms", text: $ohmsText)
                    .keyboardType(.decimalPad)
                    .font(AppTheme.resultFont)
                Picker("Tolerance", selection: $tolerance) {
                    Text("±1%").tag(1.0)
                    Text("±2%").tag(2.0)
                    Text("±5%").tag(5.0)
                    Text("±10%").tag(10.0)
                }
                .pickerStyle(.segmented)
                Toggle("Prefer 5-band", isOn: $preferFiveBand)
            }
            .padding(16)
            .cardBackground()
            .padding(.horizontal)

            if let encoding = encoded {
                ResistorBodyView(bands: encoding.bands)
                HStack(spacing: 8) {
                    ForEach(Array(encoding.bands.enumerated()), id: \.offset) { _, band in
                        VStack(spacing: 6) {
                            BandSwatch(color: band, size: 24)
                            Text(band.displayName)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)

                resultCard {
                    Text(ResistorCalculator.format(encoding.value))
                        .font(AppTheme.resultFont)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else if let encodeError {
                Text(encodeError)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }
        }
    }

    private var networkSection: some View {
        VStack(spacing: 16) {
            Picker("Network", selection: $networkMode) {
                Text("Series").tag(0)
                Text("Parallel").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            VStack(alignment: .leading, spacing: 10) {
                Text("Resistances (comma-separated Ω)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("100, 220, 330", text: $networkInputs)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .padding(16)
            .cardBackground()
            .padding(.horizontal)

            resultCard {
                let values = parseNetwork()
                if values.isEmpty {
                    Text("Enter at least one value")
                        .foregroundStyle(.secondary)
                } else {
                    let result = networkMode == 0
                        ? ResistorCalculator.series(values)
                        : ResistorCalculator.parallel(values)
                    Text(ResistorCalculator.formatOhms(result))
                        .font(AppTheme.resultFont)
                    Text(networkMode == 0 ? "Series equivalent" : "Parallel equivalent")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var encoded: BandEncoding? {
        guard let ohms = Double(ohmsText.replacingOccurrences(of: ",", with: ".")) else {
            return nil
        }
        return try? ResistorCalculator.toBands(
            ohms: ohms,
            tolerancePercent: tolerance,
            preferFiveBand: preferFiveBand
        )
    }

    private func bandPicker(index: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(bandLabel(index))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(allowedColors(for: index), id: \.self) { color in
                        Button {
                            bands[index] = color
                        } label: {
                            VStack(spacing: 4) {
                                BandSwatch(color: color, selected: bands[index] == color)
                                Text(color.displayName)
                                    .font(.caption2)
                                    .foregroundStyle(bands[index] == color ? .primary : .secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(12)
        .cardBackground()
    }

    private func bandLabel(_ index: Int) -> String {
        switch bands.count {
        case 4:
            return ["1st digit", "2nd digit", "Multiplier", "Tolerance"][index]
        case 5:
            return ["1st digit", "2nd digit", "3rd digit", "Multiplier", "Tolerance"][index]
        case 6:
            return ["1st digit", "2nd digit", "3rd digit", "Multiplier", "Tolerance", "Temp. coeff."][index]
        default:
            return "Band \(index + 1)"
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
            case 5: return index == 4
            case 6: return index == 4
            default: return false
            }
        }()
        let isTemp = bands.count == 6 && index == 5

        if isMultiplier {
            return BandColor.allCases
        }
        if isTolerance {
            return [.brown, .red, .green, .blue, .violet, .grey, .gold, .silver]
        }
        if isTemp {
            return [.black, .brown, .red, .orange, .yellow, .blue, .violet, .grey]
        }
        return BandColor.allCases.filter { $0.digit != nil }
    }

    private func resizeBands(to count: Int) {
        let defaults: [BandColor]
        switch count {
        case 5: defaults = [.brown, .black, .black, .brown, .brown]
        case 6: defaults = [.brown, .black, .black, .brown, .brown, .brown]
        default: defaults = [.brown, .black, .red, .gold]
        }
        if bands.count == count { return }
        bands = defaults
    }

    private func parseNetwork() -> [Double] {
        networkInputs
            .split(whereSeparator: { ",; \n".contains($0) })
            .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
            .filter { $0 > 0 }
    }

    private func resultCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground()
        .padding(.horizontal)
    }
}

#Preview {
    ResistorView()
}
