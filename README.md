# NeumorphicSwiftUI

**Button and toggle styles for SwiftUI, and a shadow for any view, that look pressed into or raised out of the background.**

[![CI](https://github.com/A-bv/NeumorphicSwiftUI/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/NeumorphicSwiftUI/actions/workflows/ci.yml)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
![iOS 15+ | macOS 12+](https://img.shields.io/badge/platform-iOS%2015%2B%20%7C%20macOS%2012%2B-007AFF?logo=apple&logoColor=white)
![SPM](https://img.shields.io/badge/SPM-compatible-success)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

Pick one color, and the library works out the light and the shadows from it.

<table>
  <tr>
    <td width="50%"><img src="Docs/demo-light.png" width="100%" alt="In light mode: a button with a paper plane, a toggle that is on, with a moon and a blue outline, a circle raised out of the background and a circle carved into it"></td>
    <td width="50%"><img src="Docs/demo-dark.png" width="100%" alt="The same button, toggle and circles in dark mode"></td>
  </tr>
</table>

## Install

In Xcode, **File ▸ Add Package Dependencies…** and paste:
```
https://github.com/A-bv/NeumorphicSwiftUI
```

## Usage
Set one color near the top of your app. Here, `myGray` stands for your own:

```swift
import NeumorphicSwiftUI

ContentView()
    .neumorphicTheme(NeumorphicPalette(surface: .myGray))
```
- **Background:** give your view the palette's `background` color, so the controls blend in. It's your color, slightly adjusted when it is close to white or black, or very vivid.
- **Dark mode:** use a color with a light and a dark variant, and the whole look follows.

Then style anything inside it:
```swift
Button("Send") {}.buttonStyle(NeumorphicButtonStyle())
Toggle("Dark", isOn: $isOn).toggleStyle(NeumorphicToggleStyle())
Circle().fill(Color.myGray).neumorphicShadow()
```
To make a shape look carved in (iOS 16 / macOS 13 and later):

```swift
Color.clear.frame(width: 120, height: 120).neumorphicInnerShadow(in: Circle())
Text("-12 dB").padding(28).neumorphicInnerShadow(in: RoundedRectangle(cornerRadius: 16))
```
If your app also supports iOS 15 or macOS 12, put it inside `if #available(iOS 16, macOS 13, *)`.

See the button, the toggle and the raised shadow in [`Examples/DemoApp`](Examples/DemoApp).

## Customization

To change the corners, the softness of the shadow or the depth:
```swift
ContentView()
    .neumorphicTheme(
        NeumorphicPalette(surface: .myGray),
        metrics: NeumorphicMetrics(cornerRadius: 20, shadowRadius: 16, depth: 16))
```
On raised and carved shapes, the light shadow is cast half as far as the dark one. To cast it just as far, add `lightShadowReach: 1` to the metrics.

The outline of a pressed button, or of a toggle that is on, uses your app's accent color. To choose another one:
```swift
ContentView()
    .neumorphicTheme(NeumorphicPalette(surface: .myGray, accent: .orange))
```

## Accessibility

**Grade: 2/3.** Every WCAG 2.1 AA criterion reviewed on December 28, 2026, with no known problem left.

**To reach 3/3:** listen to it with VoiceOver.

## Architecture

The code has three parts:

- **Theme:** holds the colors and the sizes. SwiftUI's environment passes it to every view below.
- **Styles:** draw the button and the toggle from the theme.
- **Shadows:** make any shape look raised or carved in.

A pressed button, or a toggle that is on, swaps its light and dark shadows, so it looks pushed in.

## Tests

```sh
swift test   # on the Mac
xcodebuild test -scheme NeumorphicSwiftUI -destination 'platform=iOS Simulator,name=iPhone 17'   # on iPhone
```

The tests cover the colors worked out from the surface, the position of the shadows, and that the button and both shadows draw.

## License
MIT. See [LICENSE](LICENSE).
