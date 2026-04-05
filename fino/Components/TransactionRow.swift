//
//  TransactionRow.swift
//  fino
//

import SwiftUI

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 14) {
            // Category icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(transaction.category.color.opacity(0.12))
                    .frame(width: 46, height: 46)

                Image(systemName: transaction.category.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(transaction.category.color)
            }

            // Title & category
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(hex: "#1A1A2E"))

                Text(transaction.categoryName)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(hex: "#8E8E9A"))
            }

            Spacer()

            // Amount
            Text("\(transaction.isExpense ? "-" : "+")$\(transaction.amount, specifier: "%.2f")")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(transaction.isExpense ? AppTheme.expense : AppTheme.income)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle()) // makes entire row tappable
    }
}
