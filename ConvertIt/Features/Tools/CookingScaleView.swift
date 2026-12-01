import SwiftUI
import ConvertCore

struct CookingScaleView: View {
    @State private var amount = "250"
    @State private var original = "4"
    @State private var neu = "6"

    private var scaled: Double? {
        guard let a = Double(amount), let o = Double(original), let n = Double(neu) else { return nil }
        return CookingScale.scale(amount: a, originalServings: o, newServings: n)
    }

    var body: some View {
        Form {
            Section("Recipe") {
                TextField("Ingredient amount", text: $amount).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField("Original servings", text: $original).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
                TextField("New servings", text: $neu).keyboardType(.decimalPad).listRowBackground(CIColor.elevated)
            }
            Section("Scaled amount") {
                if let scaled {
                    Text(String(format: "%.6g", scaled))
                        .font(AppTheme.resultFont)
                        .foregroundStyle(CIColor.primary)
                        .listRowBackground(CIColor.elevated)
                } else {
                    Text("Enter positive servings and amount ≥ 0")
                        .foregroundStyle(CIColor.secondary)
                        .listRowBackground(CIColor.elevated)
                }
            }
            Section {
                Text("new = amount × (new servings / original servings)")
                    .font(.caption).foregroundStyle(CIColor.tertiary).listRowBackground(CIColor.elevated)
            }
        }
        .toolChrome("Cooking Scale")
    }
}
