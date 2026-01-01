//
//  HelpChatView.swift
//  DijieAuthMock
//
//  Jake Lewin conversation view
//

import SwiftUI

struct HelpChatView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = []
    @State private var showTypingIndicator: Bool = false
    @FocusState private var isInputFocused: Bool
    
    struct ChatMessage: Identifiable {
        let id = UUID()
        let text: String
        let isFromUser: Bool
    }
    
    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button(action: {
                        Haptics.shared.tap()
                        dismiss()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(AppColors.textPrimary)
                        .frame(width: 44, height: 44)
                    }
                    
                    Spacer()
                    
                    if !messages.isEmpty {
                        VStack(spacing: 2) {
                            Text("Jake Lewin")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(AppColors.textPrimary)
                            Text("@jake")
                                .font(.system(size: 12))
                                .foregroundColor(AppColors.textTertiary)
                        }
                    }
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(
                    AppColors.background
                        .overlay(
                            Rectangle()
                                .fill(AppColors.divider.opacity(0.5))
                                .frame(height: 0.5),
                            alignment: .bottom
                        )
                )
                
                // Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 0) {
                            if messages.isEmpty {
                                // Jake Lewin empty state
                                VStack(spacing: 16) {
                                    Spacer()
                                        .frame(height: 120)
                                    
                                    // Jake's avatar with subtle glass halo
                                    ZStack {
                                        Circle()
                                            .fill(AppColors.emerald.opacity(0.08))
                                            .frame(width: 110, height: 110)
                                            .blur(radius: 20)
                                        
                                        if let jakeImage = UIImage(named: "JakeAvatar") {
                                            Image(uiImage: jakeImage)
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: 100, height: 100)
                                                .clipShape(Circle())
                                        } else {
                                            Circle()
                                                .fill(AppColors.card)
                                                .background(.ultraThinMaterial)
                                                .frame(width: 100, height: 100)
                                                .overlay(
                                                    Image(systemName: "person.fill")
                                                        .font(.system(size: 40))
                                                        .foregroundColor(AppColors.textTertiary)
                                                )
                                        }
                                    }
                                    
                                    VStack(spacing: 8) {
                                        Text("Start a conversation with Jake Lewin")
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundColor(AppColors.textPrimary)
                                            .multilineTextAlignment(.center)
                                        
                                        Text("@jake")
                                            .font(.system(size: 15))
                                            .foregroundColor(AppColors.textSecondary)
                                        
                                        Text("They'll see this once you send your first message.")
                                            .font(.system(size: 15))
                                            .foregroundColor(AppColors.textTertiary)
                                            .multilineTextAlignment(.center)
                                            .padding(.top, 4)
                                    }
                                    
                                    Spacer()
                                }
                                .padding(.horizontal, 40)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(messages) { message in
                                        ChatBubbleView(message: message)
                                            .id(message.id)
                                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                                    }
                                    
                                    if showTypingIndicator {
                                        TypingIndicatorView()
                                            .id("typing")
                                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                                .padding(.bottom, 16)
                            }
                        }
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let lastMessage = messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: showTypingIndicator) { _, _ in
                        withAnimation {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
                
                // Input bar (iMessage-tier)
                HStack(spacing: 10) {
                    // Photo attach
                    Button(action: {
                        Haptics.shared.tap()
                    }) {
                        Image(systemName: "photo")
                            .font(.system(size: 22))
                            .foregroundColor(AppColors.textSecondary)
                            .frame(width: 36, height: 36)
                    }
                    
                    // Input capsule
                    HStack(spacing: 8) {
                        TextField("", text: $messageText, axis: .vertical)
                            .font(.system(size: 17))
                            .foregroundColor(AppColors.textPrimary)
                            .focused($isInputFocused)
                            .tint(AppColors.emerald)
                            .lineLimit(1...4)
                            .placeholder(when: messageText.isEmpty) {
                                Text("Dijies or it didn't happen...")
                                    .font(.system(size: 17))
                                    .foregroundColor(AppColors.textTertiary)
                            }
                        
                        // Send button (integrated in capsule)
                        if !messageText.isEmpty {
                            Button(action: sendMessage) {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(AppColors.emerald)
                            }
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(AppColors.card)
                            .background(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .strokeBorder(AppColors.divider, lineWidth: 0.5)
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 8)
                .background(
                    AppColors.background
                        .overlay(
                            Rectangle()
                                .fill(AppColors.divider.opacity(0.3))
                                .frame(height: 0.5),
                            alignment: .top
                        )
                )
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: messageText.isEmpty)
            }
        }
    }
    
    // MARK: - Chat Helpers
    func sendMessage() {
        guard !messageText.isEmpty else { return }
        let userMessage = messageText
        messageText = ""
        
        Haptics.shared.lightImpact()
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            messages.append(ChatMessage(text: userMessage, isFromUser: true))
        }
        
        // Jake types and replies
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation {
                showTypingIndicator = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation {
                    showTypingIndicator = false
                    messages.append(ChatMessage(text: getJakeReply(for: userMessage), isFromUser: false))
                }
            }
        }
    }
    
    func getJakeReply(for message: String) -> String {
        let replies = [
            "Got it. I'm here.",
            "Send it through.",
            "Noted. Keep going.",
            "I'm listening.",
            "Say more."
        ]
        return replies.randomElement() ?? "Got it."
    }
}

