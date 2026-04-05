//
//  AnimatedCounter.swift
//  fino
//

import SwiftUI

struct AnimatedCounter: View {
    let value: Double
    let prefix: String
    let specifier: String

    @State private var displayedValue: Double = 0

    init(value: Double, prefix: String = "₹", specifier: String = "%.0f") {
        self.value = value
        self.prefix = prefix
        self.specifier = specifier
    }

    var body: some View {
        Text("\(prefix)\(displayedValue, specifier: specifier)")
            .contentTransition(.numericText(value: displayedValue))
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.75)) {
                    displayedValue = value
                }
            }
            .onChange(of: value) { _, newValue in
                withAnimation(.spring(response: 0.8, dampingFraction: 0.75)) {
                    displayedValue = newValue
                }
            }
    }
}
