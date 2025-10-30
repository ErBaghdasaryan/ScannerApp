//
//  ScannerViewModel.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI
import Combine

class ScannerViewModel: ObservableObject {
    @Published var allDevices: [Device] = []
    @Published var isScanning = false
    @Published var progress: Double = 0.0
    @Published var showAlert = false
    @Published var alertMessage = ""
    @Published var discoveredCount = 0
    
    private let bluetoothService: BluetoothServiceProtocol
    private let lanService: LANServiceProtocol
    private let dataManager: DataManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    private var progressTimer: Timer?
    private var isScanCompleted = false
    private var pendingErrors: [String] = []
    private var latestBluetoothDevices: [Device] = []
    private var latestLanDevices: [Device] = []
    
    init(bluetoothService: BluetoothServiceProtocol, lanService: LANServiceProtocol, dataManager: DataManagerProtocol) {
        self.bluetoothService = bluetoothService
        self.lanService = lanService
        self.dataManager = dataManager
        setupBindings()
    }
    
    private func setupBindings() {
        bluetoothService.discoveredDevicesPublisher
            .sink { [weak self] devices in
                guard let self = self else { return }
                self.latestBluetoothDevices = devices
                self.updateDevices()
            }
            .store(in: &cancellables)
        
        lanService.discoveredDevicesPublisher
            .sink { [weak self] devices in
                guard let self = self else { return }
                self.latestLanDevices = devices
                self.updateDevices()
            }
            .store(in: &cancellables)
        
        bluetoothService.isScanningPublisher
            .combineLatest(lanService.isScanningPublisher)
            .map { $0 || $1 }
            .assign(to: &$isScanning)
        
        bluetoothService.errorMessagePublisher
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.storeErrorForLater(error)
            }
            .store(in: &cancellables)
        
        lanService.errorMessagePublisher
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.storeErrorForLater(error)
            }
            .store(in: &cancellables)
    }
    
    func startScan() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.allDevices.removeAll()
            self.discoveredCount = 0
            self.progress = 0.0
            self.showAlert = false
            self.alertMessage = ""
            self.isScanCompleted = false
            self.pendingErrors.removeAll()
            
            self.bluetoothService.startScanning(timeout: 15.0)
            self.lanService.startScanning(timeout: 15.0)
            
            self.simulateProgress()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) { [weak self] in
                guard let self = self, !self.isScanCompleted else { return }
                self.finishScan()
            }
        }
    }
    
    func stopScan() {
        bluetoothService.stopScanning()
        lanService.stopScanning()
        progressTimer?.invalidate()
        progressTimer = nil
        
        if !isScanCompleted {
            isScanCompleted = true
            progress = 1.0
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                if !self.allDevices.isEmpty {
                    self.alertMessage = StringResources.scanStoppedFound(self.discoveredCount)
                    self.showAlert = true
                    
                    self.saveScanToDatabase()
                    
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: .scanSessionCompleted, object: nil)
                    }
                } else {
                    self.alertMessage = StringResources.scanStoppedNothing
                    self.showAlert = true
                }
            }
        }
    }
    
    private func updateDevices() {
        let combinedDevices = latestBluetoothDevices + latestLanDevices
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.allDevices = combinedDevices
            self.discoveredCount = combinedDevices.count
        }
    }
    
    private func simulateProgress() {
        progress = 0.0
        progressTimer?.invalidate()
        
        progressTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            if self.isScanCompleted {
                timer.invalidate()
                return
            }
            
            self.progress = min(self.progress + 0.02, 0.95)
        }
    }
    
    private func finishScan() {
        guard !isScanCompleted else { return }
        isScanCompleted = true
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.progress = 1.0
            
            DispatchQueue.main.async {
                if !self.allDevices.isEmpty {
                    self.saveScanToDatabase()
                    self.alertMessage = StringResources.scanCompletedFound(self.discoveredCount)
                    self.showAlert = true
                    
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: .scanSessionCompleted, object: nil)
                    }
                } else if !self.pendingErrors.isEmpty {
                    self.alertMessage = StringResources.scanFailed(self.pendingErrors.joined(separator: "; "))
                    self.showAlert = true
                } else {
                    self.alertMessage = StringResources.scanCompletedNothing
                    self.showAlert = true
                }
            }
        }
    }
    
    private func saveScanToDatabase() {
        guard !allDevices.isEmpty else { return }
        
        let session = dataManager.createScanSession()
        
        for device in allDevices {
            dataManager.addDevice(device, to: session)
        }
    }
    
    private func storeErrorForLater(_ message: String) {
        if !pendingErrors.contains(message) {
            pendingErrors.append(message)
        }
    }
    
    private func showErrorAlert(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.alertMessage = message
            self?.showAlert = true
        }
    }
}


