//
//  ColorTheme.swift
//  MoneySwipe
//
//  Modern pastel pink color theme - Enum for better performance
//

import SwiftUI

enum ColorTheme {
    // Pastel Pink Colors
    static let pastelPink = Color(red: 1.0, green: 0.84, blue: 0.88)
    static let pastelPinkLight = Color(red: 1.0, green: 0.93, blue: 0.95)
    static let pastelPinkDark = Color(red: 0.98, green: 0.75, blue: 0.82)

    // Accent Pink (Catchy)
    static let accentPink = Color(red: 1.0, green: 0.41, blue: 0.71)
    static let accentPinkDark = Color(red: 0.91, green: 0.33, blue: 0.65)

    // Success (Saved)
    static let savedGreen = Color(red: 0.4, green: 0.85, blue: 0.6)
    static let savedGreenLight = Color(red: 0.85, green: 0.98, blue: 0.9)

    // Spent Red
    static let spentRed = Color(red: 1.0, green: 0.45, blue: 0.45)
    static let spentRedLight = Color(red: 1.0, green: 0.93, blue: 0.93)

    // Neutral Colors (High Contrast)
    static let textPrimary = Color(red: 0.2, green: 0.2, blue: 0.25)
    static let textSecondary = Color(red: 0.5, green: 0.5, blue: 0.55)
    static let background = Color(red: 0.99, green: 0.99, blue: 1.0)
    static let cardBackground = Color.white

    // Gradients
    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [accentPink, accentPinkDark],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var pastelGradient: LinearGradient {
        LinearGradient(
            colors: [pastelPinkLight, pastelPink],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var cardGradient: LinearGradient {
        LinearGradient(
            colors: [Color.white, pastelPinkLight],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
