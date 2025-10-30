//
//  LANService.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import Foundation
import Network
import Combine

class LANService: NSObject, ObservableObject, LANServiceProtocol {
    static let shared = LANService()
    
    @Published var discoveredDevices: [Device] = []
    @Published var isScanning = false
    @Published var errorMessage: String?
    
    private var foundDevices: [String: Device] = [:]
    
    var discoveredDevicesPublisher: AnyPublisher<[Device], Never> { $discoveredDevices.eraseToAnyPublisher() }
    var isScanningPublisher: AnyPublisher<Bool, Never> { $isScanning.eraseToAnyPublisher() }
    var errorMessagePublisher: AnyPublisher<String?, Never> { $errorMessage.eraseToAnyPublisher() }
    
    private override init() {
        super.init()
    }
    
    func startScanning(timeout: TimeInterval = 15.0) {
        DispatchQueue.main.async { [weak self] in
            self?.isScanning = true
            self?.discoveredDevices.removeAll()
            self?.foundDevices.removeAll()
        }
        
        scanLocalNetwork()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout) { [weak self] in
            self?.stopScanning()
        }
    }
    
    func stopScanning() {
        DispatchQueue.main.async { [weak self] in
            self?.isScanning = false
        }
    }
    
    private func scanLocalNetwork() {
        let networkPathMonitor = NWPathMonitor(requiredInterfaceType: .wifi)
        let queue = DispatchQueue(label: "NetworkPathMonitor")
        
        networkPathMonitor.pathUpdateHandler = { [weak self] path in
            if path.status == .satisfied {
                self?.performLocalNetworkScan()
            } else {
                DispatchQueue.main.async { [weak self] in
                    self?.errorMessage = StringResources.noActiveNetwork
                }
            }
        }
        
        networkPathMonitor.start(queue: queue)
    }
    
    private func performLocalNetworkScan() {
        guard let localIP = getLocalIP() else {
            DispatchQueue.main.async { [weak self] in
                self?.errorMessage = StringResources.unableDetermineLocalIP
            }
            stopScanning()
            return
        }
        
        let ipComponents = localIP.split(separator: ".").map { String($0) }
        guard ipComponents.count == 4,
              let baseIP = ipComponents.prefix(3).joined(separator: ".") as String? else {
            DispatchQueue.main.async { [weak self] in
                self?.errorMessage = StringResources.invalidLocalNetworkConfig
            }
            stopScanning()
            return
        }
        
        let dispatchGroup = DispatchGroup()
        
        for i in 1...254 {
            let ipAddress = "\(baseIP).\(i)"
            
            dispatchGroup.enter()
            
            let host = NWEndpoint.Host(ipAddress)
            let connection = NWConnection(host: host, port: 80, using: .tcp)
            
            var hasLeft = false
            
            connection.stateUpdateHandler = { [weak self] state in
                guard !hasLeft else { return }
                hasLeft = true
                
                if state == .ready {
                    let device = Device(
                        deviceType: .lan,
                        uuid: UUID().uuidString,
                        macAddress: nil,
                        ipAddress: ipAddress,
                        status: .discovered
                    )
                    
                    self?.foundDevices[ipAddress] = device
                    DispatchQueue.main.async {
                        guard let self = self else { return }
                        self.discoveredDevices = Array(self.foundDevices.values)
                    }
                }
                
                dispatchGroup.leave()
                connection.cancel()
            }
            
            connection.start(queue: .global())
            
            DispatchQueue.main.async {
                if !hasLeft {
                    hasLeft = true
                    connection.cancel()
                    dispatchGroup.leave()
                }
            }
        }
        
        dispatchGroup.notify(queue: .main) { [weak self] in
            self?.stopScanning()
        }
    }
    
    private func getLocalIP() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0 else { return nil }
        defer { freeifaddrs(ifaddr) }
        
        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }
            
            let interface = ptr?.pointee
            let addrFamily = interface?.ifa_addr.pointee.sa_family
            
            if addrFamily == UInt8(AF_INET) || addrFamily == UInt8(AF_INET6) {
                let name = String(cString: interface!.ifa_name)
                if name == "en0" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface?.ifa_addr, socklen_t(interface!.ifa_addr.pointee.sa_len),
                                &hostname, socklen_t(hostname.count),
                                nil, socklen_t(0), NI_NUMERICHOST)
                    address = String(cString: hostname)
                }
            }
        }
        
        return address
    }
}


