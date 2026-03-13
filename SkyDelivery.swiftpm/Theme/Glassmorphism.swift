import SwiftUI

struct GlassmorphicModifier: ViewModifier {
    var cornerRadius: CGFloat = 24
    var opacity: Double = 0.15
    var blurRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .background(Color.white.opacity(opacity))
            .cornerRadius(cornerRadius)
            .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 15)
            // Liquid Glass edge highlight:
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(LinearGradient(
                        colors: [.white.opacity(0.5), .clear, .white.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ), lineWidth: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(LinearGradient(
                        colors: [.black.opacity(0.1), .clear],
                        startPoint: .bottomTrailing,
                        endPoint: .topLeading
                    ), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

extension View {
    func glassmorphic(cornerRadius: CGFloat = 24, opacity: Double = 0.15, blurRadius: CGFloat = 20) -> some View {
        modifier(GlassmorphicModifier(cornerRadius: cornerRadius, opacity: opacity, blurRadius: blurRadius))
    }
}
