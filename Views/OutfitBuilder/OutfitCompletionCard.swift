import SwiftUI

struct OutfitCompletionCard: View {
    let completion: OutfitCompletion
    let onReset: () -> Void

    @State private var animateIn = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppTheme.burgundy)

                    Text("Your Complete Look")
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

            // Matching Bottom
            resultRow(icon: "arrow.down.circle.fill", iconColor: AppTheme.burgundy, title: "Matching Bottom", value: completion.matchingBottom)

            // Why it works
            VStack(alignment: .leading, spacing: 6) {
                Label("Why This Works", systemImage: "lightbulb.min.fill")
                    .font(AppTheme.captionFont(size: 11))
                    .foregroundStyle(AppTheme.gold)

                Text(completion.bottomRationale)
                    .font(AppTheme.bodyFont(size: 13))
                    .foregroundStyle(AppTheme.charcoal.opacity(0.7))
                    .lineSpacing(3)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.gold.opacity(0.06))
            )

            // Color Combination
            resultRow(icon: "paintpalette.fill", iconColor: AppTheme.rose, title: "Color Combo", value: completion.colorCombination)

            // Layering Piece
            resultRow(icon: "square.stack.3d.up.fill", iconColor: AppTheme.taupe, title: "Layer With", value: completion.layeringPiece)

            // Accessory
            resultRow(icon: "bag.fill", iconColor: AppTheme.gold, title: "Accessory", value: completion.accessory)

            // Footwear
            resultRow(icon: "shoe.fill", iconColor: AppTheme.plum, title: "Footwear", value: completion.footwear)

            // Style Tip
            VStack(alignment: .leading, spacing: 8) {
                Label("Style Tip", systemImage: "sparkles")
                    .font(AppTheme.headlineFont(size: 14))
                    .foregroundStyle(AppTheme.burgundy)

                Text(completion.styleTip)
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
                        colors: [AppTheme.burgundy.opacity(0.3), AppTheme.gold.opacity(0.2)],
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
                    .font(AppTheme.headlineFont(size: 14))
                    .foregroundStyle(AppTheme.charcoal)
            }

            Spacer()
        }
    }
}
