//
//  Models.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 18/03/25.
//

import Foundation

enum ControlMode: String, Identifiable, CaseIterable {
    var id: String { self.rawValue }
    
    case mouth = "Mouth"
    case eye = "Eye"
    case eyebrown = "Eyebrown"
    case custom = "Custom"
}
