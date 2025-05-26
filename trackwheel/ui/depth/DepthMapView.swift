import SwiftUI
import AVFoundation
import CoreImage
import CoreImage.CIFilterBuiltins

struct DepthMapView: View {
    @State private var clippedMin: Float = 0.2
    @State private var clippedMax: Float = 1.2

    var body: some View {
        ZStack(alignment: .bottom) {
            DepthMapController(clippedMin: clippedMin, clippedMax: clippedMax)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 12) {
                Text("Min. Clipping: \(String(format: "%.2f", clippedMin))")
                Slider(value: $clippedMin, in: 0...clippedMax - 0.1)

                Text("Max. Clipping: \(String(format: "%.2f", clippedMax))")
                Slider(value: $clippedMax, in: clippedMin + 0.1...2.0)
            }
            .padding()
            .background(Color.black.opacity(0.6))
            .cornerRadius(10)
            .padding()
        }
    }
}

struct DepthMapController: UIViewControllerRepresentable {
    var clippedMin: Float
    var clippedMax: Float

    func makeUIViewController(context: Context) -> CameraViewController {
        let controller = CameraViewController()
        controller.clippedMin = clippedMin
        controller.clippedMax = clippedMax
        return controller
    }

    func updateUIViewController(_ uiViewController: CameraViewController, context: Context) {
        uiViewController.clippedMin = clippedMin
        uiViewController.clippedMax = clippedMax
    }
}


final class CameraViewController: UIViewController, AVCaptureDepthDataOutputDelegate {
    private let session = AVCaptureSession()
    private var previewLayer: CALayer!
    private let depthOutput = AVCaptureDepthDataOutput()
    private var imageView = UIImageView()
    
    var clippedMin: Float = 0.2
    var clippedMax: Float = 1.2
    var onUpdateDepthRange: ((Float, Float) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
        imageView.frame = view.bounds
        imageView.contentMode = .scaleAspectFit
        view.layer.addSublayer(imageView.layer)
    }

    private func setupCamera() {
        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(.builtInTrueDepthCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input)
        else {
            print("Failed to access TrueDepth camera.")
            return
        }

        session.addInput(input)

        if session.canAddOutput(depthOutput) {
            depthOutput.setDelegate(self, callbackQueue: DispatchQueue(label: "depthQueue"))
            session.addOutput(depthOutput)
            depthOutput.isFilteringEnabled = false
        }

        session.commitConfiguration()

        DispatchQueue.global(qos: .userInitiated).async {
            self.session.startRunning()
        }
    }

    func depthDataOutput(_ output: AVCaptureDepthDataOutput, didOutput depthData: AVDepthData, timestamp: CMTime, connection: AVCaptureConnection) {
        let converted = depthData.converting(toDepthDataType: kCVPixelFormatType_DepthFloat32)
        let depthPixelBuffer = converted.depthDataMap
        CVPixelBufferLockBaseAddress(depthPixelBuffer, .readOnly)

        let width = CVPixelBufferGetWidth(depthPixelBuffer)
        let height = CVPixelBufferGetHeight(depthPixelBuffer)
        let baseAddress = CVPixelBufferGetBaseAddress(depthPixelBuffer)!.assumingMemoryBound(to: Float32.self)

        let floatBuffer = UnsafeBufferPointer(start: baseAddress, count: width * height)
        let depths = Array(floatBuffer)

        let validDepths = depths.filter { $0.isFinite }
        guard let minDepth = validDepths.min(), let maxDepth = validDepths.max(), maxDepth > minDepth else {
            CVPixelBufferUnlockBaseAddress(depthPixelBuffer, .readOnly)
            return
        }
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        
        let clippedMin = self.clippedMin
        let clippedMax = self.clippedMax

        for i in 0..<depths.count {
            let depth = depths[i]

            if !depth.isFinite {
                pixels[i * 4 + 0] = 0
                pixels[i * 4 + 1] = 0
                pixels[i * 4 + 2] = 0
                pixels[i * 4 + 3] = 255
                continue
            }

            let clipped = min(max(depth, clippedMin), clippedMax)
            let norm = 1.0 - ((clipped - clippedMin) / (clippedMax - clippedMin))

            let hsv = hsvToRgb(h: norm, s: 1.0, v: 1.0)
            pixels[i * 4 + 0] = UInt8(hsv.r * 255)
            pixels[i * 4 + 1] = UInt8(hsv.g * 255)
            pixels[i * 4 + 2] = UInt8(hsv.b * 255)
            pixels[i * 4 + 3] = 255
        }

        CVPixelBufferUnlockBaseAddress(depthPixelBuffer, .readOnly)

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapContext = CGContext(data: &pixels,
                                      width: width,
                                      height: height,
                                      bitsPerComponent: 8,
                                      bytesPerRow: width * 4,
                                      space: colorSpace,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

        if let cgImage = bitmapContext.makeImage() {
            let uiImage = UIImage(cgImage: cgImage, scale: 1.0, orientation: .right)
            DispatchQueue.main.async {
                self.imageView.image = uiImage
            }
        }
    }

    func hsvToRgb(h: Float, s: Float, v: Float) -> (r: Float, g: Float, b: Float) {
        let h = h.truncatingRemainder(dividingBy: 1)
        let i = Int(h * 6)
        let f = h * 6 - Float(i)
        let p = v * (1 - s)
        let q = v * (1 - f * s)
        let t = v * (1 - (1 - f) * s)

        switch i % 6 {
        case 0: return (v, t, p)
        case 1: return (q, v, p)
        case 2: return (p, v, t)
        case 3: return (p, q, v)
        case 4: return (t, p, v)
        case 5: return (v, p, q)
        default: return (v, t, p)
        }
    }
}
