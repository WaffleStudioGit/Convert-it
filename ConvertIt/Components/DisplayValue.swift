import SwiftUI

struct DisplayValue: View {
    let primary: String
    var secondary: String? = nil
    var tertiary: String? = nil

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            if let tertiary, !tertiary.trimmingCharacters(in: .whitespaces).isEmpty {
                Text(tertiary)
                    .font(.subheadline)
                    .foregroundStyle(CIColor.tertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(primary)
                .font(AppTheme.displayFont)
                .monospacedDigit()
                .foregroundStyle(CIColor.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .contentTransition(.numericText())
            if let secondary, !secondary.isEmpty {
                Text(secondary)
                    .font(.title3.monospacedDigit().weight(.medium))
                    .foregroundStyle(CIColor.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .accessibilityElement(children: .combine)
    }
}
