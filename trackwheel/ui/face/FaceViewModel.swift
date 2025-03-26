//
//  FaceViewModel.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 24/03/25.
//

import Foundation
import ARKit

private let requestTimeInterval = -1.0

class FaceViewModel: ObservableObject {
    private var isMotionActive = false
    private var canToggleMotion = true
    private var lastIssuedCommandTime = Date()

    private let motionParser = MotionParser()
    private let motionRequester = MotionRequester()

    func processShapes(from blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) {
        let isToggleGesture = motionParser.isToggleGesture(blendShapes: blendShapes)

        if !isToggleGesture {
            canToggleMotion = true
        }

        if (isToggleGesture && canToggleMotion) {
            isMotionActive = !isMotionActive
            print("toggling motion: \(isMotionActive)")
            canToggleMotion = false
        }

        if isMotionActive && lastIssuedCommandTime.timeIntervalSinceNow <= requestTimeInterval {
            lastIssuedCommandTime = Date()
            print("sending request...")

//            let eyeBlinkLeft = blendShapes[.eyeBlinkLeft]?.floatValue
//            let rightEyeBlink = blendShapes[.eyeBlinkRight]?.floatValue
//
//            print("eyeBlinkLeft \(eyeBlinkLeft)")
//            print("-")
        }
    }
}
