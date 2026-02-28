import SwiftUI
import FoundationModels

@MainActor @Observable
final class MoodSettingViewModel {
    var input = MoodSettingInput()
    var recommendation: OutfitRecommendation?
    var isLoading = false
    var errorMessage: String?
    var showResult = false

    private let aiManager = AIAvailabilityManager.shared

    var canGenerate: Bool {
        !input.selectedMood.isEmpty &&
        !input.selectedOccasion.isEmpty &&
        !input.selectedSeason.isEmpty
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
            print("[MoodSetting] ⚠️ AI unavailable: \(aiManager.statusMessage ?? "unknown")")
            isLoading = false
            return
        }

        if #available(iOS 26, *) {
            let prompt = """
            You are DressDecode, an expert fashion stylist AI. Based on the following details, \
            recommend the perfect outfit:

            Mood: \(input.selectedMood)
            Occasion: \(input.selectedOccasion)
            Season: \(input.selectedSeason)
            \(input.additionalNotes.isEmpty ? "" : "Additional preferences: \(input.additionalNotes)")

            Provide a specific, stylish outfit recommendation with exact color combination (not generic like "blue" \
            but specific like "Powder Blue" or "Steel Blue"), a specific attire type, matching accessory, \
            footwear, and a brief style tip. Be creative and fashion-forward.
            """

            do {
                let session = LanguageModelSession()
                let result = try await session.respond(to: prompt, generating: GenOutfitRecommendation.self)
                recommendation = OutfitRecommendation(from: result.content)
                // Save to recent combinations
                if let rec = recommendation {
                    RecentCombinationsStore.shared.add(RecentCombination(
                        feature: .moodSetting,
                        title: rec.attireType,
                        colorInfo: "\(rec.primaryColor) + \(rec.accentColor)",
                        context: "\(input.selectedMood) · \(input.selectedOccasion)",
                        icon: "sun.max.fill",
                        details: [
                            .init(label: "Attire", value: rec.attireType, icon: "tshirt"),
                            .init(label: "Primary Color", value: rec.primaryColor, icon: "paintbrush"),
                            .init(label: "Accent Color", value: rec.accentColor, icon: "paintpalette"),
                            .init(label: "Accessory", value: rec.accessory, icon: "bag"),
                            .init(label: "Footwear", value: rec.footwear, icon: "shoe"),
                            .init(label: "Style Tip", value: rec.styleTip, icon: "lightbulb"),
                        ]
                    ))
                }
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    showResult = true
                }
            } catch {
                print("[MoodSetting] ❌ Error during generation: \(error)")
                errorMessage = "Unable to generate recommendation. Please check that Apple Intelligence is enabled on your device."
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
        input = MoodSettingInput()
    }
}
