import SwiftUI

struct HomeView: View {
    let features = FeatureItem.items
    @State private var animateCards = false
    private var recentStore = RecentCombinationsStore.shared

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.ivory.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {

                        // MARK: - Greeting
                        VStack(alignment: .leading, spacing: 6) {
                            Text("What would you like\nto decode today?")
                                .font(AppTheme.titleFont(size: 26))
                                .foregroundStyle(AppTheme.charcoal)
                                .lineSpacing(4)

                            Text("Your personal style assistant")
                                .font(AppTheme.bodyFont(size: 15))
                                .foregroundStyle(AppTheme.taupe)
                        }
                        .padding(.top, 8)

                        // MARK: - Feature Cards Grid (2×2)
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(Array(features.enumerated()), id: \.element.id) { index, feature in
                                NavigationLink {
                                    destinationView(for: feature)
                                } label: {
                                    FeatureCardView(item: feature)
                                        .opacity(animateCards ? 1 : 0)
                                        .offset(y: animateCards ? 0 : 30)
                                        .animation(
                                            .spring(response: 0.6, dampingFraction: 0.75)
                                            .delay(Double(index) * 0.1),
                                            value: animateCards
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        // MARK: - Quick Start Button
                        NavigationLink {
                            QuickDecodeView()
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(AppTheme.burgundy)
                                        .frame(width: 42, height: 42)

                                    Image(systemName: "wand.and.stars")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(.white)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Quick Decode")
                                        .font(AppTheme.headlineFont(size: 16))
                                        .foregroundStyle(AppTheme.charcoal)

                                    Text("Answer a few questions, get a full look")
                                        .font(AppTheme.captionFont(size: 12))
                                        .foregroundStyle(AppTheme.taupe)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(AppTheme.burgundy)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white.opacity(0.85))
                                    .shadow(color: AppTheme.taupe.opacity(0.1), radius: 10, x: 0, y: 4)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .compositingGroup()
                        .opacity(animateCards ? 1 : 0)
                        .offset(y: animateCards ? 0 : 20)
                        .animation(
                            .spring(response: 0.6, dampingFraction: 0.75).delay(0.5),
                            value: animateCards
                        )

                        // MARK: - Recent Combinations
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("Recent Combinations")
                                    .font(AppTheme.headlineFont(size: 18))
                                    .foregroundStyle(AppTheme.charcoal)

                                Spacer()

                                if !recentStore.combinations.isEmpty {
                                    NavigationLink {
                                        AllCombinationsView()
                                    } label: {
                                        HStack(spacing: 4) {
                                            Text("See All")
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 10, weight: .semibold))
                                        }
                                        .font(AppTheme.captionFont(size: 13))
                                        .foregroundStyle(AppTheme.burgundy)
                                    }
                                }
                            }

                            if recentStore.combinations.isEmpty {
                                // Empty state
                                VStack(spacing: 10) {
                                    Image(systemName: "sparkle")
                                        .font(.system(size: 28, weight: .medium))
                                        .foregroundStyle(AppTheme.taupe.opacity(0.4))

                                    Text("No combinations yet")
                                        .font(AppTheme.headlineFont(size: 14))
                                        .foregroundStyle(AppTheme.taupe.opacity(0.6))

                                    Text("Use any feature above to get outfit recommendations — they'll appear here!")
                                        .font(AppTheme.captionFont(size: 12))
                                        .foregroundStyle(AppTheme.taupe.opacity(0.5))
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 28)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.white.opacity(0.5))
                                )
                            } else {
                                VStack(spacing: 10) {
                                    ForEach(Array(recentStore.recentTen.enumerated()), id: \.element.id) { index, combo in
                                        NavigationLink {
                                            CombinationDetailView(combination: combo)
                                        } label: {
                                            HStack(spacing: 14) {
                                                // Icon
                                                ZStack {
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .fill(featureColor(for: combo.feature, index: index).opacity(0.2))
                                                        .frame(width: 44, height: 44)

                                                    if combo.icon == "custom.jewelry" {
                                                        JewelryIconView(size: 20, color: featureColor(for: combo.feature, index: index))
                                                    } else {
                                                        Image(systemName: combo.icon)
                                                            .font(.system(size: 18, weight: .medium))
                                                            .foregroundStyle(featureColor(for: combo.feature, index: index))
                                                    }
                                                }

                                                // Text
                                                VStack(alignment: .leading, spacing: 3) {
                                                    Text(combo.title)
                                                        .font(AppTheme.headlineFont(size: 13))
                                                        .foregroundStyle(AppTheme.charcoal)
                                                        .lineLimit(1)

                                                    HStack(spacing: 6) {
                                                        Text(combo.colorInfo)
                                                            .font(AppTheme.captionFont(size: 11))
                                                            .foregroundStyle(AppTheme.taupe)
                                                            .lineLimit(1)

                                                        Circle()
                                                            .fill(AppTheme.taupe.opacity(0.3))
                                                            .frame(width: 3, height: 3)

                                                        Text(combo.relativeDate)
                                                            .font(AppTheme.captionFont(size: 11))
                                                            .foregroundStyle(AppTheme.taupe)
                                                            .lineLimit(1)
                                                    }
                                                }

                                                Spacer()

                                                // Chevron
                                                Image(systemName: "chevron.right")
                                                    .font(.system(size: 11, weight: .semibold))
                                                    .foregroundStyle(AppTheme.taupe.opacity(0.4))
                                            }
                                            .padding(12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .fill(.white.opacity(0.8))
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                        .opacity(animateCards ? 1 : 0)
                        .animation(
                            .easeOut(duration: 0.5).delay(0.6),
                            value: animateCards
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("DressDecode")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                withAnimation {
                    animateCards = true
                }
            }
        }
    }

    // MARK: - Navigation Routing

    @ViewBuilder
    private func destinationView(for feature: FeatureItem) -> some View {
        switch feature.id {
        case 0:
            MoodSettingView()
        case 1:
            SkinToneView()
        case 2:
            OutfitBuilderView()
        case 3:
            JewelryView()
        default:
            FeatureDetailView(feature: feature)
        }
    }

    // MARK: - Feature Color

    private func featureColor(for feature: RecentCombination.FeatureSource, index: Int) -> Color {
        switch feature {
        case .moodSetting: return AppTheme.gold
        case .skinTone: return AppTheme.rose
        case .outfitBuilder: return AppTheme.burgundy
        case .jewelry: return AppTheme.plum
        case .quickDecode: return AppTheme.taupe
        }
    }
}
