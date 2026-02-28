import SwiftUI

struct FeatureCardView: View {
    let item: FeatureItem
    @State private var isPressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top — Icon area
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(item.backgroundColor.opacity(0.6))

                if item.icon == "custom.jewelry" {
                    JewelryIconView(size: 42, color: item.accentColor)
                } else {
                    Image(systemName: item.icon)
                        .font(.system(size: 36, weight: .medium))
                        .foregroundStyle(item.accentColor)
                        .symbolEffect(.pulse, options: .repeating.speed(0.3))
                }
            }
            .frame(height: 110)
            .padding(10)

            // Bottom — Title, subtitle, arrow
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(AppTheme.headlineFont(size: 15))
                        .foregroundStyle(AppTheme.charcoal)
                        .lineLimit(1)

                    Text(item.subtitle)
                        .font(AppTheme.captionFont(size: 11))
                        .foregroundStyle(AppTheme.charcoal.opacity(0.55))
                        .lineLimit(2)
                }

                Spacer()

                ZStack {
                    Circle()
                        .fill(item.accentColor.opacity(0.15))
                        .frame(width: 28, height: 28)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(item.accentColor)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white.opacity(0.85))
                .shadow(color: AppTheme.taupe.opacity(0.12), radius: 12, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}
