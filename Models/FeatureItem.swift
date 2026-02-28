import SwiftUI

struct FeatureItem: Identifiable {
    let id: Int
    let icon: String
    let title: String
    let subtitle: String
    let accentColor: Color
    let backgroundColor: Color
}

extension FeatureItem {
    static let items: [FeatureItem] = [
        FeatureItem(
            id: 0,
            icon: "sun.max.fill",
            title: "Mood & Setting",
            subtitle: "Find the perfect outfit for your vibe",
            accentColor: AppTheme.gold,
            backgroundColor: AppTheme.blush
        ),
        FeatureItem(
            id: 1,
            icon: "paintpalette.fill",
            title: "Skin Tone",
            subtitle: "Colors that complement you",
            accentColor: AppTheme.rose,
            backgroundColor: Color(red: 0.95, green: 0.88, blue: 0.85)
        ),
        FeatureItem(
            id: 2,
            icon: "tshirt.fill",
            title: "Outfit Builder",
            subtitle: "Complete look from head to toe",
            accentColor: AppTheme.burgundy,
            backgroundColor: Color(red: 0.92, green: 0.86, blue: 0.88)
        ),
        FeatureItem(
            id: 3,
            icon: "custom.jewelry",
            title: "Jewelry Match",
            subtitle: "Neckline to jewelry pairing",
            accentColor: AppTheme.plum,
            backgroundColor: Color(red: 0.90, green: 0.85, blue: 0.90)
        )
    ]
}
