//
//  MenuView.swift
//  trackwheel
//
//  Created by Lucas Monteiro
//

import SwiftUI

struct MenuView: View {
    
    @State var controlMode: ControlMode = Prefs.controlMode ?? .mouth
    var body: some View {
        VStack {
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
                            Picker(motion.rawValue) {
                                ForEach(Gestures.allCases) { gesture in
                                    Text(gesture).tag(gesture)
                                }
                            }
                        }
                    }
                }
                
                Button("Start") {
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
        .padding()
    }
}

#Preview {
    MenuView()
}
