//
//  Utils.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 30/03/25.
//

import Foundation
import SceneKit
import ARKit
import simd

extension SCNReferenceNode {
    convenience init(named resourceName: String, loadImmediately: Bool = true) {
        let url = Bundle.main.url(forResource: resourceName, withExtension: "scn", subdirectory: "Models.scnassets")!
        self.init(url: url)!
        if loadImmediately {
            self.load()
        }
    }
}

extension Optional where Wrapped == NSNumber {
    var floatOrZero: Float {
        return self?.floatValue ?? 0
    }
}

extension ARFaceAnchor {
    var currentHeadTransform: simd_float3x3 {
        return simd_float3x3(
            normalize(simd_float3(self.transform.columns.0.x, self.transform.columns.0.y, self.transform.columns.0.z)),
            normalize(simd_float3(self.transform.columns.1.x, self.transform.columns.1.y, self.transform.columns.1.z)),
            normalize(simd_float3(self.transform.columns.2.x, self.transform.columns.2.y, self.transform.columns.2.z))
        )
    }
}
