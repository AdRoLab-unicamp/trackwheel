//
//  MenuView.swift
//  trackwheel
//
//  Created by Lucas Monteiro
//

import SwiftUI

struct MenuView: View {
    @State private var controlMode: ControlMode = Prefs.controlMode ?? .mouth

    private static let controlModeInfo: [ControlMode: [String]] = [
        .eye: [
            "Control the wheelchair using your eye.\n\n• Hold one eye closed and the other open to start/stop the wheelchair.\n\n• Steer the wheelchair by looking sideways, at the desired direction.",
            "eyes"
        ],
        .mouth: [
            "Control the wheelchair using your mouth.\n\n• Open jaw to start/stop the wheelchair.\n\n• Steer the wheelchair by moving your lips sideways.\n\n• Puckering your lips moves the wheelchair forward.\n\n• Smiling moves the wheelchair backwards.",
            "mouth"
        ],
        .eyebrown: [
            "Control the wheelchair using your eyebrows.\n\n• Raising the center of the brows while lowering the extremities to start/stop the wheelchair.\n\n• Raise only one of the eybrows to steer in the according direction.\n\n• Lower both brows to move forward.\n\n• Raise both brows to move backwards.",
            "eyebrow"
        ],
        .custom: [
            "Control the wheelchair movement with manually-specified gestures.",
            "asterisk"
        ]
    ]

    var body: some View {
        VStack {
            Spacer()

            Label("Trackwheel", systemImage: "wheelchair")
                .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/.bold())
                .padding()
            
            Spacer()
            
            Form {
                Section("Navigation system:"){
                    Picker("Control Mode:", selection: $controlMode) {
                        ForEach(ControlMode.allCases) { controlMode in
                            Text(controlMode.rawValue).tag(controlMode)
                        }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: controlMode) { _, newMode in
                        Prefs.controlMode = newMode
                    }
                }
                
                if controlMode == .custom {
                    Section("Gesture assignments") {
                        ForEach(WheelchairMotion.allCases) { motion in
                            GesturePicker(motion: motion)
                        }
                    }
                }
                
                Section("Control Mode Information") {
                    if let info = MenuView.controlModeInfo[controlMode]{
                        ControlModeInformation(
                            title: controlMode.rawValue,
                            description: info[0],
                            icon: info[1]
                        )
                    } else {
                        Text("No control info to be shown.")
                    }
                }

                Button("Start") {
                    print("\(String(describing: Prefs.customAssignments))")
                    // go to a info/tutorial page about the chosen navigation control
                    // go to face view
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .listRowBackground(Color.clear)
                .cornerRadius(10)
            }
            .background(Color.clear)
            
            Spacer()
        }
    }
}

struct ControlModeInformation: View {
    let title: String
    let description: String
    let icon: String

    var body: some View {
        VStack (alignment: .leading) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                Text(title)
                    .font(.headline)
            }
            .padding(.bottom)
            Text(description)
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}

struct GesturePicker: View {
    let motion: WheelchairMotion
    @State private var gesture: Gesture = .none

    var body: some View {
        Picker(motion.rawValue, selection: $gesture) {
            ForEach(Gesture.allCases) { gesture in
                Text(gesture.rawValue).tag(gesture)
            }
        }
        .onAppear {
            gesture = Prefs.customAssignments?.gesture(for: motion) ?? .none
        }
        .onChange(of: gesture) { _, newGesture in
            print("changed \(motion.rawValue) to \(newGesture.rawValue)")
            Prefs.customAssignments?.saveGesture(for: motion, gesture: newGesture)
        }
    }
}

#Preview {
    MenuView()
}
