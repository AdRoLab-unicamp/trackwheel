//
//  MotionParser.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 11/03/25.
//

import Foundation
import ARKit

class MotionParser {
    
    private var blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber] = [:]
    
    func setBlendShapes(from blendShapes: [ARFaceAnchor.BlendShapeLocation : NSNumber]) {
        self.blendShapes = blendShapes
    }
}
