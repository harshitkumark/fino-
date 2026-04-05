//
//  GoalViewModel.swift
//  fino
//

import Foundation
import SwiftData
import SwiftUI
import Observation

@Observable
final class GoalViewModel {

    var showingAddSheet: Bool = false
    var showingContributeSheet: Bool = false
    var selectedGoal: Goal?

    // New goal form
    var newTitle: String = ""
    var newType: GoalType = .savings
    var newTargetAmount: String = "" // Acts as Target Amount OR Days for Challenge
    var newCategory: Category = Category.defaultCategories.first!
    var newStartDate: Date = Date()
    var newDeadline: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    var newEmoji: String = "🎯"
    var newColorHex: String = "#6C5CE7"
    var formValidationError: String? = nil

    // Contribute form (Savings only)
    var contributeAmount: String = ""

    let emojiOptions = ["🎯", "🛡️", "✈️", "💻", "🚗", "🏠", "💍", "📱", "🎓", "💰", "🎮", "👗", "🛍️", "🍔", "🛑"]
    let colorOptions = ["#6C5CE7", "#00B894", "#0984E3", "#E17055", "#FDCB6E", "#E84393", "#00CEC9", "#2D3436", "#FF6B6B"]

    func addGoal(context: ModelContext) -> Bool {
        formValidationError = nil
        
        guard !newTitle.isEmpty else {
            formValidationError = "Tracker title cannot be empty."
            HapticManager.shared.notification(type: .error)
            return false
        }
        
        guard let target = Double(newTargetAmount), target > 0 else {
            formValidationError = "Target value must be greater than 0."
            HapticManager.shared.notification(type: .error)
            return false
        }
        
        let goal = Goal(
            title: newTitle,
            type: newType,
            targetAmount: target,
            categoryName: (newType == .noSpend || newType == .budgetLimit) ? newCategory.name : nil,
            startDate: newStartDate,
            deadline: newDeadline,
            emoji: newEmoji,
            colorHex: newColorHex
        )
        
        context.insert(goal)
        try? context.save()
        HapticManager.shared.impact(style: .medium)
        resetForm()
        return true
    }

    func contribute(context: ModelContext) -> Bool {
        guard let goal = selectedGoal,
              goal.goalType == .savings,
              let amount = Double(contributeAmount),
              amount > 0 else { 
                  HapticManager.shared.notification(type: .error)
                  return false 
              }
              
        goal.currentAmount += amount
        try? context.save()
        
        if goal.currentAmount >= goal.targetAmount {
            HapticManager.shared.notification(type: .success)
        } else {
            HapticManager.shared.impact(style: .medium)
        }
        
        contributeAmount = ""
        return true
    }

    func deleteGoal(_ goal: Goal, context: ModelContext) {
        context.delete(goal)
        try? context.save()
    }

    func resetForm() {
        newTitle = ""
        newType = .savings
        newTargetAmount = ""
        newCategory = Category.defaultCategories.first!
        newStartDate = Date()
        newDeadline = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
        newEmoji = "🎯"
        newColorHex = "#6C5CE7"
        formValidationError = nil
    }
    
    // MARK: - Dynamic Evaluators
    
    func progress(for goal: Goal, transactions: [Transaction]) -> Double {
        switch goal.goalType {
        case .savings:
            guard goal.targetAmount > 0 else { return 0 }
            return min(goal.currentAmount / goal.targetAmount, 1.0)
            
        case .budgetLimit:
            guard goal.targetAmount > 0 else { return 0 }
            let spent = budgetSpent(for: goal, transactions: transactions)
            return min(spent / goal.targetAmount, 1.0)
            
        case .noSpend:
            guard goal.targetAmount > 0 else { return 0 }
            let streak = currentStreak(for: goal, transactions: transactions)
            return min(Double(streak) / goal.targetAmount, 1.0)
        }
    }
    
    func budgetSpent(for goal: Goal, transactions: [Transaction]) -> Double {
        guard goal.goalType == .budgetLimit, let catName = goal.categoryName else { return 0 }
        let relevant = transactions.filter {
            $0.isExpense &&
            $0.categoryName == catName &&
            $0.date >= goal.startDate &&
            $0.date <= goal.deadline
        }
        return relevant.reduce(0) { $0 + $1.amount }
    }
    
    func currentStreak(for goal: Goal, transactions: [Transaction]) -> Int {
        guard goal.goalType == .noSpend, let catName = goal.categoryName else { return 0 }
        
        let relevant = transactions
            .filter { $0.isExpense && $0.categoryName == catName && $0.date >= goal.startDate }
            .sorted { $0.date > $1.date }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let refDate: Date
        if let lastPurchase = relevant.first?.date {
            refDate = calendar.startOfDay(for: lastPurchase)
        } else {
            refDate = calendar.startOfDay(for: goal.startDate)
        }
        
        let components = calendar.dateComponents([.day], from: refDate, to: today)
        return max(components.day ?? 0, 0)
    }
    
    enum GoalStatus {
        case onTrack, atRisk, completed, failed
    }
    
    func status(for goal: Goal, transactions: [Transaction]) -> GoalStatus {
        let prog = progress(for: goal, transactions: transactions)
        
        if prog >= 1.0 {
            if goal.goalType == .budgetLimit {
                return .failed // Over budget
            }
            return .completed // Met savings / no-spend streak
        }
        
        // For partial progress, assess "At Risk" intuitively
        let calendar = Calendar.current
        let today = Date()
        
        switch goal.goalType {
        case .savings:
            return .onTrack
        case .noSpend:
            return .onTrack // Streak broken handled inside streak logic, it just drops to 0
        case .budgetLimit:
            // At risk if >80% spent, but deadline is far
            if prog > 0.8 { return .atRisk }
            return .onTrack
        }
    }
    
    func secondaryLabel(for goal: Goal, transactions: [Transaction]) -> String {
        switch goal.goalType {
        case .savings:
            let rem = max(goal.targetAmount - goal.currentAmount, 0)
            return "$\(String(format: "%.0f", rem)) remaining"
            
        case .budgetLimit:
            let spent = budgetSpent(for: goal, transactions: transactions)
            let rem = max(goal.targetAmount - spent, 0)
            return "$\(String(format: "%.0f", rem)) left over"
            
        case .noSpend:
            let str = currentStreak(for: goal, transactions: transactions)
            let rem = max(Int(goal.targetAmount) - str, 0)
            return "\(rem) days to go"
        }
    }
}
