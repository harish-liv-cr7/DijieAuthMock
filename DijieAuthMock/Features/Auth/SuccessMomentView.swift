//
//  SuccessMomentView.swift
//  DijieAuthMock
//
//  Ceremonial success animation after OTP verification
//

import SwiftUI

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
                Group {
                    if let dijieImage = UIImage(named: "DijieLogo") {
                        Image(uiImage: dijieImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: 20)
                    } else {
                        Text("dijie")
                            .font(.system(size: 17, weight: .medium, design: .default))
                            .tracking(2)
                            .foregroundColor(AppColors.textTertiary)
                    }
                }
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

