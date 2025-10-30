//
//  SessionDetailBuilder.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import SwiftUI

@MainActor
struct SessionDetailBuilder {
    let mf = ManagerFactory.shared
    
    func build(session: ScanSession) -> some View {
        let vm = HistoryViewModel(dataManager: mf.dataManager)
        return SessionDetailView(session: session, viewModel: vm)
    }
}


