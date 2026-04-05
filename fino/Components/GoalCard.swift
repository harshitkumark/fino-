//
//  GoalCard.swift
//  fino
//

import SwiftUI

struct GoalCard: View {
    let goal: Goal
    let transactions: [Transaction]
    var onContribute: (() -> Void)? = nil
    
    // We instantiate a helper viewmodel here just for the evaluator functions
    // Alternatively, this can be passed from the parent view.
    private let evaluator = GoalViewModel()

    var body: some View {
        let prog = evaluator.progress(for: goal, transactions: transactions)
        let status = evaluator.status(for: goal, transactions: transactions)
        let secLabel = evaluator.secondaryLabel(for: goal, transactions: transactions)
        
        VStack(alignment: .leading, spacing: 14) {
            // Header
            HStack(alignment: .top) {
                Text(goal.emoji)
                    .font(.system(size: 32))

                VStack(alignment: .leading, spacing: 2) {
                    Text(goal.title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))

                    Text(goal.goalType.displayName)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(Color(hex: goal.colorHex))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(hex: goal.colorHex).opacity(0.12), in: Capsule())
                }

                Spacer()

                if goal.goalType == .savings, prog < 1.0, let onContribute {
                    Button(action: onContribute) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(Color(hex: goal.colorHex))
                    }
                }
            }

            // Progress Visualization
            VStack(spacing: 8) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(hex: goal.colorHex).opacity(0.15))
                            .frame(height: 10)

                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: goal.colorHex), Color(hex: goal.colorHex).opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * prog, height: 10)
                            .animation(.spring(response: 0.6), value: prog)
                    }
                }
                .frame(height: 10)

                HStack {
                    Text(leftLabel(prog: prog))
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: goal.colorHex))

                    Spacer()

                    Text(rightLabel(prog: prog))
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }

            // Status Badge & Secondary Label
            HStack {
                statusBadge(status, color: goal.colorHex)
                
                Spacer()
                
                Text(secLabel)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(hex: goal.colorHex).opacity(0.2), lineWidth: 1)
                }
        }
        .shadow(color: Color(hex: goal.colorHex).opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    private func leftLabel(prog: Double) -> String {
        switch goal.goalType {
        case .savings:
            return "$\(String(format: "%.0f", goal.currentAmount))"
        case .budgetLimit:
            let spent = evaluator.budgetSpent(for: goal, transactions: transactions)
            return "$\(String(format: "%.0f", spent))"
        case .noSpend:
            let streak = evaluator.currentStreak(for: goal, transactions: transactions)
            return "\(streak) days"
        }
    }
    
    private func rightLabel(prog: Double) -> String {
        switch goal.goalType {
        case .savings:
            return "$\(String(format: "%.0f", goal.targetAmount))"
        case .budgetLimit:
            return "$\(String(format: "%.0f", goal.targetAmount))"
        case .noSpend:
            return "\(Int(goal.targetAmount)) days"
        }
    }
    
    @ViewBuilder
    private func statusBadge(_ status: GoalViewModel.GoalStatus, color: String) -> some View {
        switch status {
        case .completed:
            Label("Completed", systemImage: "checkmark.circle.fill")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.income)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(AppTheme.income.opacity(0.12), in: Capsule())
                
        case .failed:
            Label("Over Budget", systemImage: "xmark.circle.fill")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.expense)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(AppTheme.expense.opacity(0.12), in: Capsule())
                
        case .atRisk:
            Label("At Risk", systemImage: "exclamationmark.triangle.fill")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.orange)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.orange.opacity(0.12), in: Capsule())
                
        case .onTrack:
            Label("\(Int(evaluator.progress(for: goal, transactions: transactions) * 100))% On Track", systemImage: "chart.line.uptrend.xyaxis")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(hex: color))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(hex: color).opacity(0.12), in: Capsule())
        }
    }
}
