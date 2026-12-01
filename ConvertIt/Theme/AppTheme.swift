import SwiftUI

/// Classic dark Gruvbox palette for Convert It.
enum Gruvbox {
    // Backgrounds
    static let bgHard = Color(hex: 0x1D2021)
    static let bg = Color(hex: 0x282828)
    static let bg1 = Color(hex: 0x3C3836)
    static let bg2 = Color(hex: 0x504945)
    static let bg3 = Color(hex: 0x665C54)

    // Foregrounds
    static let fg = Color(hex: 0xEBDBB2)
    static let fg1 = Color(hex: 0xEBDBB2)
    static let gray = Color(hex: 0xA89984)
    static let grayDim = Color(hex: 0x928374)

    // Accents (bright)
    static let red = Color(hex: 0xFB4934)
    static let green = Color(hex: 0xB8BB26)
    static let yellow = Color(hex: 0xFABD2F)
    static let blue = Color(hex: 0x83A598)
    static let purple = Color(hex: 0xD3869B)
    static let aqua = Color(hex: 0x8EC07C)
    static let orange = Color(hex: 0xFE8019)
}

enum CIColor {
    static let canvas = Gruvbox.bgHard
    static let elevated = Gruvbox.bg1
    static let grouped = Gruvbox.bg
    static let fill = Gruvbox.bg2

    static let primary = Gruvbox.fg
    static let secondary = Gruvbox.gray
    static let tertiary = Gruvbox.grayDim

    /// Brand / interactive accent — Gruvbox orange.
    static let accent = Gruvbox.orange

    static let keyNumeric = Gruvbox.bg2
    static let keyOp = Gruvbox.orange
    static let keyFn = Gruvbox.bg3

    static let danger = Gruvbox.red
    static let separator = Gruvbox.bg3
    static let success = Gruvbox.aqua
    static let highlight = Gruvbox.yellow
    static let link = Gruvbox.blue
}

enum AppTheme {
    static let displayFont: Font = .system(.largeTitle, design: .default).weight(.semibold)
    static let resultFont: Font = .system(.title, design: .default).monospacedDigit().weight(.semibold)
    static let keypadFont: Font = .system(.title2, design: .default).weight(.medium)

    static let groupedBackground = CIColor.grouped
    static let secondaryGrouped = CIColor.elevated
    static let secondaryFill = CIColor.fill
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}

extension View {
    /// Interactive cluster only — skip if a plain stack would be clearer.
    func cardBackground() -> some View {
        self
            .background(CIColor.elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    /// Force Gruvbox dark chrome on Form / List screens.
    func gruvboxFormChrome() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(CIColor.grouped)
            .tint(CIColor.accent)
    }

    /// Shared navigation chrome for Tools detail screens.
    func toolChrome(_ title: String) -> some View {
        self
            .gruvboxFormChrome()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
