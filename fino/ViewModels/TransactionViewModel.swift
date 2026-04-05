//
//  TransactionViewModel.swift
//  fino
//

import Foundation
import SwiftData
import SwiftUI
import Observation

@Observable
final class TransactionViewModel {

    var searchText: String = ""
    var selectedFilter: TransactionFilter = .all
    var selectedCategoryFilter: Category? = nil
    
    var showingAddSheet: Bool = false
    var editingTransaction: Transaction? = nil

    // Form fields
    var formTitle: String = ""
    var formAmount: String = ""
    var formCategory: Category = Category.defaultCategories.first!
    var formType: String = "expense"
    var formDate: Date = Date()
    var formNote: String = ""
    var formValidationError: String? = nil

    enum TransactionFilter: String, CaseIterable {
        case all = "All"
        case income = "Income"
        case expense = "Expense"
    }

    func filteredTransactions(_ transactions: [Transaction]) -> [Transaction] {
        var filtered = transactions

        switch selectedFilter {
        case .income:
            filtered = filtered.filter(\.isIncome)
        case .expense:
            filtered = filtered.filter(\.isExpense)
        case .all:
            break
        }
        
        if let category = selectedCategoryFilter {
            filtered = filtered.filter { $0.categoryName == category.name }
        }

        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.categoryName.localizedCaseInsensitiveContains(searchText)
            }
        }

        return filtered.sorted { $0.date > $1.date }
    }
    
    func groupedTransactions(_ transactions: [Transaction]) -> [(date: Date, transactions: [Transaction])] {
        let filtered = filteredTransactions(transactions)
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filtered) { transaction in
            calendar.startOfDay(for: transaction.date)
        }
        return grouped.map { (date: $0.key, transactions: $0.value.sorted(by: { $0.date > $1.date })) }
                      .sorted(by: { $0.date > $1.date })
    }

    func saveTransaction(context: ModelContext) -> Bool {
        formValidationError = nil
        
        guard !formTitle.isEmpty else {
            formValidationError = "Please enter a transaction title."
            HapticManager.shared.notification(type: .error)
            return false
        }
        
        guard let amount = Double(formAmount), amount > 0 else {
            formValidationError = "Please enter a valid amount greater than 0."
            HapticManager.shared.notification(type: .error)
            return false
        }
        
        if let editingTransaction = editingTransaction {
            editingTransaction.title = formTitle
            editingTransaction.amount = amount
            editingTransaction.date = formDate
            editingTransaction.categoryName = formCategory.name
            editingTransaction.type = formType
            editingTransaction.note = formNote
        } else {
            let transaction = Transaction(
                title: formTitle,
                amount: amount,
                date: formDate,
                categoryName: formCategory.name,
                type: formType,
                note: formNote
            )
            context.insert(transaction)
        }
        
        try? context.save()
        HapticManager.shared.impact(style: .medium)
        resetForm()
        return true
    }

    func deleteTransactions(_ transactions: [Transaction], at offsets: IndexSet, context: ModelContext) {
        // We need to be careful with offsets if grouped, but if we delete from the group we know the items
        // Wait, standard onDelete only works well on flat arrays.
        // We'll manage deletion in the view using the specific transaction
    }
    
    func deleteTransaction(_ transaction: Transaction, context: ModelContext) {
        context.delete(transaction)
        try? context.save()
    }
    
    func prepareEdit(for transaction: Transaction) {
        editingTransaction = transaction
        formTitle = transaction.title
        formAmount = String(format: "%.2f", transaction.amount)
        formCategory = transaction.category
        formType = transaction.type
        formDate = transaction.date
        formNote = transaction.note
        showingAddSheet = true
    }

    func resetForm() {
        editingTransaction = nil
        formTitle = ""
        formAmount = ""
        formCategory = Category.defaultCategories.first!
        formType = "expense"
        formDate = Date()
        formNote = ""
        formValidationError = nil
    }
}
