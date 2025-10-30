//
//  Device.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import Foundation

struct Device: Identifiable, Codable {
    let id: UUID
    let deviceName: String
    let deviceType: DeviceType
    let uuid: String
    let macAddress: String?
    let ipAddress: String?
    let rssi: Int?
    let status: DeviceStatus
    
    init(id: UUID = UUID(), 
         deviceName: String = "Unknown Device",
         deviceType: DeviceType,
         uuid: String = "",
         macAddress: String? = nil,
         ipAddress: String? = nil,
         rssi: Int? = nil,
         status: DeviceStatus = .discovered) {
        self.id = id
        self.deviceName = deviceName
        self.deviceType = deviceType
        self.uuid = uuid
        self.macAddress = macAddress
        self.ipAddress = ipAddress
        self.rssi = rssi
        self.status = status
    }
}

enum DeviceType: String, Codable {
    case bluetooth = "Bluetooth"
    case lan = "LAN"
}

enum DeviceStatus: String, Codable {
    case discovered = "Discovered"
    case connecting = "Connecting"
    case connected = "Connected"
    case failed = "Failed"
}

