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
                
                Button("Start") {
                    
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.plain)
            }
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    MenuView()
}
