import SwiftUI

struct ChatView: View {
    @EnvironmentObject var vm: ChatViewModel
    @FocusState private var inputFocused: Bool
    @State private var scrollProxy: ScrollViewProxy? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                messageList
                Divider().opacity(0.3)
                quickChips
                inputBar
            }
            .navigationTitle("Chat")
            .navigationBarTitleDisplayMode(.inline)
            .background(CatTheme.Colors.backgroundFallback.ignoresSafeArea())
            .onAppear { vm.onAppear() }
        }
    }

    // MARK: - Message List

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: CatTheme.Spacing.sm) {
                    ForEach(vm.messages, id: \.id) { message in
                        MessageBubbleView(message: message)
                            .id(message.id)
                    }
                    if vm.isTyping {
                        typingIndicator
                            .id("typing")
                    }
                }
                .padding(.horizontal, CatTheme.Spacing.md)
                .padding(.vertical, CatTheme.Spacing.md)
            }
            .onChange(of: vm.messages.count) { _, _ in
                withAnimation { proxy.scrollTo(vm.messages.last?.id, anchor: .bottom) }
            }
            .onChange(of: vm.isTyping) { _, typing in
                if typing { withAnimation { proxy.scrollTo("typing", anchor: .bottom) } }
            }
        }
    }

    // MARK: - Typing Indicator

    private var typingIndicator: some View {
        HStack(alignment: .bottom, spacing: CatTheme.Spacing.sm) {
            Circle()
                .fill(CatTheme.Colors.accentSoftFallback)
                .frame(width: 28, height: 28)
                .overlay(Text("🐱").font(.system(size: 16)))

            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(CatTheme.Colors.textTertiaryFallback)
                        .frame(width: 6, height: 6)
                        .offset(y: -typingDot(i))
                        .animation(
                            .easeInOut(duration: 0.5)
                            .repeatForever()
                            .delay(Double(i) * 0.15),
                            value: vm.isTyping
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: CatTheme.Radius.medium, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 6)

            Spacer()
        }
    }

    @State private var dotPhase: Bool = false
    private func typingDot(_ index: Int) -> CGFloat { dotPhase ? 4 : 0 }

    // MARK: - Quick Chips

    private var quickChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: CatTheme.Spacing.sm) {
                ForEach(vm.quickChips, id: \.self) { chip in
                    Button(chip) {
                        Task { await vm.sendQuickChip(chip) }
                    }
                    .font(CatTheme.Fonts.caption())
                    .foregroundColor(CatTheme.Colors.accentFallback)
                    .padding(.horizontal, CatTheme.Spacing.sm)
                    .padding(.vertical, 6)
                    .background(CatTheme.Colors.accentSoftFallback)
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, CatTheme.Spacing.md)
            .padding(.vertical, CatTheme.Spacing.sm)
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: CatTheme.Spacing.sm) {
            TextField("Say something...", text: $vm.inputText, axis: .vertical)
                .font(CatTheme.Fonts.body())
                .lineLimit(4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: CatTheme.Radius.medium, style: .continuous))
                .focused($inputFocused)
                .onSubmit { Task { await vm.sendMessage() } }

            Button {
                Task { await vm.sendMessage() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(
                        vm.inputText.trimmingCharacters(in: .whitespaces).isEmpty
                        ? CatTheme.Colors.textTertiaryFallback
                        : CatTheme.Colors.accentFallback
                    )
            }
            .disabled(vm.inputText.trimmingCharacters(in: .whitespaces).isEmpty || vm.isTyping)
        }
        .padding(.horizontal, CatTheme.Spacing.md)
        .padding(.vertical, CatTheme.Spacing.sm)
        .background(CatTheme.Colors.backgroundFallback)
    }
}

// MARK: - Message Bubble

struct MessageBubbleView: View {
    let message: ChatMessage

    private var isPet: Bool { message.role == .pet }

    var body: some View {
        HStack(alignment: .bottom, spacing: CatTheme.Spacing.sm) {
            if isPet {
                Circle()
                    .fill(CatTheme.Colors.accentSoftFallback)
                    .frame(width: 28, height: 28)
                    .overlay(Text("🐱").font(.system(size: 16)))
            } else {
                Spacer()
            }

            VStack(alignment: isPet ? .leading : .trailing, spacing: 3) {
                Text(message.text)
                    .font(CatTheme.Fonts.body())
                    .foregroundColor(isPet ? CatTheme.Colors.textPrimaryFallback : .white)
                    .italic(isPet && message.text.hasPrefix("*"))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isPet ? Color.white : CatTheme.Colors.accentFallback)
                    .clipShape(
                        RoundedRectangle(cornerRadius: CatTheme.Radius.medium, style: .continuous)
                    )
                    .shadow(color: Color.black.opacity(isPet ? 0.05 : 0.10), radius: 6)

                Text(timeString(message.timestamp))
                    .font(CatTheme.Fonts.caption(10))
                    .foregroundColor(CatTheme.Colors.textTertiaryFallback)
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.70, alignment: isPet ? .leading : .trailing)

            if !isPet {
                Circle()
                    .fill(CatTheme.Colors.accentSoftFallback)
                    .frame(width: 28, height: 28)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 14))
                            .foregroundColor(CatTheme.Colors.accentFallback)
                    )
            } else {
                Spacer()
            }
        }
    }

    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    ChatView()
        .environmentObject(ChatViewModel())
}
