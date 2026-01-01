//
//  VerificationScreen.swift
//  DijieAuthMock
//
//  OTP verification screen with visual tiles
//

import SwiftUI
import Combine

struct VerificationScreen: View {
    let phoneNumber: String
    let onVerified: () -> Void
    let onBack: () -> Void
    
    @State private var otpCode: String = ""
    @State private var isVerifying = false
    @State private var errorMessage: String?
    @State private var shakeTrigger = false
    @State private var otpState: OTPState = .idle
    @State private var resendCountdown: Int = 60
    @State private var canResend: Bool = false
    @State private var isSendingCode: Bool = false
    @FocusState private var isOTPFocused: Bool
    
    let correctCode = "123456"
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    enum OTPState {
        case idle
        case verifying
        case error
    }
    
    var digits: [String] {
        let chars = Array(otpCode.prefix(6))
        var result = Array(repeating: "", count: 6)
        for (i, char) in chars.enumerated() {
            result[i] = String(char)
        }
        return result
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Back button
            HStack {
                Button(action: {
                    Haptics.shared.tap()
                    onBack()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Change Number")
                            .font(.system(size: 15))
                    }
                    .foregroundColor(AppColors.textSecondary)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Text("Enter Verification Code")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                
                Text("We sent a code to \(phoneNumber)")
                    .font(.system(size: 15))
                    .foregroundColor(AppColors.textSecondary)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
            .padding(.bottom, 48)
            
            // OTP input with visual tiles (iOS AutoFill compatible)
            ZStack {
                // Hidden TextField for iOS AutoFill
                TextField("", text: $otpCode)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($isOTPFocused)
                    .opacity(0)
                    .frame(width: 1, height: 1)
                    .onChange(of: otpCode) { old, new in
                        handleOTPChange(old: old, new: new)
                    }
                
                // Visual tiles (fixed geometry)
                HStack(spacing: 12) {
                    ForEach(0..<6, id: \.self) { index in
                        VisualDigitTile(
                            digit: digits[index],
                            isFocused: isOTPFocused && index == otpCode.count,
                            hasError: otpState == .error
                        )
                    }
                }
                .frame(height: 64)
                .modifier(ShakeEffect(shakes: shakeTrigger ? 2 : 0))
            }
            .padding(.horizontal, 20)
            .contentShape(Rectangle())
            .onTapGesture {
                if !isOTPFocused {
                    Haptics.shared.tap()
                    isOTPFocused = true
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: otpState)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: shakeTrigger)
            
            // Micro copy state
            VStack(spacing: 8) {
                Text(microCopyText)
                    .font(.system(size: 13))
                    .foregroundColor(microCopyColor)
                    .animation(.easeInOut(duration: 0.2), value: otpState)
                
                // Error state persistent message
                if otpState == .error {
                    Text("That code did not work. Try again.")
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.error.opacity(0.8))
                        .transition(.opacity)
                }
                
                // Resend timer / button
                resendControl
                    .padding(.top, 4)
            }
            .padding(.top, 16)
            
            Text("Code: \(correctCode)")
                .font(.system(size: 13))
                .foregroundColor(AppColors.textTertiary)
                .padding(.top, 8)
            
            Spacer()
            Spacer()
        }
        .onAppear {
            // Start resend countdown
            startResendTimer()
            otpState = .idle
        }
        .onReceive(timer) { _ in
            updateResendTimer()
        }
    }
    
    func handleOTPChange(old: String, new: String) {
        // Clear error immediately when user starts typing
        if otpState == .error && new.count > old.count {
            withAnimation(.easeOut(duration: 0.15)) {
                otpState = .idle
                errorMessage = nil
            }
        }
        
        // Filter to digits only
        let filtered = new.filter { $0.isNumber }
        otpCode = String(filtered.prefix(6))
        
        // Haptic on each new digit
        if otpCode.count > old.filter({ $0.isNumber }).count {
            Haptics.shared.tap()
        }
        
        // Auto-verify when 6 digits entered
        if otpCode.count == 6 {
            isOTPFocused = false
            verifyCode()
        }
    }
    
    var microCopyText: String {
        switch otpState {
        case .idle: return "Enter the 6-digit code"
        case .verifying: return "Verifying..."
        case .error: return "" // Error message shown separately below
        }
    }
    
    var microCopyColor: Color {
        switch otpState {
        case .idle: return AppColors.textTertiary
        case .verifying: return AppColors.textSecondary
        case .error: return AppColors.error
        }
    }
    
    var resendControl: some View {
        Group {
            if isSendingCode {
                Text("Sending new code...")
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.textSecondary)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            } else if canResend {
                Button(action: handleResend) {
                    Text("Resend code")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColors.accentBlue)
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            } else {
                Text("Resend available in \(resendCountdown)s")
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.textTertiary)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: canResend)
        .animation(.easeInOut(duration: 0.25), value: isSendingCode)
    }
    
    func startResendTimer() {
        resendCountdown = 60
        canResend = false
    }
    
    func updateResendTimer() {
        if resendCountdown > 0 {
            resendCountdown -= 1
            if resendCountdown == 0 {
                withAnimation(.easeInOut(duration: 0.3)) {
                    canResend = true
                }
            }
        }
    }
    
    func handleResend() {
        guard canResend && !isSendingCode else { return }
        
        Haptics.shared.tap()
        
        // Immediate UI feedback
        withAnimation(.easeInOut(duration: 0.2)) {
            isSendingCode = true
        }
        
        // Simulate sending (background task)
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000) // 1.2s
            
            await MainActor.run {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isSendingCode = false
                    canResend = false
                    resendCountdown = 60
                }
            }
        }
    }
    
    func verifyCode() {
        guard otpCode.count == 6 else { return }
        
        // Immediate keyboard dismissal
        isOTPFocused = false
        
        // Instant UI state update
        errorMessage = nil
        isVerifying = true
        otpState = .verifying
        
        // Background verification
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            await MainActor.run {
                if otpCode == correctCode {
                    // SUCCESS
                    onVerified()
                } else {
                    // ERROR
                    performErrorSequence()
                }
                isVerifying = false
            }
        }
    }
    
    func performErrorSequence() {
        // Immediate error feedback
        Haptics.shared.error()
        
        // Set persistent error state
        withAnimation(.easeOut(duration: 0.2)) {
            otpState = .error
        }
        
        // Shake animation
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            shakeTrigger.toggle()
        }
        
        // Clear code and refocus
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            otpCode = ""
            
            // Refocus hidden field
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                isOTPFocused = true
            }
        }
    }
}

