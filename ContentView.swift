import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var viewModel = OnboardingViewModel()
    @State private var showSplash = true

    var body: some View {
        ZStack {
            // Main app content (always in hierarchy for state preservation)
            Group {
                if hasCompletedOnboarding || viewModel.isOnboardingComplete {
                    MainTabView()
                        .transition(.opacity.combined(with: .scale(scale: 1.02)))
                } else {
                    OnboardingView(viewModel: viewModel)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: viewModel.isOnboardingComplete)
            .onChange(of: viewModel.isOnboardingComplete) { _, newValue in
                if newValue {
                    hasCompletedOnboarding = true
                }
            }

            // Splash screen overlay
            if showSplash {
                SplashScreenView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(3.0))
            withAnimation(.easeInOut(duration: 0.6)) {
                showSplash = false
            }
        }
    }
}
