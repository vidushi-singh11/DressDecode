import SwiftUI
import FoundationModels
import CoreImage
import PhotosUI

@MainActor @Observable
final class SkinToneViewModel {
    // Input
    var input = SkinToneInput()
    var selectedPhotoItem: PhotosPickerItem?
    var selectedImage: UIImage?
    var detectedSkinDescription: String?

    // Output
    var recommendation: SkinToneRecommendation?
    var isLoading = false
    var isAnalyzingPhoto = false
    var errorMessage: String?
    var showResult = false

    private let aiManager = AIAvailabilityManager.shared

    // UI State
    var inputMode: InputMode = .choose
    var showPhotoTips = false

    enum InputMode {
        case choose, photo, manual
    }

    var canGenerate: Bool {
        switch inputMode {
        case .photo:
            return detectedSkinDescription != nil
        case .manual:
            return !input.selectedTone.isEmpty && !input.selectedUndertone.isEmpty
        case .choose:
            return false
        }
    }

    // MARK: - Photo Analysis

    func processSelectedPhoto() async {
        guard let item = selectedPhotoItem else { return }
        isAnalyzingPhoto = true
        detectedSkinDescription = nil

        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let uiImage = UIImage(data: data) else {
                errorMessage = "Could not load the selected image."
                isAnalyzingPhoto = false
                return
            }

            selectedImage = uiImage
            let skinDesc = analyzeSkinTone(from: uiImage)
            detectedSkinDescription = skinDesc

        } catch {
            errorMessage = "Failed to load photo: \(error.localizedDescription)"
        }

        isAnalyzingPhoto = false
    }

    // MARK: - Skin Tone Analysis via CoreImage

    private nonisolated func analyzeSkinTone(from image: UIImage) -> String {
        guard let ciImage = CIImage(image: image) else {
            return "Medium skin tone with neutral undertone"
        }

        let extent = ciImage.extent
        let centerRect = CGRect(
            x: extent.midX - extent.width * 0.15,
            y: extent.midY - extent.height * 0.15,
            width: extent.width * 0.3,
            height: extent.height * 0.3
        )

        let context = CIContext()

        guard let croppedImage = CIFilter(name: "CICrop", parameters: [
            kCIInputImageKey: ciImage,
            "inputRectangle": CIVector(cgRect: centerRect)
        ])?.outputImage,
              let avgFilter = CIFilter(name: "CIAreaAverage", parameters: [
                  kCIInputImageKey: croppedImage,
                  kCIInputExtentKey: CIVector(cgRect: croppedImage.extent)
              ])?.outputImage else {
            return "Medium skin tone with neutral undertone"
        }

        var pixel = [UInt8](repeating: 0, count: 4)
        context.render(avgFilter, toBitmap: &pixel, rowBytes: 4,
                       bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                       format: .RGBA8, colorSpace: CGColorSpaceCreateDeviceRGB())

        let r = CGFloat(pixel[0]) / 255.0
        let g = CGFloat(pixel[1]) / 255.0
        let b = CGFloat(pixel[2]) / 255.0

        let luminance = 0.299 * r + 0.587 * g + 0.114 * b
        let warmth = r - b

        let toneCategory: String
        if luminance > 0.75 {
            toneCategory = "Fair"
        } else if luminance > 0.65 {
            toneCategory = "Light"
        } else if luminance > 0.55 {
            toneCategory = "Medium"
        } else if luminance > 0.45 {
            toneCategory = "Tan"
        } else if luminance > 0.35 {
            toneCategory = "Brown"
        } else {
            toneCategory = "Deep"
        }

        let undertone: String
        if warmth > 0.08 {
            undertone = "warm"
        } else if warmth < -0.02 {
            undertone = "cool"
        } else {
            undertone = "neutral"
        }

        return "\(toneCategory) skin tone with \(undertone) undertone (luminance: \(String(format: "%.2f", luminance)), red-blue warmth: \(String(format: "%.2f", warmth)))"
    }

    // MARK: - Generate Recommendation

    func generateRecommendation() async {
        guard canGenerate else { return }

        isLoading = true
        errorMessage = nil
        recommendation = nil
        showResult = false

        let skinInfo: String
        switch inputMode {
        case .photo:
            skinInfo = "Analyzed from photo: \(detectedSkinDescription ?? "Medium skin tone")"
        case .manual:
            skinInfo = "Skin tone: \(input.selectedTone), Undertone: \(input.selectedUndertone)"
        case .choose:
            return
        }

        // Check model availability before building prompt
        aiManager.refreshAvailability()
        guard aiManager.isAvailable else {
            errorMessage = aiManager.statusMessage
            print("[SkinTone] ⚠️ AI unavailable: \(aiManager.statusMessage ?? "unknown")")
            isLoading = false
            return
        }

        if #available(iOS 26, *) {
            let prompt = """
            You are DressDecode, an expert color analyst and fashion stylist specializing in \
            skin tone-based color recommendations. Based on the following skin tone details, \
            provide comprehensive color and outfit recommendations:

            \(skinInfo)
            \(input.additionalNotes.isEmpty ? "" : "Additional preferences: \(input.additionalNotes)")

            Consider color theory and how different colors interact with skin tones:
            - Which colors will make the complexion look radiant and bright
            - Which colors may wash out or create unwanted shadows on the skin
            - Best color combinations for both casual and formal settings
            - Specific color names (not generic like "blue" but "Powder Blue" or "Steel Blue")
            Be creative, fashion-forward, and specific. Provide actionable style advice.
            """

            do {
                let session = LanguageModelSession()
                let result = try await session.respond(to: prompt, generating: GenSkinToneRecommendation.self)
                recommendation = SkinToneRecommendation(from: result.content)
                // Save to recent combinations
                if let rec = recommendation {
                    let toneLabel = inputMode == .manual ? "\(input.selectedTone) \(input.selectedUndertone)" : "Photo Analysis"
                    RecentCombinationsStore.shared.add(RecentCombination(
                        feature: .skinTone,
                        title: rec.skinToneDescription,
                        colorInfo: rec.brighteningColors.components(separatedBy: ",").prefix(2).joined(separator: ", "),
                        context: toneLabel,
                        icon: "paintpalette.fill",
                        details: [
                            .init(label: "Skin Tone", value: rec.skinToneDescription, icon: "person.fill"),
                            .init(label: "Colors That Brighten", value: rec.brighteningColors, icon: "sun.max"),
                            .init(label: "Colors To Avoid", value: rec.colorsToAvoid, icon: "xmark.circle"),
                            .init(label: "Suggested Outfit", value: rec.suggestedCombination, icon: "tshirt"),
                            .init(label: "Attire Style", value: rec.attireRecommendation, icon: "theatermasks"),
                            .init(label: "Best Metal Tone", value: rec.bestMetalTone, icon: "paintbrush"),
                            .init(label: "Style Tip", value: rec.styleTip, icon: "lightbulb"),
                        ]
                    ))
                }
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    showResult = true
                }
            } catch {
                print("[SkinTone] ❌ Error during generation: \(error)")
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
            detectedSkinDescription = nil
            selectedImage = nil
            selectedPhotoItem = nil
        }
    }

    func resetAll() {
        recommendation = nil
        showResult = false
        errorMessage = nil
        isLoading = false
        isAnalyzingPhoto = false
        detectedSkinDescription = nil
        selectedImage = nil
        selectedPhotoItem = nil
        input = SkinToneInput()
        inputMode = .choose
    }

    func switchToManual() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            inputMode = .manual
            selectedImage = nil
            selectedPhotoItem = nil
            detectedSkinDescription = nil
        }
    }

    func switchToPhoto() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            inputMode = .photo
            input.selectedTone = ""
            input.selectedUndertone = ""
        }
    }
}
