//
//  Haptics.swift
//  DijieAuthMock
//
//  Haptic feedback manager
//

import UIKit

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

