//
//  Goal.swift
//  fino
//

import Foundation
import SwiftData

enum GoalType: String, Codable, CaseIterable {
    case savings = "savings"
    case noSpend = "noSpend"
    case budgetLimit = "budgetLimit"
    
    var displayName: String {
        switch self {
        case .savings: return "Savings Goal"
        case .noSpend: return "No-Spend Challenge"
        case .budgetLimit: return "Budget Limit"
        }
    }
}

@Model
final class Goal {
    var id: UUID
    var title: String
    var typeString: String
    
    // Configurable Fields
    var targetAmount: Double // Target $ for savings/budget, or Target Days for noSpend
    var currentAmount: Double // Manually tracked for savings
    var categoryName: String? // For matching noSpend and budget transactions
    var startDate: Date
    var deadline: Date
    
    // UI Elements
    var emoji: String
    var colorHex: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        type: GoalType = .savings,
        targetAmount: Double,
        currentAmount: Double = 0,
        categoryName: String? = nil,
        startDate: Date = Date(),
        deadline: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date(),
        emoji: String = "🎯",
        colorHex: String = "#6C5CE7",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.typeString = type.rawValue
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.categoryName = categoryName
        self.startDate = startDate
        self.deadline = deadline
        self.emoji = emoji
        self.colorHex = colorHex
        self.createdAt = createdAt
    }
    
    var goalType: GoalType {
        GoalType(rawValue: typeString) ?? .savings
    }
    
    // Legacy mapping (to be supplemented by dynamic ViewModel calculations)
    var isCompleted: Bool {
        if goalType == .savings {
            return currentAmount >= targetAmount
        }
        return false // Handled dynamically for others
    }
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: deadline)
        return max(components.day ?? 0, 0)
    }
}
