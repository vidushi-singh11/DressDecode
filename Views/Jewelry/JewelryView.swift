import SwiftUI

struct JewelryView: View {
    @State private var viewModel = JewelryViewModel()

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Intro
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Find your sparkle")
                            .font(AppTheme.titleFont(size: 24))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("Tell us about your outfit and neckline — we'll match the perfect jewelry.")
                            .font(AppTheme.bodyFont(size: 14))
                            .foregroundStyle(AppTheme.taupe)
                            .lineSpacing(3)
                    }

                    // MARK: - Neckline Selection
                    selectionSection(
                        title: "What's the neckline?",
                        icon: "triangle.fill",
                        options: JewelryInput.necklines,
                        selected: $viewModel.input.selectedNeckline
                    )

                    // MARK: - Outfit Type
                    selectionSection(
                        title: "What are you wearing?",
                        icon: "tshirt.fill",
                        options: JewelryInput.outfitTypes,
                        selected: $viewModel.input.outfitType
                    )

                    // MARK: - Outfit Color
                    selectionSection(
                        title: "Outfit color?",
                        icon: "paintpalette.fill",
                        options: JewelryInput.outfitColors,
                        selected: $viewModel.input.outfitColor
                    )

                    // MARK: - Occasion (optional)
                    selectionSection(
                        title: "Occasion (optional)",
                        icon: "calendar",
                        options: JewelryInput.occasions,
                        selected: $viewModel.input.occasion
                    )

                    // MARK: - Additional Notes
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Anything else?", systemImage: "text.bubble.fill")
                            .font(AppTheme.headlineFont(size: 16))
                            .foregroundStyle(AppTheme.charcoal)

                        TextField("e.g. I prefer minimal jewelry, no dangling earrings...", text: $viewModel.input.additionalNotes, axis: .vertical)
                            .font(AppTheme.bodyFont(size: 14))
                            .lineLimit(2...4)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(.white.opacity(0.8))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
                            )
                    }

                    // MARK: - Generate Button
                    Button {
                        Task {
                            await viewModel.generateRecommendation()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                JewelryIconView(size: 18, color: .white)
                            }

                            Text(viewModel.isLoading ? "Finding your jewels..." : "Match My Jewelry")
                                .font(AppTheme.headlineFont(size: 17))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Capsule()
                                .fill(viewModel.canGenerate
                                      ? AppTheme.buttonGradient
                                      : LinearGradient(colors: [AppTheme.taupe.opacity(0.4), AppTheme.taupe.opacity(0.3)], startPoint: .leading, endPoint: .trailing))
                                .shadow(color: viewModel.canGenerate ? AppTheme.burgundy.opacity(0.3) : .clear, radius: 12, x: 0, y: 6)
                        )
                    }
                    .disabled(!viewModel.canGenerate || viewModel.isLoading)

                    // MARK: - Error
                    if let error = viewModel.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                            Text(error)
                                .font(AppTheme.captionFont(size: 13))
                                .foregroundStyle(AppTheme.charcoal.opacity(0.7))
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(.orange.opacity(0.1))
                        )
                    }

                    // MARK: - Result
                    if viewModel.showResult, let rec = viewModel.recommendation {
                        JewelryResultCard(recommendation: rec, onReset: {
                            viewModel.reset()
                        })
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                .padding(.top, 8)
            }
        }
        .navigationTitle("Jewelry Match")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear {
            viewModel.resetAll()
        }
    }

    // MARK: - Selection Section

    private func selectionSection(
        title: String,
        icon: String,
        options: [(String, String)],
        selected: Binding<String>
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(AppTheme.headlineFont(size: 16))
                .foregroundStyle(AppTheme.charcoal)

            FlowLayout(spacing: 10) {
                ForEach(options, id: \.1) { emoji, label in
                    ChipButton(emoji: emoji, label: label, isSelected: selected.wrappedValue == label) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            selected.wrappedValue = (selected.wrappedValue == label) ? "" : label
                        }
                    }
                }
            }
        }
    }
}
