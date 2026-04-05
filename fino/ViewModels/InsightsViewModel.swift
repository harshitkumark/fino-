//
//  InsightsViewModel.swift
//  fino
//

import Foundation
import Observation

@Observable
final class InsightsViewModel {

    // MARK: - Data Types
    
    struct TopCategory {
        let category: Category
        let amount: Double
    }
    
    struct WeeklyComparison: Identifiable {
        let id = UUID()
        let dayOfWeek: String
        let weekIdentifier: String // "This Week" or "Last Week"
        let amount: Double
    }
    
    struct WeeklyDiff {
        let text: String
        let isMore: Bool
    }
    
    struct MonthlyTrend: Identifiable {
        let id = UUID()
        let monthName: String
        let date: Date
        let amount: Double
    }
    
    struct CategorySpending: Identifiable {
        let id = UUID()
        let category: Category
        let amount: Double
        let percentage: Double
    }
    
    struct CategoryFrequency: Identifiable {
        let id = UUID()
        let category: Category
        let count: Int
    }

    // MARK: - Top Spending Category
    func topSpendingCategoryThisMonth(transactions: [Transaction]) -> TopCategory? {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        
        let expenses = transactions.filter { $0.isExpense && $0.date >= startOfMonth }
        var grouped: [String: Double] = [:]
        for t in expenses { grouped[t.categoryName, default: 0] += t.amount }
        
        guard let highest = grouped.max(by: { $0.value < $1.value }) else { return nil }
        return TopCategory(category: Category.category(for: highest.key), amount: highest.value)
    }

    // MARK: - Week vs Last Week
    func weekVsLastWeek(transactions: [Transaction]) -> [WeeklyComparison] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let thisWeekStart = calendar.date(byAdding: .day, value: -6, to: today)!
        let lastWeekStart = calendar.date(byAdding: .day, value: -13, to: today)!
        let lastWeekEnd = calendar.date(byAdding: .day, value: -6, to: today)! // exclusive endpoint
        
        let expenses = transactions.filter(\.isExpense)
        
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        
        var data: [WeeklyComparison] = []
        
        for i in 0..<7 {
            let currentDay = calendar.date(byAdding: .day, value: i, to: thisWeekStart)!
            let currentDayEnd = calendar.date(byAdding: .day, value: 1, to: currentDay)!
            let twAmount = expenses.filter { $0.date >= currentDay && $0.date < currentDayEnd }.reduce(0) { $0 + $1.amount }
            
            let prevDay = calendar.date(byAdding: .day, value: i, to: lastWeekStart)!
            let prevDayEnd = calendar.date(byAdding: .day, value: 1, to: prevDay)!
            let lwAmount = expenses.filter { $0.date >= prevDay && $0.date < prevDayEnd }.reduce(0) { $0 + $1.amount }
            
            let dayName = formatter.string(from: currentDay) // Mon, Tue
            
            data.append(WeeklyComparison(dayOfWeek: dayName, weekIdentifier: "This Week", amount: twAmount))
            data.append(WeeklyComparison(dayOfWeek: dayName, weekIdentifier: "Last Week", amount: lwAmount))
        }
        
        return data
    }
    
    func weeklyDiff(transactions: [Transaction]) -> WeeklyDiff? {
        let data = weekVsLastWeek(transactions: transactions)
        let thisWeekSum = data.filter { $0.weekIdentifier == "This Week" }.reduce(0) { $0 + $1.amount }
        let lastWeekSum = data.filter { $0.weekIdentifier == "Last Week" }.reduce(0) { $0 + $1.amount }
        
        if lastWeekSum == 0 && thisWeekSum == 0 { return nil }
        
        let diff = thisWeekSum - lastWeekSum
        let isMore = diff > 0
        let formatDiff = String(format: "%.0f", abs(diff))
        
        let text = isMore ? "↑ $\(formatDiff) more than last week" : "↓ $\(formatDiff) less than last week"
        return WeeklyDiff(text: text, isMore: isMore)
    }

    // MARK: - 6 Months Trend
    func sixMonthTrend(transactions: [Transaction]) -> [MonthlyTrend] {
        let calendar = Calendar.current
        let currentMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        
        var data: [MonthlyTrend] = []
        let expenses = transactions.filter(\.isExpense)
        
        for i in (0..<6).reversed() {
            let monthStart = calendar.date(byAdding: .month, value: -i, to: currentMonthStart)!
            let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart)!
            
            let sum = expenses.filter { $0.date >= monthStart && $0.date < monthEnd }.reduce(0) { $0 + $1.amount }
            data.append(MonthlyTrend(monthName: formatter.string(from: monthStart), date: monthStart, amount: sum))
        }
        return data
    }

    // MARK: - Category Breakdown
    func categoryBreakdown(transactions: [Transaction]) -> [CategorySpending] {
        let expenses = transactions.filter(\.isExpense)
        let totalExpenses = expenses.reduce(0.0) { $0 + $1.amount }
        guard totalExpenses > 0 else { return [] }

        var grouped: [String: Double] = [:]
        for t in expenses { grouped[t.categoryName, default: 0] += t.amount }

        return grouped.map { name, amount in
            CategorySpending(
                category: Category.category(for: name),
                amount: amount,
                percentage: (amount / totalExpenses) * 100
            )
        }
        .sorted { $0.amount > $1.amount }
    }

    // MARK: - Transaction Frequency (Categories)
    func categoryFrequency(transactions: [Transaction]) -> [CategoryFrequency] {
        let expenses = transactions.filter(\.isExpense)
        var grouped: [String: Int] = [:]
        
        for t in expenses {
            grouped[t.categoryName, default: 0] += 1
        }
        
        return grouped.map { name, count in
            CategoryFrequency(category: Category.category(for: name), count: count)
        }.sorted { $0.count > $1.count }
    }
}
