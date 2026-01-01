//
//  DijieAuthMockApp.swift
//  DijieAuthMock
//
//  Created by Harish Subburaj on 1/1/26.
//

import SwiftUI

@main
struct DijieAuthMockApp: App {
    
    init() {
        // Force dark mode
        UITextField.appearance().keyboardAppearance = .dark
    }
    
    var body: some Scene {
        WindowGroup {
            AuthFlow()
                .preferredColorScheme(.dark)
        }
    }
}
