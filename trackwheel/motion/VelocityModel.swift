//
//  VelocityModel.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 12/03/25.
//

protocol Velocity: Encodable { }

struct LinVelocity: Velocity {
    let vel: Float
}

struct RotVelocity: Velocity {
    let rotvel: Float
}

struct Vel2 : Velocity { let left: Float; let right: Float }
struct WheelsVelocity: Velocity {
    let vel2: Vel2
}
