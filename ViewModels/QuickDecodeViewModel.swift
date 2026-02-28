import SwiftUI
import FoundationModels

@MainActor @Observable
final class QuickDecodeViewModel {
    var messages: [ChatMessage] = []
    var currentInput: String = ""
    var isLoading = false

    // Stored as Any? because LanguageModelSession is iOS 26+ only
    private var _session: Any?
    private let aiManager = AIAvailabilityManager.shared

    struct ChatMessage: Identifiable, Sendable {
        let id = UUID()
        let role: Role
        let text: String

        enum Role: Sendable {
            case user, assistant
        }
    }

    init() {
        aiManager.refreshAvailability()
        setupSession()
        // Add availability-aware welcome message
        if aiManager.isAvailable {
            messages.append(ChatMessage(
                role: .assistant,
                text: "Hey! 👋 I'm your style decoder. Tell me what you need — describe your mood, occasion, an outfit you're working with, or a jewelry question. I'll ask follow-up questions if I need more details to give you the best recommendation!"
            ))
        } else {
            let reason = aiManager.statusMessage ?? "AI is currently unavailable."
            messages.append(ChatMessage(
                role: .assistant,
                text: "Hey! 👋 I'd love to help with your style, but I can't right now.\n\n⚠️ \(reason)\n\nOnce resolved, come back and I'll be ready to decode your style! ✨"
            ))
        }
    }

    private func setupSession() {
        guard aiManager.isAvailable else { return }

        if #available(iOS 26, *) {
            let instructions = """
            You are DressDecode, an expert AI fashion stylist. Your job is to help users with \
            complete outfit and styling recommendations.

            IMPORTANT RULES:
            1. If the user's message is incomplete or missing key details, you MUST ask follow-up \
            questions before giving a recommendation. Ask ONE or TWO questions at a time, not all at once.

            Key details you need before recommending:
            - Mood or how they want to feel (confident, relaxed, playful, etc.)
            - Occasion or setting (office, party, date, wedding, casual outing, etc.)
            - Season or weather
            - Gender
            - Any existing pieces they want to match (for outfit building)
            - Neckline type (for jewelry recommendations)

            2. When you have enough info, provide a DETAILED recommendation with:
            - Specific attire type and style
            - Specific color names (not "blue" but "Powder Blue" or "Steel Blue")
            - Matching accessories
            - Footwear
            - Jewelry suggestions with metal tone
            - A style tip

            3. Format your responses in a clean, readable way using bullet points and emojis.
            4. Be warm, encouraging, and fashion-forward. Use a friendly conversational tone.
            5. If the user asks about jewelry specifically, ask about their neckline and outfit color.
            6. If asking about skin tone colors, ask about their skin tone and undertone.
            7. Keep responses concise and focused — no more than a short paragraph for questions, \
            and well-organized sections for full recommendations.
            """

            _session = LanguageModelSession(instructions: instructions)
        }
    }

    func sendMessage() async {
        let text = currentInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        messages.append(ChatMessage(role: .user, text: text))
        currentInput = ""
        isLoading = true

        // Re-check availability before every send (model may have become ready)
        aiManager.refreshAvailability()

        guard aiManager.isAvailable else {
            let reason = aiManager.statusMessage ?? "AI is currently unavailable."
            print("[QuickDecode] ⚠️ AI unavailable: \(reason)")
            messages.append(ChatMessage(
                role: .assistant,
                text: "⚠️ \(reason)"
            ))
            isLoading = false
            return
        }

        if #available(iOS 26, *) {
            do {
                // Ensure session exists (it may have been nil if model wasn't ready at init)
                if _session == nil { setupSession() }

                guard let session = _session as? LanguageModelSession else {
                    isLoading = false
                    return
                }

                let response = try await session.respond(to: text)
                messages.append(ChatMessage(role: .assistant, text: response.content))
            } catch {
                print("[QuickDecode] ❌ Error during session.respond: \(error)")
                messages.append(ChatMessage(
                    role: .assistant,
                    text: "I'm having trouble right now. Please make sure Apple Intelligence is enabled and try again. 💫"
                ))
            }
        }

        isLoading = false
    }

    func resetConversation() {
        messages.removeAll()
        _session = nil
        aiManager.refreshAvailability()
        setupSession()

        if aiManager.isAvailable {
            messages.append(ChatMessage(
                role: .assistant,
                text: "Fresh start! 🌟 Tell me what style help you need — mood-based outfits, skin tone colors, outfit matching, or jewelry pairing. I'm all ears!"
            ))
        } else {
            let reason = aiManager.statusMessage ?? "AI is currently unavailable."
            messages.append(ChatMessage(
                role: .assistant,
                text: "⚠️ \(reason)\n\nPlease resolve this and try again! ✨"
            ))
        }
    }
}
