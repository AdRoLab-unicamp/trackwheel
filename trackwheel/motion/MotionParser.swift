//
//  MotionParser.swift
//  trackwheel
//
//  Created by Lucas Monteiro
//

import Foundation
import ARKit

private let motionThreshold: Float = 0.8
private let maxWheelVelocity: Float = 30

private extension Float {
    var isOverThreshold: Bool { self >= motionThreshold }
    var normalize: Float { self * maxWheelVelocity }
    var normalizeOverThreshold: Float { (1 - self) * maxWheelVelocity }
}

class MotionParser {

    private static var isMotionActive = false
    private static var canToggle = true

    func isToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        switch Prefs.controlMode {
        case ControlMode.mouth: return blendShapes[.jawOpen]?.floatValue.isOverThreshold ?? false
        case ControlMode.eyes: return isBlinkToggleGesture(blendShapes: blendShapes)
        case ControlMode.eyebrows: return isBlinkToggleGesture(blendShapes: blendShapes)
        case ControlMode.custom: return getShapeValueFromPref(pref: Prefs.getMotionGesture(key: Prefs.keyToggle), shapes: blendShapes).isOverThreshold
        }
    }

    func isBlinkToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        let eyeBlinkLeft = blendShapes[.eyeBlinkLeft]?.floatValue.isOverThreshold ?? false
        let eyeBlinkRight = (blendShapes[.eyeBlinkRight]?.floatValue ?? 1) < 0.3
        return eyeBlinkLeft && eyeBlinkRight
    }
    
    func getShapeValueFromPref(pref: CustomGesture, shapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Float {
        return switch pref {
        case .none: 0.0
        case .jawOpen: shapes[.jawOpen]?.floatValue ?? 0
        case .mouthLeft: shapes[.mouthLeft]?.floatValue ?? 0
        case .mouthRight: shapes[.mouthRight]?.floatValue ?? 0
        case .mouthPucker: shapes[.mouthPucker]?.floatValue ?? 0
        case .smile: ((shapes[.mouthSmileLeft]?.floatValue ?? 0) + (shapes[.mouthSmileRight]?.floatValue ?? 0)) / 2
        case .eyeLookUp: shapes[.eyeLookUpLeft]?.floatValue ?? 0
        case .eyeLookDown: shapes[.eyeLookDownLeft]?.floatValue ?? 0
        case .eyeLookLeft: shapes[.eyeLookOutLeft]?.floatValue ?? 0
        case .eyeLookRight: shapes[.eyeLookOutRight]?.floatValue ?? 0
        case .eyeBlinkLeft: shapes[.eyeBlinkLeft]?.floatValue ?? 0
        case .eyeBlinkRight: shapes[.eyeBlinkRight]?.floatValue ?? 0
        case .browUpLeft: shapes[.browOuterUpLeft]?.floatValue ?? 0
        case .browUpRight: shapes[.browOuterUpRight]?.floatValue ?? 0
        case .browDownLeft: shapes[.browDownLeft]?.floatValue ?? 0
        case .browDownRight: shapes[.browDownRight]?.floatValue ?? 0
        }
    }

    func parseShapesIntoMotion(from blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> WheelsVelocity? {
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

        switch Prefs.controlMode {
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

    private func parseMouthMotion(
        mouthPucker: Float,
        mouthSmileLeft: Float,
        mouthSmileRight: Float,
        mouthLeft: Float,
        mouthRight: Float
    ) -> WheelsVelocity {
        let mouthSmile = (mouthSmileLeft + mouthSmileRight) / 2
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

    private func parseEyebrownMotion(
        browDownLeft: Float,
        browDownRight: Float,
        browOuterUpLeft: Float,
        browOuterUpRight: Float
    ) -> WheelsVelocity {
        let left: Float = browDownLeft - browOuterUpLeft,
            right: Float = browDownRight - browOuterUpRight
        // needs fixing on steering
        return WheelsVelocity(vel2: Vel2(left: left, right: right))
    }

    private func parseEyeMotion(
        eyeLookInLeft: Float,
        eyeLookInRight: Float,
        eyeLookOutLeft: Float,
        eyeLookOutRight: Float,
        eyeBlinkLeft: Float,
        eyeBlinkRight: Float
    ) -> WheelsVelocity {
        let left: Float = (eyeLookOutLeft + eyeLookInRight) / 2,
            right: Float = (eyeLookOutRight + eyeLookInLeft) / 2
        return WheelsVelocity(vel2: Vel2(left: left.normalize, right: right.normalize))
    }
}
