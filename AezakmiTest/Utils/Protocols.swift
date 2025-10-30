//
//  Protocols.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import Foundation
import Combine
import CoreData

protocol BluetoothServiceProtocol: AnyObject {
    var discoveredDevicesPublisher: AnyPublisher<[Device], Never> { get }
    var isScanningPublisher: AnyPublisher<Bool, Never> { get }
    var errorMessagePublisher: AnyPublisher<String?, Never> { get }
    
    func startScanning(timeout: TimeInterval)
    func stopScanning()
}

protocol LANServiceProtocol: AnyObject {
    var discoveredDevicesPublisher: AnyPublisher<[Device], Never> { get }
    var isScanningPublisher: AnyPublisher<Bool, Never> { get }
    var errorMessagePublisher: AnyPublisher<String?, Never> { get }
    
    func startScanning(timeout: TimeInterval)
    func stopScanning()
}

protocol DataManagerProtocol: AnyObject {
    func createScanSession() -> ScanSession
    func addDevice(_ device: Device, to session: ScanSession)
    func fetchScanSessions() -> [ScanSession]
    func fetchDevices(for session: ScanSession) -> [DeviceEntity]
    func deleteScanSession(_ session: ScanSession)
    func filterSessions(by deviceName: String) -> [ScanSession]
}

protocol PermissionManagerProtocol: AnyObject {
    func requestAllPermissions(completion: @escaping () -> Void)
}


