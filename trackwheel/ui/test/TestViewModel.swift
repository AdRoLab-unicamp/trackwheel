//
//  TestViewModel.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 24/01/25.
//

import SwiftUI

class TestViewModel: ObservableObject {
    let BASE_URL: String = "http://192.168.0.2:8080"
    
    func sendDirection(direction: Direction, vel: String) {
        print("sending \(direction) with vel \(vel)")
        let floatVel = Float(vel) ?? 0

        let (suffix, velBody) : (String, Encodable?) = switch direction {
            case Direction.LEFT: ("rotvel", RotVelocity(rotvel: floatVel))
            case Direction.RIGHT: ("rotvel", RotVelocity(rotvel: floatVel * -1))
            case Direction.FORWARD: ("vel", LinVelocity(vel: floatVel))
            case Direction.BACKWARD: ("vel", LinVelocity(vel: floatVel * -1))
            default: ("stop", nil)
        }
        
        let url = "\(BASE_URL)/motion/\(suffix)"
        var req = URLRequest(url: URL(string: url)!)
        req.httpMethod = "POST"
        if (velBody != nil && suffix != "stop") {
            req.httpBody = try! JSONEncoder().encode(velBody!)
        }
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        req.setValue(nil, forHTTPHeaderField: "Accept-Encoding")
    
        print("try url: \(url)")
        
        URLSession.shared.dataTask(with: req) { data, response, error in
            if let error = error {
                print("error: \(error.localizedDescription)")
            } else if let data = data {
                print("data: \(data)")
            }
        }.resume()
    }
    
    func sendWheelVelocity(vel: WheelsVelocity) {
        print("sending wheel velocity with vel \(vel)")
        let url = "\(BASE_URL)/motion/vel2"
        var req = URLRequest(url: URL(string: url)!)
        req.httpMethod = "POST"
        req.httpBody = try! JSONEncoder().encode(vel)
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
        print("try url: \(url)")
        
        URLSession.shared.dataTask(with: req) { data, response, error in
            if let error = error {
                print("error: \(error.localizedDescription)")
            } else if let data = data {
                print("data: \(data)")
            }
        }.resume()
    }
    
    struct LinVelocity: Encodable {
        let vel: Float
    }

    struct RotVelocity: Encodable {
        let rotvel: Float
    }

}

enum Direction {
    case LEFT,
    RIGHT,
    FORWARD,
    BACKWARD,
    STOP
}
