//
//  EmptyStateView.swift
//  fino
//

import SwiftUI

struct EmptyStateView: View {
    let icon: String // SF Symbol name
    let title: String
    let subtitle: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(icon: String, title: String, subtitle: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: icon)
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(Color(hex: "#C7C7CC"))
                .padding(.bottom, 8)

            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: "#1A1A2E"))

            Text(subtitle)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Color(hex: "#8E8E9A"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(AppTheme.primaryGradient, in: Capsule())
                }
                .padding(.top, 12)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, minHeight: 250)
        .background(Color.clear)
    }
}

#Preview {
    EmptyStateView(
        icon: "doc.text.magnifyingglass",
        title: "No data found",
        subtitle: "There are perfectly zero objects loaded here.",
        actionTitle: "Add Item",
        action: {}
    )
}
