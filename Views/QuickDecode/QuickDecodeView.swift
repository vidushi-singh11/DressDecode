import SwiftUI

struct QuickDecodeView: View {
    @State private var viewModel = QuickDecodeViewModel()
    @FocusState private var isInputFocused: Bool

    var body: some View {
        ZStack {
            AppTheme.ivory.ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: - Messages
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }

                            if viewModel.isLoading {
                                typingIndicator
                                    .id("typing")
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 16)
                    }
                    .onChange(of: viewModel.messages.count) { _, _ in
                        withAnimation(.easeOut(duration: 0.3)) {
                            if viewModel.isLoading {
                                proxy.scrollTo("typing", anchor: .bottom)
                            } else if let last = viewModel.messages.last {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: viewModel.isLoading) { _, loading in
                        if loading {
                            withAnimation {
                                proxy.scrollTo("typing", anchor: .bottom)
                            }
                        }
                    }
                }

                // MARK: - Input Bar
                inputBar
            }
        }
        .navigationTitle("Quick Decode")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear {
            viewModel.resetConversation()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.resetConversation()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.burgundy)
                }
            }
        }
    }

    // MARK: - Typing Indicator

    private var typingIndicator: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // Avatar
            ZStack {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(AppTheme.burgundy.opacity(0.3), lineWidth: 1)
                    )
            }

            HStack(spacing: 5) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(AppTheme.taupe.opacity(0.5))
                        .frame(width: 7, height: 7)
                        .animation(
                            .easeInOut(duration: 0.5)
                            .repeatForever()
                            .delay(Double(i) * 0.15),
                            value: viewModel.isLoading
                        )
                        .scaleEffect(viewModel.isLoading ? 1.3 : 0.8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(.white.opacity(0.85))
            )

            Spacer()
        }
        .padding(.leading, 4)
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        VStack(spacing: 0) {
            Divider()
                .background(AppTheme.taupe.opacity(0.2))

            HStack(spacing: 12) {
                TextField("Describe your style need...", text: $viewModel.currentInput, axis: .vertical)
                    .font(AppTheme.bodyFont(size: 15))
                    .lineLimit(1...4)
                    .focused($isInputFocused)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(.white.opacity(0.9))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(AppTheme.taupe.opacity(0.15), lineWidth: 1)
                    )

                // Send Button
                Button {
                    Task {
                        await viewModel.sendMessage()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(canSend ? AppTheme.burgundy : AppTheme.taupe.opacity(0.3))
                            .frame(width: 40, height: 40)

                        Image(systemName: "arrow.up")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .disabled(!canSend)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Rectangle()
                    .fill(AppTheme.ivory)
                    .shadow(color: AppTheme.taupe.opacity(0.05), radius: 8, x: 0, y: -4)
            )
        }
    }

    private var canSend: Bool {
        !viewModel.currentInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !viewModel.isLoading
    }
}

// MARK: - Message Bubble

struct MessageBubble: View {
    let message: QuickDecodeViewModel.ChatMessage

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if message.role == .assistant {
                // Avatar
                ZStack {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(AppTheme.burgundy.opacity(0.3), lineWidth: 1)
                        )
                }
            } else {
                Spacer(minLength: 50)
            }

            Text(message.text)
                .font(AppTheme.bodyFont(size: 15))
                .foregroundStyle(message.role == .user ? .white : AppTheme.charcoal)
                .lineSpacing(4)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(message.role == .user ? AppTheme.burgundy : .white.opacity(0.85))
                        .shadow(color: AppTheme.taupe.opacity(0.06), radius: 4, x: 0, y: 2)
                )

            if message.role == .user {
                // No avatar for user
            } else {
                Spacer(minLength: 30)
            }
        }
        .padding(.leading, message.role == .assistant ? 4 : 0)
        .padding(.trailing, message.role == .user ? 4 : 0)
    }
}
