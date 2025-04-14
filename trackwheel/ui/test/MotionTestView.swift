//
//  MotionTestView.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 29/01/25.
//

import SwiftUI

struct MotionTestView: View {
    
    @State private var velSlider: Double = 10
    @State private var leftWheelSlider: Double = 10
    @State private var rightWheelSlider: Double = 10
    @StateObject private var viewModel = TestViewModel()

    var body: some View {
        VStack {
            Label("Wheelchair Test", systemImage: "wheelchair")
                .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/.bold())
                .padding()
            
            Spacer()
            
            Form {
                VStack{
                    Section("Linear Test"){
                        VStack(alignment: .leading) {
                            Text("Velocity: \(velSlider)")
                                .font(.headline)
                            Slider(value: $velSlider, in: 0...50, step: 0.1)
                                .padding()
                        }
                        let velText = String(format: "%.1f", velSlider) // must test how many decimal places are supported by the wheelchair API.
                        VStack(alignment: .leading) {
                            Button("Stop") {
                                viewModel.sendDirection(direction: Direction.STOP, vel: velText)
                            }.buttonStyle(.bordered)
                            Button("Forward") {
                                viewModel.sendDirection(direction: Direction.FORWARD, vel: velText)
                            }.buttonStyle(.bordered)
                            Button("Backwards") {
                                viewModel.sendDirection(direction: Direction.BACKWARD, vel: velText)
                            }.buttonStyle(.bordered)
                            Button("Left") {
                                viewModel.sendDirection(direction: Direction.LEFT, vel: velText)
                            }.buttonStyle(.bordered)
                            Button("Right") {
                                viewModel.sendDirection(direction: Direction.RIGHT, vel: velText)
                            }.buttonStyle(.bordered)
                        }
                    }

                    Section("Wheel Velocity Test") {
                        VStack {
                            VStack(alignment: .leading) {
                                Text("Left Wheel Velocity: \(leftWheelSlider)")
                                    .font(.headline)
                                Slider(value: $leftWheelSlider, in: 0...50, step: 0.1)
                                    .padding()
                            }
                            VStack(alignment: .leading) {
                                Text("Right Wheel Velocity: \(rightWheelSlider)")
                                    .font(.headline)
                                Slider(value: $rightWheelSlider, in: 0...50, step: 0.1)
                                    .padding()
                            }
                            Button("Send") {
                                viewModel.sendWheelVelocity(
                                    vel: WheelsVelocity(
                                        vel2: Vel2(
                                            left: Float(leftWheelSlider),
                                            right: Float(rightWheelSlider)
                                        )
                                    )
                                )
                            }.buttonStyle(.bordered)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    MotionTestView()
}
