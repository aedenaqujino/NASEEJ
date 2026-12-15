import SwiftUI

/// Opening animation: warp threads drop onto the loom, a golden shuttle weaves a Sadu diamond
/// row by row, then the weaving becomes the Naseej emblem and the name appears. Tap to skip.
struct WeavingLaunchView: View {
    var onFinish: () -> Void

    @State private var start = Date()
    @State private var finished = false
    private let pattern = PatternFactory.diamond(width: 12, height: 12)
    private let totalDuration: Double = 4.2

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSince(start)
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                RadialGradient(colors: [Theme.crimson.opacity(0.35), .clear], center: .center, startRadius: 10, endRadius: 320)
                    .ignoresSafeArea()
                    .opacity(progress(t, 0, 1.2))

                VStack(spacing: 28) {
                    ZStack {
                        loom(t: t)
                            .frame(width: 240, height: 264)
                            .scaleEffect(1 - 0.1 * ease(progress(t, 2.5, 3.1)))
                            .opacity(1 - progress(t, 2.6, 3.15))
                        Image("NaseejEmblem")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 236, height: 236)
                            .clipShape(RoundedRectangle(cornerRadius: 50, style: .continuous))
                            .shadow(color: .black.opacity(0.55), radius: 26, y: 14)
                            .scaleEffect(0.84 + 0.16 * ease(progress(t, 2.6, 3.3)))
                            .opacity(progress(t, 2.6, 3.15))
                    }
                    VStack(spacing: 8) {
                        Text("NASEEJ")
                            .font(.system(size: 38, weight: .regular, design: .serif))
                            .tracking(8 + 18 * (1 - ease(progress(t, 2.95, 3.6))))
                            .opacity(progress(t, 2.95, 3.45))
                        Text("Pass the thread")
                            .font(.system(size: 16, weight: .medium, design: .serif))
                            .italic()
                            .foregroundStyle(Theme.sand)
                            .opacity(progress(t, 3.3, 3.75))
                    }
                    .foregroundStyle(Theme.cream)
                }

                VStack {
                    Spacer()
                    Text("Tap to skip")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(.bottom, 28)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { finish() }
        .task {
            try? await Task.sleep(nanoseconds: UInt64(totalDuration * 1_000_000_000))
            finish()
        }
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        Haptics.tap()
        onFinish()
    }

    private func progress(_ t: Double, _ from: Double, _ to: Double) -> Double {
        min(1, max(0, (t - from) / (to - from)))
    }

    private func ease(_ x: Double) -> Double { x * x * (3 - 2 * x) }

    private func loom(t: Double) -> some View {
        Canvas { ctx, size in
            let cols = pattern.first?.count ?? 12
            let rows = pattern.count
            let top: CGFloat = 12
            let area = CGRect(x: 0, y: top, width: size.width, height: size.height - top * 2)
            let cw = area.width / CGFloat(cols)
            let ch = area.height / CGFloat(rows)

            // Wooden beams at both ends of the ground loom
            let wood = Color(red: 0.50, green: 0.32, blue: 0.18)
            let beamIn = ease(progress(t, 0, 0.4))
            ctx.opacity = beamIn
            ctx.fill(Path(roundedRect: CGRect(x: 0, y: 2, width: size.width, height: 8), cornerRadius: 4), with: .color(wood))
            ctx.fill(Path(roundedRect: CGRect(x: 0, y: size.height - 10, width: size.width, height: 8), cornerRadius: 4), with: .color(wood))
            ctx.opacity = 1

            // Warp threads drop from the top beam, one after another
            for i in 0..<cols {
                let p = ease(progress(t, 0.1 + Double(i) * 0.035, 0.6 + Double(i) * 0.035))
                let x = area.minX + (CGFloat(i) + 0.5) * cw
                var warp = Path()
                warp.move(to: CGPoint(x: x, y: area.minY))
                warp.addLine(to: CGPoint(x: x, y: area.minY + area.height * CGFloat(p)))
                ctx.stroke(warp, with: .color(Theme.cream.opacity(0.85)), lineWidth: cw * 0.28)
            }

            // Weft rows: the shuttle carries the thread across, revealing the pattern
            for r in 0..<rows {
                let rowStart = 0.8 + Double(r) * 0.12
                let q = progress(t, rowStart, rowStart + 0.22)
                if q <= 0 { continue }
                let filled = Double(cols) * q
                let y = area.minY + CGFloat(r) * ch
                for k in 0..<cols {
                    let cellFill = min(1, max(0, filled - Double(k)))
                    if cellFill <= 0 { break }
                    let rect = CGRect(x: area.minX + CGFloat(k) * cw, y: y, width: cw * CGFloat(cellFill) + 0.5, height: ch + 0.5)
                    ctx.fill(Path(rect), with: .color(pattern[r][k].color))
                    if (r + k) % 2 == 0 {
                        // Thread passing over: a soft highlight
                        ctx.fill(Path(roundedRect: rect.insetBy(dx: cw * 0.22, dy: ch * 0.06), cornerRadius: cw * 0.25),
                                 with: .color(.white.opacity(0.14)))
                    } else if cellFill > 0.5 {
                        // Thread passing under: the warp shows through
                        let wx = area.minX + (CGFloat(k) + 0.5) * cw
                        var under = Path()
                        under.move(to: CGPoint(x: wx, y: y + ch * 0.15))
                        under.addLine(to: CGPoint(x: wx, y: y + ch * 0.85))
                        ctx.stroke(under, with: .color(Theme.cream.opacity(0.3)), lineWidth: cw * 0.16)
                    }
                }
                if q < 1 {
                    let sx = area.minX + CGFloat(filled) * cw
                    let shuttle = Path(roundedRect: CGRect(x: sx - 3, y: y + ch * 0.18, width: cw * 1.7, height: ch * 0.64),
                                       cornerRadius: ch * 0.32)
                    ctx.fill(shuttle, with: .color(Theme.gold))
                }
            }
        }
    }
}
