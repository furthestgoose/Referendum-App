//
//  StepIndicator.swift
//  My Shangri-La Referendum
//
//  Created by Adam Byford on 18/12/2025.
//


import SwiftUI
// Step indicator for indicating what step of the signup form users are on
struct StepIndicator: View {
    let totalSteps: Int
    let currentStep: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...totalSteps, id: \.self) { step in
                Circle()
                    .fill(step == currentStep ? .green : .gray.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, 12)
    }
}
