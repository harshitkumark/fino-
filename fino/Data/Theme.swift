//
//  Theme.swift
//  fino
//

import SwiftUI

enum AppTheme {
    // Primary palette – deep indigo/purple
    static let primary = Color(hex: "#4A3AFF")
    static let primaryDark = Color(hex: "#3525CC")
    static let primaryLight = Color(hex: "#7B6FFF")

    // Accent
    static let accent = Color(hex: "#6C5CE7")

    // Backgrounds
    static let backgroundPrimary = Color(hex: "#0D0B1A")
    static let backgroundSecondary = Color(hex: "#161330")
    static let backgroundCard = Color(hex: "#1E1A3A")

    // Surfaces for light mode
    static let surfaceLight = Color(hex: "#F5F3FF")
    static let surfaceLightCard = Color.white

    // Semantic colors
    static let income = Color(hex: "#10B981")
    static let expense = Color(hex: "#EF4444")

    // Text
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary

    // Gradient
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "#4A3AFF"), Color(hex: "#7B6FFF"), Color(hex: "#A78BFA")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [Color(hex: "#1E1A3A"), Color(hex: "#2D2760")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let incomeGradient = LinearGradient(
        colors: [Color(hex: "#10B981"), Color(hex: "#34D399")],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let expenseGradient = LinearGradient(
        colors: [Color(hex: "#EF4444"), Color(hex: "#F87171")],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Currency Formatter
extension Double {
    var inRupees: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "INR"
        formatter.currencySymbol = "₹"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: self)) ?? "₹0"
    }
}
