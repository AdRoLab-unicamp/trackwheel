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
    static let keyControlMode = "controlMode"
    static let keyGestureAssignments = "gestureAssignments"
    
    // MARK: Control Mode
    static var controlMode: ControlMode? {
        get {
            guard let rawValue = defaults.string(forKey: keyControlMode) else { return nil }
            return ControlMode(rawValue: rawValue)
        }
        set { defaults.set(newValue?.rawValue, forKey: keyControlMode) }
    }
    
    // MARK: Custom Gesture Assignments
    static var customAssignments: [GestureAssignment]? {
        get {
            guard let data = defaults.data(forKey: keyGestureAssignments) else { return nil }
            return try? JSONDecoder().decode([GestureAssignment].self, from: data)
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                defaults.set(encoded, forKey: keyGestureAssignments)
            } else {
                defaults.removeObject(forKey: keyGestureAssignments)
            }
        }
    }
}

// MARK: For persisting gesture assignments

struct GestureAssignment: Codable {
    var motion: WheelchairMotion
    var gesture: Gesture
}

extension Array where Element == GestureAssignment {
    func gesture(for motion: WheelchairMotion) -> Gesture {
        return first(where: { $0.motion == motion})?.gesture ?? .none
    }
    
    mutating func saveGesture(for motion: WheelchairMotion, gesture: Gesture) {
        if let index = firstIndex(where: {$0.motion == motion }) {
            if gesture == .none {
                self.remove(at: index)
            } else {
                self[index].gesture = gesture
            }
        } else {
            append(GestureAssignment(motion: motion, gesture: gesture))
        }
    }
}
