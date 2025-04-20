//
//  MotionRequester.swift
//  trackwheel
//
//  Created by Lucas Monteiro on 10/03/25.
//

import Foundation

class MotionRequester {
    static let baseUrl = "http://192.168.0.2:8080/motion"
    private var requestJob: URLSessionDataTask?
    
    // MARK: HTTP
    
    private func sendHTTPRequest(route: String, body: Velocity?) {
        DispatchQueue.main.async {
            let url = "\(MotionRequester.baseUrl)/\(route)"
            var req = URLRequest(url: URL(string: url)!)
            req.httpMethod = "PUT"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            if (body != nil) {
                req.httpBody = try! JSONEncoder().encode(body!)
            }
            
            self.requestJob = URLSession.shared.dataTask(with: req) { data, res, error in
                if let error = error {
                    print("HTTP req failed: \(error.localizedDescription)")
                } else {
                    //} if let data = data { print("HTTP data: \(data)") }
                    print("HTTP request OK.")
                }
            }
            
            self.requestJob?.resume()
        }
    }
    
    private func sendTestRequest(body: Velocity?) {
        DispatchQueue.main.async {
            self.requestJob?.cancel()
            let url = "https://httpbin.org/post"
            var req = URLRequest(url: URL(string: url)!)
            req.httpMethod = "PUT"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            if (body != nil) {
                req.httpBody = try! JSONEncoder().encode(body!)
            } else {
                req.httpBody = try! JSONEncoder().encode("STOOPPPPPPPPP")
            }
            
            self.requestJob = URLSession.shared.dataTask(with: req) { data, res, error in
                if let error = error {
                    print("HTTP req failed: \(error.localizedDescription)")
                } else {
                    //if let data = data, let body = String(data: data, encoding: .utf8) { print("HTTP data: \(body)") }
                    print("HTTP request OK.")
                }
            }
            self.requestJob?.resume()
        }
    }
    
    // MARK: Stop
    
    func sendStop() {
        print("sending stop request...")
//        sendHTTPRequest(route: "stop", body: nil)
//        sendTestRequest(body: nil)
    }
    
    // MARK: Linear Velocity
    
    func sendLinearVel(vel: Float) {
        print("sending linear velocity request...")
//        sendHTTPRequest(route: "vel", body: LinVelocity(vel: vel))
    }
    
    func sendRotVel(rotvel: Float) {
        print("sending rotation velocity request...")
//        sendHTTPRequest(route: "rotvel", body: RotVelocity(rotvel: rotvel))
    }
    
    // MARK: Per-wheel Velocity
    
    func sendWheelVelocity(vel: WheelsVelocity) {
        print("sending wheel velocity request...")
//        sendHTTPRequest(route: "vel2", body: vel)
//        sendTestRequest(body: vel)
    }
    
}
