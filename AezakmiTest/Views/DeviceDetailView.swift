//
//  DeviceDetailView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI

struct DeviceDetailView: View {
    let device: Device
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: device.deviceType.iconSystemName)
                    .font(.system(size: 80))
                    .foregroundColor(device.deviceType.tintColor)
                
                Text(device.deviceName)
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                VStack(alignment: .leading, spacing: 16) {
                    DetailRow(title: StringResources.deviceTypeTitle, value: device.deviceType.rawValue)
                    
                    if !device.uuid.isEmpty {
                        DetailRow(title: StringResources.uuidTitle, value: device.uuid)
                    }
                    
                    if let macAddress = device.macAddress, !macAddress.isEmpty {
                        DetailRow(title: StringResources.macTitle, value: macAddress)
                    }
                    
                    if let ipAddress = device.ipAddress, !ipAddress.isEmpty {
                        DetailRow(title: StringResources.ipTitle, value: ipAddress)
                    }
                    
                    if let rssi = device.rssi {
                        DetailRow(title: StringResources.rssiTitle, value: "\(rssi) dBm")
                    }
                    
                    DetailRow(title: StringResources.statusTitle, value: device.status.rawValue)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
            .padding()
        }
        .navigationTitle(StringResources.deviceDetailsTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title + ":")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    NavigationView {
        DeviceDetailView(device: Device(deviceName: "iPhone 15", deviceType: .bluetooth, uuid: "123-456", rssi: -65))
    }
}


