//
//  HistoryViewModel.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import Foundation
import CoreData
import Combine

extension Notification.Name {
    static let scanSessionCompleted = Notification.Name("scanSessionCompleted")
}

class HistoryViewModel: ObservableObject {
    @Published var scanSessions: [ScanSession] = []
    @Published var selectedSession: ScanSession?
    @Published var sessionDevices: [DeviceEntity] = []
    @Published var searchText = ""
    
    private let dataManager: DataManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(dataManager: DataManagerProtocol) {
        self.dataManager = dataManager
        loadSessions()
        setupRefresh()
    }
    
    private func setupRefresh() {
        NotificationCenter.default.publisher(for: .NSManagedObjectContextDidSave)
            .sink { [weak self] _ in
                self?.loadSessions()
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: .scanSessionCompleted)
            .sink { [weak self] _ in
                self?.loadSessions()
            }
            .store(in: &cancellables)
    }
    
    func loadSessions() {
        scanSessions = dataManager.fetchScanSessions()
    }
    
    func selectSession(_ session: ScanSession) {
        selectedSession = session
        if let selectedSession = selectedSession {
            sessionDevices = dataManager.fetchDevices(for: selectedSession)
        }
    }
    
    func deleteSession(_ session: ScanSession) {
        dataManager.deleteScanSession(session)
        loadSessions()
    }
    
    func filterSessions(by deviceName: String) {
        if deviceName.isEmpty {
            loadSessions()
        } else {
            scanSessions = dataManager.filterSessions(by: deviceName)
        }
    }
    
    func getDeviceCount(for session: ScanSession) -> Int {
        dataManager.fetchDevices(for: session).count
    }
    
    func fetchDevices(for session: ScanSession) -> [DeviceEntity] {
        dataManager.fetchDevices(for: session)
    }
}

