import SwiftUI
import FoundationModels

// MARK: - App-wide data struct (works on all iOS versions)

struct OutfitCompletion {
    var matchingBottom: String
    var bottomRationale: String
    var colorCombination: String
    var layeringPiece: String
    var accessory: String
    var footwear: String
    var styleTip: String
}

// MARK: - Structured Output for Foundation Model (iOS 26+)

@available(iOS 26, *)
@Generable
struct GenOutfitCompletion {
    @Guide(description: "The recommended matching bottom wear, e.g. 'High-waisted wide-leg trousers in Cream', 'Pleated midi skirt in Dusty Rose'")
    var matchingBottom: String

    @Guide(description: "The type of bottom recommended and why it pairs well, e.g. 'Wide-leg trousers balance the fitted crop top silhouette'")
    var bottomRationale: String

    @Guide(description: "Recommended color combination for the complete outfit, e.g. 'Black top + Cream bottom + Gold accents'")
    var colorCombination: String

    @Guide(description: "Suggested layering piece if applicable, e.g. 'Structured beige blazer' or 'Light denim jacket'. Say 'None needed' if the outfit is complete without one")
    var layeringPiece: String

    @Guide(description: "One statement accessory to elevate the look, e.g. 'Chunky gold chain necklace', 'Woven straw clutch bag'")
    var accessory: String

    @Guide(description: "Recommended footwear that ties the outfit together, e.g. 'White platform sneakers', 'Nude pointed-toe heels'")
    var footwear: String

    @Guide(description: "A brief 2-3 sentence style tip about how to wear this outfit, occasions it suits, and any styling tricks")
    var styleTip: String
}

@available(iOS 26, *)
extension OutfitCompletion {
    init(from gen: GenOutfitCompletion) {
        self.matchingBottom = gen.matchingBottom
        self.bottomRationale = gen.bottomRationale
        self.colorCombination = gen.colorCombination
        self.layeringPiece = gen.layeringPiece
        self.accessory = gen.accessory
        self.footwear = gen.footwear
        self.styleTip = gen.styleTip
    }
}

// MARK: - User Input Model

struct OutfitBuilderInput {
    var selectedGender: String = ""
    var garmentType: String = ""
    var garmentColor: String = ""
    var additionalNotes: String = ""

    static let genders: [(String, String)] = [
        ("👩", "Female"),
        ("👨", "Male"),
        ("🧑", "Non-Binary")
    ]

    static let garmentTypes: [(String, String)] = [
        ("👕", "T-Shirt"),
        ("👔", "Shirt"),
        ("🧥", "Jacket"),
        ("🎽", "Crop Top"),
        ("👗", "Dress"),
        ("🧶", "Sweater"),
        ("🦺", "Vest"),
        ("👚", "Blouse"),
        ("🩳", "Shorts"),
        ("👖", "Jeans"),
        ("🩱", "Skirt"),
        ("👘", "Kurta")
    ]

    static let commonColors: [(String, String)] = [
        ("⬛", "Black"),
        ("⬜", "White"),
        ("🔵", "Navy"),
        ("🟤", "Brown"),
        ("🔴", "Red"),
        ("🩷", "Pink"),
        ("🟢", "Green"),
        ("🟡", "Yellow"),
        ("🟠", "Orange"),
        ("🟣", "Purple"),
        ("🩶", "Grey"),
        ("🫐", "Blue")
    ]
}
