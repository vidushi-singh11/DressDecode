import SwiftUI

struct OnboardingCardView: View {
    let item: OnboardingItem
    let isActive: Bool

    var body: some View {
        VStack(spacing: 28) {
            // Icon circle
            ZStack {
                Circle()
                    .fill(item.accentColor.opacity(0.12))
                    .frame(width: 110, height: 110)

                Circle()
                    .fill(item.accentColor.opacity(0.06))
                    .frame(width: 140, height: 140)

                Image(systemName: item.icon)
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(item.accentColor)
                    .symbolEffect(.bounce, value: isActive)
            }
            .padding(.top, 16)

            // Title
            Text(item.title)
                .font(AppTheme.titleFont(size: 26))
                .foregroundStyle(AppTheme.charcoal)
                .multilineTextAlignment(.center)

            // Description
            Text(item.description)
                .font(AppTheme.bodyFont(size: 16))
                .foregroundStyle(AppTheme.charcoal.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 8)

            Spacer()
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .glassCard()
        .scaleEffect(isActive ? 1.0 : 0.85)
        .opacity(isActive ? 1.0 : 0.5)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: isActive)
    }
}
