import SwiftUI
import FoundationModels

// MARK: - App-wide data struct (works on all iOS versions)

struct OutfitRecommendation {
    var attireType: String
    var primaryColor: String
    var accentColor: String
    var styleTip: String
    var accessory: String
    var footwear: String
}

// MARK: - Structured Output for Foundation Model (iOS 26+)

@available(iOS 26, *)
@Generable
struct GenOutfitRecommendation {
    @Guide(description: "The recommended type of attire, e.g. 'Floral Maxi Dress', 'Tailored Blazer with Trousers', 'A-Line Midi Skirt with Blouse'")
    var attireType: String

    @Guide(description: "The primary recommended color for the outfit, e.g. 'Dusty Rose', 'Navy Blue', 'Emerald Green'")
    var primaryColor: String

    @Guide(description: "A secondary/accent color that pairs well, e.g. 'Champagne Gold', 'Ivory', 'Burgundy'")
    var accentColor: String

    @Guide(description: "A brief style tip explaining why this outfit works for the given mood and occasion, 2-3 sentences max")
    var styleTip: String

    @Guide(description: "One recommended accessory to complete the look, e.g. 'Statement earrings', 'Leather belt', 'Silk scarf'")
    var accessory: String

    @Guide(description: "Recommended footwear, e.g. 'Block heels', 'White sneakers', 'Strappy sandals'")
    var footwear: String
}

@available(iOS 26, *)
extension OutfitRecommendation {
    init(from gen: GenOutfitRecommendation) {
        self.attireType = gen.attireType
        self.primaryColor = gen.primaryColor
        self.accentColor = gen.accentColor
        self.styleTip = gen.styleTip
        self.accessory = gen.accessory
        self.footwear = gen.footwear
    }
}

// MARK: - User Input Model

struct MoodSettingInput {
    var selectedMood: String = ""
    var selectedOccasion: String = ""
    var selectedSeason: String = ""
    var additionalNotes: String = ""

    static let moods = [
        ("😊", "Happy"),
        ("😌", "Calm"),
        ("💪", "Confident"),
        ("🎉", "Playful"),
        ("💼", "Professional"),
        ("🌙", "Romantic"),
        ("😎", "Edgy"),
        ("🧘", "Relaxed")
    ]

    static let occasions = [
        ("☕", "Casual Outing"),
        ("💼", "Office / Work"),
        ("🎉", "Party / Night Out"),
        ("💒", "Wedding Guest"),
        ("🍽️", "Date Night"),
        ("🏖️", "Beach / Vacation"),
        ("🎓", "Formal Event"),
        ("🏠", "Stay at Home")
    ]

    static let seasons = [
        ("☀️", "Summer"),
        ("🍂", "Autumn"),
        ("❄️", "Winter"),
        ("🌸", "Spring")
    ]
}
