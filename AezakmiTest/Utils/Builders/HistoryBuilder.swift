//
//  HistoryBuilder.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import SwiftUI

@MainActor
struct HistoryBuilder {
    let mf = ManagerFactory.shared
    
    func build() -> some View {
        let vm = HistoryViewModel(dataManager: mf.dataManager)
        return HistoryView(viewModel: vm)
    }
}


