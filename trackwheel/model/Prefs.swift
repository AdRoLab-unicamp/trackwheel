//
//  Prefs.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 24/03/25.
//

import Foundation

struct Prefs {
    private static let defaults = UserDefaults.standard
    
    // MARK: Keys
    static let keyControlMode = "controlMode"
    
    // Custom
    static let keyStart = "keyStart"
    static let keyStop = "keyStop"
    static let keyForward = "keyForward"
    static let keyBackward = "keyBackward"
    static let keySteerLeft = "keySteerLeft"
    static let keySteerRight = "keySteerRight"
    
    // MARK: Control Mode
    static var controlMode: ControlMode? {
        get {
            guard let rawValue = defaults.string(forKey: keyControlMode) else { return nil }
            return ControlMode(rawValue: rawValue)
        }
        set { defaults.set(newValue?.rawValue, forKey: keyControlMode) }
    }
    
    // Custom gesture
    static func getMotionGesture(key: String) -> CustomGesture {
        guard let rawValue = defaults.string(forKey: key) else { return .none }
        return CustomGesture(rawValue: rawValue) ?? .none
    }
}
