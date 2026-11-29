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
                        CIColor.primary.opacity(selected ? 0.9 : 0.4),
                        lineWidth: selected ? 2.5 : 1
                    )
            }
            .shadow(color: .black.opacity(0.12), radius: selected ? 3 : 1, y: 1)
            .accessibilityLabel(color.displayName)
    }
}

struct ResistorBodyView: View {
    let bands: [BandColor]

    var body: some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.86, green: 0.74, blue: 0.52),
                            Color(red: 0.78, green: 0.64, blue: 0.42)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 56)
                .overlay {
                    Capsule()
                        .strokeBorder(CIColor.primary.opacity(0.18), lineWidth: 1)
                }

            HStack(spacing: 10) {
                ForEach(Array(bands.enumerated()), id: \.offset) { _, band in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(ResistorPalette.color(for: band))
                        .frame(width: 10, height: 56)
                }
            }
            .padding(.horizontal, 28)
        }
        .padding(.horizontal, 24)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Resistor with \(bands.map(\.displayName).joined(separator: ", ")) bands")
    }
}
