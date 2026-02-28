import SwiftUI

@MainActor @Observable
final class OnboardingViewModel {
    var currentPage: Int = 0
    var items: [OnboardingItem] = OnboardingItem.items
    var isOnboardingComplete: Bool = false

    var isLastPage: Bool {
        currentPage == items.count - 1
    }

    var progress: CGFloat {
        guard items.count > 1 else { return 1 }
        return CGFloat(currentPage) / CGFloat(items.count - 1)
    }

    func nextPage() {
        guard currentPage < items.count - 1 else { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
            currentPage += 1
        }
    }

    func previousPage() {
        guard currentPage > 0 else { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
            currentPage -= 1
        }
    }

    func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.6)) {
            isOnboardingComplete = true
        }
    }
}
