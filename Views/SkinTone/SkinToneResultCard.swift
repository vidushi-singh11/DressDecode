import SwiftUI

struct SkinToneResultCard: View {
    let recommendation: SkinToneRecommendation
    let onReset: () -> Void

    @State private var animateIn = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.rose)

                    Text("Your Color Palette")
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

            // Skin tone description
            HStack(spacing: 10) {
                Image(systemName: "person.fill")
                    .foregroundStyle(AppTheme.burgundy)
                Text(recommendation.skinToneDescription)
                    .font(AppTheme.headlineFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.burgundy.opacity(0.06))
            )

            // Brightening Colors
            colorSection(
                title: "Colors That Brighten You",
                icon: "sun.max.fill",
                iconColor: AppTheme.gold,
                colors: recommendation.brighteningColors,
                bgColor: AppTheme.gold.opacity(0.06)
            )

            // Colors to Avoid
            colorSection(
                title: "Colors to Avoid",
                icon: "xmark.circle.fill",
                iconColor: AppTheme.rose,
                colors: recommendation.colorsToAvoid,
                bgColor: AppTheme.rose.opacity(0.06)
            )

            // Best Metal Tone
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AppTheme.gold.opacity(0.12))
                        .frame(width: 36, height: 36)

                    Image(systemName: "diamond.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(AppTheme.gold)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Best Metal")
                        .font(AppTheme.captionFont(size: 11))
                        .foregroundStyle(AppTheme.taupe)

                    Text(recommendation.bestMetalTone)
                        .font(AppTheme.headlineFont(size: 15))
                        .foregroundStyle(AppTheme.charcoal)
                }

                Spacer()
            }

            // Suggested Combination
            VStack(alignment: .leading, spacing: 8) {
                Label("Suggested Combo", systemImage: "tshirt.fill")
                    .font(AppTheme.headlineFont(size: 14))
                    .foregroundStyle(AppTheme.burgundy)

                Text(recommendation.suggestedCombination)
                    .font(AppTheme.bodyFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal.opacity(0.8))
                    .lineSpacing(3)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.burgundy.opacity(0.05))
            )

            // Attire recommendation
            VStack(alignment: .leading, spacing: 8) {
                Label("Best Attire Style", systemImage: "hanger")
                    .font(AppTheme.headlineFont(size: 14))
                    .foregroundStyle(AppTheme.plum)

                Text(recommendation.attireRecommendation)
                    .font(AppTheme.bodyFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal.opacity(0.8))
                    .lineSpacing(3)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.plum.opacity(0.05))
            )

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
                    .fill(AppTheme.gold.opacity(0.06))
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
                        colors: [AppTheme.rose.opacity(0.3), AppTheme.gold.opacity(0.2)],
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

    // MARK: - Color Section

    private func colorSection(title: String, icon: String, iconColor: Color, colors: String, bgColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(AppTheme.headlineFont(size: 14))
                .foregroundStyle(iconColor)

            FlowLayout(spacing: 8) {
                ForEach(colors.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }, id: \.self) { color in
                    Text(color)
                        .font(AppTheme.captionFont(size: 12))
                        .foregroundStyle(AppTheme.charcoal)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule()
                                .fill(bgColor)
                        )
                        .overlay(
                            Capsule()
                                .stroke(iconColor.opacity(0.2), lineWidth: 0.5)
                        )
                }
            }
        }
    }
}
