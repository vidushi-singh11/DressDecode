import SwiftUI

struct OutfitResultCard: View {
    let recommendation: OutfitRecommendation
    let onReset: () -> Void

    @State private var animateIn = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.gold)

                    Text("Your Outfit")
                        .font(AppTheme.titleFont(size: 22))
                        .foregroundStyle(AppTheme.charcoal)
                }

                Spacer()

                Button(action: onReset) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.burgundy)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(AppTheme.blush.opacity(0.5))
                        )
                }
            }

            // Attire Type
            resultRow(icon: "tshirt.fill", iconColor: AppTheme.burgundy, title: "Attire", value: recommendation.attireType)

            // Colors
            HStack(spacing: 12) {
                colorChip(label: recommendation.primaryColor, isPrimary: true)
                colorChip(label: recommendation.accentColor, isPrimary: false)
            }

            // Accessory
            resultRow(icon: "bag.fill", iconColor: AppTheme.gold, title: "Accessory", value: recommendation.accessory)

            // Footwear
            resultRow(icon: "shoe.fill", iconColor: AppTheme.rose, title: "Footwear", value: recommendation.footwear)

            // Style Tip
            VStack(alignment: .leading, spacing: 8) {
                Label("Style Tip", systemImage: "lightbulb.fill")
                    .font(AppTheme.headlineFont(size: 14))
                    .foregroundStyle(AppTheme.gold)

                Text(recommendation.styleTip)
                    .font(AppTheme.bodyFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal.opacity(0.75))
                    .lineSpacing(4)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.gold.opacity(0.08))
            )
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.white.opacity(0.9))
                .shadow(color: AppTheme.taupe.opacity(0.15), radius: 16, x: 0, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [AppTheme.gold.opacity(0.4), AppTheme.burgundy.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .scaleEffect(animateIn ? 1 : 0.9)
        .opacity(animateIn ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                animateIn = true
            }
        }
    }

    // MARK: - Helpers

    private func resultRow(icon: String, iconColor: Color, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 36, height: 36)

                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(iconColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppTheme.captionFont(size: 11))
                    .foregroundStyle(AppTheme.taupe)

                Text(value)
                    .font(AppTheme.headlineFont(size: 15))
                    .foregroundStyle(AppTheme.charcoal)
            }

            Spacer()
        }
    }

    private func colorChip(label: String, isPrimary: Bool) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isPrimary ? AppTheme.burgundy : AppTheme.gold)
                .frame(width: 14, height: 14)

            VStack(alignment: .leading, spacing: 1) {
                Text(isPrimary ? "Primary" : "Accent")
                    .font(AppTheme.captionFont(size: 10))
                    .foregroundStyle(AppTheme.taupe)

                Text(label)
                    .font(AppTheme.headlineFont(size: 13))
                    .foregroundStyle(AppTheme.charcoal)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isPrimary ? AppTheme.burgundy.opacity(0.06) : AppTheme.gold.opacity(0.08))
        )
    }
}
