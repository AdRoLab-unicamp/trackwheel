//
//  FaceViewModel.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 24/03/25.
//

import Foundation
import ARKit

private let requestTimeInterval = -0.5

class FaceViewModel: ObservableObject {
    private var isMotionActive = false
    private var canToggleMotion = true
    private var lastIssuedCommandTime = Date()

    private let motionParser = MotionParser()
    private let motionRequester = MotionRequester()
    
    init() {
        // TODO: cancel this after view is loaded to avoid bugs of it being called after
        motionRequester.sendStop()
    }

    func processFace(from faceAnchor: ARFaceAnchor) {
        let isToggleGesture = motionParser.isToggleGesture(blendShapes: faceAnchor.blendShapes)

        if !isToggleGesture {
            canToggleMotion = true
        }

        if (isToggleGesture && canToggleMotion) {
            isMotionActive = !isMotionActive
            motionParser.onToggleMotion(faceAnchor: faceAnchor, isActive: isMotionActive)
            print("toggling motion: \(isMotionActive)")
            canToggleMotion = false
            if (!isMotionActive) {
                print("stop")
//                 motionRequester.sendStop()
            }
        }

        if isMotionActive && lastIssuedCommandTime.timeIntervalSinceNow <= requestTimeInterval {
            lastIssuedCommandTime = Date()
            if let vel = motionParser.parseIntoMotion(faceAnchor: faceAnchor) {
//                motionRequester.sendWheelVelocity(vel: vel)
                print(vel)
            }
        }
    }
}
