//
//  DeviceType+UI.swift
//  AezakmiTest
//
//  Created by Er Baghdasaryan on 29.10.25.
//

import SwiftUI

extension DeviceType {
    var iconSystemName: String {
        switch self {
        case .bluetooth: return "waveform.circle.fill"
        case .lan: return "wifi.circle.fill"
        }
    }
    
    var tintColor: Color {
        switch self {
        case .bluetooth: return .blue
        case .lan: return .green
        }
    }
}

extension Optional where Wrapped == DeviceType {
    var safe: DeviceType { self ?? .lan }
}


