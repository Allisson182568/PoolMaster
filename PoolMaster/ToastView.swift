// ToastView.swift
import SwiftUI

struct ToastView: View {
    var message: String
    var systemImage: String = "checkmark.circle.fill"
    var background: Color = Color.blue.opacity(0.85)

    @Binding var isShowing: Bool

    var body: some View {
        Group {
            if isShowing {
                VStack {
                    HStack(spacing: 12) {
                        Image(systemName: systemImage)
                            .foregroundColor(.white)
                            .imageScale(.large)
                        Text(message)
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(background)
                            .shadow(color: Color.black.opacity(0.18), radius: 8, x: 0, y: 4)
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 44)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(100)
                .animation(.spring(response: 0.45, dampingFraction: 0.8, blendDuration: 0), value: isShowing)
            }
        }
    }
}
