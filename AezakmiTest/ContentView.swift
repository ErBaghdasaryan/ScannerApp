//
//  ContentView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ScannerBuilder().build()
                .tabItem {
                    Label("Scanner", systemImage: "antenna.radiowaves.left.and.right")
                }
                .tag(0)
            
            HistoryBuilder().build()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(1)
        }
    }
}

#Preview {
    ContentView()
}
