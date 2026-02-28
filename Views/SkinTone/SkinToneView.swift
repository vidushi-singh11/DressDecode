import SwiftUI
import PhotosUI

struct SkinToneView: View {
    @State private var viewModel = SkinToneViewModel()

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Intro
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Discover your colors")
                            .font(AppTheme.titleFont(size: 24))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("Find which colors make you glow and which ones to skip.")
                            .font(AppTheme.bodyFont(size: 14))
                            .foregroundStyle(AppTheme.taupe)
                            .lineSpacing(3)
                    }

                    // MARK: - Mode Selection
                    if viewModel.inputMode == .choose {
                        modeSelectionView
                    }

                    // MARK: - Photo Path
                    if viewModel.inputMode == .photo {
                        photoInputSection
                    }

                    // MARK: - Manual Path
                    if viewModel.inputMode == .manual {
                        manualInputSection
                    }

                    // MARK: - Additional Notes (both paths)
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
                    if viewModel.showResult, let rec = viewModel.recommendation {
                        SkinToneResultCard(recommendation: rec, onReset: {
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
        .navigationTitle("Skin Tone")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear {
            viewModel.resetAll()
        }
        .sheet(isPresented: $viewModel.showPhotoTips) {
            PhotoTipsSheet()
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
            // Photo option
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
                    title: "Upload a Photo",
                    subtitle: "We'll analyze your skin tone from your photo",
                    bgColor: AppTheme.blush.opacity(0.3)
                )
            }
            .buttonStyle(.plain)

            // Manual option
            Button {
                viewModel.switchToManual()
            } label: {
                modeCard(
                    icon: "hand.tap.fill",
                    iconColor: AppTheme.plum,
                    title: "Select Manually",
                    subtitle: "Choose your skin tone and undertone",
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

    // MARK: - Photo Input

    private var photoInputSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Upload Your Photo", systemImage: "camera.fill")
                    .font(AppTheme.headlineFont(size: 16))
                    .foregroundStyle(AppTheme.charcoal)

                Spacer()

                Button("Photo Tips") {
                    viewModel.showPhotoTips = true
                }
                .font(AppTheme.captionFont(size: 12))
                .foregroundStyle(AppTheme.burgundy)

                Button("Use Manual") {
                    viewModel.switchToManual()
                }
                .font(AppTheme.captionFont(size: 12))
                .foregroundStyle(AppTheme.taupe)
            }

            if let image = viewModel.selectedImage {
                // Show selected image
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
                            Text("Analyzing skin tone...")
                                .font(AppTheme.captionFont(size: 13))
                                .foregroundStyle(AppTheme.taupe)
                        }
                    }

                    if let desc = viewModel.detectedSkinDescription {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("Detected: \(desc)")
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

                    // Re-pick button
                    PhotosPicker(selection: $viewModel.selectedPhotoItem, matching: .images) {
                        Label("Choose Different Photo", systemImage: "arrow.triangle.2.circlepath")
                            .font(AppTheme.captionFont(size: 13))
                            .foregroundStyle(AppTheme.burgundy)
                    }
                }
            } else {
                // Upload prompt
                PhotosPicker(selection: $viewModel.selectedPhotoItem, matching: .images) {
                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.blush.opacity(0.4))
                                .frame(width: 70, height: 70)

                            Image(systemName: "person.crop.rectangle.badge.plus")
                                .font(.system(size: 28, weight: .medium))
                                .foregroundStyle(AppTheme.burgundy)
                        }

                        Text("Tap to upload your photo")
                            .font(AppTheme.headlineFont(size: 15))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("We'll detect your skin tone automatically")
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
                Text("Select Manually")
                    .font(AppTheme.headlineFont(size: 16))
                    .foregroundStyle(AppTheme.charcoal)

                Spacer()

                Button("Use Photo Instead") {
                    viewModel.switchToPhoto()
                }
                .font(AppTheme.captionFont(size: 12))
                .foregroundStyle(AppTheme.burgundy)
            }

            // Skin tone
            VStack(alignment: .leading, spacing: 10) {
                Label("Skin Tone", systemImage: "circle.lefthalf.filled")
                    .font(AppTheme.headlineFont(size: 15))
                    .foregroundStyle(AppTheme.charcoal)

                FlowLayout(spacing: 10) {
                    ForEach(SkinToneInput.skinTones, id: \.1) { emoji, label in
                        ChipButton(emoji: emoji, label: label, isSelected: viewModel.input.selectedTone == label) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                viewModel.input.selectedTone = (viewModel.input.selectedTone == label) ? "" : label
                            }
                        }
                    }
                }
            }

            // Undertone
            VStack(alignment: .leading, spacing: 10) {
                Label("Undertone", systemImage: "drop.fill")
                    .font(AppTheme.headlineFont(size: 15))
                    .foregroundStyle(AppTheme.charcoal)

                HStack(spacing: 10) {
                    ForEach(SkinToneInput.undertones, id: \.1) { emoji, label in
                        ChipButton(emoji: emoji, label: label, isSelected: viewModel.input.selectedUndertone == label) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                viewModel.input.selectedUndertone = (viewModel.input.selectedUndertone == label) ? "" : label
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

            TextField("e.g. I prefer pastels, cotton fabrics...", text: $viewModel.input.additionalNotes, axis: .vertical)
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
    }

    // MARK: - Generate Button

    private var generateButton: some View {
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
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 16, weight: .semibold))
                }

                Text(viewModel.isLoading ? "Finding your colors..." : "Find My Colors")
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

// MARK: - Photo Tips Sheet

struct PhotoTipsSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let tips: [(icon: String, title: String, description: String)] = [
        ("sun.max.fill", "Good Lighting", "Use natural daylight. Avoid harsh shadows or yellow indoor lights."),
        ("person.fill", "Show Your Skin", "Face and neck should be clearly visible. Avoid heavy makeup."),
        ("camera.fill", "Straight Angle", "Hold the camera at face level. A front-facing selfie works best."),
        ("circle.lefthalf.filled", "Plain Background", "Stand against a neutral wall to avoid color reflections."),
        ("sparkles", "No Filters", "Use your original unedited photo for accurate analysis.")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.ivory.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header icon
                        ZStack {
                            Circle()
                                .fill(AppTheme.blush.opacity(0.4))
                                .frame(width: 80, height: 80)

                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 34, weight: .medium))
                                .foregroundStyle(AppTheme.burgundy)
                        }
                        .padding(.top, 8)

                        Text("Photo Guide")
                            .font(AppTheme.titleFont(size: 24))
                            .foregroundStyle(AppTheme.charcoal)

                        Text("Follow these tips for the best skin tone analysis")
                            .font(AppTheme.bodyFont(size: 14))
                            .foregroundStyle(AppTheme.taupe)
                            .multilineTextAlignment(.center)

                        // Tips list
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
