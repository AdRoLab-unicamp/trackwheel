//
//  MenuView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 23/03/25.
//

import SwiftUI
import Combine

struct MenuView: View {
    // Navigation
    @State private var selectedNavRoute: NavRoute? = nil
    
    @AppStorage(Prefs.keyControlMode)
    private var controlMode: String = ControlMode.mouth.id

    @AppStorage(Prefs.keyMaxVelocity)
    private var maxVelocity: Double = 30

    @AppStorage(Prefs.keyRequestInterval)
    private var requestInterval: Double = 30

    @AppStorage(Prefs.keyHttpMode)
    private var httpMode: String = HttpMode.wheelchair.id

    // Custom assigments
    @AppStorage(Prefs.keyForward)
    private var forwardGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keyBackward)
    private var backwardGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keySteerLeft)
    private var steerLeftGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keySteerRight)
    private var steerRightGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keyToggle)
    private var toggleGesture: String = CustomGesture.none.id

    @State private var isConnectedToWheelchair: Bool = false
    @State private var timerCancellable: Cancellable? = nil
    let timer = Timer.publish(every: 1, on: .main, in: .common)

    var body: some View {
        Label("Trackwheel", systemImage: "wheelchair")
            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/.bold())
            .padding()
        
        Form {
            Section("Wheelchair Connection") {
                HStack {
                    Text("Status:")
                    Spacer()
                    Text(isConnectedToWheelchair ? "Connected" : "Not connected")
                        .opacity(0.7)
                        .foregroundColor(isConnectedToWheelchair ? .green : .red)
                }
                .onAppear {
                    timerCancellable = timer.autoconnect().sink { _ in
                        checkWheelchairConnected { isConnectedToWheelchair = $0 }
                    }
                }
                .onDisappear {
                    timerCancellable?.cancel()
                    timerCancellable = nil
                }
            }

            Section("Preferences") {
                Picker("Control Mode:", selection: $controlMode) {
                    ForEach(ControlMode.allCases) { mode in
                        Text(mode.id).tag(mode)
                    }
                }.pickerStyle(.menu)
            }
            
            if controlMode == ControlMode.custom.id {
                Section("Custom assignments") {
                    CustomGestureView(title: "Start/Stop", binding: $toggleGesture)
                    CustomGestureView(title: "Forward", binding: $forwardGesture)
                    CustomGestureView(title: "Backward", binding: $backwardGesture)
                    CustomGestureView(title: "Steer Left", binding: $steerLeftGesture)
                    CustomGestureView(title: "Steer Right", binding: $steerRightGesture)
                }
            }
            
            Section("Max Velocity (millimeters per second)") {
                HStack {
                    Slider(value: $maxVelocity, in: 1...150, step: 1)
                    Text(String(maxVelocity))
                }
            }
            
            Section("Request Interval (seconds)") {
                HStack {
                    Slider(value: $requestInterval, in: 0.1...5, step: 0.1)
                    Text(String(format:"%.2f", requestInterval))
                }
            }

            Section("HTTP Mode") {
                Picker("", selection: $httpMode) {
                    ForEach(HttpMode.allCases) { mode in
                        Text(mode.id).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section {
                NavigationLink(value: NavRoute.face) {
                    Text("Start")
                        .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
                .cornerRadius(16)
            }
            
            Section("Testing Utilities") {
                NavigationLink(value: NavRoute.motion) {
                    Label("Force Wheelchair Motion", systemImage: "figure.roll")
                }
                NavigationLink(value: NavRoute.depth) {
                    Label("Visualize Depth Data", systemImage: "viewfinder")
                }
                NavigationLink(value: NavRoute.vision) {
                    Label("Vision FW Facial Landmarks", systemImage: "face.dashed")
                }
            }
        }
        .navigationDestination(for: NavRoute.self) { route in
            switch route {
            case .face: FaceView()
            case .motion: MotionTestView()
            case .depth: DepthMapView()
            case .vision: VisionView()
            }
        }
    }
}


struct CustomGestureView: View {
    let title: String
    let binding: Binding<String>
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(
            content: {
                Picker(self.title, selection: self.binding) {
                    ForEach(CustomGesture.allCases) { gesture in
                        Text(gesture.id).tag(gesture)
                    }
                }
                .onChange(of: binding.wrappedValue) {
                    print(binding.wrappedValue)
                    if binding.wrappedValue != CustomGesture.none.id {
                        let assigned = Prefs.allKeys.filter { key in
                            Prefs.getGestureForPref(key: key).id == binding.wrappedValue
                        }
                        if assigned.count > 1 {
                            Prefs.saveGestureForKey(key: assigned[1], gesture: CustomGesture.none)
                        }
                    }
                }
                .pickerStyle(.wheel)
            },
            label: {
                HStack {
                    Text(title)
                    Spacer()
                    Text(binding.wrappedValue)
                        .foregroundColor(.secondary)
                }
            }
        )
    }
}

#Preview {
    MenuView()
}
