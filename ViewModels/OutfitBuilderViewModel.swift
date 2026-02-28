import SwiftUI
import FoundationModels
import CoreImage
import PhotosUI

@MainActor @Observable
final class OutfitBuilderViewModel {
    // Input
    var input = OutfitBuilderInput()
    var selectedPhotoItem: PhotosPickerItem?
    var selectedImage: UIImage?
    var detectedGarmentDescription: String?

    // Output
    var completion: OutfitCompletion?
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
            return detectedGarmentDescription != nil && !input.selectedGender.isEmpty
        case .manual:
            return !input.selectedGender.isEmpty && !input.garmentType.isEmpty && !input.garmentColor.isEmpty
        case .choose:
            return false
        }
    }

    // MARK: - Photo Analysis

    func processSelectedPhoto() async {
        guard let item = selectedPhotoItem else { return }
        isAnalyzingPhoto = true
        detectedGarmentDescription = nil

        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let uiImage = UIImage(data: data) else {
                errorMessage = "Could not load the selected image."
                isAnalyzingPhoto = false
                return
            }

            selectedImage = uiImage
            let desc = analyzeGarment(from: uiImage)
            detectedGarmentDescription = desc

        } catch {
            errorMessage = "Failed to load photo: \(error.localizedDescription)"
        }

        isAnalyzingPhoto = false
    }

    // MARK: - Garment Analysis via CoreImage

    private nonisolated func analyzeGarment(from image: UIImage) -> String {
        guard let ciImage = CIImage(image: image) else {
            return "A clothing item with medium tones"
        }

        let extent = ciImage.extent
        let context = CIContext()

        // Sample multiple regions to understand the garment
        let regions: [(name: String, rect: CGRect)] = [
            ("upper", CGRect(x: extent.midX - extent.width * 0.2,
                             y: extent.midY + extent.height * 0.1,
                             width: extent.width * 0.4,
                             height: extent.height * 0.25)),
            ("center", CGRect(x: extent.midX - extent.width * 0.2,
                              y: extent.midY - extent.height * 0.15,
                              width: extent.width * 0.4,
                              height: extent.height * 0.3)),
            ("lower", CGRect(x: extent.midX - extent.width * 0.2,
                             y: extent.minY + extent.height * 0.1,
                             width: extent.width * 0.4,
                             height: extent.height * 0.25))
        ]

        var colorDescriptions: [String] = []

        for region in regions {
            if let cropped = CIFilter(name: "CICrop", parameters: [
                kCIInputImageKey: ciImage,
                "inputRectangle": CIVector(cgRect: region.rect)
            ])?.outputImage,
               let avgFilter = CIFilter(name: "CIAreaAverage", parameters: [
                   kCIInputImageKey: cropped,
                   kCIInputExtentKey: CIVector(cgRect: cropped.extent)
               ])?.outputImage {

                var pixel = [UInt8](repeating: 0, count: 4)
                context.render(avgFilter, toBitmap: &pixel, rowBytes: 4,
                               bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                               format: .RGBA8, colorSpace: CGColorSpaceCreateDeviceRGB())

                let colorName = classifyColor(
                    r: CGFloat(pixel[0]) / 255.0,
                    g: CGFloat(pixel[1]) / 255.0,
                    b: CGFloat(pixel[2]) / 255.0
                )
                colorDescriptions.append("\(region.name) area: \(colorName)")
            }
        }

        let dominantColor = colorDescriptions.isEmpty ? "unknown color" : colorDescriptions.joined(separator: ", ")
        return "Garment photographed with colors — \(dominantColor)"
    }

    private nonisolated func classifyColor(r: CGFloat, g: CGFloat, b: CGFloat) -> String {
        let luminance = 0.299 * r + 0.587 * g + 0.114 * b

        if luminance > 0.85 { return "white/ivory" }
        if luminance < 0.15 { return "black" }

        let maxC = max(r, g, b)
        let minC = min(r, g, b)
        let saturation = maxC > 0 ? (maxC - minC) / maxC : 0

        if saturation < 0.15 {
            if luminance > 0.6 { return "light grey" }
            if luminance > 0.35 { return "grey" }
            return "dark grey/charcoal"
        }

        if r > g && r > b {
            if g > b * 1.3 { return r > 0.7 ? "orange/amber" : "brown/tan" }
            return r > 0.6 ? (g > 0.4 ? "coral/salmon" : "red") : "maroon/burgundy"
        }
        if g > r && g > b {
            return g > 0.5 ? "green" : "dark green/olive"
        }
        if b > r && b > g {
            return b > 0.5 ? (r > 0.3 ? "purple/lavender" : "blue") : "navy/dark blue"
        }
        if r > 0.6 && g > 0.4 && b > 0.5 { return "pink/rose" }
        if r > 0.5 && b > 0.5 { return "purple/plum" }

        return "medium toned"
    }

    // MARK: - Generate Completion

    func generateCompletion() async {
        guard canGenerate else { return }

        isLoading = true
        errorMessage = nil
        completion = nil
        showResult = false

        let garmentInfo: String
        switch inputMode {
        case .photo:
            garmentInfo = """
            Analyzed from photo: \(detectedGarmentDescription ?? "A clothing item")
            Gender: \(input.selectedGender)
            """
        case .manual:
            garmentInfo = """
            Gender: \(input.selectedGender)
            Existing garment: \(input.garmentColor) \(input.garmentType)
            """
        case .choose:
            return
        }

        // Check model availability before building prompt
        aiManager.refreshAvailability()
        guard aiManager.isAvailable else {
            errorMessage = aiManager.statusMessage
            print("[OutfitBuilder] ⚠️ AI unavailable: \(aiManager.statusMessage ?? "unknown")")
            isLoading = false
            return
        }

        if #available(iOS 26, *) {
            let prompt = """
            You are DressDecode, an expert fashion stylist specializing in outfit completion. \
            A user has an incomplete outfit and needs your help to build a complete, stylish look.

            \(garmentInfo)
            \(input.additionalNotes.isEmpty ? "" : "Additional details: \(input.additionalNotes)")

            Based on the existing garment, suggest:
            1. The best matching bottom wear (specific type and color)
            2. Why this particular bottom type works with their existing piece
            3. The complete color combination
            4. A layering piece if it would elevate the look
            5. A statement accessory
            6. Perfect footwear

            Use specific color names (e.g. "Dusty Rose" not just "pink"). \
            Consider fashion rules like color theory, silhouette balance, and current trends. \
            Make the outfit cohesive and ready-to-wear. Be creative and fashion-forward.
            """

            do {
                let session = LanguageModelSession()
                let result = try await session.respond(to: prompt, generating: GenOutfitCompletion.self)
                completion = OutfitCompletion(from: result.content)
                // Save to recent combinations
                if let comp = completion {
                    let garment = inputMode == .manual ? "\(input.garmentColor) \(input.garmentType)" : "Photo Garment"
                    RecentCombinationsStore.shared.add(RecentCombination(
                        feature: .outfitBuilder,
                        title: "\(garment) + \(comp.matchingBottom)",
                        colorInfo: comp.colorCombination,
                        context: input.selectedGender,
                        icon: "tshirt.fill",
                        details: [
                            .init(label: "Matching Bottom", value: comp.matchingBottom, icon: "rectangle.bottomhalf.filled"),
                            .init(label: "Why It Works", value: comp.bottomRationale, icon: "lightbulb"),
                            .init(label: "Color Combination", value: comp.colorCombination, icon: "paintpalette"),
                            .init(label: "Layering Piece", value: comp.layeringPiece, icon: "square.3.layers.3d"),
                            .init(label: "Accessory", value: comp.accessory, icon: "bag"),
                            .init(label: "Footwear", value: comp.footwear, icon: "shoe"),
                            .init(label: "Style Tip", value: comp.styleTip, icon: "sparkles"),
                        ]
                    ))
                }
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    showResult = true
                }
            } catch {
                print("[OutfitBuilder] ❌ Error during generation: \(error)")
                errorMessage = "Unable to generate recommendation. Please check that Apple Intelligence is enabled."
            }
        }

        isLoading = false
    }

    func reset() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            completion = nil
            showResult = false
            errorMessage = nil
            detectedGarmentDescription = nil
            selectedImage = nil
            selectedPhotoItem = nil
        }
    }

    func resetAll() {
        completion = nil
        showResult = false
        errorMessage = nil
        isLoading = false
        isAnalyzingPhoto = false
        detectedGarmentDescription = nil
        selectedImage = nil
        selectedPhotoItem = nil
        input = OutfitBuilderInput()
        inputMode = .choose
    }

    func switchToManual() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            inputMode = .manual
            selectedImage = nil
            selectedPhotoItem = nil
            detectedGarmentDescription = nil
        }
    }

    func switchToPhoto() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            inputMode = .photo
            input.garmentType = ""
            input.garmentColor = ""
        }
    }
}
