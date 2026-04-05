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

    static let hasSeededKey = "fino_has_seeded_v2"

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
            ("Morning Coffee", 4.99, "Food & Dining", "expense", -1),
            ("Monthly Salary", 5200.00, "Salary", "income", -2),
            ("Uber Ride", 18.50, "Transport", "expense", -1),
            ("Netflix", 15.99, "Entertainment", "expense", -3),
            ("Grocery Run", 87.32, "Food & Dining", "expense", -1),
            ("Freelance Project", 850.00, "Freelance", "income", -5),
            ("Electric Bill", 120.00, "Bills & Utilities", "expense", -4),
            ("New Headphones", 79.99, "Shopping", "expense", -2),
            ("Gym Membership", 45.00, "Health", "expense", -6),
            ("Online Course", 29.99, "Education", "expense", -3),
            ("Investment Div.", 120.50, "Investment", "income", -7),
            ("Birthday Gift", 35.00, "Gifts", "expense", -1),
            ("Lunch Out", 22.50, "Food & Dining", "expense", 0),
            ("Book Purchase", 14.99, "Education", "expense", -2),
            ("Gas Fill-up", 55.00, "Transport", "expense", -3),
            ("Starbucks", 5.50, "Food & Dining", "expense", -4),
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
            targetAmount: 10000,
            currentAmount: 6500,
            emoji: "🛡️",
            colorHex: "#6C5CE7"
        ))

        // 2. Budget Limit (Food & Dining limit of $400 for the month)
        context.insert(Goal(
            title: "Dining Budget",
            type: .budgetLimit,
            targetAmount: 400,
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
