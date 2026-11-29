import SwiftUI

/// Design tokens from `docs/ios-ui-design.md` — semantic system colors + one accent.
enum CIColor {
    static let canvas = Color(.systemBackground)
    static let elevated = Color(.secondarySystemBackground)
    static let grouped = Color(.systemGroupedBackground)
    static let fill = Color(.tertiarySystemFill)

    static let primary = Color(.label)
    static let secondary = Color(.secondaryLabel)
    static let tertiary = Color(.tertiaryLabel)

    static let accent = Color("AccentColor")

    static let keyNumeric = Color(.tertiarySystemFill)
    static let keyOp = Color.orange.opacity(0.95)
    static let keyFn = Color(.secondarySystemFill)

    static let danger = Color(.systemRed)
    static let separator = Color(.separator)
}

enum AppTheme {
    static let displayFont: Font = .system(.largeTitle, design: .default).weight(.semibold)
    static let resultFont: Font = .system(.title, design: .default).monospacedDigit().weight(.semibold)
    static let keypadFont: Font = .system(.title2, design: .default).weight(.medium)

    static let groupedBackground = CIColor.grouped
    static let secondaryGrouped = CIColor.elevated
    static let secondaryFill = CIColor.fill
}

extension View {
    /// Interactive cluster only — skip if a plain stack would be clearer.
    func cardBackground() -> some View {
        self
            .background(CIColor.elevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
