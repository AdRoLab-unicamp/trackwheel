//
//  FaceViewModel.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 24/03/25.
//

import Foundation
import ARKit

class FaceViewModel: ObservableObject {
    @Published var isViewLoaded = false
    @Published var isMotionActive = false
    @Published var lastWheelVelocity = WheelsVelocity(vel2: Vel2(left: 0, right: 0))
    private var canToggleMotion = true
    private var lastIssuedCommandTime = Date()
    private let requestTimeInterval = -Prefs.requestInterval

    private let motionParser = MotionParser()
    private let motionRequester = MotionRequester()
    
    init() {
        if (!isViewLoaded) {
            motionRequester.sendStop()
        }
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
                lastWheelVelocity = WheelsVelocity.zero
                motionRequester.sendStop()
            }
            playSoundFeeback(active: isMotionActive)
//            playSounds()
        }

        if isMotionActive {
            let vel = motionParser.parseIntoMotion(faceAnchor: faceAnchor)
            lastWheelVelocity = vel
            if lastIssuedCommandTime.timeIntervalSinceNow <= requestTimeInterval {
                print("request...")
                lastIssuedCommandTime = Date()
                motionRequester.sendWheelVelocity(vel: vel)
            }
        }
    }
    
    func playSoundFeeback(active: Bool) {
        DispatchQueue.main.async {
            AudioServicesPlaySystemSound(active ? 1115 : 1116)
        }
    }
    
    func emergencyStop() {
        print("emergency stop!")
        isMotionActive = false
        lastWheelVelocity = WheelsVelocity.zero
        motionRequester.sendStop()
    }
}
