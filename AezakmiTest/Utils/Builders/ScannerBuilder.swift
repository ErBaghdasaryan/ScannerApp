//
//  ScannerBuilder.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import SwiftUI

@MainActor
struct ScannerBuilder {
    let mf = ManagerFactory.shared
    
    func build() -> some View {
        let vm = ScannerViewModel(
            bluetoothService: mf.bluetoothService,
            lanService: mf.lanService,
            dataManager: mf.dataManager
        )
        return ScannerView(viewModel: vm)
    }
}


