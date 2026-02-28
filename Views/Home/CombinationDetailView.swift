import SwiftUI

struct CombinationDetailView: View {
    let combination: RecentCombination

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {

                    // MARK: - Header Card
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(featureColor.opacity(0.15))
                                .frame(width: 64, height: 64)

                            if combination.icon == "custom.jewelry" {
                                JewelryIconView(size: 30, color: featureColor)
                            } else {
                                Image(systemName: combination.icon)
                                    .font(.system(size: 26, weight: .medium))
                                    .foregroundStyle(featureColor)
                            }
                        }

                        Text(combination.title)
                            .font(AppTheme.headlineFont(size: 20))
                            .foregroundStyle(AppTheme.charcoal)
                            .multilineTextAlignment(.center)

                        // Feature badge + timestamp
                        HStack(spacing: 10) {
                            Text(combination.feature.rawValue)
                                .font(AppTheme.captionFont(size: 11))
                                .foregroundStyle(featureColor)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule()
                                        .fill(featureColor.opacity(0.12))
                                )

                            Text(combination.formattedDate)
                                .font(AppTheme.captionFont(size: 11))
                                .foregroundStyle(AppTheme.taupe)
                        }

                        // Color info & context
                        HStack(spacing: 8) {
                            Label(combination.colorInfo, systemImage: "paintpalette")
                                .font(AppTheme.captionFont(size: 12))
                                .foregroundStyle(AppTheme.charcoal.opacity(0.7))

                            if !combination.context.isEmpty {
                                Circle()
                                    .fill(AppTheme.taupe.opacity(0.3))
                                    .frame(width: 3, height: 3)

                                Text(combination.context)
                                    .font(AppTheme.captionFont(size: 12))
                                    .foregroundStyle(AppTheme.taupe)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.white.opacity(0.85))
                            .shadow(color: AppTheme.taupe.opacity(0.08), radius: 12, x: 0, y: 4)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                    )

                    // MARK: - Details
                    if !combination.details.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Recommendation Details")
                                .font(AppTheme.headlineFont(size: 16))
                                .foregroundStyle(AppTheme.charcoal)

                            VStack(spacing: 0) {
                                ForEach(Array(combination.details.enumerated()), id: \.element.id) { index, detail in
                                    detailRow(detail: detail)

                                    if index < combination.details.count - 1 {
                                        Divider()
                                            .padding(.leading, 48)
                                    }
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white.opacity(0.85))
                                    .shadow(color: AppTheme.taupe.opacity(0.06), radius: 8, x: 0, y: 3)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
                            )
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Outfit Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Detail Row

    private func detailRow(detail: RecentCombination.DetailItem) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(featureColor.opacity(0.1))
                    .frame(width: 36, height: 36)

                Image(systemName: detail.icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(featureColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(detail.label)
                    .font(AppTheme.captionFont(size: 11))
                    .foregroundStyle(AppTheme.taupe)
                    .textCase(.uppercase)

                Text(detail.value)
                    .font(AppTheme.bodyFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Feature Color

    private var featureColor: Color {
        switch combination.feature {
        case .moodSetting: return AppTheme.gold
        case .skinTone: return AppTheme.rose
        case .outfitBuilder: return AppTheme.burgundy
        case .jewelry: return AppTheme.plum
        case .quickDecode: return AppTheme.taupe
        }
    }
}
