import SwiftUI

struct WaterBackground: View {
    @State private var phase1: CGFloat = 0
    @State private var phase2: CGFloat = 0
    @State private var amp1: CGFloat = 8
    @State private var amp2: CGFloat = 5
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // base gradient
                LinearGradient(colors: [Color.cyan.opacity(0.18), Color.blue.opacity(0.22)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                // onda 1 (mais sutil)
                Wave(phase: phase1, amplitude: amp1, frequency: 1.6, baseline: 0.55)
                    .fill(
                        LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.06), Color.cyan.opacity(0.03)]),
                                       startPoint: .top,
                                       endPoint: .bottom)
                    )
                    .frame(height: geo.size.height * 0.6)
                    .offset(y: geo.size.height * 0.18)

                // onda 2 (camada superior)
                Wave(phase: phase2, amplitude: amp2, frequency: 2.4, baseline: 0.58)
                    .fill(
                        LinearGradient(gradient: Gradient(colors: [Color.cyan.opacity(0.05), Color.blue.opacity(0.02)]),
                                       startPoint: .top,
                                       endPoint: .bottom)
                    )
                    .frame(height: geo.size.height * 0.5)
                    .offset(y: geo.size.height * 0.22)
            }
            .onAppear {
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) { phase1 = .pi * 2 }
                withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) { phase2 = -(.pi * 2) }
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) { amp1 = 12 }
                withAnimation(.easeInOut(duration: 4.5).repeatForever(autoreverses: true)) { amp2 = 7 }
            }
        }
    }
}