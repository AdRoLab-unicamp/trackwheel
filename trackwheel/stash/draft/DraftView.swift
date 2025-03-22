//
//  DraftView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 19/01/25.
//

import SwiftUI

struct DraftView: View {
    let mouthGestures = ["Smile", "Smirk Left", "Smirk Right", "Pucker", "Open"]
    let eyeGestures = ["Blink", "Double Blink", "Look Right", "Look Left"]
    let controlModes = ["Gaze Only", "Mouth Only", "Hybrid"]
    let faceParts = ["Gaze", "Mouth", "Head Orientation"]
    
    @State var currentControlMode: String
    
    init() {
        self.currentControlMode = controlModes[0]
    }
    
    var gestures: [String] {
        return mouthGestures + eyeGestures
    }
    
    var body: some View {
        VStack {
            Label("Configure Interface", systemImage: "gearshape.fill")
                .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/.bold())
            
            Spacer()
            
            Form {
                Section("Presets"){
                    Picker("Control Mode", selection: $currentControlMode) {
                        ForEach(controlModes, id: \.self) { controlMode in
                            Text(controlMode).tag(controlMode)
                        }
                    }.pickerStyle(.segmented)
                }
                
                Section("Omni Controls") {
                    CustomGesturePicker(
                        label: "Start/Stop",
                        options: gestures,
                        selectedOption: gestures[0]
                    )
                    CustomGesturePicker(
                        label: "Steering",
                        options: faceParts,
                        selectedOption: faceParts[0]
                    )
                }
                
                Section("Custom Assignments") {
                    CustomGesturePicker(
                        label: "Start/Stop",
                        options: gestures,
                        selectedOption: gestures[0]
                    )
                    CustomGesturePicker(
                        label: "Forward",
                        options: gestures,
                        selectedOption: gestures[0]
                    )
                    CustomGesturePicker(
                        label: "Backwards",
                        options: gestures,
                        selectedOption: gestures[1]
                    )
                    CustomGesturePicker(
                        label: "Steer Right",
                        options: gestures,
                        selectedOption: gestures[2]
                    )
                    CustomGesturePicker(
                        label: "Steer Left",
                        options: gestures,
                        selectedOption: gestures[3]
                    )
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

struct CustomGesturePicker: View {
    let label: String
    let options: [String]
    
    @State var selectedOption: String
    
    var body: some View {
        Picker(label, selection: $selectedOption) {
            ForEach(options, id: \.self) { option in
                Text(option).tag(option)
            }
        }
    }
}

#Preview {
    DraftView()
}
