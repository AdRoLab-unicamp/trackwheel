//
//  MenuView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 23/03/25.
//

import SwiftUI

struct MenuView: View {
    @AppStorage(Prefs.keyControlMode) 
    private var controlMode: String = ControlMode.mouth.id
    
    // Custom assigments
    @AppStorage(Prefs.keyForward)
    private var forwardGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keyBackward)
    private var backwardGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keySteerLeft)
    private var steerLeftGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keySteerRight)
    private var steerRightGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keyStart)
    private var startGesture: String = CustomGesture.none.id
    
    @AppStorage(Prefs.keyStop)
    private var stopGesture: String = CustomGesture.none.id
    
    
    var body: some View {
        Label("Trackwheel", systemImage: "wheelchair")
            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/.bold())
            .padding()
        
        Form {
            Section("Prefs") {
                Picker("Mode:", selection: $controlMode) {
                    ForEach(ControlMode.allCases) { mode in
                        Text(mode.id).tag(mode)
                    }
                }.pickerStyle(.menu)
            }
            
            if controlMode == ControlMode.custom.id {
                Section("Custom assignments") {
                    CustomGestureView(title: "Start", binding: $startGesture)
                    CustomGestureView(title: "Stop", binding: $stopGesture)
                    CustomGestureView(title: "Forward", binding: $forwardGesture)
                    CustomGestureView(title: "Backward", binding: $backwardGesture)
                    CustomGestureView(title: "Steer Left", binding: $steerLeftGesture)
                    CustomGestureView(title: "Steer Right", binding: $steerRightGesture)
                }
            }

            Section {
                NavigationLink(destination: FaceView()) {
                    Text("Start")
                        .frame(maxWidth: .infinity)
                }
                .cornerRadius(16)
            }
            
            Section {
                NavigationLink(destination: MotionTestView()) {
                    Text("Test wheelchair motion")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.automatic)
            }
            .listRowBackground(Color.clear)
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
