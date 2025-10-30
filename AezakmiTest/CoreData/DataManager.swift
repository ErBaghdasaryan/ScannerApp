//
//  DataManager.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 28.10.25.
//

import Foundation
import CoreData
import Combine

class DataManager: ObservableObject, DataManagerProtocol {
    static let shared = DataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "DeviceModel")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data load failed: \(error.localizedDescription)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    private init() {}
    
    func save() {
        let context = persistentContainer.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Core Data save error: \(error.localizedDescription)")
            }
        }
    }
    
    func createScanSession() -> ScanSession {
        let context = viewContext
        let session = ScanSession(context: context)
        session.timestamp = Date()
        save()
        return session
    }
    
    func fetchScanSession(by timestamp: Date) -> ScanSession? {
        let request: NSFetchRequest<ScanSession> = ScanSession.fetchRequest()
        request.predicate = NSPredicate(format: "timestamp == %@", timestamp as NSDate)
        
        do {
            return try viewContext.fetch(request).first
        } catch {
            return nil
        }
    }
    
    func addDevice(_ device: Device, to session: ScanSession) {
        let context = viewContext
        let deviceEntity = DeviceEntity(context: context)
        
        deviceEntity.deviceName = device.deviceName
        deviceEntity.deviceType = device.deviceType.rawValue
        deviceEntity.uuid = device.uuid
        deviceEntity.macAddress = device.macAddress
        deviceEntity.ipAddress = device.ipAddress
        deviceEntity.rssi = Int16(device.rssi ?? 0)
        deviceEntity.status = device.status.rawValue
        deviceEntity.scanSession = session
        
        save()
    }
    
    func fetchScanSessions() -> [ScanSession] {
        let request: NSFetchRequest<ScanSession> = ScanSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ScanSession.timestamp, ascending: false)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Fetch error: \(error.localizedDescription)")
            return []
        }
    }
    
    func fetchDevices(for session: ScanSession) -> [DeviceEntity] {
        guard let devices = session.devices as? Set<DeviceEntity> else { return [] }
        return Array(devices)
    }
    
    func deleteScanSession(_ session: ScanSession) {
        viewContext.delete(session)
        save()
    }
    
    func filterSessions(by deviceName: String) -> [ScanSession] {
        let request: NSFetchRequest<ScanSession> = ScanSession.fetchRequest()
        request.predicate = NSPredicate(format: "ANY devices.deviceName CONTAINS[cd] %@", deviceName)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \ScanSession.timestamp, ascending: false)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Filter error: \(error.localizedDescription)")
            return []
        }
    }
}

