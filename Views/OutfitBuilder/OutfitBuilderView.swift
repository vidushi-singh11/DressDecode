import SwiftUI
import PhotosUI

struct OutfitBuilderView: View {
    @State private var viewModel = OutfitBuilderViewModel()

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Intro
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Complete your look")
                            .font(AppTheme.titleFont(size: 24))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("Got a piece you love? We'll build the perfect outfit around it.")
                            .font(AppTheme.bodyFont(size: 14))
                            .foregroundStyle(AppTheme.taupe)
                            .lineSpacing(3)
                    }

                    // MARK: - Mode Selection
                    if viewModel.inputMode == .choose {
                        modeSelectionView
                    }

                    // MARK: - Gender (always visible in photo/manual)
                    if viewModel.inputMode != .choose {
                        genderSection
                    }

                    // MARK: - Photo Path
                    if viewModel.inputMode == .photo {
                        photoInputSection
                    }

                    // MARK: - Manual Path
                    if viewModel.inputMode == .manual {
                        manualInputSection
                    }

                    // MARK: - Additional Notes
                    if viewModel.inputMode != .choose {
                        additionalNotesSection
                    }

                    // MARK: - Generate Button
                    if viewModel.inputMode != .choose {
                        generateButton
                    }

                    // MARK: - Error
                    if let error = viewModel.errorMessage {
                        errorBanner(error)
                    }

                    // MARK: - Result
                    if viewModel.showResult, let comp = viewModel.completion {
                        OutfitCompletionCard(completion: comp, onReset: {
                            viewModel.reset()
                            viewModel.inputMode = .choose
                        })
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                .padding(.top, 8)
            }
        }
        .navigationTitle("Outfit Builder")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear {
            viewModel.resetAll()
        }
        .sheet(isPresented: $viewModel.showPhotoTips) {
            OutfitPhotoTipsSheet()
        }
        .onChange(of: viewModel.selectedPhotoItem) { _, _ in
            Task {
                await viewModel.processSelectedPhoto()
            }
        }
    }

    // MARK: - Mode Selection

    private var modeSelectionView: some View {
        VStack(spacing: 14) {
            Button {
                viewModel.showPhotoTips = true
                Task {
                    try? await Task.sleep(for: .seconds(0.3))
                    viewModel.switchToPhoto()
                }
            } label: {
                modeCard(
                    icon: "camera.fill",
                    iconColor: AppTheme.burgundy,
                    title: "Upload Outfit Photo",
                    subtitle: "We'll analyze your existing garment's color and style",
                    bgColor: AppTheme.blush.opacity(0.3)
                )
            }
            .buttonStyle(.plain)

            Button {
                viewModel.switchToManual()
            } label: {
                modeCard(
                    icon: "hand.tap.fill",
                    iconColor: AppTheme.plum,
                    title: "Describe Your Garment",
                    subtitle: "Tell us the type, color, and we'll match it",
                    bgColor: AppTheme.rose.opacity(0.15)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func modeCard(icon: String, iconColor: Color, title: String, subtitle: String, bgColor: Color) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(bgColor)
                    .frame(width: 52, height: 52)

                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(iconColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppTheme.headlineFont(size: 16))
                    .foregroundStyle(AppTheme.charcoal)

                Text(subtitle)
                    .font(AppTheme.captionFont(size: 12))
                    .foregroundStyle(AppTheme.taupe)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppTheme.taupe.opacity(0.5))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.white.opacity(0.85))
                .shadow(color: AppTheme.taupe.opacity(0.08), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
        )
    }

    // MARK: - Gender

    private var genderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("I am", systemImage: "person.fill")
                .font(AppTheme.headlineFont(size: 16))
                .foregroundStyle(AppTheme.charcoal)

            HStack(spacing: 10) {
                ForEach(OutfitBuilderInput.genders, id: \.1) { emoji, label in
                    ChipButton(emoji: emoji, label: label, isSelected: viewModel.input.selectedGender == label) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            viewModel.input.selectedGender = (viewModel.input.selectedGender == label) ? "" : label
                        }
                    }
                }
            }
        }
    }

    // MARK: - Photo Input

    private var photoInputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Your Garment", systemImage: "camera.fill")
                    .font(AppTheme.headlineFont(size: 16))
                    .foregroundStyle(AppTheme.charcoal)

                Spacer()

                Button("Photo Tips") {
                    viewModel.showPhotoTips = true
                }
                .font(AppTheme.captionFont(size: 12))
                .foregroundStyle(AppTheme.burgundy)

                Button("Describe Instead") {
                    viewModel.switchToManual()
                }
                .font(AppTheme.captionFont(size: 12))
                .foregroundStyle(AppTheme.taupe)
            }

            if let image = viewModel.selectedImage {
                VStack(spacing: 12) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(AppTheme.gold.opacity(0.3), lineWidth: 1.5)
                        )

                    if viewModel.isAnalyzingPhoto {
                        HStack(spacing: 8) {
                            ProgressView()
                                .tint(AppTheme.burgundy)
                            Text("Analyzing garment...")
                                .font(AppTheme.captionFont(size: 13))
                                .foregroundStyle(AppTheme.taupe)
                        }
                    }

                    if let desc = viewModel.detectedGarmentDescription {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text(desc)
                                .font(AppTheme.captionFont(size: 12))
                                .foregroundStyle(AppTheme.charcoal.opacity(0.7))
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.green.opacity(0.08))
                        )
                    }

                    PhotosPicker(selection: $viewModel.selectedPhotoItem, matching: .images) {
                        Label("Choose Different Photo", systemImage: "arrow.triangle.2.circlepath")
                            .font(AppTheme.captionFont(size: 13))
                            .foregroundStyle(AppTheme.burgundy)
                    }
                }
            } else {
                PhotosPicker(selection: $viewModel.selectedPhotoItem, matching: .images) {
                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.blush.opacity(0.4))
                                .frame(width: 70, height: 70)

                            Image(systemName: "tshirt.fill")
                                .font(.system(size: 28, weight: .medium))
                                .foregroundStyle(AppTheme.burgundy)
                        }

                        Text("Tap to upload your garment photo")
                            .font(AppTheme.headlineFont(size: 15))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("We'll detect the color and suggest what pairs with it")
                            .font(AppTheme.captionFont(size: 12))
                            .foregroundStyle(AppTheme.taupe)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                            .foregroundStyle(AppTheme.taupe.opacity(0.25))
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(AppTheme.blush.opacity(0.08))
                    )
                }
            }
        }
    }

    // MARK: - Manual Input

    private var manualInputSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Describe Your Garment")
                    .font(AppTheme.headlineFont(size: 16))
                    .foregroundStyle(AppTheme.charcoal)

                Spacer()

                Button("Use Photo Instead") {
                    viewModel.switchToPhoto()
                }
                .font(AppTheme.captionFont(size: 12))
                .foregroundStyle(AppTheme.burgundy)
            }

            // Garment type
            VStack(alignment: .leading, spacing: 10) {
                Label("What piece do you have?", systemImage: "tshirt.fill")
                    .font(AppTheme.headlineFont(size: 15))
                    .foregroundStyle(AppTheme.charcoal)

                FlowLayout(spacing: 10) {
                    ForEach(OutfitBuilderInput.garmentTypes, id: \.1) { emoji, label in
                        ChipButton(emoji: emoji, label: label, isSelected: viewModel.input.garmentType == label) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                viewModel.input.garmentType = (viewModel.input.garmentType == label) ? "" : label
                            }
                        }
                    }
                }
            }

            // Color
            VStack(alignment: .leading, spacing: 10) {
                Label("What color is it?", systemImage: "paintpalette.fill")
                    .font(AppTheme.headlineFont(size: 15))
                    .foregroundStyle(AppTheme.charcoal)

                FlowLayout(spacing: 10) {
                    ForEach(OutfitBuilderInput.commonColors, id: \.1) { emoji, label in
                        ChipButton(emoji: emoji, label: label, isSelected: viewModel.input.garmentColor == label) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                viewModel.input.garmentColor = (viewModel.input.garmentColor == label) ? "" : label
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Additional Notes

    private var additionalNotesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Anything else?", systemImage: "text.bubble.fill")
                .font(AppTheme.headlineFont(size: 16))
                .foregroundStyle(AppTheme.charcoal)

            TextField("e.g. I also have gold earrings, going for brunch...", text: $viewModel.input.additionalNotes, axis: .vertical)
                .font(AppTheme.bodyFont(size: 14))
                .foregroundStyle(AppTheme.charcoal)
                .tint(AppTheme.burgundy)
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
    }

    // MARK: - Generate Button

    private var generateButton: some View {
        Button {
            Task {
                await viewModel.generateCompletion()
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

                Text(viewModel.isLoading ? "Building your outfit..." : "Complete My Outfit")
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
    }

    // MARK: - Error

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(AppTheme.captionFont(size: 13))
                .foregroundStyle(AppTheme.charcoal.opacity(0.7))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.orange.opacity(0.1))
        )
    }
}

// MARK: - Outfit Photo Tips Sheet

struct OutfitPhotoTipsSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let tips: [(icon: String, title: String, description: String)] = [
        ("tshirt.fill", "Lay It Flat", "Lay the garment flat on a clean surface or hang it up for a clear shot."),
        ("sun.max.fill", "Good Lighting", "Use natural daylight so the true color of the fabric shows."),
        ("camera.fill", "Full Garment", "Make sure the entire garment is visible — collar to hem."),
        ("circle.lefthalf.filled", "Plain Background", "Use a white or neutral background to avoid color interference."),
        ("sparkles", "No Filters", "Use the original unedited photo for accurate color detection."),
        ("tag.fill", "Show Details", "If there are patterns or textures, make sure they're visible.")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.ivory.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.burgundy.opacity(0.1))
                                .frame(width: 80, height: 80)

                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 34, weight: .medium))
                                .foregroundStyle(AppTheme.burgundy)
                        }
                        .padding(.top, 8)

                        Text("Outfit Photo Guide")
                            .font(AppTheme.titleFont(size: 24))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("Follow these tips so we can accurately detect your garment")
                            .font(AppTheme.bodyFont(size: 14))
                            .foregroundStyle(AppTheme.taupe)
                            .multilineTextAlignment(.center)

                        VStack(spacing: 12) {
                            ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(AppTheme.burgundy.opacity(0.08))
                                            .frame(width: 42, height: 42)

                                        Image(systemName: tip.icon)
                                            .font(.system(size: 17, weight: .medium))
                                            .foregroundStyle(AppTheme.burgundy)
                                    }

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(tip.title)
                                            .font(AppTheme.headlineFont(size: 14))
                                            .foregroundStyle(AppTheme.charcoal)

                                        Text(tip.description)
                                            .font(AppTheme.captionFont(size: 12))
                                            .foregroundStyle(AppTheme.taupe)
                                            .lineSpacing(2)
                                    }

                                    Spacer()
                                }
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(.white.opacity(0.8))
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Got it") {
                        dismiss()
                    }
                    .font(AppTheme.headlineFont(size: 15))
                    .foregroundStyle(AppTheme.burgundy)
                }
            }
        }
    }
}
