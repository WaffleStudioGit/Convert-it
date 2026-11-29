import SwiftUI
import ConvertCore

enum ResistorPalette {
    static func color(for band: BandColor) -> Color {
        switch band {
        case .black: return Color(white: 0.12)
        case .brown: return Color(red: 0.45, green: 0.28, blue: 0.14)
        case .red: return Color(red: 0.78, green: 0.18, blue: 0.18)
        case .orange: return Color(red: 0.92, green: 0.48, blue: 0.12)
        case .yellow: return Color(red: 0.95, green: 0.82, blue: 0.18)
        case .green: return Color(red: 0.22, green: 0.62, blue: 0.30)
        case .blue: return Color(red: 0.18, green: 0.38, blue: 0.82)
        case .violet: return Color(red: 0.48, green: 0.24, blue: 0.72)
        case .grey: return Color(white: 0.55)
        case .white: return Color(white: 0.96)
        case .gold: return Color(red: 0.83, green: 0.68, blue: 0.22)
        case .silver: return Color(white: 0.72)
        }
    }
}

struct BandSwatch: View {
    let color: BandColor
    var size: CGFloat = 28
    var selected: Bool = false

    var body: some View {
        Circle()
            .fill(ResistorPalette.color(for: color))
            .frame(width: size, height: size)
            .overlay {
                Circle()
                    .strokeBorder(
                        selected ? CIColor.accent : CIColor.primary.opacity(0.35),
                        lineWidth: selected ? 2.5 : 1
                    )
            }
            .accessibilityLabel(color.displayName)
    }
}

/// Flat schematic resistor with tappable bands.
struct ResistorBodyView: View {
    let bands: [BandColor]
    var selectedIndex: Int? = nil
    var onSelectBand: ((Int) -> Void)? = nil

    var body: some View {
        ZStack {
            // Leads
            HStack(spacing: 0) {
                Capsule().fill(CIColor.grayDim).frame(width: 28, height: 4)
                Spacer(minLength: 0)
                Capsule().fill(CIColor.grayDim).frame(width: 28, height: 4)
            }
            .padding(.horizontal, 8)

            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.86, green: 0.74, blue: 0.52),
                            Color(red: 0.72, green: 0.58, blue: 0.36)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 64)
                .overlay {
                    Capsule()
                        .strokeBorder(CIColor.primary.opacity(0.2), lineWidth: 1)
                }
                .padding(.horizontal, 36)

            HStack(spacing: bands.count > 4 ? 8 : 12) {
                ForEach(Array(bands.enumerated()), id: \.offset) { index, band in
                    Button {
                        onSelectBand?(index)
                    } label: {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(ResistorPalette.color(for: band))
                            .frame(width: 14, height: 64)
                            .overlay {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .strokeBorder(
                                        selectedIndex == index ? CIColor.accent : .clear,
                                        lineWidth: 2
                                    )
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(bandRole(index)): \(band.displayName)")
                }
            }
            .padding(.horizontal, 52)
        }
        .frame(height: 72)
        .padding(.horizontal, 12)
        .accessibilityElement(children: .contain)
    }

    private func bandRole(_ index: Int) -> String {
        switch bands.count {
        case 4: return ["1st digit", "2nd digit", "Multiplier", "Tolerance"][index]
        case 5: return ["1st digit", "2nd digit", "3rd digit", "Multiplier", "Tolerance"][index]
        case 6: return ["1st digit", "2nd digit", "3rd digit", "Multiplier", "Tolerance", "Tempco"][index]
        default: return "Band \(index + 1)"
        }
    }
}

struct ColorSwatchGrid: View {
    let colors: [BandColor]
    let selected: BandColor
    let onSelect: (BandColor) -> Void

    private let columns = [GridItem(.adaptive(minimum: 72), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(colors, id: \.self) { color in
                Button {
                    onSelect(color)
                } label: {
                    VStack(spacing: 8) {
                        ZStack(alignment: .topTrailing) {
                            BandSwatch(color: color, size: 36, selected: selected == color)
                            if selected == color {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundStyle(CIColor.accent)
                                    .offset(x: 6, y: -6)
                            }
                        }
                        Text(color.displayName)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(selected == color ? CIColor.primary : CIColor.secondary)
                    }
                    .frame(minWidth: 72, minHeight: 72)
                    .padding(8)
                    .background(
                        selected == color ? CIColor.accent.opacity(0.12) : CIColor.fill.opacity(0.35),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }
}
