//
//  FaceView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 25/02/25.
//

import ARKit
import SwiftUI
import SceneKit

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
        config.maximumNumberOfTrackedFaces = 1
        config.isWorldTrackingEnabled = false

        let view = ARSCNView(frame: .zero)
        view.session = ARSession()
        view.session.run(config, options: [.resetTracking, .removeExistingAnchors])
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
        let controlMode = Prefs.controlMode

        init(viewModel: FaceViewModel) {
            self.viewModel = viewModel
        }

        func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
            guard let device = MTLCreateSystemDefaultDevice() else { return nil }
            
            let geometry = ARSCNFaceGeometry(device: device)
            geometry?.firstMaterial?.fillMode = .lines
            
            let node = SCNNode(geometry: geometry)
            
            if controlMode == .head {
                addHeadAxis(node: node)
            }
            
            return node
        }

        func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
            guard let faceAnchor = anchor as? ARFaceAnchor,
                  let faceMesh = node.geometry as? ARSCNFaceGeometry else { return }

            faceMesh.update(from: faceAnchor.geometry)
            viewModel.processFace(from: faceAnchor)
        }
        
        private func addHeadAxis(node: SCNNode) {
            let headNode = SCNReferenceNode(named: "headPointer")
            headNode.simdPivot = float4x4(diagonal: [3, 3, 3, 1])
            node.addChildNode(headNode)
        }
    }
}

#Preview {
    FaceView()
}
