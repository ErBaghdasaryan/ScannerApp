//
//  EmptyStateView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import SwiftUI

struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let subtitle: String
    let tint: Color
    
    init(systemImage: String, title: String, subtitle: String, tint: Color = .secondary) {
        self.systemImage = systemImage
        self.title = title
        self.subtitle = subtitle
        self.tint = tint
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: systemImage)
                .font(.system(size: 60))
                .foregroundColor(tint)
            
            Text(title)
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}
 
 #Preview {
    EmptyStateView(systemImage: "magnifyingglass", title: "No items", subtitle: "Nothing to show", tint: .secondary)
}


