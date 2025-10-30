//
//  DeviceRowView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI

struct DeviceRowView: View {
    let device: Device
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: device.deviceType.iconSystemName)
                .font(.system(size: 40))
                .foregroundColor(device.deviceType.tintColor)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(device.deviceName)
                    .font(.headline)
                    .lineLimit(1)
                
                HStack {
                    Label(device.deviceType.rawValue, systemImage: "tag")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let rssi = device.rssi {
                        Label("\(rssi) dBm", systemImage: "antenna.radiowaves.left.and.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    List {
        DeviceRowView(device: Device(deviceName: "iPhone 15", deviceType: .bluetooth, rssi: -65))
        DeviceRowView(device: Device(deviceName: "Network Printer", deviceType: .lan, ipAddress: "192.168.1.100"))
    }
}


