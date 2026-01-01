//
//  CheckmarkShape.swift
//  DijieAuthMock
//
//  Custom checkmark shape for success animation
//

import SwiftUI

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

