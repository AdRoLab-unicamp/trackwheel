//
//  MenuView.swift
//  trackwheel
//
//  Created by Lucas Monteiro
//

import SwiftUI

struct MenuView: View {
    
    @State private var controlMode: ControlMode = Prefs.controlMode ?? .mouth
    
    var body: some View {
        VStack {
            Spacer()

            Label("Trackwheel", systemImage: "wheelchair")
                .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/.bold())
            
            Spacer()
            
            Form {
                Section("Navigation system:"){
                    Picker("Control Mode:", selection: $controlMode) {
                        ForEach(ControlMode.allCases) { controlMode in
                            Text(controlMode.rawValue).tag(controlMode)
                        }
                    }.pickerStyle(.menu)
                }
                
                if controlMode == .custom {
                    Section("Gesture assignments") {
                        ForEach(WheelchairMotion.allCases) { motion in
                            GesturePicker(motion: motion)
                        }
                    }
                }
                
                Button("Start") {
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
            .cornerRadius(12)
            .background(Color.clear)
            
            Spacer()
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
    }
}

#Preview {
    MenuView()
}
