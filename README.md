# Convert It

Native **iPhone** utility for unit conversion, exact fraction math, resistor color codes, and related electronics helpers.

Built with **SwiftUI** (iOS 17+) and a local **ConvertCore** Swift package for domain math.

## Open & run in Xcode

1. On a Mac, clone this repo and open the project:
   ```bash
   open ConvertIt.xcodeproj
   ```
2. Select an **iPhone simulator** (e.g. iPhone 16) as the run destination.
3. Press **⌘R** to build and run.

Signing: the target uses Automatic signing with an empty Development Team. Pick your personal team under **Signing & Capabilities** if Xcode asks.

### ConvertCore tests (optional)

```bash
cd ConvertCore
swift test
```

(`swift test` requires a Mac with Swift toolchain; the package also supports macOS 14+ for host testing.)

## Features

| Tab | What it does |
|-----|----------------|
| **Convert** | Live dual-pane unit conversion (length, mass, temperature, volume, area, time, speed, data, angle, energy, pressure) with category chips and swap |
| **Calculate** | Fraction calculator — exact rationals, mixed numbers (`1 1/2`), simplify, mixed ↔ improper toggle |
| **Resistor** | Tap-band graphic → Ω (4/5/6-band), Ω → colors (supports `4.7k`), series/parallel editor |
| **Tools** | Large electronics/math/everyday suite — RC/LC, op-amp, Wheatstone, RMS, PCB trace, RGB/hex, BMI, fuel, cooking scale, and prior helpers |

## Architecture

```
ConvertIt.xcodeproj          # iOS app
ConvertIt/                   # SwiftUI shell (tabs, screens, theme)
ConvertCore/                 # Pure Swift domain library (SPM)
  Sources/ConvertCore/       # Fraction, Units, Resistor, Electronics, MoreTools, ExtraTools
  Tests/ConvertCoreTests/    # Unit tests
```

UI follows the design system in the project store (`docs/ios-ui-design.md`) with a classic dark Gruvbox theme: four-tab IA, orange accent, Apple Calculator–style convert panes, and EIA resistor swatches.

## Requirements

- Xcode 15+ (Swift 5.9+)
- iOS 17 deployment target
- iPhone (device family 1); portrait
