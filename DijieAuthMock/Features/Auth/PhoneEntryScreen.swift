//
//  PhoneEntryScreen.swift
//  DijieAuthMock
//
//  Phone number entry screen with country selector
//

import SwiftUI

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
                if let dijieImage = UIImage(named: "DijieLogo") {
                    Image(uiImage: dijieImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 40)
                } else {
                    Text("dijie")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundColor(AppColors.textPrimary)
                        .tracking(2)
                }
                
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
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.buttonText))
                    } else {
                        Text("Continue")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(isValid ? AppColors.buttonText : AppColors.buttonDisabledText)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    ZStack {
                        // Button surface with proper shadow
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                isValid ?
                                LinearGradient(
                                    colors: [
                                        buttonPressed ? AppColors.buttonPressedTop : AppColors.buttonGradientTop,
                                        buttonPressed ? AppColors.buttonPressedBottom : AppColors.buttonGradientBottom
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
                            .shadow(
                                color: isValid ? (buttonPressed ? AppColors.buttonPressedShadow : AppColors.buttonShadow) : Color.clear,
                                radius: buttonPressed ? 4 : 9,
                                y: buttonPressed ? 2 : 6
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

