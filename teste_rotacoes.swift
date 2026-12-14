// Rode no Terminal do Mac:  swift teste_rotacoes.swift
import Foundation
import simd

func rot(_ deg: Float, _ axis: SIMD3<Float>) -> simd_float4x4 {
    simd_matrix4x4(simd_quatf(angle: deg * .pi / 180, axis: axis))
}

// Mr = Rx(a) * Ry(b) * Rz(c)
func build(_ a: Float, _ b: Float, _ c: Float) -> simd_float4x4 {
    rot(a, [1, 0, 0]) * rot(b, [0, 1, 0]) * rot(c, [0, 0, 1])
}

// Fórmulas EXATAS do app (sem o "* 2"), em graus.
func appAngles(_ m: simd_float4x4) -> (yaw: Float, pitch: Float, roll: Float) {
    let pitch = atan2(-m[2][0], sqrt(m[2][1] * m[2][1] + m[2][2] * m[2][2]))
    let yaw   = -atan2(m[2][1], m[2][2])
    let roll  = atan2(m[1][0], m[0][0])
    let k = 180 / Float.pi
    return (yaw * k, pitch * k, roll * k)
}

let casos: [(Float, Float, Float)] = [
    (30, 0, 0), (0, 30, 0), (0, 0, 30),   // um eixo por vez
    (20, 30, 10), (-25, 15, 40)           // combinados
]

print("entrada (a, b, c)   ->   yaw    pitch   roll")
for (a, b, c) in casos {
    let r = appAngles(build(a, b, c))
    print(String(format: "(%4.0f,%4.0f,%4.0f)      ->  %5.1f  %5.1f  %5.1f",
                 a, b, c, r.yaw, r.pitch, r.roll))
}
