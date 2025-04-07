//
//  MotionParser.swift
//  trackwheel
//
//  Created by Lucas Monteiro
//

import Foundation
import ARKit
import simd

private let motionThreshold: Float = 0.8
private let detectionThreshold: Float = 0.3
private var maxWheelVelocity: Float { Prefs.maxVelocity }

private extension Float {
    var isOverThreshold: Bool { self >= motionThreshold }
    var normalize: Float { ((abs(self) < detectionThreshold ? 0 : self) * maxWheelVelocity).clamp(to: -maxWheelVelocity...maxWheelVelocity) }
    func clamp(to range: ClosedRange<Float>) -> Float { return max(range.lowerBound, min(self, range.upperBound)) }
}

class MotionParser {

    func isToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        switch Prefs.controlMode {
        case .mouth: return isMouthToggleGesture(blendShapes: blendShapes)
        case .eyes: return isBlinkToggleGesture(blendShapes: blendShapes)
        case .head: return isMouthToggleGesture(blendShapes: blendShapes)
        case .custom: return getShapeValueFromPref(pref: Prefs.getMotionGesture(key: Prefs.keyToggle), shapes: blendShapes).isOverThreshold
        }
    }
    
    func onToggleMotion(faceAnchor: ARFaceAnchor, isActive: Bool) {
        pivotTransform = isActive ? faceAnchor.currentHeadTransform : nil
    }
    
    func isMouthToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        return blendShapes[.jawOpen]?.floatValue.isOverThreshold ?? false
    }

    func isBlinkToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        let eyeBlinkLeft = blendShapes[.eyeBlinkLeft].floatOrZero > 0.9
        let eyeBlinkRight = (blendShapes[.eyeBlinkRight]?.floatValue ?? 1) < 0.2
        return eyeBlinkLeft && eyeBlinkRight
    }
    
    func getShapeValueFromPref(pref: CustomGesture, shapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Float {
        return switch pref {
        case .none: 0.0
        case .jawOpen: shapes[.jawOpen].floatOrZero
        case .mouthLeft: shapes[.mouthLeft].floatOrZero
        case .mouthRight: shapes[.mouthRight].floatOrZero
        case .mouthPucker: shapes[.mouthPucker].floatOrZero
        case .smile: (shapes[.mouthSmileLeft].floatOrZero + shapes[.mouthSmileRight].floatOrZero) / 2
        case .eyeLookUp: shapes[.eyeLookUpLeft].floatOrZero
        case .eyeLookDown: shapes[.eyeLookDownLeft].floatOrZero
        case .eyeLookLeft: shapes[.eyeLookOutLeft].floatOrZero
        case .eyeLookRight: shapes[.eyeLookOutRight].floatOrZero
        case .eyeBlinkLeft: shapes[.eyeBlinkLeft].floatOrZero
        case .eyeBlinkRight: shapes[.eyeBlinkRight].floatOrZero
        case .browsRaise: (shapes[.browInnerUp].floatOrZero + shapes[.browOuterUpLeft].floatOrZero + shapes[.browOuterUpRight].floatOrZero) / 3
        case .browsLower: (shapes[.browDownLeft].floatOrZero + shapes[.browDownRight].floatOrZero) / 2
        }
    }

    func parseIntoMotion(faceAnchor: ARFaceAnchor) -> WheelsVelocity? {
        switch Prefs.controlMode {
        case ControlMode.mouth:
            return parseMouthMotion(
                mouthPucker: faceAnchor.blendShapes[.mouthPucker].floatOrZero,
                mouthSmileLeft: faceAnchor.blendShapes[.mouthSmileLeft].floatOrZero,
                mouthSmileRight: faceAnchor.blendShapes[.mouthSmileRight].floatOrZero,
                mouthLeft: faceAnchor.blendShapes[.mouthLeft].floatOrZero,
                mouthRight: faceAnchor.blendShapes[.mouthRight].floatOrZero
            )
        case ControlMode.eyes:
            return parseEyeMotion(
                eyeLookInLeft: faceAnchor.blendShapes[.eyeLookInLeft].floatOrZero,
                eyeLookInRight: faceAnchor.blendShapes[.eyeLookInRight].floatOrZero,
                eyeLookOutLeft: faceAnchor.blendShapes[.eyeLookOutLeft].floatOrZero,
                eyeLookOutRight: faceAnchor.blendShapes[.eyeLookOutRight].floatOrZero,
                eyeBlinkLeft: faceAnchor.blendShapes[.eyeBlinkLeft].floatOrZero,
                eyeBlinkRight: faceAnchor.blendShapes[.eyeBlinkRight].floatOrZero,
                browDownLeft: faceAnchor.blendShapes[.browDownLeft].floatOrZero,
                browDownRight: faceAnchor.blendShapes[.browDownRight].floatOrZero,
                browOuterUpLeft: faceAnchor.blendShapes[.browOuterUpLeft].floatOrZero,
                browOuterUpRight: faceAnchor.blendShapes[.browOuterUpRight].floatOrZero
            )
        case ControlMode.head:
            return parseHeadMotion(faceAnchor: faceAnchor)
        case ControlMode.custom:
            return parseCustomMotion(blendShapes: faceAnchor.blendShapes)
        }
    }

    private func parseMouthMotion(
        mouthPucker: Float,
        mouthSmileLeft: Float,
        mouthSmileRight: Float,
        mouthLeft: Float,
        mouthRight: Float
    ) -> WheelsVelocity {
        let left = -mouthSmileLeft + mouthLeft + mouthPucker
        let right = -mouthSmileRight + mouthRight + mouthPucker
        return WheelsVelocity(vel2: Vel2(left: left.normalize, right: right.normalize))
    }

    private func parseMouthMotionOld(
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

    private func parseEyeMotion(
        eyeLookInLeft: Float,
        eyeLookInRight: Float,
        eyeLookOutLeft: Float,
        eyeLookOutRight: Float,
        eyeBlinkLeft: Float,
        eyeBlinkRight: Float,
        browDownLeft: Float,
        browDownRight: Float,
        browOuterUpLeft: Float,
        browOuterUpRight: Float
    ) -> WheelsVelocity {
        let left = (eyeLookOutLeft + eyeLookInRight) / 2,
            right = (eyeLookOutRight + eyeLookInLeft) / 2,
            forward = (browDownLeft + browDownRight) / 2,
            backward = -((browOuterUpLeft + browOuterUpRight) / 2)
        let vel = forward + backward
        return WheelsVelocity(vel2: Vel2(left: (left * vel).normalize, right: (right * vel).normalize))
    }
    
    private func parseCustomMotion(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> WheelsVelocity {
        let forward = getShapeValueFromPref(pref: Prefs.getMotionGesture(key: Prefs.keyForward), shapes: blendShapes)
        if forward.isOverThreshold { return WheelsVelocity(vel2: Vel2(left: forward.normalize, right: forward.normalize)) }

        let backward = getShapeValueFromPref(pref: Prefs.getMotionGesture(key: Prefs.keyBackward), shapes: blendShapes)
        if backward.isOverThreshold { return WheelsVelocity(vel2: Vel2(left: -backward.normalize, right: -backward.normalize)) }

        let steerLeft = getShapeValueFromPref(pref: Prefs.getMotionGesture(key: Prefs.keySteerLeft), shapes: blendShapes)
        if steerLeft.isOverThreshold { return WheelsVelocity(vel2: Vel2(left: -steerLeft.normalize, right: steerLeft.normalize)) }

        let steerRight = getShapeValueFromPref(pref: Prefs.getMotionGesture(key: Prefs.keySteerRight), shapes: blendShapes)
        if steerRight.isOverThreshold { return WheelsVelocity(vel2: Vel2(left: steerRight.normalize, right: -steerRight.normalize)) }

        return WheelsVelocity(vel2: Vel2(left: 0, right: 0))
    }
    
    var pivotTransform: simd_float3x3? = nil
    
    private func parseHeadMotion(faceAnchor: ARFaceAnchor) -> WheelsVelocity {
        guard pivotTransform != nil else { return WheelsVelocity.zero }

        let diffMat = faceAnchor.currentHeadTransform * simd_inverse(pivotTransform!)

        let pitch = atan2(diffMat[2][1], diffMat[2][2])
        let yaw = atan2(-diffMat[2][0], sqrt(diffMat[2][1] * diffMat[2][1] + diffMat[2][2] * diffMat[2][2]))
//        let roll = atan2(diffMat[1][0], diffMat[0][0])
        
        var left = -yaw
        var right = yaw
        
        if abs(pitch) > abs(left) && abs(pitch) > abs(right) {
            left = pitch
            right = pitch
        }
        
//        print(String(format: "yaw: %.2f - pitch: %.2f | left: %.2f - right: %.2f", yaw, pitch, left, right))
        
        return WheelsVelocity(vel2: Vel2(left: left.normalize, right: right.normalize))
    }
}
