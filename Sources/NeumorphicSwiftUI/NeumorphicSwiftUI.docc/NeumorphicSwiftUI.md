# ``NeumorphicSwiftUI``

Soft neumorphic button and toggle styles for SwiftUI, plus raised and recessed shadows, themed by your palette.

## Overview

NeumorphicSwiftUI gives you the pressed-and-raised neumorphic look as plain SwiftUI
styles you apply with a single modifier. It comes with a light default palette, and you
inject your own ``NeumorphicPalette`` through the environment with
``SwiftUICore/View/neumorphicTheme(_:)``, so it fits any app's design system.

```swift
ContentView()
    .neumorphicTheme(myPalette)

// then, anywhere in that subtree:
Button("Send") {}.buttonStyle(NeumorphicButtonStyle())
Toggle("Dark", isOn: $isOn).toggleStyle(NeumorphicToggleStyle())
Circle().fill(Color.cardFill).neumorphicShadow()
```

Without a theme the styles fall back to ``NeumorphicPalette``'s defaults, which show
the effect on a light surface.

## Topics

### Styles

- ``NeumorphicButtonStyle``
- ``NeumorphicToggleStyle``

### Theming

- ``NeumorphicPalette``
- ``NeumorphicMetrics``
- ``SwiftUICore/View/neumorphicTheme(_:)``
- ``SwiftUICore/View/neumorphicTheme(_:metrics:)``
- ``SwiftUICore/View/neumorphicMetrics(_:)``

### Shadows

- ``SwiftUICore/View/neumorphicShadow()``
- ``SwiftUICore/View/neumorphicInnerShadow(in:depth:radius:)``
