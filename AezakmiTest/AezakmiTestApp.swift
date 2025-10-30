//
//  AezakmiTestApp.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI

@main
struct AezakmiTestApp: App {
    @State private var showLaunch = true
    private let permissionManager: PermissionManagerProtocol = ManagerFactory.shared.permissionManager
    
    init() {
        let _ = DataManager.shared
    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if showLaunch {
                    LaunchScreen()
                        .transition(.opacity)
                } else {
                    ContentView()
                }
            }
            .onAppear {
                permissionManager.requestAllPermissions {
                    DispatchQueue.main.async {
                        withAnimation {
                            showLaunch = false
                        }
                    }
                }
            }
        }
    }
}
