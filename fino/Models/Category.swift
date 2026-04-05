//
//  Category.swift
//  fino
//

import Foundation
import SwiftUI

struct Category: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let colorHex: String

    var color: Color {
        Color(hex: colorHex)
    }

    static let defaultCategories: [Category] = [
        Category(id: "food", name: "Food & Dining", icon: "fork.knife", colorHex: "#FF6B6B"),
        Category(id: "transport", name: "Transport", icon: "car.fill", colorHex: "#4ECDC4"),
        Category(id: "shopping", name: "Shopping", icon: "bag.fill", colorHex: "#A78BFA"),
        Category(id: "entertainment", name: "Entertainment", icon: "tv.fill", colorHex: "#F472B6"),
        Category(id: "bills", name: "Bills & Utilities", icon: "bolt.fill", colorHex: "#FBBF24"),
        Category(id: "health", name: "Health", icon: "heart.fill", colorHex: "#34D399"),
        Category(id: "education", name: "Education", icon: "book.fill", colorHex: "#60A5FA"),
        Category(id: "salary", name: "Salary", icon: "banknote.fill", colorHex: "#10B981"),
        Category(id: "investment", name: "Investment", icon: "chart.line.uptrend.xyaxis", colorHex: "#8B5CF6"),
        Category(id: "freelance", name: "Freelance", icon: "laptopcomputer", colorHex: "#F59E0B"),
        Category(id: "gift", name: "Gifts", icon: "gift.fill", colorHex: "#EC4899"),
        Category(id: "general", name: "General", icon: "circle.grid.2x2.fill", colorHex: "#6B7280"),
    ]

    static let expenseCategories: [Category] = defaultCategories.filter {
        !["salary", "investment", "freelance"].contains($0.id)
    }

    static let incomeCategories: [Category] = defaultCategories.filter {
        ["salary", "investment", "freelance", "gift", "general"].contains($0.id)
    }

    static func category(for name: String) -> Category {
        defaultCategories.first { $0.name == name } ?? defaultCategories.last!
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
