import SwiftUI

struct AboutView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.ivory.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {

                        // MARK: - App Icon & Name
                        VStack(spacing: 14) {
                            ZStack {
                                Image("Logo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 70, height: 70)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(AppTheme.burgundy.opacity(0.3), lineWidth: 1.5)
                                    )
                                    .shadow(color: AppTheme.burgundy.opacity(0.2), radius: 12, x: 0, y: 6)
                            }

                            Text("DressDecode")
                                .font(AppTheme.titleFont(size: 28))
                                .foregroundStyle(AppTheme.charcoal)

                            Text("Your Personal Dress Decoder")
                                .font(AppTheme.bodyFont(size: 15))
                                .foregroundStyle(AppTheme.taupe)

                            Text("v1.0")
                                .font(AppTheme.captionFont(size: 12))
                                .foregroundStyle(AppTheme.taupe.opacity(0.6))
                        }
                        .padding(.top, 16)

                        // MARK: - What It Does
                        aboutSection(
                            title: "What is DressDecode?",
                            icon: "questionmark.circle.fill",
                            description: "DressDecode is your AI-powered style assistant that helps you pick the perfect outfit based on your mood, setting, skin tone, and occasion. No more staring at your wardrobe wondering what to wear!"
                        )

                        // MARK: - How It Works
                        aboutSection(
                            title: "How It Works",
                            icon: "gearshape.2.fill",
                            description: "Simply tell us about your mood, the occasion, and your skin tone. We'll recommend the ideal dress type, color palette, accessories, and even the best jewelry for your neckline."
                        )

                        // MARK: - Features
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(spacing: 8) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 16))
                                    .foregroundStyle(AppTheme.gold)

                                Text("Features")
                                    .font(AppTheme.headlineFont(size: 18))
                                    .foregroundStyle(AppTheme.charcoal)
                            }

                            VStack(spacing: 10) {
                                featureRow(icon: "sun.max.fill", color: AppTheme.gold, text: "Mood & setting-based recommendations")
                                featureRow(icon: "paintpalette.fill", color: AppTheme.rose, text: "Skin tone color matching")
                                featureRow(icon: "tshirt.fill", color: AppTheme.burgundy, text: "Complete outfit building")
                                jewelryFeatureRow(text: "Neckline-to-jewelry pairing")
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.8))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
                        )

                        // MARK: - Credits
                        VStack(spacing: 8) {
                            Text("Made with ❤️")
                                .font(AppTheme.bodyFont(size: 14))
                                .foregroundStyle(AppTheme.taupe)

                            Text("© 2026 DressDecode")
                                .font(AppTheme.captionFont(size: 12))
                                .foregroundStyle(AppTheme.taupe.opacity(0.6))
                        }
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Helpers

    private func aboutSection(title: String, icon: String, description: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.burgundy)

                Text(title)
                    .font(AppTheme.headlineFont(size: 18))
                    .foregroundStyle(AppTheme.charcoal)
            }

            Text(description)
                .font(AppTheme.bodyFont(size: 15))
                .foregroundStyle(AppTheme.charcoal.opacity(0.7))
                .lineSpacing(5)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white.opacity(0.8))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
        )
    }

    private func featureRow(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.15))
                    .frame(width: 32, height: 32)

                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(color)
            }

            Text(text)
                .font(AppTheme.bodyFont(size: 14))
                .foregroundStyle(AppTheme.charcoal.opacity(0.7))

            Spacer()
        }
    }

    private func jewelryFeatureRow(text: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(AppTheme.plum.opacity(0.15))
                    .frame(width: 32, height: 32)

                JewelryIconView(size: 18, color: AppTheme.plum)
            }

            Text(text)
                .font(AppTheme.bodyFont(size: 14))
                .foregroundStyle(AppTheme.charcoal.opacity(0.7))

            Spacer()
        }
    }
}
