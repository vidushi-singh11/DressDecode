import SwiftUI

struct JewelryResultCard: View {
    let recommendation: JewelryRecommendation
    let onReset: () -> Void

    @State private var animateIn = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    JewelryIconView(size: 22, color: AppTheme.gold)

                    Text("Your Jewelry Set")
                        .font(AppTheme.titleFont(size: 20))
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

            // Metal Tone Badge
            HStack(spacing: 8) {
                Image(systemName: "circle.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(metalColor(for: recommendation.metalTone))

                Text("Best Metal: \(recommendation.metalTone)")
                    .font(AppTheme.headlineFont(size: 13))
                    .foregroundStyle(AppTheme.charcoal)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(AppTheme.gold.opacity(0.1))
            )

            // Necklace
            jewelryRow(
                icon: "circle.circle.fill",
                iconColor: AppTheme.gold,
                title: "Necklace",
                value: recommendation.necklace
            )

            // Necklace Rationale
            VStack(alignment: .leading, spacing: 6) {
                Label("Why This Works", systemImage: "lightbulb.min.fill")
                    .font(AppTheme.captionFont(size: 11))
                    .foregroundStyle(AppTheme.gold)

                Text(recommendation.necklaceRationale)
                    .font(AppTheme.bodyFont(size: 13))
                    .foregroundStyle(AppTheme.charcoal.opacity(0.7))
                    .lineSpacing(3)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.gold.opacity(0.05))
            )

            // Earrings
            jewelryRow(
                icon: "sparkle",
                iconColor: AppTheme.rose,
                title: "Earrings",
                value: recommendation.earrings
            )

            // Bracelet
            jewelryRow(
                icon: "circle.dashed",
                iconColor: AppTheme.plum,
                title: "Bracelet",
                value: recommendation.bracelet
            )

            // Rings
            jewelryRow(
                icon: "circle.and.line.horizontal.fill",
                iconColor: AppTheme.taupe,
                title: "Rings",
                value: recommendation.rings
            )

            // Style Tip
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    JewelryIconView(size: 16, color: AppTheme.burgundy)
                    Text("Jewelry Tip")
                        .font(AppTheme.headlineFont(size: 14))
                        .foregroundStyle(AppTheme.burgundy)
                }

                Text(recommendation.styleTip)
                    .font(AppTheme.bodyFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal.opacity(0.75))
                    .lineSpacing(4)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.burgundy.opacity(0.04))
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
                        colors: [AppTheme.gold.opacity(0.4), AppTheme.rose.opacity(0.2)],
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

    private func jewelryRow(icon: String, iconColor: Color, title: String, value: String) -> some View {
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
                    .font(AppTheme.headlineFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal)
            }

            Spacer()
        }
    }

    private func metalColor(for metal: String) -> Color {
        let lower = metal.lowercased()
        if lower.contains("gold") && lower.contains("rose") {
            return Color(red: 0.72, green: 0.43, blue: 0.47)
        } else if lower.contains("gold") {
            return AppTheme.gold
        } else if lower.contains("silver") {
            return Color.gray
        } else {
            return AppTheme.taupe
        }
    }
}
