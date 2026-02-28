import SwiftUI

struct OnboardingView: View {
    @Bindable var viewModel: OnboardingViewModel

    @State private var dragOffset: CGFloat = 0
    @State private var animateTitle = false
    @State private var animateCards = false
    @State private var animateButton = false

    var body: some View {
        ZStack {
            // MARK: - Background
            backgroundView

            VStack(spacing: 0) {
                // MARK: - Top Bar (Logo + Name)
                headerView
                    .padding(.top, 16)
                    .padding(.horizontal, 24)

                Spacer()

                // MARK: - Card Carousel
                cardCarousel
                    .padding(.horizontal, 16)

                // MARK: - Page Indicator
                pageIndicator
                    .padding(.top, 24)

                Spacer()

                // MARK: - Bottom Button
                bottomSection
                    .padding(.horizontal, 32)
                    .padding(.bottom, 48)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateTitle = true
            }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.3)) {
                animateCards = true
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.8)) {
                animateButton = true
            }
        }
    }

    // MARK: - Background

    @State private var animateBlobs = false

    private var backgroundView: some View {
        let pageColors: [[Color]] = [
            [AppTheme.blush, AppTheme.gold, AppTheme.ivory],
            [AppTheme.rose, AppTheme.blush, AppTheme.gold],
            [AppTheme.burgundy.opacity(0.4), AppTheme.rose, AppTheme.blush],
            [AppTheme.plum.opacity(0.4), AppTheme.burgundy.opacity(0.3), AppTheme.gold]
        ]
        let colors = pageColors[min(viewModel.currentPage, pageColors.count - 1)]

        return ZStack {
            AppTheme.ivory.ignoresSafeArea()

            // Blob 1 — large, top-left, slow drift
            Circle()
                .fill(colors[0].opacity(0.55))
                .frame(width: 320, height: 320)
                .blur(radius: 60)
                .offset(
                    x: animateBlobs ? -80 : -140,
                    y: animateBlobs ? -180 : -240
                )
                .scaleEffect(animateBlobs ? 1.1 : 0.9)

            // Blob 2 — medium, top-right
            Circle()
                .fill(colors[1].opacity(0.45))
                .frame(width: 260, height: 260)
                .blur(radius: 55)
                .offset(
                    x: animateBlobs ? 120 : 170,
                    y: animateBlobs ? -100 : -50
                )
                .scaleEffect(animateBlobs ? 0.95 : 1.15)

            // Blob 3 — large, center-right, slow pulse
            Circle()
                .fill(colors[2].opacity(0.4))
                .frame(width: 280, height: 280)
                .blur(radius: 55)
                .offset(
                    x: animateBlobs ? 100 : 60,
                    y: animateBlobs ? 200 : 280
                )
                .scaleEffect(animateBlobs ? 1.15 : 0.85)

            // Blob 4 — small, bottom-left accent
            Circle()
                .fill(colors[0].opacity(0.4))
                .frame(width: 180, height: 180)
                .blur(radius: 40)
                .offset(
                    x: animateBlobs ? -150 : -100,
                    y: animateBlobs ? 350 : 420
                )
                .scaleEffect(animateBlobs ? 1.05 : 0.95)

            // Blob 5 — tiny sparkle, moves freely
            Circle()
                .fill(AppTheme.gold.opacity(0.35))
                .frame(width: 120, height: 120)
                .blur(radius: 35)
                .offset(
                    x: animateBlobs ? 40 : -60,
                    y: animateBlobs ? 80 : 150
                )
                .scaleEffect(animateBlobs ? 1.2 : 0.8)
        }
        .animation(.easeInOut(duration: 0.8), value: viewModel.currentPage)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 4.5)
                .repeatForever(autoreverses: true)
            ) {
                animateBlobs = true
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack(spacing: 10) {
            // Logo icon
            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(AppTheme.burgundy.opacity(0.3), lineWidth: 1)
                )

            Text("DressDecode")
                .font(AppTheme.titleFont(size: 24))
                .foregroundStyle(AppTheme.burgundy)

            Spacer()
        }
        .offset(y: animateTitle ? 0 : -30)
        .opacity(animateTitle ? 1 : 0)
    }

    // MARK: - Card Carousel

    private var cardCarousel: some View {
        GeometryReader { geo in
            let cardWidth = geo.size.width - 64
            let spacing: CGFloat = 16
            let totalCardWidth = cardWidth + spacing
            // Center the active card: start from the horizontal center of the container,
            // offset left by half a card width, then shift by the current page index.
            let centerOffset = (geo.size.width - cardWidth) / 2

            HStack(spacing: spacing) {
                ForEach(viewModel.items) { item in
                    OnboardingCardView(
                        item: item,
                        isActive: item.id == viewModel.currentPage
                    )
                    .frame(width: cardWidth)
                }
            }
            .offset(x: centerOffset - CGFloat(viewModel.currentPage) * totalCardWidth + dragOffset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation.width
                    }
                    .onEnded { value in
                        let threshold: CGFloat = 50
                        if value.translation.width < -threshold {
                            viewModel.nextPage()
                        } else if value.translation.width > threshold {
                            viewModel.previousPage()
                        }
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            dragOffset = 0
                        }
                    }
            )
            .animation(.spring(response: 0.5, dampingFraction: 0.75), value: viewModel.currentPage)
            .frame(maxHeight: .infinity)
        }
        .frame(height: 420)
        .clipped()
        .scaleEffect(animateCards ? 1 : 0.8)
        .opacity(animateCards ? 1 : 0)
    }

    // MARK: - Page Indicator

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(viewModel.items) { item in
                Capsule()
                    .fill(item.id == viewModel.currentPage
                          ? AppTheme.burgundy
                          : AppTheme.taupe.opacity(0.3))
                    .frame(
                        width: item.id == viewModel.currentPage ? 28 : 8,
                        height: 8
                    )
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: viewModel.currentPage)
            }
        }
    }

    // MARK: - Bottom Section

    private var bottomSection: some View {
        VStack(spacing: 16) {
            if viewModel.isLastPage {
                // Get Started button
                Button {
                    viewModel.completeOnboarding()
                } label: {
                    HStack(spacing: 8) {
                        Text("Get Started")
                            .font(AppTheme.headlineFont(size: 18))

                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(AppTheme.buttonGradient)
                            .shadow(color: AppTheme.burgundy.opacity(0.35), radius: 12, x: 0, y: 6)
                    )
                }
                .transition(.scale(scale: 0.8).combined(with: .opacity))
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: viewModel.isLastPage)
            } else {
                // Skip + Next row
                HStack {
                    Button {
                        viewModel.currentPage = viewModel.items.count - 1
                    } label: {
                        Text("Skip")
                            .font(AppTheme.bodyFont(size: 16))
                            .foregroundStyle(AppTheme.taupe)
                    }

                    Spacer()

                    Button {
                        viewModel.nextPage()
                    } label: {
                        HStack(spacing: 6) {
                            Text("Next")
                                .font(AppTheme.headlineFont(size: 16))

                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(AppTheme.burgundy)
                                .shadow(color: AppTheme.burgundy.opacity(0.25), radius: 8, x: 0, y: 4)
                        )
                    }
                }
                .transition(.opacity)
            }
        }
        .opacity(animateButton ? 1 : 0)
        .offset(y: animateButton ? 0 : 20)
    }
}
