import SwiftUI
import FoundationModels

// MARK: - App-wide data struct (works on all iOS versions)

struct SkinToneRecommendation {
    var skinToneDescription: String
    var brighteningColors: String
    var colorsToAvoid: String
    var suggestedCombination: String
    var attireRecommendation: String
    var styleTip: String
    var bestMetalTone: String
}

// MARK: - Structured Output for Foundation Model (iOS 26+)

@available(iOS 26, *)
@Generable
struct GenSkinToneRecommendation {
    @Guide(description: "The detected or selected skin tone category, e.g. 'Fair with Warm Undertone', 'Medium Olive', 'Deep Cool'")
    var skinToneDescription: String

    @Guide(description: "Comma-separated list of 4-5 colors that will brighten the complexion and make the user glow, use specific color names like 'Coral', 'Emerald Green', 'Powder Blue'")
    var brighteningColors: String

    @Guide(description: "Comma-separated list of 3-4 colors that may wash out or darken the complexion, to be avoided, use specific color names")
    var colorsToAvoid: String

    @Guide(description: "A suggested outfit color combination that would look stunning, e.g. 'Royal Blue top with Cream trousers and Gold accessories'")
    var suggestedCombination: String

    @Guide(description: "The best type of attire that complements this skin tone, e.g. 'Flowing fabrics in jewel tones', 'Crisp cotton in earth tones'")
    var attireRecommendation: String

    @Guide(description: "A brief 2-3 sentence style tip about dressing for this skin tone, mentioning both day and evening suggestions")
    var styleTip: String

    @Guide(description: "Best metal tone for jewelry and accessories, e.g. 'Gold', 'Silver', 'Rose Gold'")
    var bestMetalTone: String
}

@available(iOS 26, *)
extension SkinToneRecommendation {
    init(from gen: GenSkinToneRecommendation) {
        self.skinToneDescription = gen.skinToneDescription
        self.brighteningColors = gen.brighteningColors
        self.colorsToAvoid = gen.colorsToAvoid
        self.suggestedCombination = gen.suggestedCombination
        self.attireRecommendation = gen.attireRecommendation
        self.styleTip = gen.styleTip
        self.bestMetalTone = gen.bestMetalTone
    }
}

// MARK: - User Input Model

struct SkinToneInput {
    var selectedTone: String = ""
    var selectedUndertone: String = ""
    var additionalNotes: String = ""

    static let skinTones: [(String, String)] = [
        ("🤍", "Fair"),
        ("🏻", "Light"),
        ("🏼", "Medium"),
        ("🫒", "Olive"),
        ("🏽", "Tan"),
        ("🏾", "Brown"),
        ("🤎", "Dark"),
        ("🏿", "Deep")
    ]

    static let undertones: [(String, String)] = [
        ("❄️", "Cool"),
        ("☀️", "Warm"),
        ("⚖️", "Neutral")
    ]
}
