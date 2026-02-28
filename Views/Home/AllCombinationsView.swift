import SwiftUI

struct AllCombinationsView: View {
    private var store = RecentCombinationsStore.shared

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            if store.combinations.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        // Summary
                        HStack(spacing: 12) {
                            statBadge(
                                value: "\(store.combinations.count)",
                                label: "Total",
                                icon: "sparkles"
                            )
                            statBadge(
                                value: "\(uniqueFeatures)",
                                label: "Features",
                                icon: "square.grid.2x2"
                            )
                        }
                        .padding(.top, 4)

                        // Date-grouped list
                        ForEach(store.groupedByDate, id: \.0) { dateLabel, combos in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(dateLabel)
                                    .font(AppTheme.headlineFont(size: 14))
                                    .foregroundStyle(AppTheme.taupe)
                                    .padding(.leading, 4)

                                VStack(spacing: 8) {
                                    ForEach(combos) { combo in
                                        NavigationLink {
                                            CombinationDetailView(combination: combo)
                                        } label: {
                                            comboRow(combo)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationTitle("All Combinations")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !store.combinations.isEmpty {
                    Button("Clear All") {
                        withAnimation { store.clear() }
                    }
                    .font(AppTheme.captionFont(size: 13))
                    .foregroundStyle(AppTheme.rose)
                }
            }
        }
    }

    // MARK: - Combo Row

    private func comboRow(_ combo: RecentCombination) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(featureColor(for: combo.feature).opacity(0.15))
                    .frame(width: 44, height: 44)

                if combo.icon == "custom.jewelry" {
                    JewelryIconView(size: 20, color: featureColor(for: combo.feature))
                } else {
                    Image(systemName: combo.icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(featureColor(for: combo.feature))
                }
            }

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
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AppTheme.taupe.opacity(0.5))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.85))
                .shadow(color: AppTheme.taupe.opacity(0.06), radius: 6, x: 0, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
        )
    }

    // MARK: - Stat Badge

    private func statBadge(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppTheme.burgundy)

            Text(value)
                .font(AppTheme.headlineFont(size: 22))
                .foregroundStyle(AppTheme.charcoal)

            Text(label)
                .font(AppTheme.captionFont(size: 11))
                .foregroundStyle(AppTheme.taupe)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.85))
                .shadow(color: AppTheme.taupe.opacity(0.06), radius: 6, x: 0, y: 2)
        )
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 40, weight: .medium))
                .foregroundStyle(AppTheme.taupe.opacity(0.3))

            Text("No combinations yet")
                .font(AppTheme.headlineFont(size: 18))
                .foregroundStyle(AppTheme.charcoal.opacity(0.6))

            Text("Your outfit recommendations will appear here as you use the app's features.")
                .font(AppTheme.bodyFont(size: 14))
                .foregroundStyle(AppTheme.taupe)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }

    // MARK: - Helpers

    private var uniqueFeatures: Int {
        Set(store.combinations.map(\.feature)).count
    }

    private func featureColor(for feature: RecentCombination.FeatureSource) -> Color {
        switch feature {
        case .moodSetting: return AppTheme.gold
        case .skinTone: return AppTheme.rose
        case .outfitBuilder: return AppTheme.burgundy
        case .jewelry: return AppTheme.plum
        case .quickDecode: return AppTheme.taupe
        }
    }
}
