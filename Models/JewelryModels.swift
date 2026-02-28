import SwiftUI
import FoundationModels

// MARK: - App-wide data struct (works on all iOS versions)

struct JewelryRecommendation {
    var necklace: String
    var necklaceRationale: String
    var earrings: String
    var bracelet: String
    var rings: String
    var metalTone: String
    var styleTip: String
}

// MARK: - Structured Output for Foundation Model (iOS 26+)

@available(iOS 26, *)
@Generable
struct GenJewelryRecommendation {
    @Guide(description: "The best necklace type and style for this neckline, e.g. 'Layered gold chains with a small pendant' or 'Pearl choker'. Include metal color and style details")
    var necklace: String

    @Guide(description: "Why this necklace works with the given neckline, 1-2 sentences explaining the pairing logic")
    var necklaceRationale: String

    @Guide(description: "Recommended earring type with specific color and style, e.g. 'Gold statement hoops' or 'Small diamond studs' or 'Emerald drop earrings'")
    var earrings: String

    @Guide(description: "Recommended bracelet or bangle, e.g. 'Thin gold cuff bracelet' or 'Beaded pearl bracelet'. Say 'None needed — keep it minimal' if over-accessorizing")
    var bracelet: String

    @Guide(description: "Recommended ring style if applicable, e.g. 'Stacked thin gold rings' or 'Minimal silver band'. Say 'Optional' if not needed")
    var rings: String

    @Guide(description: "The best metal tone for all the jewelry, e.g. 'Gold', 'Silver', 'Rose Gold', 'Mixed metals'")
    var metalTone: String

    @Guide(description: "A brief 2-3 sentence style tip about jewelry pairing rules for this outfit and neckline. Mention what to avoid as well")
    var styleTip: String
}

@available(iOS 26, *)
extension JewelryRecommendation {
    init(from gen: GenJewelryRecommendation) {
        self.necklace = gen.necklace
        self.necklaceRationale = gen.necklaceRationale
        self.earrings = gen.earrings
        self.bracelet = gen.bracelet
        self.rings = gen.rings
        self.metalTone = gen.metalTone
        self.styleTip = gen.styleTip
    }
}

// MARK: - User Input Model

struct JewelryInput {
    var selectedNeckline: String = ""
    var outfitType: String = ""
    var outfitColor: String = ""
    var occasion: String = ""
    var additionalNotes: String = ""

    static let necklines: [(String, String)] = [
        ("⭕", "Round Neck"),
        ("🔽", "V-Neck"),
        ("▪️", "Square Neck"),
        ("⬆️", "High Neck"),
        ("↔️", "Off-Shoulder"),
        ("🔲", "Boat Neck"),
        ("❤️", "Sweetheart"),
        ("📐", "Halter"),
        ("👔", "Collared"),
        ("🔳", "Scoop Neck"),
        ("💧", "Cowl Neck"),
        ("🎀", "Strapless")
    ]

    static let outfitTypes: [(String, String)] = [
        ("👗", "Dress"),
        ("👕", "Top & Jeans"),
        ("👚", "Blouse & Skirt"),
        ("🧥", "Blazer Look"),
        ("👘", "Saree"),
        ("🥻", "Lehenga"),
        ("👔", "Formal Shirt"),
        ("🎽", "Crop Top"),
        ("🧶", "Sweater"),
        ("🩱", "Jumpsuit")
    ]

    static let outfitColors: [(String, String)] = [
        ("⬛", "Black"),
        ("⬜", "White"),
        ("🔴", "Red"),
        ("🩷", "Pink"),
        ("🔵", "Navy"),
        ("🟢", "Green"),
        ("🟡", "Yellow"),
        ("🟣", "Purple"),
        ("🟤", "Brown"),
        ("🟠", "Orange"),
        ("🩶", "Grey"),
        ("🫐", "Blue")
    ]

    static let occasions: [(String, String)] = [
        ("☕", "Casual"),
        ("💼", "Office"),
        ("🎉", "Party"),
        ("💒", "Wedding"),
        ("🍽️", "Date Night"),
        ("🎓", "Formal Event")
    ]
}
