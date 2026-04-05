//
//  GoalsView.swift
//  fino
//

import SwiftUI
import SwiftData

struct GoalsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Goal.createdAt, order: .reverse) private var goals: [Goal]
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @State private var viewModel = GoalViewModel()
    @FocusState private var isTargetAmountFocused: Bool
    @FocusState private var isContributeAmountFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    
                    // Summary bar
                    summaryCard
                        .padding(.horizontal)

                    if goals.isEmpty {
                        EmptyStateView(
                            icon: "flag.checkered.2.crossed",
                            title: "Set Your First Tracker",
                            subtitle: "Start saving or take on a no-spend challenge!",
                            actionTitle: "Create Tracker"
                        ) {
                            viewModel.showingAddSheet = true
                        }
                    } else {
                        // Dynamic structured lists
                        let savings = goals.filter { $0.goalType == .savings }
                        if !savings.isEmpty {
                            goalSection(title: "Savings Goals", items: savings)
                        }
                        
                        let budgets = goals.filter { $0.goalType == .budgetLimit }
                        if !budgets.isEmpty {
                            goalSection(title: "Budget Limits", items: budgets)
                        }
                        
                        let noSpends = goals.filter { $0.goalType == .noSpend }
                        if !noSpends.isEmpty {
                            goalSection(title: "No-Spend Challenges", items: noSpends)
                        }
                    }

                    Spacer(minLength: 40)
                }
                .padding(.top, 16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Goals & Challenges")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.resetForm()
                        viewModel.showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(AppTheme.primary)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingAddSheet) {
                addGoalSheet
            }
            .sheet(isPresented: $viewModel.showingContributeSheet) {
                contributeSheet
            }
        }
    }
    
    // MARK: - Goal Section
    
    private func goalSection(title: String, items: [Goal]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: "#1A1A2E"))
                .padding(.horizontal, 20)
            
            LazyVStack(spacing: 16) {
                ForEach(items) { goal in
                    GoalCard(goal: goal, transactions: transactions) {
                        if goal.goalType == .savings {
                            viewModel.selectedGoal = goal
                            viewModel.contributeAmount = ""
                            viewModel.showingContributeSheet = true
                        }
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            withAnimation {
                                viewModel.deleteGoal(goal, context: context)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    // MARK: – Summary Card
    private var summaryCard: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("\(goals.count)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.primary)
                Text("Active Trackers")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)

            Divider().frame(height: 40)

            VStack(spacing: 4) {
                let savingsGoals = goals.filter { $0.goalType == .savings }
                let totalSaved = savingsGoals.reduce(0) { $0 + $1.currentAmount }
                Text("$\(String(format: "%.0f", totalSaved))")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.income)
                Text("Total Saved")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)

            Divider().frame(height: 40)

            VStack(spacing: 4) {
                let completed = goals.filter { viewModel.progress(for: $0, transactions: transactions) >= 1.0 }.count
                Text("\(completed)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.orange)
                Text("Completed")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                }
        }
    }

    // Empty state replaced by EmptyStateView reusable component

    // MARK: – Add Goal Sheet
    private var addGoalSheet: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Goal Type", selection: $viewModel.newType) {
                        ForEach(GoalType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
                
                Section("Details") {
                    TextField("Title", text: $viewModel.newTitle)
                        .font(.system(.body, design: .rounded))

                    if viewModel.newType == .savings || viewModel.newType == .budgetLimit {
                        HStack {
                            Text("$")
                                .foregroundStyle(.secondary)
                            TextField(viewModel.newType == .savings ? "Target amount" : "Budget limit", text: $viewModel.newTargetAmount)
                                .keyboardType(.decimalPad)
                                .focused($isTargetAmountFocused)
                                .font(.system(.body, design: .rounded))
                                .frame(minHeight: 44)
                        }
                    } else {
                        // No spend challenge
                        HStack {
                            Text("🗓")
                                .foregroundStyle(.secondary)
                            TextField("Days to challenge", text: $viewModel.newTargetAmount)
                                .keyboardType(.numberPad)
                                .focused($isTargetAmountFocused)
                                .font(.system(.body, design: .rounded))
                                .frame(minHeight: 44)
                        }
                    }
                    
                    if let error = viewModel.formValidationError {
                        Text(error)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(AppTheme.expense)
                    }
                    
                    if viewModel.newType != .savings {
                        Picker("Category to Track", selection: $viewModel.newCategory) {
                            ForEach(Category.expenseCategories) { cat in
                                Text("\(cat.icon) \(cat.name)").tag(cat)
                            }
                        }
                    }
                    
                    if viewModel.newType != .savings {
                        DatePicker("Start Date", selection: $viewModel.newStartDate, displayedComponents: .date)
                    }

                    DatePicker("End Date", selection: $viewModel.newDeadline, displayedComponents: .date)
                }

                Section("Emoji") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(viewModel.emojiOptions, id: \.self) { emoji in
                            Text(emoji)
                                .font(.system(size: 28))
                                .frame(width: 48, height: 48)
                                .background {
                                    Circle()
                                        .fill(viewModel.newEmoji == emoji ? AppTheme.primary.opacity(0.2) : Color.clear)
                                        .overlay {
                                            if viewModel.newEmoji == emoji {
                                                Circle().stroke(AppTheme.primary, lineWidth: 2)
                                            }
                                        }
                                }
                                .onTapGesture {
                                    viewModel.newEmoji = emoji
                                }
                        }
                    }
                    .padding(.vertical, 8)
                }

                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 10) {
                        ForEach(viewModel.colorOptions, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 34, height: 34)
                                .overlay {
                                    if viewModel.newColorHex == hex {
                                        Circle()
                                            .stroke(.white, lineWidth: 3)
                                            .frame(width: 28, height: 28)
                                    }
                                }
                                .onTapGesture {
                                    viewModel.newColorHex = hex
                                }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("New Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isTargetAmountFocused = false }
                        .font(.system(size: 15, weight: .bold))
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.showingAddSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        if viewModel.addGoal(context: context) {
                            viewModel.showingAddSheet = false
                        }
                    }
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.primary)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: – Contribute Sheet (Savings Only)
    private var contributeSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                if let goal = viewModel.selectedGoal, goal.goalType == .savings {
                    Text(goal.emoji)
                        .font(.system(size: 56))
                        .padding(.top, 20)

                    Text(goal.title)
                        .font(.system(size: 22, weight: .bold, design: .rounded))

                    let prog = viewModel.progress(for: goal, transactions: transactions)
                    let rem = max(goal.targetAmount - goal.currentAmount, 0)
                    Text("$\(String(format: "%.2f", rem)) remaining")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)

                    HStack {
                        Text("$")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(.secondary)
                        TextField("0", text: $viewModel.contributeAmount)
                            .keyboardType(.decimalPad)
                            .focused($isContributeAmountFocused)
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .frame(minHeight: 60)
                    }
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                }

                Spacer()
            }
            .navigationTitle("Add Funds")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isContributeAmountFocused = false }
                        .font(.system(size: 15, weight: .bold))
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.showingContributeSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.contribute(context: context) {
                            viewModel.showingContributeSheet = false
                        }
                    }
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.primary)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
