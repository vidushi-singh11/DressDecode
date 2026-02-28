import SwiftUI
import FoundationModels

@MainActor @Observable
final class JewelryViewModel {
    var input = JewelryInput()
    var recommendation: JewelryRecommendation?
    var isLoading = false
    var errorMessage: String?
    var showResult = false

    private let aiManager = AIAvailabilityManager.shared

    var canGenerate: Bool {
        !input.selectedNeckline.isEmpty &&
        !input.outfitType.isEmpty &&
        !input.outfitColor.isEmpty
    }

    func generateRecommendation() async {
        guard canGenerate else { return }

        isLoading = true
        errorMessage = nil
        recommendation = nil
        showResult = false

        // Check model availability before building prompt
        aiManager.refreshAvailability()
        guard aiManager.isAvailable else {
            errorMessage = aiManager.statusMessage
            print("[Jewelry] ⚠️ AI unavailable: \(aiManager.statusMessage ?? "unknown")")
            isLoading = false
            return
        }

        if #available(iOS 26, *) {
            let prompt = """
            You are DressDecode, an expert jewelry stylist who specializes in matching jewelry \
            to outfits based on neckline, outfit type, color, and occasion.

            Outfit details:
            - Neckline: \(input.selectedNeckline)
            - Outfit type: \(input.outfitType)
            - Outfit color: \(input.outfitColor)
            \(input.occasion.isEmpty ? "" : "- Occasion: \(input.occasion)")
            \(input.additionalNotes.isEmpty ? "" : "- Additional preferences: \(input.additionalNotes)")

            Based on these details, recommend the perfect jewelry set:
            1. The ideal necklace type that complements the neckline (explain WHY it works)
            2. Earring style and specific color
            3. Bracelet if appropriate (or suggest skipping if over-accessorizing)
            4. Ring suggestion if it adds to the look
            5. The best metal tone for everything

            Key jewelry-neckline rules to follow:
            - V-neck: pendant or lariat necklaces that follow the V line
            - Round neck: choker or short pendant
            - Off-shoulder: statement necklace or choker to highlight collarbone
            - High neck: skip necklace, focus on earrings
            - Square neck: angular or geometric necklaces
            - Sweetheart: delicate pendant that rests above the neckline curve
            - Collared: no necklace or very delicate chain, focus on earrings and bracelets
            - Boat neck: princess-length necklace or skip, statement earrings

            Use specific descriptions with colors (e.g. "Rose gold layered chains" not just "necklace"). \
            Be creative, on-trend, and specific. Consider the outfit color when suggesting metal tones.
            """

            do {
                let session = LanguageModelSession()
                let result = try await session.respond(to: prompt, generating: GenJewelryRecommendation.self)
                recommendation = JewelryRecommendation(from: result.content)
                // Save to recent combinations
                if let rec = recommendation {
                    RecentCombinationsStore.shared.add(RecentCombination(
                        feature: .jewelry,
                        title: rec.necklace,
                        colorInfo: "\(rec.metalTone) · \(rec.earrings)",
                        context: "\(input.selectedNeckline) · \(input.outfitColor) \(input.outfitType)",
                        icon: "custom.jewelry",
                        details: [
                            .init(label: "Necklace", value: rec.necklace, icon: "circle.circle"),
                            .init(label: "Why It Works", value: rec.necklaceRationale, icon: "lightbulb"),
                            .init(label: "Earrings", value: rec.earrings, icon: "staroflife"),
                            .init(label: "Bracelet", value: rec.bracelet, icon: "circle"),
                            .init(label: "Rings", value: rec.rings, icon: "diamond"),
                            .init(label: "Metal Tone", value: rec.metalTone, icon: "paintbrush"),
                            .init(label: "Style Tip", value: rec.styleTip, icon: "sparkles"),
                        ]
                    ))
                }
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    showResult = true
                }
            } catch {
                print("[Jewelry] ❌ Error during generation: \(error)")
                errorMessage = "Unable to generate recommendation. Please check that Apple Intelligence is enabled."
            }
        }

        isLoading = false
    }

    func reset() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            recommendation = nil
            showResult = false
            errorMessage = nil
        }
    }

    func resetAll() {
        recommendation = nil
        showResult = false
        errorMessage = nil
        isLoading = false
        input = JewelryInput()
    }
}
