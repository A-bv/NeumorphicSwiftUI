import SwiftUI

public extension View {
    /// Adds the soft raised neumorphic shadow pair behind a filled shape: a dark cast to the
    /// lower-right and a light cast to the upper-left, read from the palette and metrics in the
    /// environment. Meant for a simple, opaque shape, as after a `.fill(...)`. It draws two
    /// copies of the view behind to cast the two shadows without stacking them, so give it an
    /// opaque fill and avoid stateful or interactive content directly under it.
    func neumorphicShadow() -> some View {
        modifier(NeumorphicShadow())
    }
}

private struct NeumorphicShadow: ViewModifier {
    @Environment(\.neumorphicPalette) private var palette
    @Environment(\.neumorphicMetrics) private var metrics

    func body(content: Content) -> some View {
        // Cast each shadow from its own copy behind the view. Chaining the two `.shadow`s on
        // one view would let the light shadow blur the dark one and smudge small edges, the
        // stacking fixed for the button and toggle in 3.4.1. The copies are decorative, so they
        // are hidden from hit-testing and accessibility to avoid duplicating the view there.
        let offsets = NeumorphicMetrics.raisedShadowOffsets(depth: metrics.depth)
        return content
            .background(shadowLayer(content, color: palette.lowerShadow, offset: offsets.dark))
            .background(shadowLayer(content, color: palette.upperShadow, offset: offsets.light))
    }

    private func shadowLayer(_ content: Content, color: Color, offset: CGFloat) -> some View {
        content
            .shadow(color: color, radius: metrics.shadowRadius, x: offset, y: offset)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
