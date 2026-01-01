//
//  DijieAuthFlow.swift
//  DijieAuthMock
//
//  Complete working auth flow
//

import SwiftUI

// MARK: - Colors

struct AppColors {
    static let background = Color.black
    static let accentBlue = Color(red: 0.45, green: 0.55, blue: 0.70)
    static let textPrimary = Color.white.opacity(0.95)
    static let textSecondary = Color.white.opacity(0.65)
    static let textTertiary = Color.white.opacity(0.45)
    static let cardBackground = Color(white: 0.1)
    static let error = Color(red: 0.85, green: 0.35, blue: 0.35)
}

// MARK: - Auth State

enum AuthState {
    case phoneEntry
    case verification
    case authenticated
}

// MARK: - Main Coordinator

struct AuthFlow: View {
    @State private var currentState: AuthState = .phoneEntry
    @State private var phoneNumber: String = ""
    
    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            
            switch currentState {
            case .phoneEntry:
                PhoneEntryScreen(onContinue: { phone in
                    phoneNumber = phone
                    withAnimation {
                        currentState = .verification
                    }
                })
                
            case .verification:
                VerificationScreen(
                    phoneNumber: phoneNumber,
                    onVerified: {
                        withAnimation {
                            currentState = .authenticated
                        }
                    },
                    onBack: {
                        withAnimation {
                            currentState = .phoneEntry
                        }
                    }
                )
                
            case .authenticated:
                MainAppScreen()
            }
        }
    }
}

// MARK: - Phone Entry Screen

struct PhoneEntryScreen: View {
    @State private var phoneText: String = ""
    @State private var isLoading: Bool = false
    @FocusState private var isFocused: Bool
    
    let onContinue: (String) -> Void
    
    var isValid: Bool {
        let digits = phoneText.filter { $0.isNumber }
        return digits.count == 10
    }
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Header
            VStack(spacing: 16) {
                Text("dijie")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundColor(AppColors.textPrimary)
                    .tracking(2)
                
                Text("Enter your phone number to continue")
                    .font(.system(size: 15))
                    .foregroundColor(AppColors.textSecondary)
            }
            
            // Card
            VStack(spacing: 20) {
                // Country row
                HStack {
                    Text("🇺🇸")
                        .font(.system(size: 28))
                    Text("United States")
                        .font(.system(size: 17))
                        .foregroundColor(AppColors.textPrimary)
                    Spacer()
                    Text("+1")
                        .font(.system(size: 15))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Divider()
                    .background(Color.white.opacity(0.2))
                
                // Phone input
                VStack(alignment: .leading, spacing: 8) {
                    Text("MOBILE NUMBER")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppColors.textTertiary)
                        .tracking(0.5)
                    
                    TextField("(555) 123-4567", text: $phoneText)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .keyboardType(.phonePad)
                        .focused($isFocused)
                        .tint(AppColors.accentBlue)
                        .onChange(of: phoneText) { _, newValue in
                            phoneText = formatPhone(newValue)
                        }
                }
            }
            .padding(20)
            .background(AppColors.cardBackground)
            .cornerRadius(16)
            .padding(.horizontal, 20)
            .onTapGesture {
                isFocused = true
            }
            
            Spacer()
            
            // Continue button
            Button(action: {
                if isValid && !isLoading {
                    isLoading = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        isLoading = false
                        onContinue(phoneText)
                    }
                }
            }) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Continue")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(isValid ? AppColors.accentBlue : AppColors.accentBlue.opacity(0.3))
            .cornerRadius(12)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .disabled(!isValid || isLoading)
        }
    }
    
    func formatPhone(_ text: String) -> String {
        let digits = text.filter { $0.isNumber }
        var formatted = ""
        for (i, digit) in digits.prefix(10).enumerated() {
            if i == 0 { formatted += "(" }
            if i == 3 { formatted += ") " }
            if i == 6 { formatted += "-" }
            formatted.append(digit)
        }
        return formatted
    }
}

// MARK: - Verification Screen

struct VerificationScreen: View {
    let phoneNumber: String
    let onVerified: () -> Void
    let onBack: () -> Void
    
    @State private var code: String = ""
    @State private var isVerifying: Bool = false
    @State private var errorMessage: String?
    @FocusState private var isFocused: Bool
    
    let correctCode = "123456"
    
    var body: some View {
        VStack(spacing: 40) {
            // Back button
            HStack {
                Button(action: onBack) {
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
            
            // Code input
            VStack(spacing: 16) {
                TextField("", text: $code)
                    .font(.system(size: 32, weight: .medium, design: .monospaced))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .keyboardType(.numberPad)
                    .focused($isFocused)
                    .tint(AppColors.accentBlue)
                    .frame(height: 64)
                    .background(AppColors.cardBackground)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isFocused ? AppColors.accentBlue : Color.white.opacity(0.2), lineWidth: isFocused ? 2 : 1)
                    )
                    .onChange(of: code) { _, newValue in
                        let filtered = newValue.filter { $0.isNumber }
                        code = String(filtered.prefix(6))
                        
                        if code.count == 6 {
                            verifyCode()
                        }
                    }
                    .padding(.horizontal, 40)
                
                if let error = errorMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 14))
                        Text(error)
                            .font(.system(size: 14))
                    }
                    .foregroundColor(AppColors.error)
                }
            }
            
            Text("Code: \(correctCode)")
                .font(.system(size: 13))
                .foregroundColor(AppColors.textTertiary)
            
            Spacer()
            Spacer()
        }
        .onAppear {
            isFocused = true
        }
    }
    
    func verifyCode() {
        isVerifying = true
        errorMessage = nil
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if code == correctCode {
                onVerified()
            } else {
                errorMessage = "Incorrect verification code"
                code = ""
            }
            isVerifying = false
        }
    }
}

// MARK: - Main App Screen

struct MainAppScreen: View {
    var body: some View {
        VStack {
            // Header
            HStack {
                Text("dijie")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(AppColors.textPrimary)
                    .tracking(2)
                Spacer()
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 24))
                    .foregroundColor(AppColors.textSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            Spacer()
            
            Text("NO DUMPS")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(AppColors.textTertiary)
                .tracking(1)
            
            Spacer()
            
            // Bottom tab bar
            HStack(spacing: 0) {
                ForEach(["house.fill", "magnifyingglass", "camera.fill", "bell.fill", "person.circle.fill"], id: \.self) { icon in
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(AppColors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                }
            }
            .padding(.horizontal, 20)
            .background(AppColors.cardBackground)
            .cornerRadius(24)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }
}

