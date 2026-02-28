import SwiftUI

struct SplashScreenView: View {
    // MARK: - Animation States
    @State private var animateBlobs = false
    @State private var showLogo = false
    @State private var showTitle = false
    @State private var showTagline = false
    @State private var shimmerOffset: CGFloat = -200

    var body: some View {
        ZStack {
            // MARK: - Animated Background
            backgroundView

            VStack(spacing: 0) {
                Spacer()

                // MARK: - Logo
                ZStack {
                    // Outer glow ring
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AppTheme.burgundy.opacity(0.15))
                        .frame(width: 130, height: 130)
                        .blur(radius: 20)
                        .scaleEffect(showLogo ? 1.2 : 0.5)
                        .opacity(showLogo ? 1 : 0)

                    // Main logo circle
                    ZStack {

                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 70, height: 70)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(AppTheme.burgundy.opacity(0.3), lineWidth: 1.5)
                            )
                            .shadow(color: AppTheme.burgundy.opacity(0.2), radius: 12, x: 0, y: 6)
                            .rotationEffect(.degrees(showLogo ? 0 : -90))
                    }
                    .scaleEffect(showLogo ? 1 : 0.3)
                    .opacity(showLogo ? 1 : 0)
                }

                // MARK: - Title
                Text("DressDecode")
                    .font(AppTheme.titleFont(size: 36))
                    .foregroundStyle(AppTheme.burgundy)
                    .padding(.top, 28)
                    .opacity(showTitle ? 1 : 0)
                    .offset(y: showTitle ? 0 : 15)

                // MARK: - Tagline
                Text("Your Personal Style Assistant")
                    .font(AppTheme.bodyFont(size: 16))
                    .foregroundStyle(AppTheme.taupe)
                    .padding(.top, 8)
                    .opacity(showTagline ? 1 : 0)
                    .offset(y: showTagline ? 0 : 10)

                Spacer()

                // MARK: - Bottom Shimmer Bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(AppTheme.taupe.opacity(0.15))
                    .frame(width: 60, height: 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .clear,
                                        AppTheme.gold.opacity(0.6),
                                        .clear
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .offset(x: shimmerOffset)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                    .opacity(showTagline ? 1 : 0)
                    .padding(.bottom, 60)
            }
        }
        .onAppear {
            startAnimations()
        }
    }

    // MARK: - Animated Background

    private var backgroundView: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            // Blob 1 — top-left blush
            Circle()
                .fill(AppTheme.blush.opacity(0.6))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(
                    x: animateBlobs ? -100 : -140,
                    y: animateBlobs ? -220 : -260
                )
                .scaleEffect(animateBlobs ? 1.1 : 0.9)

            // Blob 2 — top-right gold
            Circle()
                .fill(AppTheme.gold.opacity(0.4))
                .frame(width: 240, height: 240)
                .blur(radius: 55)
                .offset(
                    x: animateBlobs ? 130 : 160,
                    y: animateBlobs ? -120 : -80
                )
                .scaleEffect(animateBlobs ? 0.95 : 1.1)

            // Blob 3 — bottom-right rose
            Circle()
                .fill(AppTheme.rose.opacity(0.35))
                .frame(width: 260, height: 260)
                .blur(radius: 55)
                .offset(
                    x: animateBlobs ? 80 : 50,
                    y: animateBlobs ? 250 : 300
                )
                .scaleEffect(animateBlobs ? 1.15 : 0.9)

            // Blob 4 — bottom-left burgundy hint
            Circle()
                .fill(AppTheme.burgundy.opacity(0.15))
                .frame(width: 200, height: 200)
                .blur(radius: 50)
                .offset(
                    x: animateBlobs ? -140 : -110,
                    y: animateBlobs ? 320 : 380
                )
                .scaleEffect(animateBlobs ? 1.05 : 0.95)

            // Blob 5 — center gold sparkle
            Circle()
                .fill(AppTheme.gold.opacity(0.25))
                .frame(width: 140, height: 140)
                .blur(radius: 40)
                .offset(
                    x: animateBlobs ? 20 : -30,
                    y: animateBlobs ? 50 : 100
                )
                .scaleEffect(animateBlobs ? 1.15 : 0.85)
        }
    }

    // MARK: - Animation Sequencing

    private func startAnimations() {
        // Start blob drift
        withAnimation(
            .easeInOut(duration: 4.0)
            .repeatForever(autoreverses: true)
        ) {
            animateBlobs = true
        }

        // Logo — scales in with spring
        withAnimation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.2)) {
            showLogo = true
        }

        // Title — fades in after logo
        withAnimation(.easeOut(duration: 0.6).delay(0.7)) {
            showTitle = true
        }

        // Tagline — fades in last
        withAnimation(.easeOut(duration: 0.5).delay(1.1)) {
            showTagline = true
        }

        // Shimmer loop
        Task {
            try? await Task.sleep(for: .seconds(1.3))
            withAnimation(
                .linear(duration: 1.2)
                .repeatForever(autoreverses: false)
            ) {
                shimmerOffset = 200
            }
        }
    }
}
