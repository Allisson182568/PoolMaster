//
//  PressableButtonStyle.swift
//  PoolMaster
//
//  Created by Allisson dantas on 08/11/25.
//


// PressableButtonStyle.swift
import SwiftUI

/// ButtonStyle que produz um efeito de "press" (scale) com animação e executa uma ação opcional
/// quando o botão é pressionado (útil para tocar haptics).
struct PressableButtonStyle: ButtonStyle {
    var scaleAmount: CGFloat = 0.97
    var pressedOpacity: Double = 0.98
    var animation: Animation = .spring(response: 0.28, dampingFraction: 0.75, blendDuration: 0)

    /// closure chamada quando o botão é pressionado (antes da ação principal)
    var onPress: (() -> Void)? = nil

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scaleAmount : 1.0)
            .opacity(configuration.isPressed ? pressedOpacity : 1.0)
            .animation(animation, value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { pressed in
                if pressed {
                    // chama o callback de press — normalmente para tocar haptic
                    onPress?()
                }
            }
    }
}