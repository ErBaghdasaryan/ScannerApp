//
//  BluetoothService.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import Foundation
import CoreBluetooth
import Combine

class BluetoothService: NSObject, ObservableObject, BluetoothServiceProtocol {
    static let shared = BluetoothService()
    
    @Published var discoveredDevices: [Device] = []
    @Published var isScanning = false
    @Published var errorMessage: String?
    
    private var centralManager: CBCentralManager?
    private var foundDevices: [UUID: Device] = [:]
    private var scanTimer: Timer?
    
    var discoveredDevicesPublisher: AnyPublisher<[Device], Never> { $discoveredDevices.eraseToAnyPublisher() }
    var isScanningPublisher: AnyPublisher<Bool, Never> { $isScanning.eraseToAnyPublisher() }
    var errorMessagePublisher: AnyPublisher<String?, Never> { $errorMessage.eraseToAnyPublisher() }

    private override init() {
        super.init()
    }
    
    func startScanning(timeout: TimeInterval = 15.0) {
        if centralManager == nil {
            centralManager = CBCentralManager(delegate: self, queue: nil)
        }
        
        DispatchQueue.main.async { [weak self] in
            self?.isScanning = true
        }
        
        if centralManager?.state == .poweredOn {
            startCentralScan(timeout: timeout)
        }
        
        scanTimer?.invalidate()
        scanTimer = Timer.scheduledTimer(withTimeInterval: timeout, repeats: false) { [weak self] _ in
            self?.stopScanning()
        }
    }
    
    func stopScanning() {
        DispatchQueue.main.async { [weak self] in
            self?.isScanning = false
        }
        scanTimer?.invalidate()
        scanTimer = nil
        centralManager?.stopScan()
    }
    
    private func startCentralScan(timeout: TimeInterval = 15.0) {
        guard let centralManager = centralManager, centralManager.state == .poweredOn else { return }
        
        DispatchQueue.main.async { [weak self] in
            self?.isScanning = true
        }
        foundDevices.removeAll()
        discoveredDevices.removeAll()
        
        centralManager.scanForPeripherals(withServices: nil, options: [
            CBCentralManagerScanOptionAllowDuplicatesKey: false
        ])
        
        scanTimer?.invalidate()
        scanTimer = Timer.scheduledTimer(withTimeInterval: timeout, repeats: false) { [weak self] _ in
            self?.stopScanning()
        }
    }
    
    private func handleDiscoveredPeripheral(_ peripheral: CBPeripheral, rssi: NSNumber) {
        let device = Device(
            deviceName: peripheral.name ?? "Unknown Device",
            deviceType: .bluetooth,
            uuid: peripheral.identifier.uuidString,
            rssi: rssi.intValue,
            status: .discovered
        )
        
        foundDevices[peripheral.identifier] = device
        discoveredDevices = Array(foundDevices.values)
    }
}

extension BluetoothService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                if self.isScanning {
                    self.startCentralScan()
                }
            }
        case .poweredOff:
            DispatchQueue.main.async { [weak self] in
                self?.isScanning = false
                self?.errorMessage = StringResources.btOff
            }
            central.stopScan()
        case .unauthorized:
            DispatchQueue.main.async { [weak self] in
                self?.isScanning = false
                self?.errorMessage = StringResources.btPermissionDenied
            }
            central.stopScan()
        case .unsupported:
            DispatchQueue.main.async { [weak self] in
                self?.isScanning = false
                self?.errorMessage = StringResources.btUnsupported
            }
        case .resetting:
            DispatchQueue.main.async { [weak self] in
                self?.isScanning = false
            }
        case .unknown:
            DispatchQueue.main.async { [weak self] in
                self?.isScanning = false
            }
        @unknown default:
            DispatchQueue.main.async { [weak self] in
                self?.isScanning = false
            }
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        DispatchQueue.main.async { [weak self] in
            self?.handleDiscoveredPeripheral(peripheral, rssi: RSSI)
        }
    }
}


