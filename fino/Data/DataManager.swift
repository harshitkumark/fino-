//
//  DataManager.swift
//  fino
//

import Foundation
import SwiftData
import SwiftUI

final class DataManager {
    static let shared = DataManager()
    private init() {}

    static let hasSeededKey = "fino_has_seeded_v3"

    static func seedIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: hasSeededKey) else { return }
        generateSampleTransactions(in: context)
        generateSampleGoals(in: context)
        try? context.save()
        UserDefaults.standard.set(true, forKey: hasSeededKey)
    }

    // MARK: - Sample Transactions
    static func generateSampleTransactions(in context: ModelContext) {
        let samples: [(String, Double, String, String, Int)] = [
            ("Morning Coffee", 250.00, "Food & Dining", "expense", -1),
            ("Monthly Salary", 65000.00, "Salary", "income", -2),
            ("Uber Ride", 350.00, "Transport", "expense", -1),
            ("Netflix", 499.00, "Entertainment", "expense", -3),
            ("Grocery Run", 1250.00, "Food & Dining", "expense", -1),
            ("Freelance Project", 12000.00, "Freelance", "income", -5),
            ("Electric Bill", 2100.00, "Bills & Utilities", "expense", -4),
            ("New Headphones", 3500.00, "Shopping", "expense", -2),
            ("Gym Membership", 1500.00, "Health", "expense", -6),
            ("Online Course", 999.00, "Education", "expense", -3),
            ("Investment Div.", 1500.00, "Investment", "income", -7),
            ("Birthday Gift", 2500.00, "Gifts", "expense", -1),
            ("Lunch Out", 450.00, "Food & Dining", "expense", 0),
            ("Book Purchase", 350.00, "Education", "expense", -2),
            ("Gas Fill-up", 2200.00, "Transport", "expense", -3),
            ("Starbucks", 320.00, "Food & Dining", "expense", -4),
        ]

        for (title, amount, category, type, daysAgo) in samples {
            let date = Calendar.current.date(byAdding: .day, value: daysAgo, to: Date()) ?? Date()
            context.insert(Transaction(title: title, amount: amount, date: date, categoryName: category, type: type))
        }
    }

    // MARK: - Sample Goals
    static func generateSampleGoals(in context: ModelContext) {
        let calendar = Calendar.current
        let today = Date()
        let endOfMonth = calendar.date(byAdding: .month, value: 1, to: today)!

        // 1. Savings Goal
        context.insert(Goal(
            title: "Emergency Fund",
            type: .savings,
            targetAmount: 250000,
            currentAmount: 85000,
            emoji: "🛡️",
            colorHex: "#6C5CE7"
        ))

        // 2. Budget Limit (Food & Dining limit of $400 for the month)
        context.insert(Goal(
            title: "Dining Budget",
            type: .budgetLimit,
            targetAmount: 8000,
            categoryName: "Food & Dining",
            startDate: calendar.startOfDay(for: calendar.date(byAdding: .month, value: -1, to: today)!),
            deadline: endOfMonth,
            emoji: "🍔",
            colorHex: "#FF6B6B"
        ))

        // 3. No-Spend Challenge (Shopping for 14 days)
        context.insert(Goal(
            title: "No Shopping Challenge",
            type: .noSpend,
            targetAmount: 14,
            categoryName: "Shopping",
            startDate: calendar.date(byAdding: .day, value: -5, to: today)!,
            deadline: calendar.date(byAdding: .day, value: 9, to: today)!,
            emoji: "🛍️",
            colorHex: "#00B894"
        ))
    }
}
