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
    static let keyMaxVelocity = "maxVelocity"
    static let keyRequestInterval = "requestInterval"
    static let keyHttpMode = "httpMode"
    
    // Custom
    static let keyToggle = "keyToggle"
    static let keyForward = "keyForward"
    static let keyBackward = "keyBackward"
    static let keySteerLeft = "keySteerLeft"
    static let keySteerRight = "keySteerRight"

    static let allKeys = [keyToggle, keyForward, keyBackward, keySteerLeft, keySteerRight]

    static var controlMode: ControlMode {
        get {
            guard let rawValue = defaults.string(forKey: keyControlMode) else { return .mouth }
            return ControlMode(rawValue: rawValue) ?? .mouth
        }
        set { defaults.set(newValue.rawValue, forKey: keyControlMode) }
    }

    static var maxVelocity: Float {
        get { return defaults.float(forKey: keyMaxVelocity) }
        set { defaults.set(newValue, forKey: keyMaxVelocity) }
    }

    static var requestInterval: Double {
        get { return defaults.double(forKey: keyRequestInterval) }
        set { defaults.set(newValue, forKey: keyRequestInterval) }
    }

    static var httpMode: HttpMode {
        get {
            guard let rawValue = defaults.string(forKey: keyHttpMode) else { return .wheelchair }
            return HttpMode(rawValue: rawValue) ?? .wheelchair
        }
        set { defaults.set(newValue.rawValue, forKey: keyHttpMode) }
    }

    static func getGestureForPref(key: String) -> CustomGesture {
        guard let rawValue = defaults.string(forKey: key) else { return .none }
        return CustomGesture(rawValue: rawValue) ?? .none
    }
    
    static func saveGestureForKey(key: String, gesture: CustomGesture) {
        defaults.set(gesture.id, forKey: key)
    }
}
