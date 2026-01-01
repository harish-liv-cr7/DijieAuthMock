//
//  DijieAuthFlow.swift
//  DijieAuthMock
//
//  Zero-lag Apple-grade authentication
//

import SwiftUI
internal import Combine

// MARK: - Country Data

struct Country: Identifiable, Codable {
    var id = UUID()
    let name: String
    let code: String
    let dialCode: String
    let flag: String
    
    static let unitedStates = Country(name: "United States", code: "US", dialCode: "+1", flag: "🇺🇸")
    static let canada = Country(name: "Canada", code: "CA", dialCode: "+1", flag: "🇨🇦")
    static let unitedKingdom = Country(name: "United Kingdom", code: "GB", dialCode: "+44", flag: "🇬🇧")
    static let australia = Country(name: "Australia", code: "AU", dialCode: "+61", flag: "🇦🇺")
    static let india = Country(name: "India", code: "IN", dialCode: "+91", flag: "🇮🇳")
    static let germany = Country(name: "Germany", code: "DE", dialCode: "+49", flag: "🇩🇪")
    static let france = Country(name: "France", code: "FR", dialCode: "+33", flag: "🇫🇷")
    static let japan = Country(name: "Japan", code: "JP", dialCode: "+81", flag: "🇯🇵")
    static let china = Country(name: "China", code: "CN", dialCode: "+86", flag: "🇨🇳")
    static let brazil = Country(name: "Brazil", code: "BR", dialCode: "+55", flag: "🇧🇷")
    
    static let all: [Country] = [
        unitedStates, canada, unitedKingdom, australia, india,
        germany, france, japan, china, brazil
    ]
}

// MARK: - Colors (Obsidian Glass System)

struct AppColors {
    // Base
    static let background = Color(hex: "050505")
    static let surface = Color(hex: "0B0B0B")
    static let card = Color(hex: "111111")
    static let divider = Color(hex: "1A1A1A")
    
    // Text
    static let textPrimary = Color(hex: "FFFFFF")
    static let textSecondary = Color(hex: "A7A7A7")
    static let textTertiary = Color(hex: "6A6A6A")
    static let textDisabled = Color(hex: "3A3A3A")
    
    // Accent (Emerald)
    static let emerald = Color(hex: "00D7A7")
    
    // Legacy aliases for compatibility
    static let foundation = background
    static let accentBlue = emerald
    static let error = Color(hex: "FF3B30")
    
    // Glass materials
    static let glassCard = Color(red: 17/255, green: 17/255, blue: 17/255, opacity: 0.72)
    static let glassHighlight = Color.white.opacity(0.06)
    static let glassShadowInner = Color.black.opacity(0.45)
    static let glassShadowOuter = Color.black.opacity(0.55)
    
    // OTP tiles
    static let otpDefault = Color.white.opacity(0.04)
    static let otpStroke = Color.white.opacity(0.07)
    static let otpFocusFill = emerald.opacity(0.10)
    static let otpFocusStroke = emerald.opacity(0.45)
    static let otpFocusHighlight = Color.white.opacity(0.10)
    
    // Button states
    static let buttonDisabledFill = Color.white.opacity(0.06)
    static let buttonDisabledStroke = Color.white.opacity(0.08)
    static let buttonDisabledText = Color.white.opacity(0.25)
    static let buttonGradientTop = Color.white.opacity(0.20)
    static let buttonGradientBottom = Color.white.opacity(0.10)
    static let buttonStroke = Color.white.opacity(0.12)
    static let buttonGlow = emerald.opacity(0.18)
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Haptics

class Haptics {
    static let shared = Haptics()
    
    private let lightGenerator = UIImpactFeedbackGenerator(style: .light)
    private let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    internal let selectionGenerator = UISelectionFeedbackGenerator()
    private let notificationGenerator = UINotificationFeedbackGenerator()
    
    // Simple tap alias
    func tap() { lightGenerator.impactOccurred() }
    
    // Explicit names to avoid clashes
    func lightImpact() { lightGenerator.impactOccurred() }
    func impact() { mediumGenerator.impactOccurred() }
    
    // Match call sites that use `select()`
    func select() { selectionGenerator.selectionChanged() }
    
    func success() { notificationGenerator.notificationOccurred(.success) }
    func error() { notificationGenerator.notificationOccurred(.error) }
}

// MARK: - Main Flow

enum AuthState {
    case phoneEntry
    case verification
    case successMoment
    case authenticated
}

struct AuthFlow: View {
    @State private var state: AuthState = .phoneEntry
    @State private var phoneNumber: String = ""
    
    var body: some View {
        ZStack {
            AppColors.foundation.ignoresSafeArea()
            
            Group {
                switch state {
                case .phoneEntry:
                    PhoneEntryScreen { phone in
                        phoneNumber = phone
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            state = .verification
                        }
                    }
                    .transition(.asymmetric(
                        insertion: .opacity,
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    
                case .verification:
                    VerificationScreen(
                        phoneNumber: phoneNumber,
                        onVerified: {
                            // Immediate transition to success moment
                            withAnimation(.easeOut(duration: 0.25)) {
                                state = .successMoment
                            }
                        },
                        onBack: {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                state = .phoneEntry
                            }
                        }
                    )
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
                    
                case .successMoment:
                    SuccessMomentView {
                        // Morph into home
                        state = .authenticated
                    }
                    .transition(.opacity)
                    
                case .authenticated:
                    MainAppScreen()
                        .transition(.asymmetric(
                            insertion: .scale(scale: 1.02).combined(with: .opacity),
                            removal: .opacity
                        ))
                }
            }
        }
    }
}

// MARK: - Phone Entry

struct PhoneEntryScreen: View {
    @State private var phoneText = ""
    @State private var isLoading = false
    @FocusState private var isFocused: Bool
    @State private var buttonPressed = false
    @State private var selectedCountry: Country = Country.unitedStates
    @State private var showCountryPicker = false
    
    let onContinue: (String) -> Void
    
    var isValid: Bool {
        phoneText.filter { $0.isNumber }.count == 10
    }
    
    var body: some View {
        VStack(spacing: 0) {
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
            .padding(.bottom, 48)
            
            // Phone card
            VStack(spacing: 20) {
                // Apple Pay-grade country selector
                Button(action: {
                    Haptics.shared.tap()
                    showCountryPicker = true
                }) {
                    HStack {
                        Text(selectedCountry.flag)
                            .font(.system(size: 28))
                        Text(selectedCountry.name)
                            .font(.system(size: 17))
                            .foregroundColor(AppColors.textPrimary)
                        Spacer()
                        Text(selectedCountry.dialCode)
                            .foregroundColor(AppColors.textSecondary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppColors.textTertiary)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                Rectangle()
                    .fill(AppColors.divider)
                    .frame(height: 1)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("MOBILE NUMBER")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppColors.textTertiary)
                        .tracking(0.5)
                    
                    TextField("(555) 123-4567", text: $phoneText)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                        .focused($isFocused)
                        .tint(AppColors.emerald)
                        .onChange(of: phoneText) { _, new in
                            phoneText = formatPhone(new)
                        }
                }
            }
            .padding(20)
            .background(
                ZStack {
                    // Glass card material
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppColors.glassCard)
                        .background(.ultraThinMaterial)
                    
                    // Top highlight
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [AppColors.glassHighlight, Color.clear],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                    
                    // Inner shadow (top edge)
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppColors.glassShadowInner, Color.clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: 2)
                        .offset(y: -9)
                }
                .shadow(color: AppColors.glassShadowOuter, radius: 12, y: 4)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 20)
            .contentShape(Rectangle())
            .onTapGesture {
                if !isFocused {
                    Haptics.shared.tap()
                    isFocused = true
                }
            }
            
            Spacer()
            
            // Continue button
            Button {
                if isValid && !isLoading {
                    Haptics.shared.impact()
                    isFocused = false
                    
                    // Instant UI response
                    isLoading = true
                    
                    // Background task doesn't block UI
                    Task {
                        try? await Task.sleep(nanoseconds: 800_000_000)
                        isLoading = false
                        onContinue(phoneText)
                    }
                }
            } label: {
                ZStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Continue")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(isValid ? AppColors.textPrimary : AppColors.buttonDisabledText)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    ZStack {
                        // Emerald glow (enabled only, behind)
                        if isValid && !buttonPressed {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppColors.buttonGlow)
                                .blur(radius: 12)
                                .padding(-4)
                        }
                        
                        // Button surface (less blur, more authority)
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                isValid ?
                                LinearGradient(
                                    colors: [
                                        buttonPressed ? AppColors.buttonGradientTop.opacity(0.90) : AppColors.buttonGradientTop,
                                        buttonPressed ? AppColors.buttonGradientBottom.opacity(0.90) : AppColors.buttonGradientBottom
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ) :
                                LinearGradient(
                                    colors: [AppColors.buttonDisabledFill, AppColors.buttonDisabledFill],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(
                                // Top inner highlight
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [
                                                isValid ? Color.white.opacity(0.15) : Color.clear,
                                                Color.clear
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 1
                                    )
                            )
                            .overlay(
                                // Outer stroke
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(
                                        isValid ? AppColors.buttonStroke : AppColors.buttonDisabledStroke,
                                        lineWidth: 1
                                    )
                            )
                    }
                )
                .scaleEffect(buttonPressed ? 0.98 : 1.0)
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(!isValid || isLoading)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in buttonPressed = true }
                    .onEnded { _ in buttonPressed = false }
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: buttonPressed)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerSheet(selectedCountry: $selectedCountry)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }
    
    func formatPhone(_ text: String) -> String {
        // Normalize input
        let normalized = text.filter { $0.isNumber }
        
        // Handle E.164 format (AutoFill may provide +12097183133)
        var digits = normalized
        if normalized.count == 11 && normalized.hasPrefix("1") {
            // E.164 US format: drop leading 1, keep 10 digits
            digits = String(normalized.dropFirst())
        } else if normalized.count > 10 {
            // Other format: take last 10 digits
            digits = String(normalized.suffix(10))
        }
        
        // Format as (XXX) XXX-XXXX
        var formatted = ""
        for (i, d) in digits.prefix(10).enumerated() {
            if i == 0 { formatted += "(" }
            if i == 3 { formatted += ") " }
            if i == 6 { formatted += "-" }
            formatted.append(d)
        }
        return formatted
    }
}

// MARK: - Country Picker Sheet

struct CountryPickerSheet: View {
    @Binding var selectedCountry: Country
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(Country.all) { country in
                    Button(action: {
                        Haptics.shared.select()
                        withAnimation(.easeOut(duration: 0.2)) {
                            selectedCountry = country
                        }
                        dismiss()
                    }) {
                        HStack(spacing: 16) {
                            Text(country.flag)
                                .font(.system(size: 32))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(country.name)
                                    .font(.system(size: 17))
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Text(country.dialCode)
                                    .font(.system(size: 14))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            
                            Spacer()
                            
                            if country.id == selectedCountry.id {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(AppColors.accentBlue)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .listRowBackground(AppColors.surface)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(AppColors.background)
            .navigationTitle("Select Country")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Verification Screen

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

// MARK: - Visual Digit Tile with Caret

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

// MARK: - Success Moment View

struct SuccessMomentView: View {
    let onComplete: () -> Void
    
    @State private var phase: CeremonialPhase = .stillness
    @State private var glyphOpacity: Double = 0
    @State private var glyphScale: CGFloat = 1.35
    @State private var ringProgress: CGFloat = 0
    @State private var checkProgress: CGFloat = 0
    @State private var haloScale: CGFloat = 1.0
    @State private var haloOpacity: Double = 0
    @State private var shadowOpacity: Double = 0
    @State private var labelOpacity: Double = 0
    @State private var sealScale: CGFloat = 1.0
    @State private var logoOpacity: Double = 0
    @State private var contentBlur: CGFloat = 10
    @State private var contentScale: CGFloat = 1.03
    
    enum CeremonialPhase {
        case stillness       // 140ms - breathing space
        case materialization // 320ms - glyph appears, heavy and slow
        case identityPulse   // 380ms - deep halo bloom
        case lockIn          // moment - haptic fires
        case seal            // 220ms - gentle contraction
        case hold            // 750ms - deterministic stillness
        case dissolve        // 300ms - morph into home
    }
    
    var body: some View {
        ZStack {
            AppColors.foundation
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Monumental unlock glyph
                ZStack {
                    // Deep halo expansion (identity pulse)
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppColors.emerald.opacity(haloOpacity * 0.25),
                                    AppColors.emerald.opacity(haloOpacity * 0.08),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 10,
                                endRadius: 90
                            )
                        )
                        .frame(width: 180, height: 180)
                        .scaleEffect(haloScale)
                        .blur(radius: 12)
                    
                    // Z-depth shadow bloom
                    Circle()
                        .fill(Color.black.opacity(shadowOpacity * 0.4))
                        .frame(width: 96, height: 96)
                        .blur(radius: 16)
                        .offset(y: 4)
                    
                    // Glyph container
                    ZStack {
                        // Ring
                        Circle()
                            .trim(from: 0, to: ringProgress)
                            .stroke(
                                AppColors.emerald,
                                style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                            )
                            .frame(width: 88, height: 88)
                            .rotationEffect(.degrees(-90))
                        
                        // Checkmark (draws in)
                        if checkProgress > 0 {
                            CheckmarkShape()
                                .trim(from: 0, to: checkProgress)
                                .stroke(
                                    AppColors.emerald,
                                    style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round)
                                )
                                .frame(width: 44, height: 44)
                        }
                    }
                    .scaleEffect(glyphScale * sealScale)
                    .opacity(glyphOpacity)
                }
                
                // Connected label
                Text("Connected")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(AppColors.textSecondary)
                    .opacity(labelOpacity)
                    .padding(.top, 32)
                
                // Dijie logo signature (appears during hold)
                Text("dijie")
                    .font(.system(size: 17, weight: .medium, design: .default))
                    .tracking(2)
                    .foregroundColor(AppColors.textTertiary)
                    .opacity(logoOpacity)
                    .padding(.top, 16)
                
                Spacer()
            }
        }
        .onAppear {
            performCeremonialUnlock()
        }
    }
    
    func performCeremonialUnlock() {
        // Stage A: Stillness (140ms) - Breathing space after OTP disappears
        phase = .stillness
        // Empty silence - primes emotional attention
        
        // Stage B: Core glyph materialization (320ms) - Heavy, weighty appearance
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            phase = .materialization
            
            // Glyph fades in with weight
            withAnimation(.easeOut(duration: 0.32)) {
                glyphOpacity = 1.0
                glyphScale = 1.35
                shadowOpacity = 1.0
            }
            
            // Ring draws slowly
            withAnimation(.easeInOut(duration: 0.32)) {
                ringProgress = 1.0
            }
        }
        
        // Stage C: Identity pulse (380ms) - Deep halo bloom
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.46) {
            phase = .identityPulse
            
            // Slow, deep halo expansion (like FaceID but slower)
            withAnimation(.easeOut(duration: 0.38)) {
                haloScale = 1.5
                haloOpacity = 1.0
            }
            
            // Check draws in during bloom
            withAnimation(.easeOut(duration: 0.28).delay(0.1)) {
                checkProgress = 1.0
            }
        }
        
        // Stage D: Lock-in haptic (fires AFTER bloom finishes)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.84) {
            phase = .lockIn
            
            // Deliberate haptic after bloom completes
            Haptics.shared.success()
            
            // Label appears
            withAnimation(.easeOut(duration: 0.2)) {
                labelOpacity = 1.0
            }
        }
        
        // Stage E: Seal (220ms) - Gentle contraction
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.90) {
            phase = .seal
            
            // Glyph gently contracts 2% and settles
            withAnimation(.easeInOut(duration: 0.22)) {
                sealScale = 0.98
                haloOpacity = 0.6
            }
        }
        
        // Stage F: Hold (750ms) - Deterministic stillness
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.12) {
            phase = .hold
            
            // Subtle final glow settle in first 120ms
            withAnimation(.easeOut(duration: 0.12)) {
                haloOpacity = 0.4
            }
            
            // Logo fades in quietly during hold
            withAnimation(.easeOut(duration: 0.3)) {
                logoOpacity = 0.7
            }
            
            // Then complete stillness - user registers success
            // 750ms deterministic hold (not dependent on async tasks)
        }
        
        // Stage G: Dissolve (300ms) - Only after hold completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.87) {
            phase = .dissolve
            
            // Glyph dissolves into center of home
            withAnimation(.easeOut(duration: 0.3)) {
                glyphOpacity = 0
                labelOpacity = 0
                logoOpacity = 0
                onComplete()
            }
        }
        
        // Total time: ~1.87s (140 + 320 + 380 + lock + 220 + 750 + 300)
    }
}

// MARK: - Checkmark Shape

struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        // Start point (left side of check)
        path.move(to: CGPoint(x: width * 0.2, y: height * 0.5))
        
        // Bottom point (bend of check)
        path.addLine(to: CGPoint(x: width * 0.42, y: height * 0.72))
        
        // End point (top right)
        path.addLine(to: CGPoint(x: width * 0.8, y: height * 0.28))
        
        return path
    }
}

// MARK: - Shake Effect

struct ShakeEffect: GeometryEffect {
    var shakes: CGFloat
    
    var animatableData: CGFloat {
        get { shakes }
        set { shakes = newValue }
    }
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(translationX: 10 * sin(shakes * .pi * 2), y: 0)
        )
    }
}

// MARK: - Main App

struct MainAppScreen: View {
    @State private var tabBarOpacity: Double = 0
    @State private var tabBarOffset: CGFloat = 10
    @State private var showHelpChat: Bool = false
    @State private var capturePressed: Bool = false
    @State private var selectedTab: Int = 0
    
    // ═══════════════════════════════════════════════════════════════════════════
    // MARK: - Tutorial State (Single Source of Truth)
    // The tutorial runs EVERY TIME the user arrives at Home after OTP success.
    // No persistence is used for completion - it's always fresh per session.
    // This is triggered in onAppear with idempotent guard via tutorialHasStarted.
    // ═══════════════════════════════════════════════════════════════════════════
    @State private var isTutorialActive: Bool = false           // Master lock for UI
    @State private var tutorialHasStarted: Bool = false         // Idempotent guard (prevents double-start)
    @State private var tutorialStepIndex: Int = 0               // Current step (0-5)
    @State private var walkthroughDimOpacity: Double = 0
    @State private var captionContainerOpacity: Double = 0
    @State private var captionContainerOffset: CGFloat = 24
    @State private var captionContainerScale: CGFloat = 0.96
    @State private var displayedCaptionText: String = ""        // For crossfade text
    @State private var captionTextOpacity: Double = 0
    @State private var liftedElementIndex: Int? = nil
    @State private var helpButtonLifted: Bool = false
    @State private var glowBreathing: Bool = false
    @State private var helpButtonPulse: CGFloat = 1.0
    
    // Permanent halo animation (persists after tutorial)
    @State private var haloPulsing: Bool = false
    
    // Tutorial step definitions
    static let tutorialSteps: [(caption: String, tabIndex: Int?, isHelp: Bool)] = [
        ("This is your Home. Your drops live here.", 0, false),
        ("Search and discover new drops around you.", 1, false),
        ("Create a new drop in seconds.", 2, false),
        ("See what's happening around your drops.", 3, false),
        ("Manage your profile and account here.", 4, false),
        ("Need help? Message one of the founders directly.", nil, true)
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("dijie")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(AppColors.textPrimary)
                        .tracking(2)
                    Spacer()
                    ZStack {
                        // Glass Focus State for help button (during tutorial)
                        if helpButtonLifted {
                            Circle()
                                .fill(AppColors.glassCard.opacity(0.95))
                                .background(.ultraThinMaterial)
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                                )
                                .frame(width: 52, height: 52)
                                .shadow(color: AppColors.emerald.opacity(glowBreathing ? 0.6 : 0.3), radius: 24, y: 0)
                        }
                        
                        Button(action: {
                            // During tutorial: only tappable when lifted, advances tutorial
                            // After tutorial: opens help chat normally
                            if !isTutorialActive || helpButtonLifted {
                                Haptics.shared.tap()
                                if helpButtonLifted {
                                    advanceTutorial()
                                } else {
                                    showHelpChat = true
                                }
                            }
                        }) {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(helpButtonLifted ? AppColors.emerald : AppColors.textSecondary)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .scaleEffect(helpButtonLifted ? helpButtonPulse : 1.0)
                    }
                    .zIndex(helpButtonLifted ? 100 : 0)
                    .offset(y: helpButtonLifted ? 4 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: helpButtonLifted)
                }
                
                // Supportive microcopy
                Text("Start a drop. Stay anonymous. Keep it moving.")
                    .font(.system(size: 15))
                    .foregroundColor(AppColors.textSecondary)
                
                // Home breadcrumb
                HStack(spacing: 6) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 11))
                    Text("Home")
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(AppColors.textTertiary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AppColors.otpDefault)
                        .background(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(AppColors.glassHighlight, lineWidth: 0.5)
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 24)
            
            ScrollView {
                VStack(spacing: 20) {
                    // Primary capture action card
                    Button(action: {
                        Haptics.shared.impact()
                        // Placeholder - switch to camera or show action
                    }) {
                        HStack(spacing: 16) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 32))
                                .foregroundColor(AppColors.emerald)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("New dump")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Text("Share a moment instantly")
                                    .font(.system(size: 15))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(AppColors.textTertiary)
                        }
                        .padding(20)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppColors.glassCard)
                                    .background(.ultraThinMaterial)
                                
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [AppColors.glassHighlight, Color.clear],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 1
                                    )
                            }
                            .shadow(color: AppColors.glassShadowOuter, radius: 12, y: 4)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .scaleEffect(capturePressed ? 0.98 : 1.0)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in capturePressed = true }
                            .onEnded { _ in capturePressed = false }
                    )
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: capturePressed)
                    
                    // Empty feed scaffold
                    VStack(spacing: 16) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppColors.otpDefault)
                                .background(.ultraThinMaterial)
                                .frame(height: 80)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(AppColors.glassHighlight, lineWidth: 0.5)
                                )
                                .opacity(0.4)
                        }
                        
                        Text("Your drops will show up here.")
                            .font(.system(size: 15))
                            .foregroundColor(AppColors.textTertiary)
                            .padding(.top, 8)
                    }
                    .padding(.top, 16)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            
            Spacer()
            
            // Tab bar with permanent glass rail and halo
            ZStack(alignment: .bottom) {
                // Permanent pulsing halo under active tab
                GeometryReader { geo in
                    let tabWidth = (geo.size.width - 40) / 5
                    let haloX = CGFloat(selectedTab) * tabWidth + tabWidth / 2 + 20
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [AppColors.emerald.opacity(0.3), AppColors.emerald.opacity(0)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 30
                            )
                        )
                        .frame(width: 60, height: 60)
                        .scaleEffect(haloPulsing ? 1.15 : 0.95)
                        .opacity(haloPulsing ? 0.8 : 0.5)
                        .position(x: haloX, y: geo.size.height - 28)
                        .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: haloPulsing)
                }
                .allowsHitTesting(false)
                
                // Tab icons with Glass Focus State during walkthrough
                HStack(spacing: 0) {
                    ForEach(Array(["house.fill", "magnifyingglass", "camera.fill", "bell.fill", "person.circle.fill"].enumerated()), id: \.offset) { index, icon in
                        let isLifted = liftedElementIndex == index
                        
                        ZStack {
                            // Glass Focus State backing plate (only during walkthrough lift)
                            if isLifted {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppColors.glassCard.opacity(0.9))
                                    .background(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
                                    )
                                    .frame(width: 56, height: 56)
                                    .shadow(color: AppColors.emerald.opacity(glowBreathing ? 0.4 : 0.2), radius: 20, y: 0)
                            }
                            
                            Button(action: {
                                // During tutorial: only highlighted tab is tappable (advances)
                                // After tutorial: tabs work normally
                                if !isTutorialActive {
                                    Haptics.shared.select()
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        selectedTab = index
                                    }
                                } else if isLifted {
                                    advanceTutorial()
                                }
                            }) {
                                Image(systemName: icon)
                                    .font(.system(size: 24))
                                    .foregroundColor(
                                        isLifted ? AppColors.emerald :
                                        (selectedTab == index ? AppColors.emerald : AppColors.textPrimary)
                                    )
                                    .frame(width: 56, height: 56)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .disabled(isTutorialActive && !isLifted)
                        }
                        .frame(maxWidth: .infinity)
                        .zIndex(isLifted ? 100 : 0)
                        .offset(y: isLifted ? -8 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: isLifted)
                    }
                }
            }
            .frame(height: 64)
            .background(
                // Permanent frosted glass rail
                ZStack {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(AppColors.glassCard.opacity(0.95))
                        .background(.ultraThinMaterial)
                    
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                }
                .shadow(color: Color.black.opacity(0.3), radius: 16, y: 6)
            )
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .opacity(tabBarOpacity)
            .offset(y: tabBarOffset)
        }
        .onAppear {
            // Tab bar settles into place
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                tabBarOpacity = 1.0
                tabBarOffset = 0
            }
            
            // Start permanent halo pulsing
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                haloPulsing = true
            }
            
            // ═══════════════════════════════════════════════════════════════════
            // TUTORIAL TRIGGER: Runs every time Home appears after OTP login.
            // Uses tutorialHasStarted as idempotent guard to prevent double-start
            // if the view re-renders. No persistence - always fresh per session.
            // Delay of 350ms makes it feel intentional, not abrupt.
            // ═══════════════════════════════════════════════════════════════════
            if !tutorialHasStarted {
                tutorialHasStarted = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    startTutorial(reason: .postOTPLogin)
                }
            }
        }
        .fullScreenCover(isPresented: $showHelpChat) {
            HelpChatView()
        }
        // World Lock dim layer (only during active tutorial)
        .overlay(
            Group {
                if isTutorialActive {
                    Color.black
                        .opacity(walkthroughDimOpacity * 0.55)
                        .ignoresSafeArea()
                        .allowsHitTesting(true)
                        .onTapGesture {
                            // Tap dimmed area does nothing - must use buttons
                        }
                }
            }
        )
        // Premium caption UI with spring entrance and crossfade text
        .overlay(
            Group {
                if isTutorialActive && !displayedCaptionText.isEmpty {
                    VStack(spacing: 0) {
                        Spacer()
                        
                        VStack(spacing: 16) {
                            // Caption card with premium glass material
                            VStack(spacing: 0) {
                                Text(displayedCaptionText)
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundColor(AppColors.textPrimary)
                                    .multilineTextAlignment(.center)
                                    .opacity(captionTextOpacity)
                                    .animation(.easeInOut(duration: 0.2), value: captionTextOpacity)
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 18)
                            .frame(minWidth: 280)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(AppColors.glassCard.opacity(0.92))
                                    .background(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(.ultraThinMaterial)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .strokeBorder(
                                                LinearGradient(
                                                    colors: [Color.white.opacity(0.18), Color.white.opacity(0.06)],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                ),
                                                lineWidth: 1
                                            )
                                    )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .shadow(color: Color.black.opacity(0.35), radius: 24, y: 10)
                            
                            // Navigation buttons: Close | Back | Next/Done
                            HStack(spacing: 12) {
                                // Close button (always visible)
                                Button(action: {
                                    Haptics.shared.tap()
                                    closeTutorial()
                                }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(AppColors.textSecondary)
                                        .frame(width: 40, height: 40)
                                        .background(
                                            Circle()
                                                .fill(AppColors.card.opacity(0.8))
                                                .overlay(
                                                    Circle()
                                                        .strokeBorder(AppColors.divider, lineWidth: 1)
                                                )
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                // Back button (hidden on first step)
                                if tutorialStepIndex > 0 {
                                    Button(action: {
                                        Haptics.shared.tap()
                                        goBackTutorial()
                                    }) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "chevron.left")
                                                .font(.system(size: 13, weight: .semibold))
                                            Text("Back")
                                                .font(.system(size: 15, weight: .medium))
                                        }
                                        .foregroundColor(AppColors.textSecondary)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(
                                            Capsule()
                                                .fill(AppColors.card.opacity(0.8))
                                                .overlay(
                                                    Capsule()
                                                        .strokeBorder(AppColors.divider, lineWidth: 1)
                                                )
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                                }
                                
                                // Next / Done button
                                Button(action: {
                                    Haptics.shared.lightImpact()
                                    advanceTutorial()
                                }) {
                                    HStack(spacing: 6) {
                                        Text(tutorialStepIndex == Self.tutorialSteps.count - 1 ? "Done" : "Next")
                                            .font(.system(size: 15, weight: .semibold))
                                        if tutorialStepIndex < Self.tutorialSteps.count - 1 {
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 13, weight: .semibold))
                                        }
                                    }
                                    .foregroundColor(AppColors.textPrimary)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 10)
                                    .background(
                                        Capsule()
                                            .fill(AppColors.emerald.opacity(0.25))
                                            .overlay(
                                                Capsule()
                                                    .strokeBorder(AppColors.emerald.opacity(0.6), lineWidth: 1)
                                            )
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: tutorialStepIndex)
                        }
                        // Container spring animation
                        .opacity(captionContainerOpacity)
                        .offset(y: captionContainerOffset)
                        .scaleEffect(captionContainerScale)
                        
                        Spacer()
                            .frame(height: 140)
                    }
                    .allowsHitTesting(true)
                }
            }
        )
    }
    
    // ═══════════════════════════════════════════════════════════════════════════
    // MARK: - Tutorial Control Functions
    // These functions manage the tutorial state and animations.
    // Tutorial runs every time after OTP login - no persistence.
    // ═══════════════════════════════════════════════════════════════════════════
    
    enum TutorialTriggerReason {
        case postOTPLogin
    }
    
    func startTutorial(reason: TutorialTriggerReason) {
        // Set active and go to first step
        isTutorialActive = true
        tutorialStepIndex = 0
        
        let step = Self.tutorialSteps[0]
        liftedElementIndex = step.tabIndex
        helpButtonLifted = step.isHelp
        displayedCaptionText = step.caption
        
        // Dim world with smooth animation
        withAnimation(.easeOut(duration: 0.4)) {
            walkthroughDimOpacity = 1.0
        }
        
        // Start glow breathing
        withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
            glowBreathing = true
        }
        
        // Spring entrance for caption container (0.25-0.35s with scale)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.75)) {
                captionContainerOpacity = 1.0
                captionContainerOffset = 0
                captionContainerScale = 1.0
            }
            // Text fades in slightly after container
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeOut(duration: 0.2)) {
                    captionTextOpacity = 1.0
                }
            }
        }
    }
    
    func advanceTutorial() {
        guard tutorialStepIndex < Self.tutorialSteps.count - 1 else {
            completeTutorial()
            return
        }
        
        let nextIndex = tutorialStepIndex + 1
        let nextStep = Self.tutorialSteps[nextIndex]
        
        // Crossfade text: fade out current
        withAnimation(.easeOut(duration: 0.15)) {
            captionTextOpacity = 0
        }
        
        // Update step and lift next element
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            tutorialStepIndex = nextIndex
            displayedCaptionText = nextStep.caption
            
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                liftedElementIndex = nextStep.tabIndex
                helpButtonLifted = nextStep.isHelp
            }
            
            // Special pulse for help button
            if nextStep.isHelp {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    helpButtonPulse = 1.1
                }
            } else {
                helpButtonPulse = 1.0
            }
            
            // Crossfade text: fade in new
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeOut(duration: 0.2)) {
                    captionTextOpacity = 1.0
                }
            }
        }
    }
    
    func goBackTutorial() {
        guard tutorialStepIndex > 0 else { return }
        
        let prevIndex = tutorialStepIndex - 1
        let prevStep = Self.tutorialSteps[prevIndex]
        
        // Crossfade text: fade out current
        withAnimation(.easeOut(duration: 0.15)) {
            captionTextOpacity = 0
        }
        
        // Update step and lift previous element
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            tutorialStepIndex = prevIndex
            displayedCaptionText = prevStep.caption
            helpButtonPulse = 1.0  // Reset pulse
            
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                liftedElementIndex = prevStep.tabIndex
                helpButtonLifted = prevStep.isHelp
            }
            
            // Crossfade text: fade in previous
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeOut(duration: 0.2)) {
                    captionTextOpacity = 1.0
                }
            }
        }
    }
    
    func closeTutorial() {
        // Immediately unlock UI and remove overlays
        withAnimation(.easeOut(duration: 0.4)) {
            walkthroughDimOpacity = 0
            captionContainerOpacity = 0
            captionContainerOffset = 24
            captionContainerScale = 0.96
            captionTextOpacity = 0
            liftedElementIndex = nil
            helpButtonLifted = false
            helpButtonPulse = 1.0
            glowBreathing = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            isTutorialActive = false
            // Note: tutorialHasStarted remains true to prevent re-trigger on same session
            // No persistence - tutorial will run again on next OTP login
        }
    }
    
    func completeTutorial() {
        // Graceful exit with all states cleaned up
        withAnimation(.easeOut(duration: 0.5)) {
            walkthroughDimOpacity = 0
            captionContainerOpacity = 0
            captionContainerOffset = 24
            captionContainerScale = 0.96
            captionTextOpacity = 0
            liftedElementIndex = nil
            helpButtonLifted = false
            helpButtonPulse = 1.0
        }
        
        // Stop glow breathing but keep halo pulsing (permanent)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            glowBreathing = false
            isTutorialActive = false
            // Halo remains permanently active
        }
    }
}


// MARK: - Chat Bubble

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

// MARK: - Typing Indicator

struct TypingIndicatorView: View {
    @State private var animating = false
    
    var body: some View {
        HStack {
            HStack(spacing: 6) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(AppColors.textTertiary)
                        .frame(width: 8, height: 8)
                        .scaleEffect(animating ? 1.0 : 0.6)
                        .animation(
                            .easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                            value: animating
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppColors.otpDefault)
                    .background(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(AppColors.glassHighlight, lineWidth: 0.5)
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            
            Spacer(minLength: 60)
        }
        .onAppear {
            animating = true
        }
    }
}

// MARK: - Placeholder Extension

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - Jake Conversation View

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

// END OF FILE

