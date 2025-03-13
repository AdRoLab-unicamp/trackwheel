//
//  MotionParser.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 11/03/25.
//

import Foundation
import ARKit

enum ControlMode {
    case mouth
    case eye
    case custom
}

class MotionParser {
    
    private static var controlMode: ControlMode = .mouth
    
    func parseShapesIntoMotion(from blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) -> Velocity {
        switch MotionParser.controlMode {
        case ControlMode.mouth:
            return parseMouthMotion(
                mouthPucker: blendShapes[.mouthPucker]?.floatValue ?? 0,
                mouthSmileLeft: blendShapes[.mouthSmileLeft]?.floatValue ?? 0,
                mouthSmileRight: blendShapes[.mouthSmileRight]?.floatValue ?? 0,
                mouthLeft: blendShapes[.mouthLeft]?.floatValue ?? 0,
                mouthRight: blendShapes[.mouthRight]?.floatValue ?? 0
            )
        case ControlMode.eye:
            return parseEyeMotion()
        case ControlMode.custom:
            return parseEyeMotion()
        }
    }
    
    func parseMouthMotion(mouthPucker: Float, mouthSmileLeft: Float, mouthSmileRight: Float, mouthLeft: Float, mouthRight: Float) -> LinVelocity {
        let mouthSmile = (mouthSmileLeft + mouthRight) / 2
        return LinVelocity(vel: 10.0)
    }
    
    func parseEyeMotion() -> WheelsVelocity {
        return WheelsVelocity(vel2: Vel2(left: 10.0, right: 10.0))
    }
}
