//
//  ContentView.swift
//  fino
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showSplash = true

    var body: some View {
        ZStack {
            // Main Tab View
            TabView(selection: $selectedTab) {
                HomeView()
                    .tabItem { Label("Home", systemImage: "house.fill") }
                    .tag(0)

                TransactionsView()
                    .tabItem { Label("Transactions", systemImage: "list.bullet.rectangle.fill") }
                    .tag(1)

                GoalsView()
                    .tabItem { Label("Goals", systemImage: "target") }
                    .tag(2)

                InsightsView()
                    .tabItem { Label("Insights", systemImage: "chart.bar.fill") }
                    .tag(3)
            }
            .tint(AppTheme.primary)
            .onChange(of: selectedTab) { _, _ in
                HapticManager.shared.impact(style: .light)
            }
            
            // Splash Screen Overlay
            if showSplash {
                ZStack {
                    Color(hex: "#1A1A2E").ignoresSafeArea()
                    
                    VStack(spacing: 16) {
                        Image(systemName: "banknote.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(Color(hex: "#6C5CE7"))
                            .shadow(color: Color(hex: "#6C5CE7").opacity(0.5), radius: 20, x: 0, y: 10)
                        
                        Text("fino")
                            .font(.system(size: 38, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .tracking(2)
                        
                        Text("Your money, simplified.")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                .transition(.opacity)
                .zIndex(2)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation(.easeInOut(duration: 0.6)) {
                            showSplash = false
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Transaction.self, Goal.self], inMemory: true)
}
