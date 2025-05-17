//
//  Domain.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 24/03/25.
//

import Foundation
import ARKit

enum ControlMode: String, Identifiable, CaseIterable {
    var id: String { self.rawValue }
    
    case eyes = "Eyes"
    case mouth = "Mouth"
    case head = "Head orientation"
    case custom = "Custom"
}

enum CustomGesture: String, Identifiable, CaseIterable {
    var id: String { self.rawValue }

    case none = "None"
    case jawOpen = "Open Jaw"
    case mouthLeft = "Mouth Left"
    case mouthRight = "Mouth Right"
    case mouthPucker = "Mouth Pucker"
    case smile = "Smile"
    case eyeLookUp = "Look Up"
    case eyeLookDown = "Look Down"
    case eyeLookLeft = "Look Left"
    case eyeLookRight = "Look Right"
    case eyeBlinkLeft = "Blink Left Eye"
    case eyeBlinkRight = "Blink Right Eye"
    case browsRaise = "Raise Eyebrows"
    case browsLower = "Lower Eyebrows"
}

enum HttpMode: String, Identifiable, CaseIterable  {
    var id: String { self.rawValue }

    case wheelchair = "Wheelchair"
    case test = "Test"
    case offline = "Off"
}

enum NavRoute: Hashable {
    case face, motion, depth, vision
}
