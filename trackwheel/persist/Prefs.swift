//
//  Prefs.swift
//  trackwheel
//
//  Created by Lucas Monteiro
//

import Foundation

struct Prefs {
    
    private static let defaults = UserDefaults.standard
    
    // MARK: Keys
    private static let keyControlMode = "controlMode"
    
    static var controlMode: ControlMode? {
        get {
            guard let rawValue = defaults.string(forKey: keyControlMode) else { return nil }
            return ControlMode(rawValue: rawValue)
        }
        set { defaults.set(newValue?.rawValue, forKey: Prefs.keyControlMode) }
    }
}
