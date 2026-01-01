//
//  AppColors.swift
//  DijieAuthMock
//
//  Apple-Grade Neutral Material System
//

import SwiftUI

struct AppColors {
    // Base surfaces
    static let absoluteBlack = Color(hex: "000000")
    static let carbonBlack = Color(hex: "0A0A0A")
    static let deepGraphite = Color(hex: "121212")
    static let panelGraphite = Color(hex: "1A1A1A")
    static let hairline = Color(hex: "2A2A2A")
    
    // Semantic aliases (for existing code compatibility)
    static let background = absoluteBlack
    static let surface = carbonBlack
    static let card = deepGraphite
    static let divider = panelGraphite
    
    // Text hierarchy
    static let textPrimary = Color(hex: "FFFFFF")
    static let textSecondary = Color(hex: "B3B3B3")
    static let textTertiary = Color(hex: "7A7A7A")
    static let textDisabled = Color(hex: "4A4A4A")
    
    // Primary action whites
    static let primaryActionWhite = Color(hex: "F5F5F5")
    static let pressedWhite = Color(hex: "DADADA")
    static let focusRing = Color.white.opacity(0.18)
    
    // Legacy aliases for compatibility
    static let foundation = background
    static let emerald = Color.white  // Neutral system uses white as accent
    static let accentBlue = emerald
    static let error = Color(hex: "FF3B30")
    
    // Glass material (blur radius 35 applied in views)
    static let glassCard = Color(red: 28/255, green: 28/255, blue: 28/255, opacity: 0.72)
    static let glassHighlight = Color.white.opacity(0.06)
    static let glassShadowInner = Color.black.opacity(0.45)
    static let glassShadowOuter = Color.black.opacity(0.55)
    
    // OTP tiles
    static let otpDefault = Color(hex: "121212")          // DeepGraphite fill
    static let otpStroke = Color(hex: "202020")           // Dark stroke
    static let otpFocusFill = Color(hex: "161616")        // Slightly lighter on focus
    static let otpFocusStroke = Color.white.opacity(0.4)  // White focus ring
    static let otpFocusHighlight = Color.white.opacity(0.10)
    static let otpCaret = Color.white                     // White caret
    
    // Button states - Disabled
    static let buttonDisabledFill = Color(hex: "141414")
    static let buttonDisabledStroke = Color(hex: "202020")
    static let buttonDisabledText = Color(hex: "3A3A3A")
    
    // Button states - Enabled (gradient from F5F5F5 to DADADA)
    static let buttonGradientTop = Color(hex: "F5F5F5")
    static let buttonGradientBottom = Color(hex: "DADADA")
    static let buttonStroke = Color.white.opacity(0.25)
    static let buttonText = Color.black
    static let buttonShadow = Color.black.opacity(0.45)
    
    // Button states - Pressed (gradient from DADADA to CFCFCF)
    static let buttonPressedTop = Color(hex: "DADADA")
    static let buttonPressedBottom = Color(hex: "CFCFCF")
    static let buttonPressedShadow = Color.black.opacity(0.7)
    
    // Legacy (unused but kept for compatibility)
    static let buttonGlow = Color.white.opacity(0.18)
}

