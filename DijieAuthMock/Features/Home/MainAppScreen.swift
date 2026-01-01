//
//  MainAppScreen.swift
//  DijieAuthMock
//
//  Main app home screen with tutorial overlay
//

import SwiftUI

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
                    if let dijieImage = UIImage(named: "DijieLogo") {
                        Image(uiImage: dijieImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 28)
                    } else {
                        Text("dijie")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(AppColors.textPrimary)
                            .tracking(2)
                    }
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
                                            .fill(AppColors.focusRing)
                                            .overlay(
                                                Capsule()
                                                    .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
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

