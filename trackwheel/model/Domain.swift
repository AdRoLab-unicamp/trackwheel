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
    case eye = "Eyes"
    case eyebrown = "Eyebrowns"
    case custom = "Custom"
}

enum Gesture: String, Identifiable, CaseIterable, Codable {
    var id: String { self.rawValue }
    
    case none = "None"
    case jawOpen = "Jaw Open"
    case smile = "Smile"
    case smirkLeft = "Left Smirk"
    case smirkRight = "Right Smirk"
    case mouthLeft = "Mouth Left"
    case mouthRight = "Mouth Right"
    case mouthPucker = "Mouth Pucker"
    case eyeBlinkLeft = "Left Blink"
    case eyeBlinkRight = "Right Blink"
    case eyeLookLeft = "Look Left"
    case eyeLookRight = "Look Right"
    case browUpLeft = "Brow Up Left"
    case browUpRight = "Brow Up Right"
}

enum WheelchairMotion: String, Identifiable, CaseIterable, Codable {
    var id: String { self.rawValue }
    
    case stop = "Stop"
    case forward = "Forward"
    case backward = "Backward"
    case steerLeft = "Steer Left"
    case steerRight = "Steer Right"
}
