import SwiftUI
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - Colours and type (taken from the Naseej emblem)

enum Theme {
    static let crimson = Color(red: 0.62, green: 0.08, blue: 0.10)
    static let deepRed = Color(red: 0.30, green: 0.03, blue: 0.05)
    static let night = Color(red: 0.13, green: 0.02, blue: 0.04)
    static let cream = Color(red: 0.96, green: 0.90, blue: 0.80)
    static let sand = Color(red: 0.84, green: 0.70, blue: 0.50)
    static let charcoal = Color(red: 0.10, green: 0.08, blue: 0.07)
    static let gold = Color(red: 0.86, green: 0.70, blue: 0.45)

    static var backgroundGradient: LinearGradient {
        LinearGradient(colors: [deepRed, night], startPoint: .top, endPoint: .bottom)
    }

    static func serif(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

/// "AED 120" or "AED 12.50"
func aed(_ value: Double, decimals: Int = 0) -> String {
    String(format: "AED %.\(decimals)f", value)
}

// MARK: - Card and buttons

struct CardStyle: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Theme.cream.opacity(0.12), lineWidth: 1)
            )
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        modifier(CardStyle(padding: padding))
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.night)
            .padding(.vertical, 14)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .background(Capsule().fill(isEnabled ? Theme.gold : Theme.gold.opacity(0.35)))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(isEnabled ? Theme.cream : Theme.cream.opacity(0.4))
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(Capsule().fill(Color.white.opacity(configuration.isPressed ? 0.16 : 0.08)))
            .overlay(Capsule().strokeBorder(Theme.cream.opacity(0.2)))
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Haptics

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func thud() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func error() { UINotificationFeedbackGenerator().notificationOccurred(.error) }
}

// MARK: - Small reusable views

struct Chip: View {
    let text: String
    var color: Color = Theme.gold

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.18)))
            .foregroundStyle(color)
    }
}

struct InitialsAvatar: View {
    let name: String
    var size: CGFloat = 48
    var ring: Color = Theme.gold

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.36, weight: .semibold, design: .serif))
            .foregroundStyle(Theme.cream)
            .frame(width: size, height: size)
            .background(Circle().fill(Theme.crimson.gradient))
            .overlay(Circle().strokeBorder(ring, lineWidth: 2))
    }

    private var initials: String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map { String($0) }.joined()
        return letters.isEmpty ? "?" : letters.uppercased()
    }
}

/// Draws a Sadu pattern grid with a woven (warp-faced) look.
struct WovenGrid: View {
    let rows: [[ThreadColor]]
    var highlightRow: Int? = nil
    var showsGrid: Bool = true

    var body: some View {
        let w = max(rows.first?.count ?? 1, 1)
        let h = max(rows.count, 1)
        Canvas { ctx, size in
            let cw = size.width / CGFloat(w)
            let ch = size.height / CGFloat(h)
            for (y, row) in rows.enumerated() {
                for (x, thread) in row.enumerated() {
                    let rect = CGRect(x: CGFloat(x) * cw, y: CGFloat(y) * ch, width: cw + 0.5, height: ch + 0.5)
                    ctx.fill(Path(rect), with: .color(thread.color))
                    let over = (x + y) % 2 == 0
                    let ridge = Path(roundedRect: rect.insetBy(dx: cw * 0.2, dy: ch * 0.05), cornerRadius: min(cw, ch) * 0.3)
                    ctx.fill(ridge, with: .color(.white.opacity(over ? 0.12 : 0.04)))
                    if showsGrid {
                        ctx.stroke(Path(rect), with: .color(.black.opacity(0.2)), lineWidth: 0.5)
                    }
                }
            }
            if let hr = highlightRow, hr >= 0, hr < h {
                let r = CGRect(x: 0, y: CGFloat(hr) * ch, width: size.width, height: ch)
                ctx.stroke(Path(roundedRect: r.insetBy(dx: 1, dy: 1), cornerRadius: 3), with: .color(Theme.gold), lineWidth: 2.5)
            }
        }
        .aspectRatio(CGFloat(w) / CGFloat(h), contentMode: .fit)
    }
}

/// Little side-to-side shake used by Thread Check when a row is wrong.
struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 8
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: amount * sin(animatableData * .pi * 4), y: 0))
    }
}

// MARK: - QR codes for piece provenance

enum QRCode {
    private static let context = CIContext()

    static func image(for string: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 10, y: 10)),
              let cg = context.createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}
