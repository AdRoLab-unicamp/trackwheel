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
        ZStack {
            FaceUIView(viewModel: viewModel).edgesIgnoringSafeArea(/*@START_MENU_TOKEN@*/.all/*@END_MENU_TOKEN@*/)
            if (viewModel.isViewLoaded) {
                OverlayView(viewModel: viewModel)
            } else {
                LoadingView()
            }
        }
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
        view.scene = SCNScene()
        view.delegate = context.coordinator
        view.session.delegate = context.coordinator
        view.session.run(config, options: [.resetTracking, .removeExistingAnchors])
        
        return view
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        // Empty implementation
    }

    static func dismantleUIView(_ uiView: ARSCNView, coordinator: Coordinator) {
        uiView.session.pause()
    }

    func makeCoordinator() -> Coordinator { Coordinator(viewModel: viewModel) }

    class Coordinator: NSObject, ARSCNViewDelegate, ARSessionDelegate {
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
            DispatchQueue.main.async {
                self.viewModel.processFace(from: faceAnchor)
            }
        }
        
        func session(_ session: ARSession, didUpdate frame: ARFrame) {
            DispatchQueue.main.async {
                self.viewModel.isViewLoaded = true
            }
        }
        
        private func addHeadAxis(node: SCNNode) {
            let headNode = SCNReferenceNode(named: "headPointer")
            headNode.simdPivot = float4x4(diagonal: [3, 3, 3, 1])
            node.addChildNode(headNode)
        }
    }
}

struct OverlayView: View {
    @ObservedObject var viewModel: FaceViewModel
    
    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()

                if viewModel.isMotionActive {
                    Button(action: { viewModel.emergencyStop() }) {
                        Image(systemName: "stop.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.white)
                            .padding(20)
                            .frame(width: 60, height: 60)
                            .background(.red)
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                }

                Image(systemName: "figure.roll.runningpace")
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.white)
                    .padding(12)
                    .frame(width: 60, height: 60)
                    .background(viewModel.isMotionActive ? .green : .gray)
                    .clipShape(Circle())
                    .shadow(radius: 4)
                
                HStack {
                    Image(systemName: "tachometer")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.white)
                        .padding(20)
                        .frame(width: 60, height: 60)
    
                    Text(String(format:"Speed: L: %.2f R: %.2f", viewModel.lastWheelVelocity.vel2.left, viewModel.lastWheelVelocity.vel2.right))
                        .padding()
                        .background(.black)
                        .foregroundColor(.white)
                }
                .background(.black)
                .shadow(radius: 4)
    
            }
        }
        .padding()
    }
}

struct LoadingView: View {
    var body: some View {
        VStack {
            ProgressView("Loading…")
                .progressViewStyle(CircularProgressViewStyle())
                .padding()
        }
    }
}


#Preview {
    FaceView()
}
