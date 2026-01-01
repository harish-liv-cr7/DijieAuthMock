//
//  DijieAuthFlow.swift
//  DijieAuthMock
//
//  Zero-lag Apple-grade authentication
//

import SwiftUI

// MARK: - Colors

struct AppColors {
    static let foundation = Color.black
    static let accentBlue = Color(red: 0.45, green: 0.55, blue: 0.70)
    static let accentBright = Color(red: 0.60, green: 0.70, blue: 0.85)
    static let textPrimary = Color.white.opacity(0.95)
    static let textSecondary = Color.white.opacity(0.65)
    static let textTertiary = Color.white.opacity(0.45)
    static let glassTint = Color(red: 0.10, green: 0.12, blue: 0.15)
    static let error = Color(red: 0.85, green: 0.35, blue: 0.35)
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
                HStack {
                    Text("🇺🇸")
                        .font(.system(size: 28))
                    Text("United States")
                        .font(.system(size: 17))
                        .foregroundColor(AppColors.textPrimary)
                    Spacer()
                    Text("+1")
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Rectangle()
                    .fill(Color.white.opacity(0.1))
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
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppColors.glassTint.opacity(0.6))
                    .background(.ultraThinMaterial)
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
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isValid ? AppColors.accentBlue : AppColors.accentBlue.opacity(0.3))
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

// MARK: - Verification Screen

struct VerificationScreen: View {
    let phoneNumber: String
    let onVerified: () -> Void
    let onBack: () -> Void
    
    @State private var digits: [String] = ["", "", "", "", "", ""]
    @State private var isVerifying = false
    @State private var errorMessage: String?
    @State private var shakeTrigger = false
    @State private var microCopyState: MicroCopyState = .idle
    @State private var isResettingAfterError = false
    @FocusState private var focusedIndex: Int?
    
    let correctCode = "123456"
    
    enum MicroCopyState {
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
            
            // Six digit tiles
            HStack(spacing: 12) {
                ForEach(0..<6, id: \.self) { index in
                    DigitTile(
                        digit: $digits[index],
                        isFocused: focusedIndex == index,
                        hasError: errorMessage != nil,
                        isVerifying: isVerifying
                    )
                    .focused($focusedIndex, equals: index)
                    .onChange(of: digits[index]) { old, new in
                        handleDigitChange(at: index, old: old, new: new)
                    }
                }
            }
            .modifier(ShakeEffect(shakes: shakeTrigger ? 2 : 0))
            .padding(.horizontal, 20)
            
            // Micro copy state
            Text(microCopyText)
                .font(.system(size: 13))
                .foregroundColor(microCopyColor)
                .padding(.top, 16)
                .animation(.easeInOut(duration: 0.2), value: microCopyState)
            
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
                microCopyState = .idle
            }
        }
    }
    
    var microCopyText: String {
        switch microCopyState {
        case .idle: return "Enter the 6-digit code"
        case .verifying: return "Verifying..."
        case .error: return "That code didn't work"
        }
    }
    
    var microCopyColor: Color {
        switch microCopyState {
        case .idle: return AppColors.textTertiary
        case .verifying: return AppColors.textSecondary
        case .error: return AppColors.error
        }
    }
    
    func handleDigitChange(at index: Int, old: String, new: String) {
        // Ignore changes during programmatic reset
        if isResettingAfterError {
            return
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
        microCopyState = .verifying
        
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
        errorMessage = "Incorrect code, try again"
        microCopyState = .error
        
        // Shake animation
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            shakeTrigger.toggle()
        }
        
        // Clear and reset focus to first box (after shake starts)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Set flag to prevent onChange from interfering
            isResettingAfterError = true
            
            // Clear all digits
            digits = ["", "", "", "", "", ""]
            
            // Clear error state
            errorMessage = nil
            microCopyState = .idle
            
            // Reset flag and set focus to first box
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
    
    var body: some View {
        ZStack {
            TextField("", text: $digit)
                .font(.system(size: 32, weight: .medium, design: .monospaced))
                .foregroundColor(AppColors.textPrimary)
                .multilineTextAlignment(.center)
                .keyboardType(.numberPad)
                .frame(maxWidth: .infinity)
                .frame(height: 64)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(digit.isEmpty ? AppColors.glassTint.opacity(0.3) : AppColors.glassTint.opacity(0.6))
                        .background(.ultraThinMaterial)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(
                            hasError ? AppColors.error :
                            isFocused ? AppColors.accentBlue :
                            !digit.isEmpty ? AppColors.accentBlue.opacity(0.5) :
                            Color.white.opacity(0.2),
                            lineWidth: isFocused ? 2 : 1
                        )
                )
                .scaleEffect(isFocused ? 1.05 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: digit)
        }
    }
}

// MARK: - Success Moment View

struct SuccessMomentView: View {
    let onComplete: () -> Void
    
    @State private var phase: AnimationPhase = .ringDraw
    @State private var ringProgress: CGFloat = 0
    @State private var checkScale: CGFloat = 0
    @State private var checkOpacity: Double = 0
    @State private var labelOpacity: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    
    enum AnimationPhase {
        case ringDraw
        case ringSettle
        case checkAppear
        case pulse
        case dissolve
    }
    
    var body: some View {
        ZStack {
            AppColors.foundation
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Center unlock animation
                ZStack {
                    // Ring
                    Circle()
                        .trim(from: 0, to: ringProgress)
                        .stroke(
                            AppColors.accentBlue,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 64, height: 64)
                        .rotationEffect(.degrees(-90))
                    
                    // Checkmark
                    Image(systemName: "checkmark")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(AppColors.accentBlue)
                        .scaleEffect(checkScale)
                        .opacity(checkOpacity)
                }
                .scaleEffect(pulseScale)
                
                // Connected label
                Text("Connected")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppColors.textSecondary)
                    .opacity(labelOpacity)
                    .padding(.top, 24)
                
                Spacer()
            }
        }
        .onAppear {
            performUnlockAnimation()
        }
    }
    
    func performUnlockAnimation() {
        // Phase 1: Ring draw (300ms)
        withAnimation(.easeOut(duration: 0.3)) {
            ringProgress = 1.0
        }
        
        // Phase 2: Ring settle + check appear (200ms delay)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            phase = .checkAppear
            
            // Success haptic at lock-in moment
            Haptics.shared.success()
            
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                checkScale = 1.0
                checkOpacity = 1.0
                labelOpacity = 1.0
            }
        }
        
        // Phase 3: Micro pulse (150ms delay)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            phase = .pulse
            withAnimation(.easeInOut(duration: 0.2)) {
                pulseScale = 1.08
            }
            withAnimation(.easeInOut(duration: 0.2).delay(0.2)) {
                pulseScale = 1.0
            }
        }
        
        // Phase 4: Dissolve and reveal home (total 750ms)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            phase = .dissolve
            withAnimation(.easeOut(duration: 0.3)) {
                onComplete()
            }
        }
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
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(AppColors.glassTint.opacity(0.6))
                    .background(.ultraThinMaterial)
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
