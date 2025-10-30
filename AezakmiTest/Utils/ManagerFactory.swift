//
//  ManagerFactory.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import Foundation

final class ManagerFactory {
    static let shared = ManagerFactory()
    private init() {}
    
    var bluetoothService: BluetoothServiceProtocol { BluetoothService.shared }
    var lanService: LANServiceProtocol { LANService.shared }
    var dataManager: DataManagerProtocol { DataManager.shared }
    var permissionManager: PermissionManagerProtocol { PermissionManager() }
}


