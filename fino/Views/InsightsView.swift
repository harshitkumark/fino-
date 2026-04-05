//
//  InsightsView.swift
//  fino
//

import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @State private var viewModel = InsightsViewModel()
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                if transactions.isEmpty {
                    EmptyStateView(
                        icon: "chart.pie.fill",
                        title: "No Insights Yet",
                        subtitle: "We need a few transactions to generate your visual spending reports."
                    )
                    .padding(.top, 40)
                } else {
                    VStack(spacing: 24) {
                        
                        // 1. Top Category
                        topCategoryCard
                            .padding(.horizontal)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.0), value: appeared)

                        // 2. Weekly Comparison
                        weeklyComparisonCard
                            .padding(.horizontal)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)
                        
                        // 3. Monthly Trend
                        monthlyTrendCard
                            .padding(.horizontal)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.2), value: appeared)

                        // 4. Category Breakdown
                        categoryBreakdownCard
                            .padding(.horizontal)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.3), value: appeared)

                        // 5. Frequency Donut
                        frequencyDonutCard
                            .padding(.horizontal)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.easeOut(duration: 0.5).delay(0.4), value: appeared)

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 16)
                }
            }
            .background(Color(hex: "#F6F6FA"))
            .navigationTitle("Insights")
            .onAppear {
                appeared = true
            }
        }
    }

    // MARK: - 1. Top Category Card
    @ViewBuilder
    private var topCategoryCard: some View {
        cardContainer {
            if let top = viewModel.topSpendingCategoryThisMonth(transactions: transactions) {
                VStack(alignment: .center, spacing: 12) {
                    Image(systemName: top.category.icon)
                        .font(.system(size: 48, weight: .semibold))
                        .foregroundStyle(AppTheme.primary)
                        .frame(width: 80, height: 80)
                        .background(AppTheme.primary.opacity(0.12), in: Circle())
                        .padding(.bottom, 8)
                        
                    Text("\(top.category.name) — $\(String(format: "%.0f", top.amount))")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "#1A1A2E"))
                        .multilineTextAlignment(.center)
                        
                    Text("Your biggest expense this month")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(AppTheme.primary.opacity(0.1), in: Capsule())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            } else {
                emptyChart
            }
        }
    }

    // MARK: - 2. Weekly Comparison (Grouped Bar)
    private var weeklyComparisonCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeader(title: "Weekly Comparison", subtitle: "")
                
                if let diff = viewModel.weeklyDiff(transactions: transactions) {
                    Text(diff.text)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(diff.isMore ? AppTheme.expense : AppTheme.income)
                        .padding(.bottom, 4)
                }
                
                let data = viewModel.weekVsLastWeek(transactions: transactions)
                if data.isEmpty {
                    emptyChart
                } else {
                    Chart(data) { item in
                        BarMark(
                            x: .value("Day", item.dayOfWeek),
                            y: .value("Amount", appeared ? item.amount : 0)
                        )
                        .foregroundStyle(by: .value("Week", item.weekIdentifier))
                        .position(by: .value("Week", item.weekIdentifier))
                        .cornerRadius(4)
                    }
                    .chartForegroundStyleScale([
                        "This Week": AppTheme.primary,
                        "Last Week": Color(hex: "#C5C0F5")
                    ])
                    .chartLegend(position: .bottom)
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
                    .frame(height: 220)
                }
            }
        }
    }

    // MARK: - 3. Monthly Trend (Line Chart)
    private var monthlyTrendCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeader(title: "Monthly Spending Trend", subtitle: "Past 6 months overview")
                
                let data = viewModel.sixMonthTrend(transactions: transactions)
                if data.filter({ $0.amount > 0 }).isEmpty {
                    emptyChart
                } else {
                    Chart(data) { item in
                        LineMark(
                            x: .value("Month", item.monthName),
                            y: .value("Amount", appeared ? item.amount : 0)
                        )
                        .foregroundStyle(AppTheme.primary)
                        .symbol(Circle().strokeBorder(lineWidth: 2))
                        .interpolationMethod(.catmullRom)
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
                    .frame(height: 180)
                }
            }
        }
    }

    // MARK: - 4. Category Breakdown (Horizontal Bar)
    private var categoryBreakdownCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeader(title: "Spending by Category", subtitle: "All-time proportional breakdown")
                
                let data = Array(viewModel.categoryBreakdown(transactions: transactions).prefix(5))
                if data.isEmpty {
                    emptyChart
                } else {
                    Chart(data) { item in
                        BarMark(
                            x: .value("Amount", appeared ? item.amount : 0),
                            y: .value("Category", item.category.name)
                        )
                        .foregroundStyle(AppTheme.primary)
                        .cornerRadius(4)
                        .annotation(position: .trailing) {
                            Text("\(Int(item.percentage))%")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(Color(hex: "#8E8E9A"))
                        }
                    }
                    .chartXAxis(.hidden)
                    .chartYAxis {
                        AxisMarks { value in
                            if let name = value.as(String.self), let item = data.first(where: { $0.category.name == name }) {
                                AxisValueLabel {
                                    HStack(spacing: 4) {
                                        Image(systemName: item.category.icon)
                                        Text(name)
                                    }
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundStyle(Color(hex: "#1A1A2E"))
                                }
                            }
                        }
                    }
                    .frame(height: CGFloat(max(data.count * 45, 120)))
                }
            }
        }
    }

    // MARK: - 5. Most Frequent Transaction Type (Donut)
    private var frequencyDonutCard: some View {
        cardContainer {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeader(title: "Most Frequent Categories", subtitle: "Transaction count distribution")
                
                let data = Array(viewModel.categoryFrequency(transactions: transactions).prefix(5))
                if data.isEmpty {
                    emptyChart
                } else {
                    ZStack {
                        Chart(data) { item in
                            SectorMark(
                                angle: .value("Count", item.count),
                                innerRadius: .ratio(0.65),
                                angularInset: 1.5
                            )
                            .foregroundStyle(by: .value("Category", item.category.name))
                            .cornerRadius(4)
                        }
                        .chartLegend(.hidden)
                        .frame(height: 200)
                        
                        if let top = data.first {
                            VStack(spacing: 4) {
                                Text("Most used:")
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                                Image(systemName: top.category.icon)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(AppTheme.primary)
                                Text(top.category.name)
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color(hex: "#1A1A2E"))
                            }
                        }
                    }
                    
                    // Custom Legend Below
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                        ForEach(data) { item in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(item.category.color) // Using original category color here for legend contrast if desired, or map to Chart scales
                                    .frame(width: 8, height: 8)
                                Text("\(item.category.name) (\(item.count))")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundStyle(Color(hex: "#4A4A5A"))
                                Spacer()
                            }
                        }
                    }
                    .padding(.top, 8)
                }
            }
        }
    }

    // MARK: - Helpers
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

    private func sectionHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: "#1A1A2E"))
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(hex: "#8E8E9A"))
            }
        }
    }
    
    private var emptyChart: some View {
        VStack(spacing: 10) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 32))
                .foregroundStyle(Color(hex: "#C7C7CC"))
            Text("Not enough data yet")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Color(hex: "#8E8E9A"))
        }
        .frame(maxWidth: .infinity, minHeight: 120)
    }
}

#Preview {
    InsightsView()
        .modelContainer(for: [Transaction.self, Goal.self], inMemory: true)
}
