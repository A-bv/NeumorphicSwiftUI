import Testing
import SwiftUI
import CoreGraphics
#if canImport(AppKit)
import AppKit
#endif
@testable import NeumorphicSwiftUI

@MainActor
struct NeumorphicSwiftUITests {
    @Test func paletteDefaultsAreSensible() {
        let palette = NeumorphicPalette()
        // The two gradient shades differ so the neumorphic depth shows without a theme.
        #expect(palette.gradientStart == Color(white: 0.97))
        #expect(palette.gradientEnd == Color(white: 0.86))
        #expect(palette.gradientStart != palette.gradientEnd)
        #expect(palette.background == .clear)
        #expect(palette.highlightStroke == .accentColor)
    }

    @Test func environmentDefaultsToThePaletteDefaults() {
        let palette = EnvironmentValues().neumorphicPalette
        #expect(palette.gradientStart == Color(white: 0.97))
        #expect(palette.background == .clear)
    }

    @Test func settingThePaletteEnvironmentValueStoresIt() {
        // The `.neumorphicTheme(_:)` modifier writes this same key; reading back the modified
        // view's environment needs a host, so this covers the key the modifier sets.
        var environment = EnvironmentValues()
        environment.neumorphicPalette = NeumorphicPalette(gradientStart: .red, background: .black)

        #expect(environment.neumorphicPalette.gradientStart == .red)
        #expect(environment.neumorphicPalette.background == .black)
    }

    @Test func surfaceInitDerivesDistinctShadesFromOneColor() {
        let surface = Color(white: 0.9)
        let palette = NeumorphicPalette(surface: surface)
        #expect(palette.background == surface)
        #expect(palette.gradientStart != palette.gradientEnd)
        #expect(palette.highlightStroke == .accentColor)
    }

    @Test func surfaceInitUsesTheGivenAccent() {
        let palette = NeumorphicPalette(surface: Color(white: 0.9), accent: .red)
        #expect(palette.highlightStroke == .red)
    }

#if canImport(AppKit)
    @available(macOS 12.0, *)
    @Test func aPaletteFromADynamicSurfaceKeepsItsShadesDynamic() {
        // A surface that differs between light and dark should yield derived shades that do too.
        let surface = Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(white: 0.17, alpha: 1) : NSColor(white: 0.90, alpha: 1)
        })
        let shade = NeumorphicPalette(surface: surface).gradientEnd
        let light = resolvedRedComponent(of: shade, in: NSAppearance(named: .aqua)!)
        let dark = resolvedRedComponent(of: shade, in: NSAppearance(named: .darkAqua)!)
        #expect(abs(light - dark) > 0.1)
    }
#endif

    @Test func metricsDefaultsMatchTheBuiltInLook() {
        let metrics = NeumorphicMetrics()
        #expect(metrics.cornerRadius == 10)
        #expect(metrics.shadowRadius == 10)
        #expect(metrics.strokeWidth == 4)
        #expect(metrics.depth == 10)
    }

    @Test func raisedShadowOffsetsCastOutward() {
        let offsets = NeumorphicMetrics().shadowOffsets(isHighlighted: false)
        #expect(offsets.near == -10)
        #expect(offsets.far == 10)
    }

    @Test func pressedShadowOffsetsPullInward() {
        let offsets = NeumorphicMetrics().shadowOffsets(isHighlighted: true)
        #expect(offsets.near == 5)
        #expect(offsets.far == -5)
    }

    @Test func depthScalesTheShadowOffsets() {
        let deep = NeumorphicMetrics(depth: 24)
        #expect(deep.shadowOffsets(isHighlighted: false) == (near: -24, far: 24))
        #expect(deep.shadowOffsets(isHighlighted: true) == (near: 12, far: -12))
    }

    @Test func settingTheMetricsEnvironmentValueStoresIt() {
        // As above: `.neumorphicMetrics(_:)` and `.neumorphicTheme(_:metrics:)` write this key.
        var environment = EnvironmentValues()
        environment.neumorphicMetrics = NeumorphicMetrics(cornerRadius: 20, depth: 6)
        #expect(environment.neumorphicMetrics.cornerRadius == 20)
        #expect(environment.neumorphicMetrics.depth == 6)
    }

    @Test func environmentDefaultsToTheMetricsDefaults() {
        #expect(EnvironmentValues().neumorphicMetrics.cornerRadius == 10)
    }

    @Test func raisedModifierOffsetsCastDarkOutAndLightHalfBack() {
        // The pair shared by neumorphicShadow() and neumorphicInnerShadow(in:).
        let offsets = NeumorphicMetrics.raisedShadowOffsets(depth: 12)
        #expect(offsets.dark == 12)
        #expect(offsets.light == -6)
    }

    // The two tests below render the modifiers off-screen and confirm they draw something
    // other than the background, covering the fixes that made the recess show under the
    // default palette and kept the raised shadow from stacking.

    @available(macOS 13.0, iOS 16.0, *)
    @Test func recessedWellIsVisibleUnderTheDefaultPalette() {
        let view = Color.clear.frame(width: 120, height: 120)
            .neumorphicInnerShadow(in: Circle())
            .padding(30)
            .background(Color(white: 0.86))
            .neumorphicTheme(NeumorphicPalette())
        #expect(renderedPixelsDifferingFromBackground(of: view) > 200)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func raisedShadowRendersBehindAShape() {
        let surface = Color(white: 0.9)
        let view = Circle().fill(surface).frame(width: 110, height: 110)
            .neumorphicShadow()
            .padding(30)
            .background(surface)
            .neumorphicTheme(NeumorphicPalette(surface: surface))
        #expect(renderedPixelsDifferingFromBackground(of: view) > 200)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func raisedAndRecessedReadAsOppositeReliefs() {
        // The raised shadow and the recessed well pass the same offset pair; the relief flips
        // only because one draws behind the shape and the other inside it. Compare the
        // upper-left and lower-right brightness of each look to pin that opposite reading.
        let deep = NeumorphicMetrics(shadowRadius: 12, depth: 24)
        let surface = Color(white: 0.85)

        let raised = ZStack {
            surface
            Circle().fill(surface).frame(width: 120, height: 120).neumorphicShadow()
        }
        .frame(width: 200, height: 200)
        .neumorphicTheme(NeumorphicPalette(surface: surface), metrics: deep)
        // Raised: light shadow upper-left, dark shadow lower-right.
        #expect(averageLuminance(of: raised, x: 38, y: 38) > averageLuminance(of: raised, x: 162, y: 162) + 8)

        let recessed = ZStack {
            Color(white: 0.86)
            Color.clear.frame(width: 140, height: 140).neumorphicInnerShadow(in: Circle())
        }
        .frame(width: 200, height: 200)
        .neumorphicTheme(NeumorphicPalette(), metrics: deep)
        // Recessed: the relief flips, dark upper-left and light lower-right.
        #expect(averageLuminance(of: recessed, x: 66, y: 66) < averageLuminance(of: recessed, x: 134, y: 134) - 8)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func aDisabledControlRendersDimmerThanAnEnabledOne() {
        let surface = Color(white: 0.85)
        func control(disabled: Bool) -> some View {
            ZStack {
                surface
                Button("Go") {}.buttonStyle(NeumorphicButtonStyle()).disabled(disabled)
            }
            .frame(width: 200, height: 200)
            .neumorphicTheme(NeumorphicPalette(surface: surface))
        }
        let enabled = totalContrastFromBackground(of: control(disabled: false))
        let disabled = totalContrastFromBackground(of: control(disabled: true))
        #expect(enabled > 0)
        // The disabled surface renders at half opacity, so it blends toward the background.
        #expect(disabled < enabled * 0.8)
    }
}

/// Renders a view to a bitmap and counts the pixels that differ from the top-left corner,
/// taken as the background. Returns -1 if the platform cannot produce the image.
@available(macOS 13.0, iOS 16.0, *)
@MainActor
private func renderedPixelsDifferingFromBackground(of view: some View, side: CGFloat = 180) -> Int {
    let renderer = ImageRenderer(content: view.frame(width: side, height: side))
    renderer.scale = 1
    guard let cgImage = renderer.cgImage else { return -1 }
    let width = cgImage.width, height = cgImage.height
    let bytesPerRow = width * 4
    var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
    guard let context = CGContext(
        data: &pixels, width: width, height: height, bitsPerComponent: 8,
        bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return -1 }
    context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

    func pixel(_ x: Int, _ y: Int) -> (Int, Int, Int) {
        let i = y * bytesPerRow + x * 4
        return (Int(pixels[i]), Int(pixels[i + 1]), Int(pixels[i + 2]))
    }
    let background = pixel(2, 2)
    var differing = 0
    for y in 0..<height {
        for x in 0..<width {
            let p = pixel(x, y)
            let delta = abs(p.0 - background.0) + abs(p.1 - background.1) + abs(p.2 - background.2)
            if delta > 16 { differing += 1 }
        }
    }
    return differing
}

/// Average luminance (0-255) of a small box centered on (x, y) in a 200x200 render of the view.
@available(macOS 13.0, iOS 16.0, *)
@MainActor
private func averageLuminance(of view: some View, x: Int, y: Int, box: Int = 10) -> Double {
    let side = 200
    let renderer = ImageRenderer(content: view.frame(width: CGFloat(side), height: CGFloat(side)))
    renderer.scale = 1
    guard let cgImage = renderer.cgImage else { return -1 }
    let width = cgImage.width, height = cgImage.height
    let bytesPerRow = width * 4
    var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
    guard let context = CGContext(
        data: &pixels, width: width, height: height, bitsPerComponent: 8,
        bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return -1 }
    context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

    var sum = 0.0, count = 0
    for yy in (y - box)...(y + box) {
        for xx in (x - box)...(x + box) {
            guard xx >= 0, yy >= 0, xx < width, yy < height else { continue }
            let i = yy * bytesPerRow + xx * 4
            sum += 0.299 * Double(pixels[i]) + 0.587 * Double(pixels[i + 1]) + 0.114 * Double(pixels[i + 2])
            count += 1
        }
    }
    return count == 0 ? -1 : sum / Double(count)
}

#if canImport(AppKit)
/// The red component (0-1) of a color resolved for a specific light or dark appearance.
@MainActor
private func resolvedRedComponent(of color: Color, in appearance: NSAppearance) -> Double {
    var value = 0.0
    appearance.performAsCurrentDrawingAppearance {
        if let rgb = NSColor(color).usingColorSpace(.deviceRGB) {
            value = Double(rgb.redComponent)
        }
    }
    return value
}
#endif

/// Sum of each pixel's luminance distance from the top-left corner (the background), over a
/// 180x180 render. Higher means more of the view stands out from its background.
@available(macOS 13.0, iOS 16.0, *)
@MainActor
private func totalContrastFromBackground(of view: some View, side: CGFloat = 180) -> Double {
    let renderer = ImageRenderer(content: view.frame(width: side, height: side))
    renderer.scale = 1
    guard let cgImage = renderer.cgImage else { return -1 }
    let width = cgImage.width, height = cgImage.height
    let bytesPerRow = width * 4
    var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
    guard let context = CGContext(
        data: &pixels, width: width, height: height, bitsPerComponent: 8,
        bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return -1 }
    context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

    func luminance(_ i: Int) -> Double {
        0.299 * Double(pixels[i]) + 0.587 * Double(pixels[i + 1]) + 0.114 * Double(pixels[i + 2])
    }
    let background = luminance(2 * bytesPerRow + 2 * 4)
    var total = 0.0
    for y in 0..<height {
        for x in 0..<width {
            total += abs(luminance(y * bytesPerRow + x * 4) - background)
        }
    }
    return total
}
