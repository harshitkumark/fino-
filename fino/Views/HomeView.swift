//
//  HomeView.swift
//  fino
//

import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]

    @State private var viewModel = HomeViewModel()
    @State private var appeared = false
    @State private var isLoading = true

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default:      return "Good Night"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {

                    // 1 ─ Greeting Header
                    greetingHeader
                        .padding(.horizontal, 20)

                    // 2 ─ Balance Card
                    balanceCard
                        .padding(.horizontal, 20)

                    // 3 ─ Category Donut Chart
                    categoryDonutCard
                        .padding(.horizontal, 20)

                    // 4 ─ Weekly Spending Bar Chart
                    weeklyBarCard
                        .padding(.horizontal, 20)

                    // 5 ─ Recent Transactions
                    recentTransactionsCard
                        .padding(.horizontal, 20)

                    // 6 ─ Savings Progress Card
                    savingsProgressCard
                        .padding(.horizontal, 20)

                    Spacer(minLength: 40)
                }
                .padding(.top, 16)
                .redacted(reason: isLoading ? .placeholder : [])
                .animation(.easeInOut(duration: 0.4), value: isLoading)
            }
            .background(Color(hex: "#F6F6FA"))
            .navigationBarHidden(true)
            .onAppear {
                viewModel.refresh(transactions: transactions, goals: goals)
                withAnimation(.easeOut(duration: 0.6).delay(0.05)) {
                    appeared = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    isLoading = false
                }
            }
            .onChange(of: transactions.count) { _, _ in
                viewModel.refresh(transactions: transactions, goals: goals)
            }
            .onChange(of: goals.count) { _, _ in
                viewModel.refresh(transactions: transactions, goals: goals)
            }
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: 1 ─ Greeting Header
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private var greetingHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(greeting), Alex 👋")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#1A1A2E"))

                Text("Here's your financial overview")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(hex: "#8E8E9A"))
            }
            .opacity(appeared ? 1 : 0)
            .offset(x: appeared ? 0 : -20)

            Spacer()

            // Avatar
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 46, height: 46)
                    .shadow(color: AppTheme.primary.opacity(0.3), radius: 8, x: 0, y: 4)

                Text("A")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .opacity(appeared ? 1 : 0)
            .scaleEffect(appeared ? 1 : 0.5)
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: 2 ─ Balance Card
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private var balanceCard: some View {
        VStack(spacing: 20) {
            // Total Balance
            VStack(spacing: 6) {
                Text("TOTAL BALANCE")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.6))

                AnimatedCounter(value: viewModel.totalBalance, specifier: "%.2f")
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.top, 4)

            // Divider line
            Rectangle()
                .fill(.white.opacity(0.12))
                .frame(height: 1)
                .padding(.horizontal, 10)

            // Income / Expenses row
            HStack(spacing: 0) {
                // Income
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.15))
                            .frame(width: 36, height: 36)
                        Image(systemName: "arrow.down.left")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(hex: "#34D399"))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Income")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                        Text("$\(viewModel.totalIncome, specifier: "%.2f")")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                }

                Spacer()

                // Divider
                Rectangle()
                    .fill(.white.opacity(0.15))
                    .frame(width: 1, height: 36)

                Spacer()

                // Expenses
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.15))
                            .frame(width: 36, height: 36)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(hex: "#F87171"))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Expenses")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                        Text("$\(viewModel.totalExpenses, specifier: "%.2f")")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding(.horizontal, 6)
        }
        .padding(24)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#4A3AFF"), Color(hex: "#6C5CE7"), Color(hex: "#8B6FFF")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: AppTheme.primary.opacity(0.35), radius: 16, x: 0, y: 8)
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 24)
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: 3 ─ Category Donut Chart
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private var categoryDonutCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeader(title: "Spending by Category", icon: "chart.pie.fill")

                if viewModel.categorySpending.isEmpty {
                    emptyChartPlaceholder(text: "No spending data yet")
                } else {
                    HStack(spacing: 20) {
                        // Donut Chart
                        Chart(viewModel.categorySpending) { slice in
                            SectorMark(
                                angle: .value("Amount", slice.amount),
                                innerRadius: .ratio(0.6),
                                angularInset: 2
                            )
                            .foregroundStyle(slice.category.color)
                            .cornerRadius(4)
                        }
                        .frame(width: 140, height: 140)
                        .chartBackground { _ in
                            VStack(spacing: 2) {
                                Text("Total")
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                                Text("$\(String(format: "%.0f", viewModel.totalExpenses))")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color(hex: "#1A1A2E"))
                            }
                        }

                        // Legend
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(viewModel.categorySpending.prefix(5))) { slice in
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(slice.category.color)
                                        .frame(width: 8, height: 8)

                                    Text(slice.category.name)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundStyle(Color(hex: "#4A4A5A"))
                                        .lineLimit(1)

                                    Spacer()

                                    Text("\(Int(slice.percentage))%")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color(hex: "#1A1A2E"))
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: 4 ─ Weekly Spending Bar Chart
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private var weeklyBarCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeader(title: "This Week", icon: "calendar")

                if viewModel.weeklySpending.isEmpty {
                    emptyChartPlaceholder(text: "No data this week")
                } else {
                    let maxAmount = viewModel.weeklySpending.map(\.amount).max() ?? 1

                    Chart(viewModel.weeklySpending) { day in
                        BarMark(
                            x: .value("Day", day.shortLabel),
                            y: .value("Amount", day.amount)
                        )
                        .foregroundStyle(
                            day.amount == maxAmount
                            ? AppTheme.primary
                            : Color(hex: "#D4D0FF")
                        )
                        .cornerRadius(6)
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                                .foregroundStyle(Color(hex: "#E5E5EA"))
                            AxisValueLabel {
                                if let val = value.as(Double.self) {
                                    Text("$\(Int(val))")
                                        .font(.system(size: 10, weight: .medium, design: .rounded))
                                        .foregroundStyle(Color(hex: "#8E8E9A"))
                                }
                            }
                        }
                    }
                    .chartXAxis {
                        AxisMarks { value in
                            AxisValueLabel()
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color(hex: "#8E8E9A"))
                        }
                    }
                    .frame(height: 160)
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.15), value: appeared)
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: 5 ─ Recent Transactions
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private var recentTransactionsCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    sectionHeader(title: "Recent Transactions", icon: "clock.fill")
                    Spacer()
                    Text("See All")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(AppTheme.primary)
                }

                if viewModel.recentTransactions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "tray")
                            .font(.system(size: 32))
                            .foregroundStyle(Color(hex: "#C7C7CC"))
                        Text("No transactions yet")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(Color(hex: "#8E8E9A"))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(viewModel.recentTransactions.enumerated()), id: \.element.id) { index, transaction in
                            homeTransactionRow(transaction: transaction)

                            if index < viewModel.recentTransactions.count - 1 {
                                Divider()
                                    .padding(.leading, 56)
                            }
                        }
                    }
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.2), value: appeared)
    }

    private func homeTransactionRow(transaction: Transaction) -> some View {
        HStack(spacing: 14) {
            // Category icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(transaction.category.color.opacity(0.12))
                    .frame(width: 42, height: 42)

                Image(systemName: transaction.category.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(transaction.category.color)
            }

            // Title & category
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(hex: "#1A1A2E"))

                Text(formattedDate(transaction.date))
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(hex: "#8E8E9A"))
            }

            Spacer()

            // Amount
            Text("\(transaction.isExpense ? "-" : "+")$\(transaction.amount, specifier: "%.2f")")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(transaction.isExpense ? AppTheme.expense : AppTheme.income)
        }
        .padding(.vertical, 10)
    }

    private func formattedDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: 6 ─ Savings Progress Card
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private var savingsProgressCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    sectionHeader(title: "Monthly Savings", icon: "leaf.fill")
                    Spacer()
                    Text("\(Int(viewModel.savingsProgress * 100))%")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.primary)
                }

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // Background track
                        Capsule()
                            .fill(Color(hex: "#EEEDF5"))
                            .frame(height: 14)

                        // Fill
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#4A3AFF"), Color(hex: "#8B6FFF")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(0, geo.size.width * viewModel.savingsProgress), height: 14)
                            .animation(.spring(response: 0.8, dampingFraction: 0.7), value: viewModel.savingsProgress)
                            .shadow(color: AppTheme.primary.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                }
                .frame(height: 14)

                // Info row
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Saved")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(Color(hex: "#8E8E9A"))
                        Text("$\(String(format: "%.2f", max(0, viewModel.totalIncome - viewModel.totalExpenses)))")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.income)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Total Income")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(Color(hex: "#8E8E9A"))
                        Text("$\(String(format: "%.2f", viewModel.totalIncome))")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(Color(hex: "#1A1A2E"))
                    }
                }

                // Motivational note
                HStack(spacing: 8) {
                    Image(systemName: savingsMotivationIcon)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(savingsMotivationColor)

                    Text(savingsMotivationText)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(savingsMotivationColor)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(savingsMotivationColor.opacity(0.08), in: Capsule())
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.25), value: appeared)
    }

    private var savingsMotivationText: String {
        let pct = viewModel.savingsProgress * 100
        if pct >= 50 { return "Amazing! You're saving over half your income!" }
        if pct >= 30 { return "Great job! Keep up the savings momentum." }
        if pct >= 10 { return "Good start. Try to save a bit more this month." }
        return "Consider reviewing your expenses to save more."
    }

    private var savingsMotivationIcon: String {
        let pct = viewModel.savingsProgress * 100
        if pct >= 50 { return "star.fill" }
        if pct >= 30 { return "hand.thumbsup.fill" }
        if pct >= 10 { return "chart.line.uptrend.xyaxis" }
        return "lightbulb.fill"
    }

    private var savingsMotivationColor: Color {
        let pct = viewModel.savingsProgress * 100
        if pct >= 50 { return Color(hex: "#10B981") }
        if pct >= 30 { return Color(hex: "#3B82F6") }
        if pct >= 10 { return Color(hex: "#F59E0B") }
        return Color(hex: "#EF4444")
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: – Helpers
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private func cardContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading) {
            content()
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 4)
        }
    }

    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(AppTheme.primary)

            Text(title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: "#1A1A2E"))
        }
    }

    private func emptyChartPlaceholder(text: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 32))
                .foregroundStyle(Color(hex: "#C7C7CC"))
            Text(text)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Color(hex: "#8E8E9A"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [Transaction.self, Goal.self], inMemory: true)
}
