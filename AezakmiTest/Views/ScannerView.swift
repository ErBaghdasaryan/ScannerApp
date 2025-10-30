//
//  ScannerView.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import SwiftUI

struct ScannerView: View {
    @StateObject private var viewModel: ScannerViewModel
    
    init(viewModel: ScannerViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    @State private var selectedDevice: Device?
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isScanning {
                    VStack {
                        ScanningAnimationView()
                        
                        ProgressView(value: viewModel.progress)
                            .padding()
                            .tint(.blue)
                    }
                } else if viewModel.allDevices.isEmpty {
                    EmptyStateView(
                        systemImage: "magnifyingglass",
                        title: StringResources.noDevicesFoundTitle,
                        subtitle: StringResources.noDevicesFoundSubtitle
                    )
                } else {
                    deviceList
                }
            }
            .navigationTitle(StringResources.scannerTitle)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(viewModel.isScanning ? StringResources.stop : StringResources.start) {
                        if viewModel.isScanning {
                            viewModel.stopScan()
                        } else {
                            viewModel.startScan()
                        }
                    }
                }
            }
            .alert(StringResources.scanResult, isPresented: $viewModel.showAlert) {
                Button(StringResources.ok, role: .cancel) {
                    viewModel.showAlert = false
                }
            } message: {
                Text(viewModel.alertMessage)
            }
            .sheet(item: $selectedDevice) { device in
                NavigationView {
                    DeviceDetailView(device: device)
                }
            }
        }
    }
    
    private var deviceList: some View {
        List {
            ForEach(viewModel.allDevices) { device in
                Button {
                    selectedDevice = device
                } label: {
                    DeviceRowView(device: device)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

#Preview {
    ScannerBuilder().build()
}


