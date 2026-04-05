//
//  HomeViewModel.swift
//  fino
//

import Foundation
import SwiftData
import SwiftUI
import Observation

@Observable
final class HomeViewModel {

    var totalBalance: Double = 0
    var totalIncome: Double = 0
    var totalExpenses: Double = 0
    var recentTransactions: [Transaction] = []
    var topGoal: Goal?
    var categorySpending: [CategorySlice] = []
    var weeklySpending: [DaySpending] = []
    var savingsProgress: Double = 0

    // MARK: - Nested Types

    struct CategorySlice: Identifiable {
        let id = UUID()
        let category: Category
        let amount: Double
        let percentage: Double
    }

    struct DaySpending: Identifiable {
        let id = UUID()
        let dayLabel: String
        let shortLabel: String
        let amount: Double
        let date: Date
    }

    // MARK: - Refresh

    func refresh(transactions: [Transaction], goals: [Goal]) {
        totalIncome = transactions.filter(\.isIncome).reduce(0) { $0 + $1.amount }
        totalExpenses = transactions.filter(\.isExpense).reduce(0) { $0 + $1.amount }
        totalBalance = totalIncome - totalExpenses

        recentTransactions = Array(
            transactions.sorted { $0.date > $1.date }.prefix(4)
        )

        let evaluator = GoalViewModel()
        topGoal = goals
            .filter { evaluator.progress(for: $0, transactions: transactions) < 1.0 }
            .sorted { evaluator.progress(for: $0, transactions: transactions) > evaluator.progress(for: $1, transactions: transactions) }
            .first

        computeCategorySpending(transactions: transactions)
        computeWeeklySpending(transactions: transactions)
        computeSavingsProgress()
    }

    var balanceChangePercent: Double {
        guard totalIncome > 0 else { return 0 }
        return ((totalIncome - totalExpenses) / totalIncome) * 100
    }

    // MARK: - Category Donut Data

    private func computeCategorySpending(transactions: [Transaction]) {
        let expenses = transactions.filter(\.isExpense)
        let total = expenses.reduce(0.0) { $0 + $1.amount }
        guard total > 0 else {
            categorySpending = []
            return
        }

        var grouped: [String: Double] = [:]
        for t in expenses {
            grouped[t.categoryName, default: 0] += t.amount
        }

        categorySpending = grouped.map { name, amount in
            CategorySlice(
                category: Category.category(for: name),
                amount: amount,
                percentage: (amount / total) * 100
            )
        }
        .sorted { $0.amount > $1.amount }
    }

    // MARK: - Weekly Bar Chart Data

    private func computeWeeklySpending(transactions: [Transaction]) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEEE"

        let shortFormatter = DateFormatter()
        shortFormatter.dateFormat = "EEE"

        var days: [DaySpending] = []
        for offset in stride(from: -6, through: 0, by: 1) {
            let day = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            let nextDay = calendar.date(byAdding: .day, value: 1, to: day) ?? day

            let dayTotal = transactions
                .filter { $0.isExpense && $0.date >= day && $0.date < nextDay }
                .reduce(0.0) { $0 + $1.amount }

            days.append(DaySpending(
                dayLabel: dayFormatter.string(from: day),
                shortLabel: shortFormatter.string(from: day),
                amount: dayTotal,
                date: day
            ))
        }
        weeklySpending = days
    }

    // MARK: - Savings Progress

    private func computeSavingsProgress() {
        guard totalIncome > 0 else {
            savingsProgress = 0
            return
        }
        // Savings as percentage of income
        savingsProgress = max(0, min(1, (totalIncome - totalExpenses) / totalIncome))
    }
}
