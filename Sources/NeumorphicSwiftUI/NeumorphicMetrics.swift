import SwiftUI

/// Tunes the shape and depth of the neumorphic look. Inject it alongside the palette, or
/// on its own, to make the controls rounder, softer, or more raised. Every value has a
/// default matching the built-in look, so you set only what you want to change.
public struct NeumorphicMetrics: Sendable {
    /// The corner roundness of the button and toggle. Larger is rounder.
    public var cornerRadius: CGFloat
    /// The blur of every soft shadow. Larger is softer.
    public var shadowRadius: CGFloat
    /// The width of the outline around a control.
    public var strokeWidth: CGFloat
    /// How far the shadows are cast, which reads as how raised the control looks.
    public var depth: CGFloat
    /// How far the light shadow of a raised or carved shape is cast, as a fraction of `depth`.
    /// The dark shadow is always cast `depth` out; the light one is cast `depth * lightShadowReach`
    /// the other way. The default `0.5` casts it half as far, the look of 3.7; `1` casts it as far
    /// as the dark shadow. It tunes ``SwiftUICore/View/neumorphicShadow()`` and
    /// ``SwiftUICore/View/neumorphicInnerShadow(in:depth:radius:)`` only: the button and toggle
    /// don't use it, as their two shadows are already even.
    public var lightShadowReach: CGFloat

    /// Builds metrics, each parameter defaulting to the built-in look so you set only what you
    /// want to change. A larger `depth` reads as more raised, a larger `shadowRadius` as softer,
    /// a larger `lightShadowReach` casts the light shadow further.
    public init(
        cornerRadius: CGFloat = 10,
        shadowRadius: CGFloat = 10,
        strokeWidth: CGFloat = 4,
        depth: CGFloat = 10,
        lightShadowReach: CGFloat = 0.5
    ) {
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
        self.strokeWidth = strokeWidth
        self.depth = depth
        self.lightShadowReach = lightShadowReach
    }

    /// Offsets for the two background shadows, defined once from `depth` so the raised and
    /// pressed looks stay in proportion. The raised state casts them `depth` points out;
    /// the pressed state pulls them halfway back and flips them.
    func shadowOffsets(isHighlighted: Bool) -> (near: CGFloat, far: CGFloat) {
        isHighlighted ? (near: depth / 2, far: -depth / 2) : (near: -depth, far: depth)
    }

    /// The offset pair for the raised and recessed shadow modifiers, defined once from a
    /// depth so ``SwiftUICore/View/neumorphicShadow()`` and
    /// ``SwiftUICore/View/neumorphicInnerShadow(in:depth:radius:)`` stay in step: the dark
    /// shadow is cast `depth` out, the light one `depth * lightShadowReach` back (half by
    /// default).
    func raisedShadowOffsets(depth: CGFloat) -> (dark: CGFloat, light: CGFloat) {
        (dark: depth, light: -depth * lightShadowReach)
    }
}

private struct NeumorphicMetricsKey: EnvironmentKey {
    static let defaultValue = NeumorphicMetrics()
}

public extension EnvironmentValues {
    /// The metrics the neumorphic styles read. Defaults to ``NeumorphicMetrics``'s own
    /// defaults; override for a subtree with ``SwiftUICore/View/neumorphicMetrics(_:)``.
    var neumorphicMetrics: NeumorphicMetrics {
        get { self[NeumorphicMetricsKey.self] }
        set { self[NeumorphicMetricsKey.self] = newValue }
    }
}

public extension View {
    /// Sets the shape and depth of the neumorphic styles for this subtree.
    func neumorphicMetrics(_ metrics: NeumorphicMetrics) -> some View {
        environment(\.neumorphicMetrics, metrics)
    }

    /// Injects the palette and the metrics together, for a single call near the root.
    func neumorphicTheme(_ palette: NeumorphicPalette, metrics: NeumorphicMetrics) -> some View {
        environment(\.neumorphicPalette, palette)
            .environment(\.neumorphicMetrics, metrics)
    }
}
