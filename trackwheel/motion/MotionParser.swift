//
//  MotionParser.swift
//  trackwheel
//
//  Created by Lucas Monteiro
//

import Foundation
import ARKit

private let motionThreshold: Float = 0.79
private let maxWheelVelocity: Float = 30

private extension Float {
    var isOverThreshold: Bool { self >= motionThreshold }
    var normalize: Float { self * maxWheelVelocity }
    var normalizeOverThreshold: Float { (1 - self) * maxWheelVelocity }
}

class MotionParser {
    
    private static var isMotionActive = false
    private static var canToggle = true
    
    private func parseShapesIntoMotion(from blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Velocity? {
        let jawOpen = blendShapes[.jawOpen]?.floatValue ?? 0
        
        if (!jawOpen.isOverThreshold) {
            MotionParser.canToggle = true
        }
    
        if (jawOpen.isOverThreshold && MotionParser.canToggle) {
            MotionParser.isMotionActive = !MotionParser.isMotionActive
            MotionParser.canToggle = false
            print("toggled motion: \(MotionParser.isMotionActive)")
        }
        
        if (!MotionParser.isMotionActive) { return nil }
        
        switch Prefs.controlMode ?? .mouth {
        case ControlMode.mouth:
            return parseMouthMotion(
                mouthPucker: blendShapes[.mouthPucker]?.floatValue ?? 0,
                mouthSmileLeft: blendShapes[.mouthSmileLeft]?.floatValue ?? 0,
                mouthSmileRight: blendShapes[.mouthSmileRight]?.floatValue ?? 0,
                mouthLeft: blendShapes[.mouthLeft]?.floatValue ?? 0,
                mouthRight: blendShapes[.mouthRight]?.floatValue ?? 0
            )
        case ControlMode.eyes:
            return parseEyeMotion(
                eyeLookInLeft: blendShapes[.eyeLookInLeft]?.floatValue ?? 0,
                eyeLookInRight: blendShapes[.eyeLookInRight]?.floatValue ?? 0,
                eyeLookOutLeft: blendShapes[.eyeLookOutLeft]?.floatValue ?? 0,
                eyeLookOutRight: blendShapes[.eyeLookOutRight]?.floatValue ?? 0,
                eyeBlinkLeft: blendShapes[.eyeBlinkLeft]?.floatValue ?? 0,
                eyeBlinkRight: blendShapes[.eyeBlinkRight]?.floatValue ?? 0
            )
        case ControlMode.eyebrows:
            return parseEyebrownMotion(
                browInnerUp: blendShapes[.browInnerUp]?.floatValue ?? 0,
                browDownLeft: blendShapes[.browDownLeft]?.floatValue ?? 0,
                browDownRight: blendShapes[.browDownRight]?.floatValue ?? 0,
                browOuterUpLeft: blendShapes[.browOuterUpLeft]?.floatValue ?? 0,
                browOuterUpRight: blendShapes[.browOuterUpRight]?.floatValue ?? 0
            )
        case ControlMode.custom:
            // do nothing, for now
            return nil
        }
    }
    
    func parseMouthMotion(
        mouthPucker: Float,
        mouthSmileLeft: Float,
        mouthSmileRight: Float,
        mouthLeft: Float,
        mouthRight: Float
    ) -> WheelsVelocity {
        let mouthSmile = (mouthSmileLeft + mouthRight) / 2
        var left: Float = 0, right: Float = 0
        
        if (mouthSmile.isOverThreshold) {
            left = -mouthSmile.normalize
            right = -mouthSmile.normalize
        } else if (mouthPucker.isOverThreshold) {
            let speed = mouthPucker.normalize
            left = speed
            right = speed
        } else {
            left = mouthLeft.normalize
            right = mouthRight.normalize
        }
        
        return WheelsVelocity(vel2: Vel2(left: left, right: right))
    }
    
    func parseEyebrownMotion(
        browInnerUp: Float,
        browDownLeft: Float,
        browDownRight: Float,
        browOuterUpLeft: Float,
        browOuterUpRight: Float
    ) -> WheelsVelocity {
        let left: Float = browDownLeft - browOuterUpLeft,
            right: Float = browDownRight - browOuterUpRight
        
        return WheelsVelocity(vel2: Vel2(left: left, right: right))
    }

    func parseEyeMotion(
        eyeLookInLeft: Float,
        eyeLookInRight: Float,
        eyeLookOutLeft: Float,
        eyeLookOutRight: Float,
        eyeBlinkLeft: Float,
        eyeBlinkRight: Float
    ) -> WheelsVelocity {
        // blink one eye to stop
        // keep it blinked to start movement
        return WheelsVelocity(vel2: Vel2(left: 10.0, right: 10.0))
    }
}
