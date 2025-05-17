import SwiftUI
import AVFoundation
import Vision

struct VisionView: UIViewRepresentable {
    func makeUIView(context: Context) -> CameraUIView {
        let view = CameraUIView()
        context.coordinator.setup(view: view)
        return view
    }

    func updateUIView(_ uiView: CameraUIView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {
        private let session = AVCaptureSession()
        private let queue = DispatchQueue(label: "visionQueue")
        private var previewLayer: AVCaptureVideoPreviewLayer!
        private var overlay = CAShapeLayer()

        func setup(view: CameraUIView) {
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device) else { return }

            session.beginConfiguration()
            session.sessionPreset = .high
            if session.canAddInput(input) { session.addInput(input) }

            let output = AVCaptureVideoDataOutput()
            output.setSampleBufferDelegate(self, queue: queue)
            if session.canAddOutput(output) { session.addOutput(output) }
            session.commitConfiguration()

            previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer.videoGravity = .resizeAspectFill
            previewLayer.frame = view.bounds
            view.layer.addSublayer(previewLayer)

            overlay.frame = view.bounds
            overlay.strokeColor = UIColor.red.cgColor
            overlay.fillColor = UIColor.red.cgColor
            overlay.lineWidth = 1
            view.layer.addSublayer(overlay)

            view.onLayout = { [weak self, weak view] in
                guard let self = self, let view = view else { return }
                self.previewLayer.frame = view.bounds
                self.overlay.frame = view.bounds
            }

            DispatchQueue.main.async {
                self.session.startRunning()
            }

            if let connection = previewLayer.connection, connection.isVideoOrientationSupported {
                connection.videoOrientation = .portrait
            }
        }

        func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
            guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

            let request = VNDetectFaceLandmarksRequest { [weak self] request, _ in
                guard let self = self,
                      let result = request.results?.first as? VNFaceObservation,
                      let landmarks = result.landmarks else { return }

                DispatchQueue.main.async {
                    self.drawLandmarks(landmarks, in: result)
                }
            }

            let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
            try? handler.perform([request])
        }

        func drawLandmarks(_ landmarks: VNFaceLandmarks2D, in obs: VNFaceObservation) {
            let path = UIBezierPath()

            func draw(_ region: VNFaceLandmarkRegion2D?) {
                guard let region = region else { return }
                for point in region.normalizedPoints {
                    let x = obs.boundingBox.origin.x + point.x * obs.boundingBox.width
                    let y = obs.boundingBox.origin.y + point.y * obs.boundingBox.height
                    let pt = CGPoint(x: x, y: 1 - y)
                    let converted = previewLayer.layerPointConverted(fromCaptureDevicePoint: pt)
                    path.move(to: converted)
                    path.addArc(withCenter: converted, radius: 2, startAngle: 0, endAngle: .pi * 2, clockwise: true)
                }
            }

            draw(landmarks.faceContour)
            draw(landmarks.leftEye)
            draw(landmarks.rightEye)
            draw(landmarks.nose)
            draw(landmarks.outerLips)
            draw(landmarks.innerLips)

            overlay.path = path.cgPath
        }
    }
}

class CameraUIView: UIView {
    var onLayout: (() -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayout?()
    }
}
