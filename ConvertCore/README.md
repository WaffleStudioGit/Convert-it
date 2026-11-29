# ConvertCore

Pure Swift domain library for the Convert-it iPhone app. No UI.

## Modules

| File | Responsibility |
|------|----------------|
| `Fraction.swift` | Exact rationals — simplify, arithmetic, mixed numbers, parse/format |
| `UnitConversion.swift` | Length, mass, temperature, volume, area, time, speed, data, angle, energy, pressure |
| `Resistor.swift` | 3/4/5-band color ↔ ohms + tolerance; series/parallel |
| `OhmsLaw.swift` | Ohm’s law solver (V/I/R/P); LED series-resistor helper |
| `ConvertCore.swift` | Package metadata |

## Requirements

- Swift 5.9+ (Swift 6 OK)
- Platforms: iOS 17+, macOS 14+ (for local `swift test`)

## Build & test

```bash
cd ConvertCore
swift test
```

## Use from the iOS app

Add the local package in Xcode (**File → Add Package Dependencies… → Add Local…**) pointing at `ConvertCore/`, or declare:

```swift
// In app Package / project
.package(path: "ConvertCore")
```

Then `import ConvertCore`.
