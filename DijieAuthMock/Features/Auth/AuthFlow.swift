//
//  AuthFlow.swift
//  DijieAuthMock
//
//  Main authentication flow coordinator
//

import SwiftUI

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

