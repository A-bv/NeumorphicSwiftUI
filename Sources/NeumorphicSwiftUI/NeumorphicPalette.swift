import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// The colors the SwiftUI neumorphic styles need. Every value has a sensible default,
/// so a host app overrides only the values it cares about, then injects the palette
/// with ``SwiftUICore/View/neumorphicTheme(_:)``.
public struct NeumorphicPalette: Sendable {
    /// The lighter surface shade. Fills the top-left of the button and toggle gradient.
    public let gradientStart: Color
    /// The darker surface shade. Fills the bottom-right of that gradient.
    public let gradientEnd: Color
    /// The dark shadow of the raised look (button, toggle, and
    /// ``SwiftUICore/View/neumorphicShadow()``), and the dark inner shadow of a
    /// ``SwiftUICore/View/neumorphicInnerShadow(in:depth:radius:)`` well.
    public let lowerShadow: Color
    /// The light shadow that pairs with ``lowerShadow`` in the same four places.
    public let upperShadow: Color
    /// One end of the stroke drawn around a pressed button or toggle.
    public let highlightStroke: Color
    /// The other end of that pressed stroke, opposite ``highlightStroke``. ``init(surface:accent:)``
    /// derives it to meet 3:1 against the surface so the outline stays visible instead of sinking
    /// in; a value you set yourself is drawn as is.
    public let baseStroke: Color
    /// Your surface color: the stroke drawn around a button or toggle at rest so the edge
    /// blends in, and the fill of a ``SwiftUICore/View/neumorphicInnerShadow(in:depth:radius:)``
    /// well. Defaults to `.clear`; ``init(surface:accent:)`` sets it to the surface, pulled just
    /// inside the brightness limits at the extremes so both shadows show. Use this as the backdrop
    /// behind the controls for an exact match when the surface is near white, black, or fully vivid.
    public let background: Color
    /// The stroke drawn around a control at rest only when the system Increase Contrast setting
    /// is on, so its edge stays visible there. ``init(surface:accent:)`` derives it to meet a
    /// 3:1 contrast against the surface, darker on a light surface and lighter on a dark one.
    /// Defaults to `.gray`.
    public let contrastEdge: Color

    /// Builds a palette by setting each color yourself. Every parameter has a default suiting
    /// a light surface, so you can pass only the ones you want to change. Reach for
    /// ``init(surface:accent:)`` instead to derive the whole palette from one color.
    public init(
        gradientStart: Color = Color(white: 0.97),
        gradientEnd: Color = Color(white: 0.86),
        lowerShadow: Color = .black.opacity(0.2),
        upperShadow: Color = .white,
        highlightStroke: Color = .accentColor,
        baseStroke: Color = .gray,
        background: Color = .clear,
        contrastEdge: Color = .gray
    ) {
        self.gradientStart = gradientStart
        self.gradientEnd = gradientEnd
        self.lowerShadow = lowerShadow
        self.upperShadow = upperShadow
        self.highlightStroke = highlightStroke
        self.baseStroke = baseStroke
        self.background = background
        self.contrastEdge = contrastEdge
    }

    /// Builds a full palette from one surface color, deriving the light and dark shades,
    /// the shadows, and the strokes by brightening and darkening it. Use this for the
    /// common case; reach for the memberwise initializer to set every color yourself.
    /// - Parameters:
    ///   - surface: The control's base color, ideally matching the background it sits on.
    ///   - accent: The color outlining a pressed control. Defaults to the app accent.
    public init(surface: Color, accent: Color = .accentColor) {
        // Pull a near-white, near-black or fully vivid surface just inside the brightness limits
        // so a lighter and a darker shade both still show and the raised look keeps both of its
        // shadows. The limits sit near the ends, so an ordinary light or dark surface is inside
        // them and left unchanged; only the last stretch toward pure white or black is nudged.
        let anchor = surface.clampingBrightness(to: 0.08 ... 0.92)
        // The pressed outline fades to baseStroke, so derive it as the same safe edge that meets
        // 3:1 against the surface. The far end of the outline then stays visible instead of sinking
        // in, and an app that sets baseStroke itself still gets exactly its own color.
        let edge = anchor.contrastingEdge()
        self.init(
            gradientStart: anchor.brightened(by: 0.07),
            gradientEnd: anchor.brightened(by: -0.07),
            lowerShadow: anchor.brightened(by: -0.12),
            upperShadow: anchor.brightened(by: 0.12),
            highlightStroke: accent,
            baseStroke: edge,
            background: anchor,
            contrastEdge: edge)
    }
}

private extension Color {
    /// Returns this color with its brightness moved by `delta` (clamped to `0...1`), keeping
    /// hue, saturation, and opacity. It is backed by a dynamic color that re-reads the base for
    /// the current light or dark appearance, so deriving the shades from a dynamic surface color
    /// gives shades that follow light and dark too. Returns the color unchanged where the
    /// platform color types are unavailable.
    func brightened(by delta: Double) -> Color {
        #if canImport(UIKit)
        return Color(uiColor: UIColor { traits in
            UIColor(self).resolvedColor(with: traits).byBrightness(delta)
        })
        #elseif canImport(AppKit)
        return Color(nsColor: NSColor(name: nil) { appearance in
            var result = NSColor(self)
            appearance.performAsCurrentDrawingAppearance {
                if let rgb = NSColor(self).usingColorSpace(.deviceRGB) {
                    result = rgb.byBrightness(delta)
                }
            }
            return result
        })
        #else
        return self
        #endif
    }

    /// Returns a gray stroke that meets `minRatio` (WCAG contrast) against this color, moving
    /// toward black on a light color and toward white on a dark one, by the smallest amount that
    /// reaches the ratio. Backed by a dynamic color that re-reads this color per appearance, so a
    /// dynamic surface gets an edge that stays visible in light and dark. Returns this color
    /// unchanged where the platform color types are unavailable.
    func contrastingEdge(minRatio: Double = 3.2) -> Color {
        #if canImport(UIKit)
        return Color(uiColor: UIColor { traits in
            UIColor(self).resolvedColor(with: traits).edgeReaching(minRatio)
        })
        #elseif canImport(AppKit)
        return Color(nsColor: NSColor(name: nil) { appearance in
            var result = NSColor(self)
            appearance.performAsCurrentDrawingAppearance {
                if let rgb = NSColor(self).usingColorSpace(.deviceRGB) {
                    result = rgb.edgeReaching(minRatio)
                }
            }
            return result
        })
        #else
        return self
        #endif
    }

    /// Returns this color with its brightness pulled into `range`, keeping hue, saturation, and
    /// opacity. A color already inside the range is unchanged. Backed by a dynamic color that
    /// re-reads this color per appearance, so a dynamic surface stays dynamic. Returns this color
    /// unchanged where the platform color types are unavailable.
    func clampingBrightness(to range: ClosedRange<Double>) -> Color {
        #if canImport(UIKit)
        return Color(uiColor: UIColor { traits in
            UIColor(self).resolvedColor(with: traits).clampingBrightness(to: range)
        })
        #elseif canImport(AppKit)
        return Color(nsColor: NSColor(name: nil) { appearance in
            var result = NSColor(self)
            appearance.performAsCurrentDrawingAppearance {
                if let rgb = NSColor(self).usingColorSpace(.deviceRGB) {
                    result = rgb.clampingBrightness(to: range)
                }
            }
            return result
        })
        #else
        return self
        #endif
    }
}

/// The WCAG relative luminance of an sRGB component triple, each in `0...1`.
private func wcagLuminance(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> CGFloat {
    func lin(_ c: CGFloat) -> CGFloat { c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
}

/// The WCAG contrast ratio between two relative luminances.
private func wcagContrast(_ a: CGFloat, _ b: CGFloat) -> CGFloat {
    (max(a, b) + 0.05) / (min(a, b) + 0.05)
}

/// The sRGB triple on the line from `surface` to `target` whose contrast with `surface` first
/// reaches `ratio`, found by bisection. Monotonic, so the result is the smallest such blend.
private func edgeBlend(surface: (CGFloat, CGFloat, CGFloat), target: CGFloat, ratio: Double)
    -> (CGFloat, CGFloat, CGFloat) {
    let ls = wcagLuminance(surface.0, surface.1, surface.2)
    var lo: CGFloat = 0, hi: CGFloat = 1
    for _ in 0..<24 {
        let t = (lo + hi) / 2
        let r = surface.0 + (target - surface.0) * t
        let g = surface.1 + (target - surface.1) * t
        let b = surface.2 + (target - surface.2) * t
        if wcagContrast(ls, wcagLuminance(r, g, b)) >= CGFloat(ratio) { hi = t } else { lo = t }
    }
    return (surface.0 + (target - surface.0) * hi,
            surface.1 + (target - surface.1) * hi,
            surface.2 + (target - surface.2) * hi)
}

#if canImport(UIKit)
private extension UIColor {
    func byBrightness(_ delta: Double) -> UIColor {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        guard getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) else { return self }
        return UIColor(hue: hue, saturation: saturation,
                       brightness: min(max(brightness + CGFloat(delta), 0), 1), alpha: alpha)
    }

    /// A gray at `ratio` contrast with this color, darker on a light color and lighter on a dark one.
    func edgeReaching(_ ratio: Double) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard getRed(&r, green: &g, blue: &b, alpha: &a) else { return self }
        // Darken toward black when black alone clears the ratio, otherwise lighten toward white.
        let target: CGFloat = wcagContrast(wcagLuminance(r, g, b), 0) >= CGFloat(ratio) ? 0 : 1
        let e = edgeBlend(surface: (r, g, b), target: target, ratio: ratio)
        return UIColor(red: e.0, green: e.1, blue: e.2, alpha: a)
    }

    /// This color with its HSB brightness pulled into `range`, keeping hue, saturation, and opacity.
    func clampingBrightness(to range: ClosedRange<Double>) -> UIColor {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard getHue(&h, saturation: &s, brightness: &b, alpha: &a) else { return self }
        return UIColor(hue: h, saturation: s,
                       brightness: min(max(b, CGFloat(range.lowerBound)), CGFloat(range.upperBound)),
                       alpha: a)
    }
}
#elseif canImport(AppKit)
private extension NSColor {
    func byBrightness(_ delta: Double) -> NSColor {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        return NSColor(hue: hue, saturation: saturation,
                       brightness: min(max(brightness + CGFloat(delta), 0), 1), alpha: alpha)
    }

    /// A gray at `ratio` contrast with this color, darker on a light color and lighter on a dark one.
    func edgeReaching(_ ratio: Double) -> NSColor {
        let r = redComponent, g = greenComponent, b = blueComponent
        let target: CGFloat = wcagContrast(wcagLuminance(r, g, b), 0) >= CGFloat(ratio) ? 0 : 1
        let e = edgeBlend(surface: (r, g, b), target: target, ratio: ratio)
        return NSColor(deviceRed: e.0, green: e.1, blue: e.2, alpha: alphaComponent)
    }

    /// This color with its HSB brightness pulled into `range`, keeping hue, saturation, and opacity.
    func clampingBrightness(to range: ClosedRange<Double>) -> NSColor {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return NSColor(hue: h, saturation: s,
                       brightness: min(max(b, CGFloat(range.lowerBound)), CGFloat(range.upperBound)),
                       alpha: a)
    }
}
#endif
