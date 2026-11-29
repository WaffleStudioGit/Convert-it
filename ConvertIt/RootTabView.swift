import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ConvertView()
                .tabItem {
                    Label("Convert", systemImage: "arrow.left.arrow.right")
                }

            CalculatorView()
                .tabItem {
                    Label("Calculate", systemImage: "plus.forwardslash.minus")
                }

            ResistorView()
                .tabItem {
                    Label("Resistor", systemImage: "circle.grid.cross")
                }

            ToolsView()
                .tabItem {
                    Label("Tools", systemImage: "wrench.and.screwdriver")
                }
        }
        .tint(CIColor.accent)
        .preferredColorScheme(.dark)
        .toolbarBackground(CIColor.elevated, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        .background(CIColor.canvas.ignoresSafeArea())
    }
}

#Preview {
    RootTabView()
}
