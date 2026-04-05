//
//  ErrorCardView.swift
//  fino
//

import SwiftUI

struct ErrorCardView: View {
    let errorTarget: String
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            
            ZStack {
                Circle()
                    .fill(AppTheme.expense.opacity(0.12))
                    .frame(width: 80, height: 80)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(AppTheme.expense)
            }
            .padding(.top, 40)
            
            VStack(spacing: 8) {
                Text("Something went wrong")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                
                Text("We couldn't load your \(errorTarget) data securely. This can happen during development version upgrades.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            
            Button(action: action) {
                Text("Reset & Retry")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(height: 54)
                    .frame(maxWidth: .infinity)
                    .background(AppTheme.expense, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    ErrorCardView(errorTarget: "Finance Models", action: {})
}
