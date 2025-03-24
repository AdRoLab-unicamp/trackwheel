//
//  Config.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 23/03/25.
//

import SwiftUI

enum GestureMode: String, Identifiable, CaseIterable {
    var id: String { self.rawValue }
    
    case eyes = "Eyes"
    case mouth = "Mouth"
    case eyebrows = "Eyebrows"
    case custom = "Custom"
}

enum CustomGesture: String, Identifiable, CaseIterable {
    var id: String { self.rawValue }

    case none = "None"
    case jawOpen = "Open Jaw"
    case mouthLeft = "Mouth Left"
    case mouthRight = "Mouth Right"
    case mouthPucker = "Mouth Pucker"
    case smile = "Smile"
    case eyeLookUp = "Look Up"
    case eyeLookDown = "Look Down"
    case eyeLookLeft = "Look Left"
    case eyeLookRight = "Look Right"
    case eyeBlinkLeft = "Blink Left Eye"
    case eyeBlinkRight = "Blink Right Eye"
    case browUpLeft = "Raise Left Eyebrow"
    case browUpRight = "Raise Right Eyebrow"
    case browDownLeft = "Lower Left Eyebrow"
    case browDownRight = "Lower Right Eyebrow"
}

struct ConfigView: View {
    @AppStorage("gestureMode") private var gestureMode: String = GestureMode.mouth.id
    
    // Custom assigments
    @AppStorage("forwardGesture") private var forwardGesture: String = CustomGesture.none.id
    @AppStorage("backwardGesture") private var backwardGesture: String = CustomGesture.none.id
    @AppStorage("steerLeftGesture") private var steerLeftGesture: String = CustomGesture.none.id
    @AppStorage("steerRightGesture") private var steerRightGesture: String = CustomGesture.none.id
    @AppStorage("startGesture") private var startGesture: String = CustomGesture.none.id
    @AppStorage("stopGesture") private var stopGesture: String = CustomGesture.none.id
    
    var body: some View {
        Label("Trackwheel", systemImage: "wheelchair")
            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/.bold())
            .padding()
        
        Form {
            Section("Prefs") {
                Picker("Mode:", selection: $gestureMode) {
                    ForEach(GestureMode.allCases) { mode in
                        Text(mode.id).tag(mode)
                    }
                }.pickerStyle(.menu)
            }
            
            if gestureMode == GestureMode.custom.id {
                Section("Custom assignments") {
                    CustomGestureView(title: "Start", binding: $startGesture)
                    CustomGestureView(title: "Stop", binding: $stopGesture)
                    CustomGestureView(title: "Forward", binding: $forwardGesture)
                    CustomGestureView(title: "Backward", binding: $backwardGesture)
                    CustomGestureView(title: "Steer Left", binding: $steerLeftGesture)
                    CustomGestureView(title: "Steer Right", binding: $steerRightGesture)
                }
            }
            
            Button("Start") {
                print("start...")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .listRowBackground(Color.clear)
            .cornerRadius(10)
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
    ConfigView()
}
