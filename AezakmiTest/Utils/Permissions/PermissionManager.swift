//
//  PermissionManager.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import Foundation
import CoreBluetooth
import Network

final class PermissionManager: NSObject, PermissionManagerProtocol {
    private var bluetoothCentral: CBCentralManager?
    private var pendingCompletions: [() -> Void] = []
    
    func requestAllPermissions(completion: @escaping () -> Void) {
        pendingCompletions.append(completion)
        requestBluetoothPermission { [weak self] in
            self?.requestLocalNetworkPermission { [weak self] in
                self?.finish()
            }
        }
    }
    
    private func finish() {
        let completions = pendingCompletions
        pendingCompletions.removeAll()
        completions.forEach { $0() }
    }
    
    // MARK: - Bluetooth
    private func requestBluetoothPermission(completion: @escaping () -> Void) {
        // Инициализация central почти всегда достаточна, чтобы система определила статус
        bluetoothCentral = CBCentralManager(delegate: self, queue: nil)
        // Дадим системе один цикл runloop для обновления состояния
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            completion()
        }
    }
    
    // MARK: - Local Network
    private func requestLocalNetworkPermission(completion: @escaping () -> Void) {
        // Создадим краткоживущее соединение к локальному адресу, что в большинстве случаев вызывает prompt
        let connection = NWConnection(host: .ipv4(IPv4Address("127.0.0.1")!), port: 80, using: .tcp)
        connection.stateUpdateHandler = { _ in }
        connection.start(queue: .main)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            connection.cancel()
            completion()
        }
    }
}

extension PermissionManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        // Ничего не делаем: цель — инициировать определение статуса/потенциальный prompt
    }
}


