//
//  FaceView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 25/02/25.
//

import ARKit
import RealityKit
import SwiftUI

struct FaceView : View {
    var body: some View {
        FaceUIView().edgesIgnoringSafeArea(/*@START_MENU_TOKEN@*/.all/*@END_MENU_TOKEN@*/)
    }
}

struct FaceUIView: UIViewRepresentable {
    func makeUIView(context: Context) -> ARSCNView {
        let config = ARFaceTrackingConfiguration()
        config.isLightEstimationEnabled = true

        let view = ARSCNView(frame: .zero)
        view.session = ARSession()
        view.session.run(config)
        view.delegate = context.coordinator
        view.scene = SCNScene()
        
        return view
    }
    
    func updateUIView(_ uiView: ARSCNView, context: Context) {
        // Empty implementation
    }
    
    func makeCoordinator() -> Coordinator { Coordinator() }
    
    class Coordinator: NSObject, ARSCNViewDelegate {
        func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
            guard let device = MTLCreateSystemDefaultDevice() else { return nil }
            
            let geometry = ARSCNFaceGeometry(device: device)
            geometry?.firstMaterial?.fillMode = .lines
            
            return SCNNode(geometry: geometry)
        }
        
        func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
            guard let faceAnchor = anchor as? ARFaceAnchor,
                  let faceMesh = node.geometry as? ARSCNFaceGeometry else { return }
            
            faceMesh.update(from: faceAnchor.geometry)
            let eyeShape = faceAnchor.blendShapes[.eyeBlinkRight]
            print("Blink right: \(String(describing: eyeShape))")
        }
    }
}

#Preview {
    FaceView()
}
