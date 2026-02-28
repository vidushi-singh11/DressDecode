import SwiftUI

struct OnboardingItem: Identifiable {
    let id: Int
    let icon: String
    let title: String
    let description: String
    let accentColor: Color
}

extension OnboardingItem {
    static let items: [OnboardingItem] = [
        OnboardingItem(
            id: 0,
            icon: "sun.max.fill",
            title: "Mood & Setting",
            description: "Tell us your vibe, occasion, and the setting — we'll curate the perfect look for the moment.",
            accentColor: AppTheme.gold
        ),
        OnboardingItem(
            id: 1,
            icon: "paintpalette.fill",
            title: "Skin Tone Match",
            description: "Get personalized color recommendations that complement your unique skin tone beautifully.",
            accentColor: AppTheme.rose
        ),
        OnboardingItem(
            id: 2,
            icon: "tshirt.fill",
            title: "Outfit Builder",
            description: "Discover complete outfit ideas — from dress type and color to shoes and accessories.",
            accentColor: AppTheme.burgundy
        ),
        OnboardingItem(
            id: 3,
            icon: "sparkles",
            title: "Jewelry Decoder",
            description: "Find the perfect jewelry for every neckline — from chokers to pendants, we've got you covered.",
            accentColor: AppTheme.plum
        )
    ]
}
