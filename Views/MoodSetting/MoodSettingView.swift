import SwiftUI

struct MoodSettingView: View {
    @State private var viewModel = MoodSettingViewModel()

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {

                    // MARK: - Intro
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Tell us your vibe")
                            .font(AppTheme.titleFont(size: 24))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("Select your mood, occasion & season to get a personalized outfit recommendation.")
                            .font(AppTheme.bodyFont(size: 14))
                            .foregroundStyle(AppTheme.taupe)
                            .lineSpacing(3)
                    }

                    // MARK: - Mood Selection
                    selectionSection(
                        title: "How are you feeling?",
                        icon: "face.smiling.fill",
                        options: MoodSettingInput.moods,
                        selected: $viewModel.input.selectedMood
                    )

                    // MARK: - Occasion Selection
                    selectionSection(
                        title: "What's the occasion?",
                        icon: "calendar",
                        options: MoodSettingInput.occasions,
                        selected: $viewModel.input.selectedOccasion
                    )

                    // MARK: - Season Selection
                    selectionSection(
                        title: "What season is it?",
                        icon: "cloud.sun.fill",
                        options: MoodSettingInput.seasons,
                        selected: $viewModel.input.selectedSeason
                    )

                    // MARK: - Additional Notes
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Anything else?", systemImage: "text.bubble.fill")
                            .font(AppTheme.headlineFont(size: 16))
                            .foregroundStyle(AppTheme.charcoal)

                        TextField("e.g. I prefer pastels, no heels...", text: $viewModel.input.additionalNotes, axis: .vertical)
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
                                Image(systemName: "wand.and.stars")
                                    .font(.system(size: 16, weight: .semibold))
                            }

                            Text(viewModel.isLoading ? "Decoding your style..." : "Decode My Outfit")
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

                    // MARK: - Error Message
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

                    // MARK: - Result Card
                    if viewModel.showResult, let rec = viewModel.recommendation {
                        OutfitResultCard(recommendation: rec, onReset: {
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
        .navigationTitle("Mood & Setting")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear {
            viewModel.resetAll()
        }
    }

    // MARK: - Selection Section Builder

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

            WrappingHStack(options: options, selected: selected)
        }
    }
}

// MARK: - Wrapping Chip Layout

struct WrappingHStack: View {
    let options: [(String, String)]
    @Binding var selected: String

    var body: some View {
        FlowLayout(spacing: 10) {
            ForEach(options, id: \.1) { emoji, label in
                ChipButton(emoji: emoji, label: label, isSelected: selected == label) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        selected = (selected == label) ? "" : label
                    }
                }
            }
        }
    }
}

// MARK: - Chip Button

struct ChipButton: View {
    let emoji: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(emoji)
                    .font(.system(size: 16))
                Text(label)
                    .font(AppTheme.captionFont(size: 13))
                    .foregroundStyle(isSelected ? .white : AppTheme.charcoal)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? AppTheme.burgundy : .white.opacity(0.85))
                    .shadow(color: isSelected ? AppTheme.burgundy.opacity(0.2) : AppTheme.taupe.opacity(0.08), radius: 6, x: 0, y: 3)
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : Color.white.opacity(0.4), lineWidth: 0.5)
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - FlowLayout (wrapping horizontal layout)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(in: proposal.width ?? 0, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(in: bounds.width, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func layout(in width: CGFloat, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxWidth = max(maxWidth, x)
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
