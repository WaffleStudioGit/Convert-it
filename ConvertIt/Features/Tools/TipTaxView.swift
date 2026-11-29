import SwiftUI
import ConvertCore

struct TipTaxView: View {
    @State private var bill = "42.50"
    @State private var taxPercent = "6"
    @State private var tipPercent = "18"
    @State private var tipOnTax = false

    private var result: TipTaxResult? {
        guard let s = Double(bill), let tax = Double(taxPercent), let tip = Double(tipPercent) else { return nil }
        return TipTax.calculate(subtotal: s, taxPercent: tax, tipPercent: tip, tipOnTax: tipOnTax)
    }

    var body: some View {
        Form {
            Section("Bill") {
                TextField("Subtotal", text: $bill)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                TextField("Tax %", text: $taxPercent)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                TextField("Tip %", text: $tipPercent)
                    .keyboardType(.decimalPad)
                    .listRowBackground(CIColor.elevated)
                Toggle("Tip on tax-inclusive amount", isOn: $tipOnTax)
                    .listRowBackground(CIColor.elevated)
                    .tint(CIColor.accent)
            }
            if let result {
                Section("Totals") {
                    money("Tax", result.tax)
                    money("Tip", result.tip)
                    money("Total", result.total)
                }
            }
        }
        .gruvboxFormChrome()
        .navigationTitle("Tip & Tax")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CIColor.elevated, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func money(_ title: String, _ value: Double) -> some View {
        LabeledContent(title, value: String(format: "%.2f", value))
            .font(.body.monospacedDigit())
            .listRowBackground(CIColor.elevated)
    }
}
