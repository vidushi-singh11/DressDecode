import SwiftUI

// MARK: - DressDecode Design System

enum AppTheme {

    // MARK: - Colors

    /// Deep burgundy — primary brand color
    static let burgundy = Color(red: 0.55, green: 0.09, blue: 0.18)

    /// Champagne gold — accent highlights
    static let gold = Color(red: 0.85, green: 0.72, blue: 0.53)

    /// Soft blush pink
    static let blush = Color(red: 0.96, green: 0.80, blue: 0.78)

    /// Warm ivory background
    static let ivory = Color(red: 0.98, green: 0.96, blue: 0.93)

    /// Deep charcoal for text
    static let charcoal = Color(red: 0.18, green: 0.15, blue: 0.15)

    /// Soft muted rose
    static let rose = Color(red: 0.86, green: 0.44, blue: 0.46)

    /// Warm taupe
    static let taupe = Color(red: 0.72, green: 0.62, blue: 0.55)

    /// Rich plum for accents
    static let plum = Color(red: 0.42, green: 0.15, blue: 0.32)

    // MARK: - Gradients

    static let backgroundGradient = LinearGradient(
        colors: [ivory, blush.opacity(0.4), ivory],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [
            Color.white.opacity(0.85),
            Color.white.opacity(0.6)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let buttonGradient = LinearGradient(
        colors: [burgundy, plum],
        startPoint: .leading,
        endPoint: .trailing
    )

    // MARK: - Fonts

    static func titleFont(size: CGFloat = 28) -> Font {
        .system(size: size, weight: .bold, design: .serif)
    }

    static func headlineFont(size: CGFloat = 20) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func bodyFont(size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }

    static func captionFont(size: CGFloat = 13) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
}

// MARK: - Glass Card Modifier

struct GlassCard: ViewModifier, Sendable {
    var cornerRadius: CGFloat = 24

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.cardGradient)
                    .shadow(color: AppTheme.taupe.opacity(0.15), radius: 16, x: 0, y: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.6),
                                Color.white.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 24) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }
}
