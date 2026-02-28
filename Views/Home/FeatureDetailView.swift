import SwiftUI

struct FeatureDetailView: View {
    let feature: FeatureItem

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(feature.backgroundColor.opacity(0.5))
                        .frame(width: 120, height: 120)

                    Image(systemName: feature.icon)
                        .font(.system(size: 48, weight: .medium))
                        .foregroundStyle(feature.accentColor)
                }

                Text(feature.title)
                    .font(AppTheme.titleFont(size: 28))
                    .foregroundStyle(AppTheme.charcoal)

                Text(feature.subtitle)
                    .font(AppTheme.bodyFont(size: 16))
                    .foregroundStyle(AppTheme.charcoal.opacity(0.6))

                Text("Coming soon...")
                    .font(AppTheme.captionFont(size: 14))
                    .foregroundStyle(AppTheme.taupe)
                    .padding(.top, 20)
            }
            .padding()
        }
        .navigationTitle(feature.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
