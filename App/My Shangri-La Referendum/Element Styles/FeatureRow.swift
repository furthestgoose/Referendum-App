//
//  FeatureRow.swift
//  My Shangri-La Referendum
//
//  Created by Adam Byford on 18/12/2025.
//
import SwiftUI

// Small row with an icon and text for feature highlights
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 30)
            
            Text(text)
                .font(.body)
        }
    }
}
