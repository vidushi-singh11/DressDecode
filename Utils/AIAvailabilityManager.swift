import SwiftUI
import FoundationModels

/// Centralized manager for checking Foundation Model (Apple Intelligence) availability.
/// Uses `SystemLanguageModel.default.availability` on iOS 26+ to determine if the
/// on-device LLM is ready before attempting AI calls.
@MainActor @Observable
final class AIAvailabilityManager {
    static let shared = AIAvailabilityManager()

    /// Whether the AI model is available and ready to use.
    private(set) var isAvailable: Bool = false

    /// A user-friendly status message when the model is NOT available. Nil when available.
    private(set) var statusMessage: String?

    /// SF Symbol icon name reflecting the current availability status.
    private(set) var statusIcon: String = "cpu"

    private init() {
        refreshAvailability()
    }

    /// Re-checks model availability. Call this on view appear or before AI operations.
    func refreshAvailability() {
        if #available(iOS 26, *) {
            let model = SystemLanguageModel.default
            switch model.availability {
            case .available:
                isAvailable = true
                statusMessage = nil
                statusIcon = "checkmark.circle.fill"
                print("[AIAvailability] ✅ Model is available and ready.")

            case .unavailable(let reason):
                isAvailable = false
                switch reason {
                case .deviceNotEligible:
                    statusMessage = "This device doesn't support Apple Intelligence. An iPhone 15 Pro or newer is required."
                    statusIcon = "iphone.slash"
                    print("[AIAvailability] ❌ Device not eligible for Apple Intelligence.")
                case .appleIntelligenceNotEnabled:
                    statusMessage = "Apple Intelligence is not enabled. Please enable it in Settings → Apple Intelligence & Siri to use AI features."
                    statusIcon = "gear.badge.xmark"
                    print("[AIAvailability] ❌ Apple Intelligence is not enabled in Settings.")
                case .modelNotReady:
                    statusMessage = "The AI model is still downloading. Please wait a moment and try again."
                    statusIcon = "arrow.down.circle"
                    print("[AIAvailability] ⏳ Model not ready (still downloading).")
                @unknown default:
                    statusMessage = "AI features are currently unavailable. Please check your device settings."
                    statusIcon = "exclamationmark.triangle"
                    print("[AIAvailability] ❌ Unknown unavailability reason.")
                }
            @unknown default:
                isAvailable = false
                statusMessage = "Unable to determine AI availability."
                statusIcon = "questionmark.circle"
                print("[AIAvailability] ❌ Unknown availability case.")
            }
        } else {
            isAvailable = false
            statusMessage = "AI features require iOS 26 or later with Apple Intelligence enabled."
            statusIcon = "arrow.up.circle"
            print("[AIAvailability] ❌ iOS version < 26. FoundationModels not available.")
        }
    }
}
