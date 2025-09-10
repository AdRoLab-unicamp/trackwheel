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
    var isUnderThreshold: Bool { self < detectionThreshold }
    var normalize: Float { ((abs(self) < detectionThreshold ? 0 : self) * maxWheelVelocity).clamp(to: -maxWheelVelocity...maxWheelVelocity) }
    func clamp(to range: ClosedRange<Float>) -> Float { return max(range.lowerBound, min(self, range.upperBound)) }
}

class MotionParser {
    
    private var pivotTransform: simd_float3x3? = nil

    func isToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        switch Prefs.controlMode {
        case .mouth: return isMouthToggleGesture(blendShapes: blendShapes)
        case .eyes: return isBlinkToggleGesture(blendShapes: blendShapes)
        case .head: return isMouthToggleGesture(blendShapes: blendShapes)
        case .custom: return getShapeValueForGesture(gesture: Prefs.getGestureForPref(key: Prefs.keyToggle), shapes: blendShapes).isOverThreshold
        }
    }
    
    func onToggleMotion(faceAnchor: ARFaceAnchor, isActive: Bool) {
        if Prefs.controlMode == .head {
            pivotTransform = isActive ? faceAnchor.currentHeadTransform : nil
        }
    }
    
    func isMouthToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        return blendShapes[.jawOpen].floatOrZero.isOverThreshold
    }

    func isBlinkToggleGesture(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Bool {
        let eyeBlinkLeft = blendShapes[.eyeBlinkLeft].floatOrZero.isOverThreshold
        let eyeBlinkRight = blendShapes[.eyeBlinkRight].floatOrZero.isUnderThreshold
        return eyeBlinkLeft && eyeBlinkRight
    }

    func parseIntoMotion(faceAnchor: ARFaceAnchor) -> WheelsVelocity {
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
    
    private func getShapeValueForGesture(gesture: CustomGesture, shapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Float {
        return switch gesture {
        case .none: 0.0
        case .jawOpen: shapes[.jawOpen].floatOrZero
        case .mouthLeft: shapes[.mouthRight].floatOrZero
        case .mouthRight: shapes[.mouthLeft].floatOrZero
        case .mouthPucker: shapes[.mouthPucker].floatOrZero
        case .smile: (shapes[.mouthSmileLeft].floatOrZero + shapes[.mouthSmileRight].floatOrZero) / 2
        case .eyeLookUp: shapes[.eyeLookUpLeft].floatOrZero
        case .eyeLookDown: shapes[.eyeLookDownLeft].floatOrZero
        case .eyeLookLeft: shapes[.eyeLookOutLeft].floatOrZero
        case .eyeLookRight: shapes[.eyeLookOutRight].floatOrZero
        case .eyeBlinkLeft: shapes[.eyeBlinkRight].floatOrZero
        case .eyeBlinkRight: shapes[.eyeBlinkLeft].floatOrZero
        case .browsRaise: (shapes[.browInnerUp].floatOrZero + shapes[.browOuterUpLeft].floatOrZero + shapes[.browOuterUpRight].floatOrZero) / 3
        case .browsLower: (shapes[.browDownLeft].floatOrZero + shapes[.browDownRight].floatOrZero) / 2
        }
    }

    private func parseMouthMotion(
        mouthPucker: Float,
        mouthSmileLeft: Float,
        mouthSmileRight: Float,
        mouthLeft: Float,
        mouthRight: Float
    ) -> WheelsVelocity {
        let smile = (mouthSmileLeft + mouthSmileRight) / 2,
            left = mouthLeft - mouthRight,
            right = mouthRight - mouthLeft,
            velLeft = smile > mouthPucker ? -smile : mouthPucker > abs(left) ? mouthPucker : left,
            velRight = smile > mouthPucker ? -smile : mouthPucker > abs(right) ? mouthPucker : right

        return WheelsVelocity(vel2: Vel2(left: velLeft.normalize, right: velRight.normalize))
    }

    private func parseEyeMotion(
        eyeLookInLeft: Float,
        eyeLookInRight: Float,
        eyeLookOutLeft: Float,
        eyeLookOutRight: Float,
        browDownLeft: Float,
        browDownRight: Float,
        browOuterUpLeft: Float,
        browOuterUpRight: Float
    ) -> WheelsVelocity {
        var left = (eyeLookOutLeft + eyeLookInRight) / 2,
            right = (eyeLookOutRight + eyeLookInLeft) / 2
            
        let forward = (browDownLeft + browDownRight) / 2,
            backward = -((browOuterUpLeft + browOuterUpRight) / 2),
            vel = forward + backward
        
        left = left > right ? left : -right
        right = right > left ? right : -left
        
        if abs(vel) > abs(left) && abs(vel) > abs(right) {
            left = vel
            right = vel
        }
        
        return WheelsVelocity(vel2: Vel2(left: left.normalize, right: right.normalize))
    }
    
    private func parseHeadMotion(faceAnchor: ARFaceAnchor) -> WheelsVelocity {
        guard pivotTransform != nil else { return WheelsVelocity.zero }

        let diffMat = faceAnchor.currentHeadTransform * simd_inverse(pivotTransform!)

        let pitch = atan2(-diffMat[2][0], sqrt(diffMat[2][1] * diffMat[2][1] + diffMat[2][2] * diffMat[2][2])) * 2
        let yaw = -atan2(diffMat[2][1], diffMat[2][2]) * 2
        let roll = atan2(diffMat[1][0], diffMat[0][0])
        
        let moreYawThanRoll = abs(yaw) > abs(roll)
        var left = moreYawThanRoll ? -yaw : roll
        var right = moreYawThanRoll ? yaw : -roll
        
        if abs(pitch) > abs(left) && abs(pitch) > abs(right) {
            left = pitch
            right = pitch
        }
        
        return WheelsVelocity(vel2: Vel2(left: left.normalize, right: right.normalize))
    }
    
    private func parseCustomMotion(blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> WheelsVelocity {
        let forward = getShapeValueForGesture(gesture: Prefs.getGestureForPref(key: Prefs.keyForward), shapes: blendShapes)
        let backward = getShapeValueForGesture(gesture: Prefs.getGestureForPref(key: Prefs.keyBackward), shapes: blendShapes)
        let steerLeft = getShapeValueForGesture(gesture: Prefs.getGestureForPref(key: Prefs.keySteerLeft), shapes: blendShapes)
        let steerRight = getShapeValueForGesture(gesture: Prefs.getGestureForPref(key: Prefs.keySteerRight), shapes: blendShapes)
        
        if forward >= backward && forward >= steerLeft && forward >= steerRight {
            return WheelsVelocity(vel2: Vel2(left: forward.normalize, right: forward.normalize))
        }
        if backward >= forward && backward >= steerLeft && backward >= steerRight {
            return WheelsVelocity(vel2: Vel2(left: -backward.normalize, right: -backward.normalize))
        }
        if steerLeft >= forward && steerLeft >= backward && steerLeft >= steerRight {
            return WheelsVelocity(vel2: Vel2(left: -steerLeft.normalize, right: steerLeft.normalize))
        }
        if steerRight >= forward && steerRight >= backward && steerRight >= steerLeft {
            return WheelsVelocity(vel2: Vel2(left: steerRight.normalize, right: -steerRight.normalize))
        }

        return WheelsVelocity(vel2: Vel2(left: 0, right: 0))
    }
}
