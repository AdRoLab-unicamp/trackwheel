//
//  MotionRequester.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 10/03/25.
//

import Foundation

class MotionRequester {
    static let baseUrl = "http://192.168.0.2:8080/motion"
    
    // MARK: Model
    
    struct LinVelocity: Encodable {
        let vel: Float
    }

    struct RotVelocity: Encodable {
        let rotvel: Float
    }
    
    struct Vel2 : Encodable { let left: Float; let right: Float }
    struct WheelsVelocity: Encodable {
        let vel2: Vel2
    }
    
    // MARK: HTTP
    
    private func sendHTTPRequest(route: String, body: Encodable?) {
        let url = "\(MotionRequester.baseUrl)/\(route)"
        var req = URLRequest(url: URL(string: url)!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if (body != nil) {
            req.httpBody = try! JSONEncoder().encode(body!)
        }
        
        URLSession.shared.dataTask(with: req) { data, res, error in
            if let error = error {
                print("HTTP req failed: \(error.localizedDescription)")
            } else if let data = data {
                print("HTTP data: \(data)")
            }
        }.resume()
    }
    
    // MARK: Stop
    
    func sendStop() {
        sendHTTPRequest(route: "stop", body: nil)
    }
    
    // MARK: Linear Velocity
    
    func sendLinearVel(vel: Float) {
        sendHTTPRequest(route: "vel", body: LinVelocity(vel: vel))
    }
    
    func sendRotVel(rotvel: Float) {
        sendHTTPRequest(route: "rotvel", body: RotVelocity(rotvel: rotvel))
    }
    
    // MARK: Per-wheel Velocity
    
    func sendWheelVelocity(left: Float, right: Float) {
        let vel2 = Vel2(left: left, right: right)
        sendHTTPRequest(route: "vel2", body: WheelsVelocity(vel2: vel2))
    }
    
}
