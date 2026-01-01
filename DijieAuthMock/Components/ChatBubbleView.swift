//
//  ChatBubbleView.swift
//  DijieAuthMock
//
//  Chat message bubble component
//

import SwiftUI

struct ChatBubbleView: View {
    let message: HelpChatView.ChatMessage
    
    var body: some View {
        HStack {
            if message.isFromUser {
                Spacer(minLength: 60)
            }
            
            Text(message.text)
                .font(.system(size: 17))
                .foregroundColor(AppColors.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(message.isFromUser ? AppColors.card : AppColors.otpDefault)
                            .background(.ultraThinMaterial)
                        
                        if !message.isFromUser {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(AppColors.glassHighlight, lineWidth: 0.5)
                        } else {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [AppColors.glassHighlight.opacity(1.5), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            
            if !message.isFromUser {
                Spacer(minLength: 60)
            }
        }
    }
}

