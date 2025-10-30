//
//  ScanningAnimationView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI

struct ScanningAnimationView: View {
    @State private var animationOffset: CGFloat = -100
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                ZStack {
                    Circle()
                        .stroke(Color.blue.opacity(0.3), lineWidth: 20)
                        .frame(width: 150, height: 150)
                    
                    Circle()
                        .stroke(Color.blue, lineWidth: 20)
                        .frame(width: 150, height: 150)
                        .overlay(
                            Circle()
                                .trim(from: 0, to: 0.3)
                                .stroke(Color.white, lineWidth: 20)
                                .frame(width: 150, height: 150)
                                .rotationEffect(.degrees(animationOffset))
                        )
                }
                
                Text("Scanning...")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Searching for devices")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
                animationOffset = 360
            }
        }
    }
}

#Preview {
    ScanningAnimationView()
}


