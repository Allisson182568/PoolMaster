//
//  Wave.swift
//  PoolMaster
//
//  Created by Allisson dantas on 08/11/25.
//


//
//  MeasurementsGlassPopup.swift
//  PoolMaster
//
//  Popup com efeito vidro + ondas animadas de água no fundo
//  Feito para ser usado no TasksView com MeasurementsView
//

import SwiftUI

// MARK: - Onda animada
struct Wave: Shape {
    var phase: CGFloat
    var amplitude: CGFloat
    var frequency: CGFloat
    var baseline: CGFloat // posição vertical (0 = topo, 1 = fundo)

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(phase, amplitude) }
        set { phase = newValue.first; amplitude = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let midY = h * (1 - baseline)

        path.move(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: 0, y: midY))

        let step: CGFloat = 2
        for x in stride(from: 0, through: w, by: step) {
            let relativeX = x / w
            let y = midY + sin((relativeX * frequency * .pi * 2) + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(x: w, y: h))
        path.closeSubpath()
        return path
    }
}

// MARK: - Popup com efeito vidro e ondas de água animadas
struct MeasurementsGlassPopup<Content: View>: View {
    @Binding var isPresented: Bool
    let content: () -> Content

    // Estados para animar as ondas
    @State private var phase1: CGFloat = 0
    @State private var phase2: CGFloat = 0
    @State private var amplitude1: CGFloat = 10
    @State private var amplitude2: CGFloat = 6
    @State private var opacity: Double = 0.0

    // Parâmetros visuais
    private let cornerRadius: CGFloat = 16
    private let maxHeightFraction: CGFloat = 0.48

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Fundo escurecido para o modal
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { hidePopup() }

                VStack {
                    Spacer(minLength: 40)

                    ZStack {
                        // --- Fundo com ondas animadas ---
                        ZStack {
                            // Base escura levemente azulada
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .fill(Color.blue.opacity(0.12))
                                .frame(width: popupWidth(geo), height: popupHeight(geo))

                            // Canvas com duas ondas
                            Canvas { context, size in
                                let rect = CGRect(origin: .zero, size: size)

                                // Onda 1
                                let wave1 = Wave(phase: phase1, amplitude: amplitude1, frequency: 1.6, baseline: 0.55)
                                let path1 = wave1.path(in: rect)
                                context.fill(path1, with: .linearGradient(
                                    Gradient(colors: [Color.cyan.opacity(0.25), Color.blue.opacity(0.15)]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                ))

                                // Onda 2
                                let wave2 = Wave(phase: phase2, amplitude: amplitude2, frequency: 2.4, baseline: 0.58)
                                let path2 = wave2.path(in: rect)
                                context.fill(path2, with: .linearGradient(
                                    Gradient(colors: [Color.blue.opacity(0.20), Color.cyan.opacity(0.12)]),
                                    startPoint: .bottomLeading,
                                    endPoint: .topTrailing
                                ))
                            }
                            .frame(width: popupWidth(geo), height: popupHeight(geo))
                            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                            .opacity(0.8)

                            // Camada de vidro (blur)
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .fill(.ultraThinMaterial)
                                .frame(width: popupWidth(geo), height: popupHeight(geo))
                                .overlay(
                                    RoundedRectangle(cornerRadius: cornerRadius)
                                        .stroke(Color.white.opacity(0.05), lineWidth: 0.8)
                                )
                        }

                        // --- Conteúdo do popup ---
                        VStack(spacing: 0) {
                            Capsule()
                                .fill(Color.white.opacity(0.5))
                                .frame(width: 44, height: 5)
                                .padding(.top, 10)
                                .padding(.bottom, 8)

                            content()
                                .padding(.horizontal, 16)
                                .padding(.bottom, 12)
                                .frame(width: popupWidth(geo) - 40,
                                       height: popupHeight(geo) - 50)
                        }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .shadow(color: Color.black.opacity(0.25), radius: 14, x: 0, y: 10)

                    Spacer(minLength: 40)
                }
                .opacity(opacity)
                .onAppear {
                    withAnimation(.easeOut(duration: 0.25)) { opacity = 1 }
                    startWaveAnimations()
                }
            }
        }
    }

    // MARK: - Helpers
    private func popupWidth(_ geo: GeometryProxy) -> CGFloat {
        min(geo.size.width - 48, 740)
    }

    private func popupHeight(_ geo: GeometryProxy) -> CGFloat {
        min(max(geo.size.height * maxHeightFraction, 300), 520)
    }

    private func hidePopup() {
        withAnimation(.easeOut(duration: 0.25)) {
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            isPresented = false
        }
    }

    private func startWaveAnimations() {
        // movimento contínuo das ondas
        withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
            phase1 = .pi * 2
        }
        withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
            phase2 = -(.pi * 2)
        }
        // amplitude pulsante
        withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
            amplitude1 = 14
        }
        withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) {
            amplitude2 = 10
        }
    }
}