//
//  CustomTextFieldStyle.swift
//  My Shangri-La Referendum
//
//  Created by Adam Byford on 16/11/2025.
//

import SwiftUI

// Custom TextField Style
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.green.opacity(0.3), lineWidth: 1)
            )
    }
}
