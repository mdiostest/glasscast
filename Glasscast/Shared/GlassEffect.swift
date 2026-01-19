import SwiftUI

extension View {
    func glassEffect(cornerRadius: CGFloat = 12) -> some View {
        self
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.primary.opacity(0.12))
            )
            .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}
