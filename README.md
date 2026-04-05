# Fino — Personal Finance Companion

## Overview
Fino is a modern, beautifully designed personal finance companion mapping out your financial footprint cleanly and proactively. The application allows users to track their incomes and expenses dynamically, visualize their spending habits natively via advanced Swift Charts, and set robust smart tracking goals (from savings thresholds to no-spend streaks).

## Features
- **Home Dashboard:** High-level dynamic balance, total income vs expenses, active recent transactions, and categorical donut charts.
- **Transaction Tracking:** Comprehensive searchable, filterable transaction list grouped natively by date.
- **Goals & Challenges:** Create targeted monetary goals, including strict savings thresholds, budget limitations, and automated no-spend streak calculations.
- **Insights:** Deep dive into financial trends using dynamic Swift Charts to view weekly comparisons, a multi-month trend analysis, and frequency breakouts.
- **UX Polish:** Completely modern architecture wrapping Dark Mode, fluid haptic feedback responses, keyboard interaction dismissals, and seamless empty/loading/error states for fault tolerance.

## Tech Stack
- **SwiftUI** (100% native declarative UI framework)
- **SwiftData** (High-performance modern local data persistence layer)
- **Swift Charts** (Declarative data visualizations for data insights)
- **MVVM Architecture** (ViewModel driven separation mapping raw data to context views)

## Project Structure
```text
fino/
├── Assets.xcassets/
├── Components/
│   ├── EmptyStateView.swift
│   ├── ErrorCardView.swift
│   ├── GoalCard.swift
│   └── HapticManager.swift
├── ContentView.swift
├── Data/
│   ├── DataManager.swift
│   └── Theme.swift
├── Models/
│   ├── Goal.swift
│   └── Transaction.swift
├── ViewModels/
│   ├── GoalViewModel.swift
│   ├── HomeViewModel.swift
│   ├── InsightsViewModel.swift
│   └── TransactionViewModel.swift
├── Views/
│   ├── GoalsView.swift
│   ├── HomeView.swift
│   ├── InsightsView.swift
│   └── TransactionsView.swift
└── finoApp.swift
```

## Setup Instructions
1. Clone the repository
2. Open `fino.xcodeproj` in Xcode 15+
3. Select a simulator (iPhone 15 or newer recommended)
4. Press Run (Cmd + R)

*No external dependencies or package loading required.*

## Design Decisions & Assumptions
- Used **SwiftData** over CoreData for modern, simpler, and declarative persistence tied natively into Swift property wrappers.
- Chose **MVVM** for clean separation of UI components and business logic, pulling heavy computations (streak evaluation, multi-chart groupings) out of the UI tree.
- Mock seed data is added actively on your first launch out-of-the-box to heavily demonstrate all features instantly without requiring manual data-entry testing.
- Currency shown in INR (₹) by default — can be changed in Settings.

## Screens
<p align="center">
  <img src="Screenshots/screenshot_1.png" width="22%" />
  <img src="Screenshots/screenshot_2.png" width="22%" />
  <img src="Screenshots/screenshot_3.png" width="22%" />
  <img src="Screenshots/screenshot_4.png" width="22%" />
</p>

## Future Improvements
- iCloud sync across devices via CloudKit
- Biometric lock (Face ID / Touch ID)
- CSV export of transactions for advanced external accounting
- Push notification reminders for budget limits
- Multi-currency support implementations

## Author
Harshit — iOS Developer Intern Candidate
Submitted to: Fino HQ
