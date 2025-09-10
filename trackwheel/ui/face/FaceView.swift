//
//  FaceView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 25/02/25.
//

import ARKit
import SwiftUI
import SceneKit

struct FaceView: View {
    @StateObject private var viewModel = FaceViewModel()

    var body: some View {
        ZStack {
            FaceUIView(viewModel: viewModel).edgesIgnoringSafeArea(/*@START_MENU_TOKEN@*/.all/*@END_MENU_TOKEN@*/)
            if viewModel.isViewLoaded {
                OverlayView(viewModel: viewModel)
            } else {
                LoadingView()
            }
        }
        .onDisappear {
            viewModel.emergencyStop()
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
        config.worldAlignment = .camera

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
        var timestamp: Int {
            Int(Date().timeIntervalSince1970 * 1000)
        }

        lazy var rightEyeNode = SCNReferenceNode(named: "eyeGizmo")
        lazy var leftEyeNode = SCNReferenceNode(named: "eyeGizmo")

        init(viewModel: FaceViewModel) {
            self.viewModel = viewModel
        }

        func renderer(_ renderer: SCNSceneRenderer, nodeFor anchor: ARAnchor) -> SCNNode? {
            guard let device = MTLCreateSystemDefaultDevice() else { return nil }
            
            let geometry = ARSCNFaceGeometry(device: device)
            geometry?.firstMaterial?.fillMode = .lines
            geometry?.firstMaterial?.transparency = 0.5
            
            let node = SCNNode(geometry: geometry)
            
            if controlMode == .head {
                addHeadAxis(node: node)
            } else if controlMode == .eyes {
                addEyesAxis(node: node, anchor: anchor)
            }
            
            return node
        }

        func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
            guard let faceAnchor = anchor as? ARFaceAnchor else { return }
//            print("LAB: ARKIT FACE DETECTED - \(String(describing: timestamp))")

            guard let faceMesh = node.geometry as? ARSCNFaceGeometry else { return }
            faceMesh.update(from: faceAnchor.geometry)
            rightEyeNode.simdTransform = faceAnchor.rightEyeTransform
            leftEyeNode.simdTransform = faceAnchor.leftEyeTransform
            
            DispatchQueue.main.async {
                self.viewModel.processFace(from: faceAnchor)
            }
        }
        
        func session(_ session: ARSession, didUpdate frame: ARFrame) {
            DispatchQueue.main.async {
                self.viewModel.isViewLoaded = true
            }

            guard let device = AVCaptureDevice.default(.builtInTrueDepthCamera, for: .video, position: .front) else {
                return
            }

//            do {
//                try device.lockForConfiguration()
//                let iso = device.iso
//                let aperture = device.lensAperture
//                let shutterSpeed = device.exposureDuration
//                device.unlockForConfiguration()
//
//                print("LAB: ISO: \(iso), Aperture: \(aperture), Shutter Speed: \(shutterSpeed.seconds) seconds - \(String(describing: timestamp))")
//            } catch {
//                print("Error accessing camera parameters: \(error)")
//            }
        }
        
        private func addHeadAxis(node: SCNNode) {
            let headNode = SCNReferenceNode(named: "coordinateOrigin")
//            headNode.simdPivot = float4x4(diagonal: [3, 3, 3, 1])
            node.addChildNode(headNode)
        }
        
        private func addEyesAxis(node: SCNNode, anchor: ARAnchor) {
            rightEyeNode.simdPivot = float4x4(diagonal: [3, 3, 3, 1])
            leftEyeNode.simdPivot = float4x4(diagonal: [3, 3, 3, 1])
            node.addChildNode(leftEyeNode)
            node.addChildNode(rightEyeNode)
        }
    }
}

struct OverlayView: View {
    @ObservedObject var viewModel: FaceViewModel
    
    var body: some View {
        VStack {
            Spacer()
            JoystickIndicatorView(
                isMotionActive: viewModel.isMotionActive,
                wheelVelocity: viewModel.lastWheelVelocity
            )
            HStack {
                Spacer()
                VelocityIndicatorView(
                    isMotionActive: viewModel.isMotionActive, 
                    wheelVel: viewModel.lastWheelVelocity,
                    stopAction: { viewModel.emergencyStop() }
                )
                Spacer()
            }
            .padding()
        }
        .padding()
    }
}

struct VelocityIndicatorView: View {
    var isMotionActive: Bool = false
    var wheelVel: WheelsVelocity = WheelsVelocity.zero
    var stopAction: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "figure.roll.runningpace")
                .resizable()
                .scaledToFit()
                .frame(width: 40)
                .foregroundColor(isMotionActive ? .green : .white)

            Spacer()

            Text(String(format: "%.1f", wheelVel.vel2.left))
                .foregroundColor(.white)

            Divider()
                .frame(height: 20)
                .background(.white)

            Text(String(format: "%.1f", wheelVel.vel2.right))
                .foregroundColor(.white)

            Spacer()

            Button(action: stopAction) {
                Image(systemName: "stop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 45)
                    .foregroundColor(isMotionActive ? .red : .white)
            }
        }
        .padding()
        .frame(width: 250, height: 70)
        .background(.black)
        .clipShape(Capsule())
        .shadow(radius: 3)
        .opacity(isMotionActive ? 1 : 0.6)
        .transition(.opacity)
        .animation(.smooth(duration: 0.15), value: isMotionActive)
    }
}

struct JoystickIndicatorView: View {
    var isMotionActive: Bool = false
    var wheelVelocity: WheelsVelocity = WheelsVelocity.zero

    var body: some View {
        let direction = getDirectionFromVel()
        
        HStack {
            Image(systemName: "arrowtriangle.backward.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 40)
                .foregroundColor(.white)
                .opacity(direction == .left ? 1 : 0.5)
            
            VStack {
                Image(systemName: "arrowtriangle.up.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40)
                    .foregroundColor(.white)
                    .opacity(direction == .up ? 1: 0.5)
                Image(systemName: "arrowtriangle.down.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40)
                    .foregroundColor(.white)
                    .opacity(direction == .down ? 1 : 0.5)
            }

            Image(systemName: "arrowtriangle.right.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 40)
                .foregroundColor(.white)
                .opacity(direction == .right ? 1 : 0.5)
        }
        .opacity(isMotionActive ? 0.8 : 0.5)
    }
    
    enum UIDirection {
        case idle
        case left
        case right
        case up
        case down
    }
    
    func getDirectionFromVel() -> UIDirection {
        let vel = wheelVelocity.vel2
        if vel.left < 0 && vel.right > 0 { return .left }
        if vel.right < 0 && vel.left > 0 { return .right }
        if vel.right > 0 && vel.left > 0 { return .up }
        if vel.right < 0 && vel.left < 0 { return .down }
        return .idle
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
