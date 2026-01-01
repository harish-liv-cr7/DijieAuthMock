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
    
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let medium = UIImpactFeedbackGenerator(style: .medium)
    private let selection = UISelectionFeedbackGenerator()
    private let notification = UINotificationFeedbackGenerator()
    
    func tap() { light.impactOccurred() }
    func impact() { medium.impactOccurred() }
    func select() { selection.selectionChanged() }
    func success() { notification.notificationOccurred(.success) }
    func error() { notification.notificationOccurred(.error) }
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
                        .focused($isFocused)
                        .tint(AppColors.accentBlue)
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
                        // Emerald glow (enabled only)
                        if isValid && !buttonPressed {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppColors.buttonGlow)
                                .blur(radius: 16)
                        }
                        
                        // Button surface
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                isValid ?
                                LinearGradient(
                                    colors: [
                                        buttonPressed ? AppColors.buttonGradientTop.opacity(0.85) : AppColors.buttonGradientTop,
                                        buttonPressed ? AppColors.buttonGradientBottom.opacity(0.85) : AppColors.buttonGradientBottom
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
        let digits = text.filter { $0.isNumber }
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
    
    @State private var digits: [String] = ["", "", "", "", "", ""]
    @State private var isVerifying = false
    @State private var errorMessage: String?
    @State private var shakeTrigger = false
    @State private var otpState: OTPState = .idle
    @State private var isResettingAfterError = false
    @State private var resendCountdown: Int = 60
    @State private var canResend: Bool = false
    @State private var isSendingCode: Bool = false
    @State private var tileAnimationID: UUID = UUID()
    @FocusState private var focusedIndex: Int?
    
    let correctCode = "123456"
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    enum OTPState {
        case idle
        case verifying
        case error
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
            
            // Six digit tiles - unified animation driver
            HStack(spacing: 12) {
                ForEach(0..<6, id: \.self) { index in
                    DigitTile(
                        digit: $digits[index],
                        isFocused: focusedIndex == index,
                        hasError: otpState == .error,
                        isVerifying: isVerifying,
                        animationID: tileAnimationID
                    )
                    .focused($focusedIndex, equals: index)
                    .onChange(of: digits[index]) { old, new in
                        handleDigitChange(at: index, old: old, new: new)
                    }
                }
            }
            .id(tileAnimationID)
            .modifier(ShakeEffect(shakes: shakeTrigger ? 2 : 0))
            .padding(.horizontal, 20)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: otpState)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: tileAnimationID)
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
            // Focus first digit after brief delay for smooth transition
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                focusedIndex = 0
                otpState = .idle
            }
            // Start resend countdown
            startResendTimer()
        }
        .onReceive(timer) { _ in
            updateResendTimer()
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
    
    func handleDigitChange(at index: Int, old: String, new: String) {
        // Ignore changes during programmatic reset
        if isResettingAfterError {
            return
        }
        
        // Clear error state immediately when user starts typing
        if otpState == .error {
            withAnimation(.easeOut(duration: 0.15)) {
                otpState = .idle
                errorMessage = nil
            }
        }
        
        let filtered = new.filter { $0.isNumber }
        
        // Handle paste
        if filtered.count > 1 {
            for (i, char) in filtered.prefix(6).enumerated() {
                if index + i < 6 {
                    digits[index + i] = String(char)
                }
            }
            Haptics.shared.impact()
            focusedIndex = nil
            verifyCode()
            return
        }
        
        // Single digit
        if filtered.count == 1 {
            digits[index] = String(filtered.first!)
            Haptics.shared.tap()
            
            // Auto-advance
            if index < 5 {
                focusedIndex = index + 1
            } else {
                // Last digit - dismiss keyboard and verify
                focusedIndex = nil
                verifyCode()
            }
        } else if new.isEmpty && old.count == 1 {
            // Backspace
            digits[index] = ""
            if index > 0 {
                focusedIndex = index - 1
            }
        }
    }
    
    func verifyCode() {
        let code = digits.joined()
        guard code.count == 6 else { return }
        
        // Immediate keyboard dismissal
        focusedIndex = nil
        
        // Instant UI state update
        errorMessage = nil
        isVerifying = true
        otpState = .verifying
        
        // Background verification
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            await MainActor.run {
                if code == correctCode {
                    // SUCCESS CHOREOGRAPHY
                    performSuccessSequence()
                } else {
                    // ERROR WITH FOCUS RESET
                    performErrorSequence()
                }
                isVerifying = false
            }
        }
    }
    
    func performSuccessSequence() {
        // Immediate transition to success moment
        onVerified()
    }
    
    func performErrorSequence() {
        // Immediate error feedback
        Haptics.shared.error()
        
        // Set persistent error state
        withAnimation(.easeOut(duration: 0.2)) {
            otpState = .error
        }
        
        // Unified tile shake - all tiles animate together
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            shakeTrigger.toggle()
            tileAnimationID = UUID() // Force all tiles to sync
        }
        
        // Clear and reset focus to first box (after shake starts)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Set flag to prevent onChange from interfering
            isResettingAfterError = true
            
            // Clear all digits with unified transaction
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                digits = ["", "", "", "", "", ""]
                tileAnimationID = UUID() // All tiles reset together
            }
            
            // Reset flag and set focus to first box
            // Error state remains until user starts typing
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                isResettingAfterError = false
                focusedIndex = 0
            }
        }
    }
}

// MARK: - Digit Tile

struct DigitTile: View {
    @Binding var digit: String
    let isFocused: Bool
    let hasError: Bool
    let isVerifying: Bool
    let animationID: UUID
    
    var body: some View {
        TextField("", text: $digit)
            .font(.system(size: 32, weight: .medium, design: .monospaced))
            .foregroundColor(AppColors.textPrimary)
            .multilineTextAlignment(.center)
            .keyboardType(.numberPad)
            .textContentType(.oneTimeCode)
            .tint(AppColors.emerald)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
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
            .scaleEffect(isFocused ? 1.05 : 1.0)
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
    
    var body: some View {
        VStack {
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
            
            // Tab bar with settling animation
            HStack(spacing: 0) {
                ForEach(["house.fill", "magnifyingglass", "camera.fill", "bell.fill", "person.circle.fill"], id: \.self) { icon in
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(AppColors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                }
            }
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(AppColors.glassCard)
                        .background(.ultraThinMaterial)
                    
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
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
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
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
        }
    }
}

