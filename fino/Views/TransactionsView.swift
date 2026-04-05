//
//  TransactionsView.swift
//  fino
//

import SwiftUI
import SwiftData

struct TransactionsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @State private var viewModel = TransactionViewModel()
    @FocusState private var isAmountFocused: Bool
    
    // For date formatting
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    // Top Filters
                    filterSection
                        .padding(.vertical, 12)
                        .background(Color(.systemGroupedBackground))
                    
                    // Main List
                    let grouped = viewModel.groupedTransactions(transactions)
                    if grouped.isEmpty {
                        EmptyStateView(
                            icon: "doc.text.magnifyingglass",
                            title: "No transactions found",
                            subtitle: "Tap the + button below to add your first transaction."
                        )
                    } else {
                        List {
                            ForEach(grouped, id: \.date) { group in
                                Section {
                                    ForEach(group.transactions) { transaction in
                                        TransactionRow(transaction: transaction)
                                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                            .listRowSeparator(.hidden)
                                            .onTapGesture {
                                                viewModel.prepareEdit(for: transaction)
                                            }
                                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                                Button(role: .destructive) {
                                                    withAnimation {
                                                        viewModel.deleteTransaction(transaction, context: context)
                                                    }
                                                } label: {
                                                    Label("Delete", systemImage: "trash")
                                                }
                                            }
                                    }
                                } header: {
                                    Text(dateFormatter.string(from: group.date))
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .foregroundStyle(.secondary)
                                        .textCase(.uppercase)
                                        .padding(.bottom, 4)
                                        .padding(.top, 8)
                                }
                            }
                        }
                        .listStyle(.plain)
                        .background(Color(.systemGroupedBackground))
                    }
                }
                
                // Floating Action Button
                Button {
                    viewModel.resetForm()
                    viewModel.showingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(
                            AppTheme.primaryGradient,
                            in: Circle()
                        )
                        .shadow(color: AppTheme.primary.opacity(0.4), radius: 10, x: 0, y: 6)
                }
                .padding()
                .padding(.bottom, 8)
            }
            .navigationTitle("Transactions")
            .searchable(text: $viewModel.searchText, prompt: "Search transactions...")
            .sheet(isPresented: $viewModel.showingAddSheet) {
                addTransactionSheet
            }
        }
    }

    // MARK: – Filter Section
    private var filterSection: some View {
        VStack(spacing: 12) {
            // Type Pill Bar
            HStack(spacing: 10) {
                ForEach(TransactionViewModel.TransactionFilter.allCases, id: \.self) { filter in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.selectedFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(viewModel.selectedFilter == filter ? .white : .primary)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 8)
                            .background {
                                if viewModel.selectedFilter == filter {
                                    Capsule().fill(AppTheme.primaryGradient)
                                } else {
                                    Capsule().fill(Color(.systemGray6))
                                }
                            }
                    }
                }
                Spacer()
            }
            .padding(.horizontal)
            
            // Category Scrollable Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // "All Categories" button
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.selectedCategoryFilter = nil
                        }
                    } label: {
                        Text("All")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(viewModel.selectedCategoryFilter == nil ? .white : Color.secondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background {
                                if viewModel.selectedCategoryFilter == nil {
                                    Capsule().fill(Color(hex: "#1A1A2E"))
                                } else {
                                    Capsule().stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                                }
                            }
                    }
                    
                    let availableCategories = viewModel.selectedFilter == .expense ? Category.expenseCategories :
                                              (viewModel.selectedFilter == .income ? Category.incomeCategories : Category.defaultCategories)
                                              
                    ForEach(availableCategories) { cat in
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                viewModel.selectedCategoryFilter = cat
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: cat.icon)
                                    .font(.system(size: 10, weight: .bold))
                                Text(cat.name)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                            }
                            .foregroundStyle(viewModel.selectedCategoryFilter?.id == cat.id ? .white : cat.color)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background {
                                if viewModel.selectedCategoryFilter?.id == cat.id {
                                    Capsule().fill(cat.color)
                                } else {
                                    Capsule().stroke(cat.color.opacity(0.4), lineWidth: 1)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    // Empty state removed in favor of EmptyStateView component

    // MARK: – Add/Edit Transaction Sheet
    private var addTransactionSheet: some View {
        NavigationStack {
            Form {
                // Type picker
                Section {
                    Picker("Type", selection: $viewModel.formType) {
                        Text("Expense").tag("expense")
                        Text("Income").tag("income")
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    .padding(.vertical, 4)
                }

                Section("Details") {
                    TextField("Title", text: $viewModel.formTitle)
                        .font(.system(.body, design: .rounded))

                    HStack {
                        Text("₹")
                            .foregroundStyle(.secondary)
                        TextField("Amount", text: $viewModel.formAmount)
                            .keyboardType(.decimalPad)
                            .focused($isAmountFocused)
                            .font(.system(.body, design: .rounded))
                            .frame(minHeight: 44) // UX touch target
                    }
                    
                    if let error = viewModel.formValidationError {
                        Text(error)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(AppTheme.expense)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                            .padding(.top, 4)
                    }

                    DatePicker("Date", selection: $viewModel.formDate, displayedComponents: .date)
                        .font(.system(.body, design: .rounded))
                }

                Section("Category") {
                    let categories = viewModel.formType == "expense"
                        ? Category.expenseCategories
                        : Category.incomeCategories

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 14) {
                        ForEach(categories) { cat in
                            VStack(spacing: 6) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(cat.color.opacity(viewModel.formCategory.id == cat.id ? 0.3 : 0.08))
                                        .frame(width: 52, height: 52)
                                        .overlay {
                                            if viewModel.formCategory.id == cat.id {
                                                RoundedRectangle(cornerRadius: 14).stroke(cat.color, lineWidth: 2)
                                            }
                                        }

                                    Image(systemName: cat.icon)
                                        .font(.system(size: 20))
                                        .foregroundStyle(cat.color)
                                }

                                Text(cat.name)
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            .onTapGesture {
                                withAnimation(.spring(response: 0.25)) {
                                    viewModel.formCategory = cat
                                }
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }

                Section("Note (Optional)") {
                    TextField("Add a note...", text: $viewModel.formNote, axis: .vertical)
                        .lineLimit(3)
                        .font(.system(.body, design: .rounded))
                }
            }
            .navigationTitle(viewModel.editingTransaction != nil ? "Edit Transaction" : "New Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isAmountFocused = false }
                        .font(.system(size: 15, weight: .bold))
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.showingAddSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.saveTransaction(context: context) {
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
}

#Preview {
    TransactionsView()
        .modelContainer(for: [Transaction.self, Goal.self], inMemory: true)
}
