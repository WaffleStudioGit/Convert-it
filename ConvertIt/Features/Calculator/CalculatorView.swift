import SwiftUI
import ConvertCore

/// Fraction-aware calculator: exact rationals with mixed-number display.
struct CalculatorView: View {
    @State private var display = "0"
    @State private var expressionHint = ""
    @State private var stored: Fraction?
    @State private var pendingOp: Op?
    @State private var enteringFresh = true
    @State private var showMixed = true
    @State private var lastResult: Fraction?

    private enum Op: String {
        case add = "+"
        case sub = "−"
        case mul = "×"
        case div = "÷"
    }

    private var secondaryLine: String? {
        guard let lastResult else { return nil }
        if showMixed {
            let improper = lastResult.description
            return improper == lastResult.mixedDescription ? nil : "= \(improper)"
        }
        let mixed = lastResult.mixedDescription
        return mixed == lastResult.description ? nil : "= \(mixed)"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                displayPanel
                Spacer(minLength: 12)
                keypad
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .background(CIColor.grouped)
            .navigationTitle("Calculate")
            .toolbarBackground(CIColor.elevated, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(showMixed ? "a b/c" : "a/b") {
                        showMixed.toggle()
                        if let lastResult {
                            display = format(lastResult)
                        }
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(CIColor.accent)
                    .accessibilityLabel(showMixed ? "Showing mixed numbers" : "Showing improper fractions")
                }
            }
        }
    }

    private var displayPanel: some View {
        DisplayValue(
            primary: display,
            secondary: secondaryLine,
            tertiary: expressionHint.isEmpty ? nil : expressionHint
        )
        .padding(20)
        .frame(maxWidth: .infinity)
        .cardBackground()
        .padding(.top, 12)
        .textSelection(.enabled)
    }

    private var keypad: some View {
        let rows: [[CalcKey]] = [
            [.fn("AC"), .fn("±"), .fn("/"), .op(.div)],
            [.digit("7"), .digit("8"), .digit("9"), .op(.mul)],
            [.digit("4"), .digit("5"), .digit("6"), .op(.sub)],
            [.digit("1"), .digit("2"), .digit("3"), .op(.add)],
            [.digit("0"), .fn("␣"), .fn("=")]
        ]

        return VStack(spacing: 8) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.id) { key in
                        CalcKeyButton(key: key) { handle(key) }
                    }
                }
            }
            Text("Tap / for fractions · ␣ for mixed numbers like 1 1/2")
                .font(.caption)
                .foregroundStyle(CIColor.tertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
        }
    }

    private enum CalcKey: Hashable {
        case digit(String)
        case op(Op)
        case fn(String)

        var id: String {
            switch self {
            case .digit(let d): return "d\(d)"
            case .op(let o): return "o\(o.rawValue)"
            case .fn(let s): return "f\(s)"
            }
        }

        var label: String {
            switch self {
            case .digit(let d): return d
            case .op(let o): return o.rawValue
            case .fn(let s): return s
            }
        }

        var role: Role {
            switch self {
            case .digit: return .numeric
            case .op: return .op
            case .fn(let s): return s == "=" ? .op : .fn
            }
        }

        enum Role { case numeric, op, fn }
    }

    private struct CalcKeyButton: View {
        let key: CalcKey
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                Text(key.label)
                    .font(AppTheme.keypadFont)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .foregroundStyle(foreground)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibilityLabel)
        }

        private var background: Color {
            switch key.role {
            case .numeric: return CIColor.keyNumeric
            case .op: return CIColor.keyOp
            case .fn: return CIColor.keyFn
            }
        }

        private var foreground: Color {
            switch key.role {
            case .op: return Gruvbox.bgHard
            default: return CIColor.primary
            }
        }

        private var accessibilityLabel: String {
            switch key {
            case .fn("␣"): return "Space for mixed number"
            case .fn("/"): return "Fraction slash"
            case .fn("AC"): return "All clear"
            case .fn("="): return "Equals"
            default: return key.label
            }
        }
    }

    private func handle(_ key: CalcKey) {
        switch key {
        case .digit(let d):
            append(d)
        case .fn("/"):
            append("/")
        case .fn("␣"):
            if !display.contains(" ") { append(" ") }
        case .fn("AC"):
            display = "0"
            expressionHint = ""
            stored = nil
            pendingOp = nil
            lastResult = nil
            enteringFresh = true
        case .fn("±"):
            toggleSign()
        case .fn("="):
            applyPending()
            pendingOp = nil
            expressionHint = ""
            enteringFresh = true
        case .op(let op):
            applyPending()
            pendingOp = op
            stored = currentFraction()
            if let stored {
                expressionHint = "\(format(stored)) \(op.rawValue)"
            }
            enteringFresh = true
        default:
            break
        }
    }

    private func append(_ s: String) {
        if enteringFresh || (display == "0" && s != "/" && s != " ") {
            display = s == " " ? "0 " : s
            enteringFresh = false
        } else {
            display += s
        }
    }

    private func toggleSign() {
        if display.hasPrefix("-") {
            display.removeFirst()
        } else if display != "0" {
            display = "-" + display
        }
    }

    private func currentFraction() -> Fraction? {
        try? Fraction.parse(display)
    }

    private func applyPending() {
        guard let op = pendingOp, let left = stored, let right = currentFraction() else {
            if let f = currentFraction() {
                lastResult = f
                withAnimation { display = format(f) }
            }
            return
        }
        let result: Fraction
        switch op {
        case .add: result = left + right
        case .sub: result = left - right
        case .mul: result = left * right
        case .div:
            guard right.numerator != 0 else {
                display = "÷0"
                stored = nil
                pendingOp = nil
                return
            }
            result = left / right
        }
        lastResult = result
        withAnimation { display = format(result) }
        stored = result
    }

    private func format(_ f: Fraction) -> String {
        showMixed ? f.mixedDescription : f.description
    }
}

#Preview {
    CalculatorView()
}
