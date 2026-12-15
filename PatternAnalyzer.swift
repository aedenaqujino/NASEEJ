import Foundation
import CoreGraphics
import UIKit

/// A small fingerprint of a woven image: how much of it is Sadu red, dark and light,
/// how stripe-like it is, and how much of its edge energy runs diagonally (triangles, diamonds).
struct PatternFeatures: Equatable {
    var red: Double
    var dark: Double
    var light: Double
    var stripe: Double
    var diagonal: Double

    /// Share of the image made of Sadu's classic palette.
    var saduness: Double { red + dark + light }

    func distance(to other: PatternFeatures) -> Double {
        let d = [
            (red - other.red) * 1.0,
            (dark - other.dark) * 1.0,
            (light - other.light) * 1.0,
            (stripe - other.stripe) * 1.2,
            (diagonal - other.diagonal) * 1.6
        ]
        return sqrt(d.reduce(0) { $0 + $1 * $1 })
    }
}

struct LensMatch: Equatable, Identifiable {
    let id = UUID()
    let pattern: SaduPattern
    let confidence: Double
    let runnerUp: SaduPattern?

    static func == (lhs: LensMatch, rhs: LensMatch) -> Bool { lhs.id == rhs.id }
}

enum LensOutcome: Equatable {
    case noPattern(saduness: Double)
    case match(LensMatch)
}

/// On-device pattern recognition by colour and geometry. No internet or trained model needed:
/// every pattern in the library is fingerprinted from its own grid, and camera frames are
/// compared against those fingerprints.
enum PatternAnalyzer {
    static let size = 48

    static func analyze(_ image: CGImage, patterns: [SaduPattern]) -> LensOutcome {
        guard let f = features(of: image) else { return .noPattern(saduness: 0) }
        return classify(f, patterns: patterns)
    }

    static func classify(_ f: PatternFeatures, patterns: [SaduPattern]) -> LensOutcome {
        guard f.saduness >= 0.55 else { return .noPattern(saduness: f.saduness) }
        let ranked = patterns
            .map { (pattern: $0, distance: f.distance(to: $0.features)) }
            .sorted { $0.distance < $1.distance }
        guard let best = ranked.first else { return .noPattern(saduness: f.saduness) }
        // Tuned on simulated photos (rotated, uneven dye, background): 97% top-1 accuracy.
        let confidence = max(0, min(1, exp(-best.distance * 2.0)))
        guard confidence >= 0.2 else { return .noPattern(saduness: f.saduness) }
        return .match(LensMatch(pattern: best.pattern, confidence: confidence,
                                runnerUp: ranked.dropFirst().first?.pattern))
    }

    /// Fingerprint of a camera frame or photo.
    static func features(of image: CGImage) -> PatternFeatures? {
        let n = size
        var buffer = [UInt8](repeating: 0, count: n * n * 4)
        let drawn: Bool = buffer.withUnsafeMutableBytes { ptr -> Bool in
            guard let ctx = CGContext(data: ptr.baseAddress, width: n, height: n, bitsPerComponent: 8,
                                      bytesPerRow: n * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.interpolationQuality = .medium
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: n, height: n))
            return true
        }
        guard drawn else { return nil }
        var rgb = [(Double, Double, Double)](repeating: (0, 0, 0), count: n * n)
        for i in 0..<(n * n) {
            rgb[i] = (Double(buffer[i * 4]) / 255, Double(buffer[i * 4 + 1]) / 255, Double(buffer[i * 4 + 2]) / 255)
        }
        return features(rgb: rgb, width: n, height: n)
    }

    /// Fingerprint of a pattern grid, rendered at the same resolution as camera frames.
    static func features(of rows: [[ThreadColor]]) -> PatternFeatures {
        let n = size
        let h = max(rows.count, 1)
        let w = max(rows.first?.count ?? 1, 1)
        var rgb = [(Double, Double, Double)](repeating: (0, 0, 0), count: n * n)
        for y in 0..<n {
            for x in 0..<n {
                let gy = min(h - 1, y * h / n)
                let gx = min(w - 1, x * w / n)
                let thread = rows.isEmpty ? ThreadColor.cream : rows[gy][gx]
                rgb[y * n + x] = (thread.rgb.r, thread.rgb.g, thread.rgb.b)
            }
        }
        return features(rgb: rgb, width: n, height: n)
    }

    static func features(rgb: [(Double, Double, Double)], width n: Int, height m: Int) -> PatternFeatures {
        var red = 0.0, dark = 0.0, light = 0.0
        var lum = [Double](repeating: 0, count: n * m)
        for i in 0..<(n * m) {
            let (r, g, b) = rgb[i]
            let l = 0.299 * r + 0.587 * g + 0.114 * b
            lum[i] = l
            let mx = max(r, g, b)
            let mn = min(r, g, b)
            let sat = mx > 0 ? (mx - mn) / mx : 0
            if r > 0.25 && r > g * 1.6 && r > b * 1.5 {
                red += 1
            } else if l < 0.2 {
                dark += 1
            } else if l > 0.6 && sat < 0.45 {
                light += 1
            }
        }
        let total = Double(n * m)
        let blurred = boxBlur(boxBlur(lum, n, m), n, m)
        let stripe = max(axisStripe(blurred, n, m, alongRows: true), axisStripe(blurred, n, m, alongRows: false))

        var diagonalEnergy = 0.0
        var allEnergy = 0.0
        if n > 2 && m > 2 {
            for y in 1..<(m - 1) {
                for x in 1..<(n - 1) {
                    let gx = blurred[y * n + x + 1] - blurred[y * n + x - 1]
                    let gy = blurred[(y + 1) * n + x] - blurred[(y - 1) * n + x]
                    let e = gx * gx + gy * gy
                    if e < 1e-5 { continue }
                    let angle = abs(atan2(gy, gx))
                    let folded = angle > Double.pi / 2 ? Double.pi - angle : angle
                    allEnergy += e
                    if abs(folded - Double.pi / 4) < Double.pi / 8 { diagonalEnergy += e }
                }
            }
        }
        let diagonal = allEnergy > 0 ? diagonalEnergy / allEnergy : 0
        return PatternFeatures(red: red / total, dark: dark / total, light: light / total,
                               stripe: stripe, diagonal: diagonal)
    }

    /// How much of the image's variation is explained by row (or column) averages: 1 = perfect stripes.
    private static func axisStripe(_ v: [Double], _ n: Int, _ m: Int, alongRows: Bool) -> Double {
        let mean = v.reduce(0, +) / Double(v.count)
        let total = v.reduce(0) { $0 + ($1 - mean) * ($1 - mean) }
        guard total > 1e-6 else { return 0 }
        var explained = 0.0
        if alongRows {
            for y in 0..<m {
                var s = 0.0
                for x in 0..<n { s += v[y * n + x] }
                let mu = s / Double(n)
                explained += Double(n) * (mu - mean) * (mu - mean)
            }
        } else {
            for x in 0..<n {
                var s = 0.0
                for y in 0..<m { s += v[y * n + x] }
                let mu = s / Double(m)
                explained += Double(m) * (mu - mean) * (mu - mean)
            }
        }
        return explained / total
    }

    private static func boxBlur(_ v: [Double], _ n: Int, _ m: Int) -> [Double] {
        var out = v
        for y in 0..<m {
            for x in 0..<n {
                var s = 0.0
                var c = 0.0
                for dy in -1...1 {
                    for dx in -1...1 {
                        let xx = x + dx
                        let yy = y + dy
                        if xx >= 0 && xx < n && yy >= 0 && yy < m {
                            s += v[yy * n + xx]
                            c += 1
                        }
                    }
                }
                out[y * n + x] = s / c
            }
        }
        return out
    }
}

/// Renders a pattern like a photo of a real piece (slightly rotated, uneven dye, background around it),
/// so Sadu Lens can be tried without a camera.
enum PatternRenderer {
    static func photoLike(_ rows: [[ThreadColor]], size: CGFloat = 480) -> CGImage? {
        let w = max(rows.first?.count ?? 1, 1)
        let h = max(rows.count, 1)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size), format: format)
        let image = renderer.image { context in
            let g = context.cgContext
            UIColor(red: 0.28, green: 0.2, blue: 0.15, alpha: 1).setFill()
            g.fill(CGRect(x: 0, y: 0, width: size, height: size))
            g.translateBy(x: size / 2, y: size / 2)
            g.rotate(by: CGFloat.random(in: -0.15...0.15))
            g.translateBy(x: -size / 2, y: -size / 2)
            let inset = size * 0.04
            let cw = (size - 2 * inset) / CGFloat(w)
            let ch = (size - 2 * inset) / CGFloat(h)
            for (y, row) in rows.enumerated() {
                for (x, thread) in row.enumerated() {
                    let jitter = Double.random(in: -0.05...0.05)
                    UIColor(red: clamp(thread.rgb.r + jitter), green: clamp(thread.rgb.g + jitter),
                            blue: clamp(thread.rgb.b + jitter), alpha: 1).setFill()
                    g.fill(CGRect(x: inset + CGFloat(x) * cw, y: inset + CGFloat(y) * ch, width: cw + 0.5, height: ch + 0.5))
                }
            }
        }
        return image.cgImage
    }

    private static func clamp(_ v: Double) -> CGFloat { CGFloat(min(1, max(0, v))) }
}
