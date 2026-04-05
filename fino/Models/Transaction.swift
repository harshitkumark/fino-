//
//  Transaction.swift
//  fino
//

import Foundation
import SwiftData

@Model
final class Transaction {
    var id: UUID
    var title: String
    var amount: Double
    var date: Date
    var categoryName: String
    var type: String // "income" or "expense"
    var note: String

    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        date: Date = Date(),
        categoryName: String = "General",
        type: String = "expense",
        note: String = ""
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.date = date
        self.categoryName = categoryName
        self.type = type
        self.note = note
    }

    var isExpense: Bool { type == "expense" }
    var isIncome: Bool { type == "income" }

    var category: Category {
        Category.category(for: categoryName)
    }
}
