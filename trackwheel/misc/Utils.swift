//
//  Utils.swift
//  trackwheel
//
//  Created by Lucas Monteiro.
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

func checkWheelchairConnected(callback: @escaping (Bool) -> Void) {
//    let req = Bool.random() ? URLRequest(url: URL(string: "http://192.168.0.2:8080/")!) : URLRequest(url: URL(string: "https://mock.httpstatus.io/200")!)
    let req = URLRequest(url: URL(string: "http://192.168.0.2:8080/")!)
    URLSession.shared.dataTask(with: req) { data, res, error in
        callback((res as? HTTPURLResponse)?.statusCode == 200)
        if let error = error {
            print("wheelchair connection error: \(error.localizedDescription)")
        }
    }.resume()
}
