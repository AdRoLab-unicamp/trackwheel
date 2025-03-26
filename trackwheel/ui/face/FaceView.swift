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
    @StateObject private var viewModel = FaceViewModel()

    var body: some View {
        FaceUIView(viewModel: viewModel).edgesIgnoringSafeArea(/*@START_MENU_TOKEN@*/.all/*@END_MENU_TOKEN@*/)
    }
}

struct FaceUIView: UIViewRepresentable {
    @ObservedObject var viewModel: FaceViewModel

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

    static func dismantleUIView(_ uiView: ARSCNView, coordinator: Coordinator) {
        uiView.session.pause()
    }

    func makeCoordinator() -> Coordinator { Coordinator(viewModel: viewModel) }

    class Coordinator: NSObject, ARSCNViewDelegate {
        let viewModel: FaceViewModel

        init(viewModel: FaceViewModel) {
            self.viewModel = viewModel
        }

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
            viewModel.processShapes(from: faceAnchor.blendShapes)
        }
    }
}

#Preview {
    FaceView()
}
