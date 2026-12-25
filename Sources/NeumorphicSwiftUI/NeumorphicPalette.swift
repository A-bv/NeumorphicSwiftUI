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
    /// The other end of that pressed stroke.
    public let baseStroke: Color
    /// Your surface color: the stroke drawn around a button or toggle at rest so the edge
    /// blends in, and the fill of a ``SwiftUICore/View/neumorphicInnerShadow(in:depth:radius:)``
    /// well. Defaults to `.clear`; ``init(surface:accent:)`` sets it to the surface.
    public let background: Color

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
        background: Color = .clear
    ) {
        self.gradientStart = gradientStart
        self.gradientEnd = gradientEnd
        self.lowerShadow = lowerShadow
        self.upperShadow = upperShadow
        self.highlightStroke = highlightStroke
        self.baseStroke = baseStroke
        self.background = background
    }

    /// Builds a full palette from one surface color, deriving the light and dark shades,
    /// the shadows, and the strokes by brightening and darkening it. Use this for the
    /// common case; reach for the memberwise initializer to set every color yourself.
    /// - Parameters:
    ///   - surface: The control's base color, ideally matching the background it sits on.
    ///   - accent: The color outlining a pressed control. Defaults to the app accent.
    public init(surface: Color, accent: Color = .accentColor) {
        self.init(
            gradientStart: surface.brightened(by: 0.07),
            gradientEnd: surface.brightened(by: -0.07),
            lowerShadow: surface.brightened(by: -0.12),
            upperShadow: surface.brightened(by: 0.12),
            highlightStroke: accent,
            baseStroke: surface.brightened(by: -0.07),
            background: surface)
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
}

#if canImport(UIKit)
private extension UIColor {
    func byBrightness(_ delta: Double) -> UIColor {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        guard getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) else { return self }
        return UIColor(hue: hue, saturation: saturation,
                       brightness: min(max(brightness + CGFloat(delta), 0), 1), alpha: alpha)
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
}
#endif
