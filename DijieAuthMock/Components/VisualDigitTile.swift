//
//  VisualDigitTile.swift
//  DijieAuthMock
//
//  OTP digit tile component with caret
//

import SwiftUI
import Combine

struct VisualDigitTile: View {
    let digit: String
    let isFocused: Bool
    let hasError: Bool
    @State private var caretVisible: Bool = true
    
    let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // Digit text
            Text(digit)
                .font(.system(size: 32, weight: .medium, design: .monospaced))
                .foregroundColor(AppColors.textPrimary)
            
            // Caret indicator (when focused and empty)
            if isFocused && digit.isEmpty {
                Rectangle()
                    .fill(AppColors.emerald.opacity(0.6))
                    .frame(width: 2, height: 36)
                    .opacity(caretVisible ? 1 : 0.3)
                    .onReceive(timer) { _ in
                        caretVisible.toggle()
                    }
            }
        }
        .frame(width: 52, height: 64)
        .background(
            ZStack {
                // Base glass fill
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isFocused ? AppColors.otpFocusFill : AppColors.otpDefault)
                    .background(.ultraThinMaterial)
                
                // Inner highlight (focused only)
                if isFocused {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [AppColors.otpFocusHighlight, Color.clear],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    hasError ? AppColors.error :
                    isFocused ? AppColors.otpFocusStroke :
                    !digit.isEmpty ? AppColors.emerald.opacity(0.3) :
                    AppColors.otpStroke,
                    lineWidth: isFocused ? 2 : 1
                )
        )
        .scaleEffect(isFocused ? 1.03 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
    }
}

