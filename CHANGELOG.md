# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Git tags exist from 3.2.0 onward; the earlier versions are recorded here for history but
were not tagged.

## 3.8.0 - 2026-12-29

### Added
- `NeumorphicMetrics.lightShadowReach` sets how far the light shadow of a raised or carved shape
  is cast, as a fraction of `depth`. The default, `0.5`, keeps the look of 3.7; `1` casts it as
  far as the dark shadow. The button and toggle don't change.

## 3.7.1 - 2026-12-28

### Fixed
- A palette derived from one surface color draws its pressed and on outline from `baseStroke`
  again. 3.7.0 stopped using that public color, so an app that set its own outline color saw no
  effect; the derived value still meets 3:1 against the surface, and a custom one is drawn as is.

## 3.7.0 - 2026-12-28

### Added
- Controls take a stroke that meets 3:1 against the surface when the system Increase Contrast
  setting is on, so their edge stays visible there. The look is unchanged when it is off.

### Changed
- A palette built from a near white, black or fully vivid surface now pulls that surface just
  inside the brightness limits so the raised look keeps both shadows; an ordinary surface is
  unchanged. Use the palette's `background` behind the controls to match it.
- The pressed and on outline fades to a stroke that meets 3:1 against the surface instead of
  sinking into it, so that state stays legible.

## 3.6.0 - 2026-12-27

### Fixed
- `neumorphicInnerShadow(in:)` now shows under the default palette. It fills the well with
  `background`, which defaults to `.clear`; it now falls back to the opaque `gradientEnd` in
  that case, so a recess is visible without building the palette from a surface color.
- `neumorphicShadow()` no longer casts its two shadows on the same view, the stacking already
  fixed for the button and toggle in 3.4.1, so small raised shapes keep crisp edges.
- The neumorphic toggle now exposes a system switch to the accessibility system, so VoiceOver
  reports the toggle role and the system's own translated on/off value instead of a button with
  a hand-written value.

### Changed
- A disabled button or toggle now dims, so it no longer looks identical to an active one.
- `NeumorphicPalette` and `NeumorphicMetrics` now conform to `Sendable`, so apps using them build clean under strict concurrency.
- A palette built from one surface color now follows light and dark on its own: give it a dynamic surface color and each derived shade resolves for the current appearance.

## 3.5.0 - 2026-11-26

### Added
- `neumorphicInnerShadow(in:)` carves a view into a recessed well of any shape, the inset
  mirror of `neumorphicShadow()`. It reads the palette and metrics from the environment
  like the raised shadow, with optional `depth:` and `radius:` to override them per well.
  Requires iOS 16 / macOS 13, since it uses SwiftUI's inner `ShapeStyle` shadows.

## 3.4.1 - 2026-11-10

### Fixed
- The button and toggle shadows no longer stack: the dark shadow used to also shade the
  light one, which smudged the edges of small controls.

## 3.4.0 - 2026-11-10

### Changed
- The button and toggle now cast their shadows in the palette's `lowerShadow` and
  `upperShadow`, like `neumorphicShadow()`, instead of the gradient colors. They look
  more raised, and one pair of colors sets every shadow. If you pass your own gradient
  colors, set `lowerShadow` and `upperShadow` too, since their defaults suit a light surface.

## 3.3.0 - 2026-07-10

### Added
- `NeumorphicMetrics` tunes the corner radius, shadow softness, stroke width, and depth.
  Inject it with `.neumorphicMetrics(_:)`, or alongside the palette in `.neumorphicTheme`.

## 3.2.0 - 2026-07-09

### Added
- `NeumorphicPalette(surface:accent:)` derives the whole palette from one color, so
  the common case no longer needs all seven colors passed by hand.

### Changed
- The default palette now uses two distinct light shades, so the styles show the
  neumorphic effect even without an injected theme (they were a flat grey before).

### Fixed
- The toggle's on/off change is now instant, matching the button's crisp press.

## 3.1.1 - 2026-07-01

### Added
- MIT `LICENSE`, so the package can now be depended on and redistributed.

### Fixed
- The neumorphic toggle no longer inherits the system button tint and
  press dimming, so its label renders like `NeumorphicButtonStyle`'s.

## 3.1.0 - 2026-06-30

### Added
- `NeumorphicButtonStyle` and `NeumorphicToggleStyle`, aligning the public API on
  the `Neumorphic*` prefix used by `neumorphicShadow()` / `neumorphicTheme(_:)`.

### Deprecated
- `ColorfulButtonStyle` and `DarkToggleStyle` are now deprecated aliases of the
  renamed styles. They keep working and the compiler offers a fix-it; they will be
  removed in a future major release.

### Changed
- Grouped the shared corner radius, shadow blur, and stroke width into a single
  internal `NeumorphicMetrics` so the styles stay visually consistent.

### Fixed
- Installation snippet pointed at `from: "1.0.0"`, which never resolved to the
  current `neumorphicTheme` API; it now points at `3.0.0`.

## 3.0.0 - 2026-06-29

### Changed
- **Breaking:** the palette is now injected through the SwiftUI environment with
  `.neumorphicTheme(_:)` instead of the `NeumorphicTheme.configure(_:)` global.
  This removes the global mutable state, so the palette flows per subtree and the
  styles re-render reactively when it changes.

### Fixed
- Button/toggle hit-test now matches the visible rounded rectangle (was a circle).
- `DarkToggleStyle` reports proper switch accessibility (on/off value plus the
  `.isToggle` trait on iOS 17+).
- README states the real minimum (iOS 15) and drops the stale `#Preview` mentions.

### Added
- Declared the macOS platform so `swift build` / `swift test` work from the CLI.

### Migration
```swift
// Before (2.x)
NeumorphicTheme.configure(palette)

// After (3.0)
ContentView().neumorphicTheme(palette)
```

## 2.1.0 - 2026-06-22

### Changed
- Support iOS 15 by using `PreviewProvider` instead of the `#Preview` macro.

## 2.0.0 - 2026-06-22

### Changed
- **Breaking:** `neumorphicShadow()` is now additive and replaces `outerNeumorphism`;
  the palette gained sensible defaults.

## 1.0.1 - 2026-06-22

### Added
- README and a standalone preview.
- Unit tests covering palette configuration.

## 1.0.0 - 2026-06-22

### Added
- Initial release: palette-agnostic neumorphic theme with a configure entry point.

