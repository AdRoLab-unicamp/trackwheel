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
    case custom = "Custom" // TODO: implement this!!!!!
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
    case browUpLeft = "Raise Left Eyebrow" // TODO: perhaps we'll need to fuse both brows, individual detection doesn't seem to work
    case browUpRight = "Raise Right Eyebrow"
    case browDownLeft = "Lower Left Eyebrow"
    case browDownRight = "Lower Right Eyebrow"
}
