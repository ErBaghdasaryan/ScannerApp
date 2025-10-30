//
//  StringResources.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import Foundation

enum StringResources {
    static var ok: String { "OK" }
    static var delete: String { "Delete" }
    static var cancel: String { "Cancel" }
    
    static var appTitle: String { "Network Scanner" }
    static var appSubtitle: String { "Scanning Bluetooth & LAN devices" }
    
    static var scannerTitle: String { "Network Scanner" }
    static var start: String { "Start" }
    static var stop: String { "Stop" }
    static var scanResult: String { "Scan Result" }
    static var noDevicesFoundTitle: String { "No devices found" }
    static var noDevicesFoundSubtitle: String { "Start scanning to discover devices" }
    static func scanStoppedFound(_ count: Int) -> String { "Scan stopped. Found \(count) device(s) before stopping." }
    static var scanStoppedNothing: String { "Scan stopped. No devices found." }
    static func scanCompletedFound(_ count: Int) -> String { "Scan completed! Found \(count) device(s)." }
    static func scanFailed(_ reason: String) -> String { "Scan failed: \(reason)" }
    static var scanCompletedNothing: String { "Scan completed! No devices found." }
    
    static var historyTitle: String { "Scan History" }
    static var historyEmptyTitle: String { "No scan history" }
    static var historyEmptySubtitle: String { "Your scan sessions will appear here" }
    static var deleteSessionQuestion: String { "Delete session?" }
    
    static var sessionDetailsTitle: String { "Session Details" }
    static var sessionNoDevices: String { "No devices in this session" }
    
    static var deviceDetailsTitle: String { "Device Details" }
    static var deviceTypeTitle: String { "Device Type" }
    static var uuidTitle: String { "UUID" }
    static var macTitle: String { "MAC Address" }
    static var ipTitle: String { "IP Address" }
    static var rssiTitle: String { "RSSI" }
    static var statusTitle: String { "Status" }
    
    static var btOff: String { "Bluetooth is turned off. Please enable Bluetooth in Settings." }
    static var btPermissionDenied: String { "Bluetooth permission is denied. Please enable in Settings." }
    static var btUnsupported: String { "This device does not support Bluetooth." }
    static var noActiveNetwork: String { "No active network connection" }
    static var unableDetermineLocalIP: String { "Unable to determine local IP address" }
    static var invalidLocalNetworkConfig: String { "Invalid local network configuration" }
}
