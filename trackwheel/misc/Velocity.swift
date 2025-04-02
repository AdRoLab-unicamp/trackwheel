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
struct WheelsVelocity: Velocity, CustomStringConvertible {
    let vel2: Vel2
    
    static var zero: WheelsVelocity {
        return WheelsVelocity(vel2: Vel2(left: 0, right: 0))
    }

    var description: String {
        return String(format: "WheelsVelocity(%.2f, %.2f)", vel2.left, vel2.right)
    }
}
