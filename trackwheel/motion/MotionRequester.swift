//
//  MotionRequester.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 10/03/25.
//

import Foundation

class MotionRequester {
    static let baseUrl = "http://192.168.0.2:8080/motion"
    
    // MARK: HTTP
    
    private func sendHTTPRequest(route: String, body: Velocity?) {
        DispatchQueue.main.async {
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
    }
    
    private func sendTestRequest(body: Velocity?) {
        DispatchQueue.main.async {
            let url = "https://httpbin.org/post"
            var req = URLRequest(url: URL(string: url)!)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            if (body != nil) {
                req.httpBody = try! JSONEncoder().encode(body!)
            } else {
                req.httpBody = try! JSONEncoder().encode("STOOPPPPPPPPP")
            }
            
            URLSession.shared.dataTask(with: req) { data, res, error in
                if let error = error {
                    print("HTTP req failed: \(error.localizedDescription)")
                } else if let data = data, let body = String(data: data, encoding: .utf8) {
                    print("HTTP data: \(body)")
                }
            }.resume()
        }
    }
    
    // MARK: Stop
    
    func sendStop() {
//        sendHTTPRequest(route: "stop", body: nil)
        sendTestRequest(body: nil)
    }
    
    // MARK: Linear Velocity
    
    func sendLinearVel(vel: Float) {
        sendHTTPRequest(route: "vel", body: LinVelocity(vel: vel))
    }
    
    func sendRotVel(rotvel: Float) {
        sendHTTPRequest(route: "rotvel", body: RotVelocity(rotvel: rotvel))
    }
    
    // MARK: Per-wheel Velocity
    
    func sendWheelVelocity(vel: WheelsVelocity) {
//        sendHTTPRequest(route: "vel2", body: vel)
        sendTestRequest(body: vel)
    }
    
}
