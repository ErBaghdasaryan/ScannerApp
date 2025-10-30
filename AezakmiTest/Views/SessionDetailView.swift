//
//  SessionDetailView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI
import CoreData

struct SessionDetailView: View {
    let session: ScanSession
    @StateObject private var viewModel: HistoryViewModel
    
    init(session: ScanSession, viewModel: HistoryViewModel) {
        self.session = session
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    @State private var selectedDevice: DeviceEntity?
    
    private var devices: [DeviceEntity] {
        viewModel.fetchDevices(for: session) 
    }
    
    var body: some View {
        ZStack {
            if devices.isEmpty {
                EmptyStateView(
                    systemImage: "exclamationmark.triangle",
                    title: StringResources.sessionNoDevices,
                    subtitle: ""
                )
            } else {
                List {
                    ForEach(devices, id: \.objectID) { device in
                        Button {
                            selectedDevice = device
                        } label: {
                            DeviceEntityRowView(device: device)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
        .navigationTitle(StringResources.sessionDetailsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.selectSession(session)
        }
        .sheet(item: $selectedDevice) { device in
            NavigationView {
                DeviceEntityDetailView(device: device)
            }
        }
    }
}

struct DeviceEntityRowView: View {
    let device: DeviceEntity
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: deviceDeviceType.iconSystemName)
                .font(.system(size: 40))
                .foregroundColor(deviceDeviceType.tintColor)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(device.deviceName ?? "Unknown")
                    .font(.headline)
                    .lineLimit(1)
                
                HStack {
                    Label(deviceDeviceType.rawValue, systemImage: "tag")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding(.vertical, 8)
    }
    
    private var deviceDeviceType: DeviceType {
        DeviceType(rawValue: device.deviceType ?? "LAN") ?? .lan
    }
}

struct DeviceEntityDetailView: View {
    let device: DeviceEntity
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
            Image(systemName: deviceDeviceType.iconSystemName)
                    .font(.system(size: 80))
                    .foregroundColor(deviceDeviceType.tintColor)
                
                Text(device.deviceName ?? "Unknown Device")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                VStack(alignment: .leading, spacing: 16) {
                    DetailRow(title: "Device Type", value: deviceDeviceType.rawValue)
                    
                    if let uuid = device.uuid, !uuid.isEmpty {
                        DetailRow(title: "UUID", value: uuid)
                    }
                    
                    if let macAddress = device.macAddress, !macAddress.isEmpty {
                        DetailRow(title: "MAC Address", value: macAddress)
                    }
                    
                    if let ipAddress = device.ipAddress, !ipAddress.isEmpty {
                        DetailRow(title: "IP Address", value: ipAddress)
                    }
                    
                    if device.rssi != 0 {
                        DetailRow(title: "RSSI", value: "\(device.rssi) dBm")
                    }
                    
                    if let status = device.status, !status.isEmpty {
                        DetailRow(title: "Status", value: status)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
            .padding()
        }
        .navigationTitle("Device Details")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var deviceDeviceType: DeviceType {
        DeviceType(rawValue: device.deviceType ?? "LAN") ?? .lan
    }
}

